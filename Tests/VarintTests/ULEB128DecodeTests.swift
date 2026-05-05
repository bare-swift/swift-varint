// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception

import Testing
@testable import Varint

@Suite("Varint.decode (unsigned LEB128)")
struct ULEB128DecodeTests {
    @Test("[0x00] decodes to (0, 1)")
    func zero() throws {
        let (v, n) = try Varint.decode([0x00] as [UInt8])
        #expect(v == 0)
        #expect(n == 1)
    }

    @Test("[0x7F] decodes to (127, 1)")
    func maxSingleByte() throws {
        let (v, n) = try Varint.decode([0x7F] as [UInt8])
        #expect(v == 127)
        #expect(n == 1)
    }

    @Test("[0x80, 0x01] decodes to (128, 2)")
    func minTwoByte() throws {
        let (v, n) = try Varint.decode([0x80, 0x01] as [UInt8])
        #expect(v == 128)
        #expect(n == 2)
    }

    @Test("[0xE5, 0x8E, 0x26] decodes to (624485, 3)")
    func canonical() throws {
        let (v, n) = try Varint.decode([0xE5, 0x8E, 0x26] as [UInt8])
        #expect(v == 624485)
        #expect(n == 3)
    }

    @Test("UInt64.max round trip")
    func uint64Max() throws {
        let bytes: [UInt8] = [0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0x01]
        let (v, n) = try Varint.decode(bytes)
        #expect(v == UInt64.max)
        #expect(n == 10)
    }

    @Test("decode stops at first continuation-clear byte; bytesConsumed reflects that")
    func partialBuffer() throws {
        // Trailing garbage after a complete ULEB128 should be ignored;
        // bytesConsumed reports only the consumed prefix.
        let bytes: [UInt8] = [0x05, 0xDE, 0xAD]
        let (v, n) = try Varint.decode(bytes)
        #expect(v == 5)
        #expect(n == 1)
    }

    @Test("truncated input throws .truncated")
    func truncated() {
        // High bit set but no continuation byte
        #expect(throws: VarintError.truncated) {
            try Varint.decode([0x80] as [UInt8])
        }
        // Empty buffer
        #expect(throws: VarintError.truncated) {
            try Varint.decode([UInt8]())
        }
    }

    @Test("overflow: 11 continuation bytes throws .overflow")
    func overflowLength() {
        // 10 0x80 bytes + 1 terminating 0x01 — 11 bytes total, exceeds 10-byte max
        let bytes: [UInt8] = [0x80, 0x80, 0x80, 0x80, 0x80, 0x80, 0x80, 0x80, 0x80, 0x80, 0x01]
        #expect(throws: VarintError.overflow) {
            try Varint.decode(bytes)
        }
    }

    @Test("overflow: 10-byte encoding with high bits set in final byte throws .overflow")
    func overflowHighBitsInFinal() {
        // 10-byte ULEB128 of UInt64.max has final byte 0x01.
        // Final byte 0x02 means bit 64 of the encoded integer would be set → overflow.
        let bytes: [UInt8] = [0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0x02]
        #expect(throws: VarintError.overflow) {
            try Varint.decode(bytes)
        }
    }
}
