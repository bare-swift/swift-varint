// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception

import Testing
@testable import Varint

@Suite("Varint.decodeSignedLEB128")
struct SLEB128DecodeTests {
    @Test("[0x00] decodes to (0, 1)")
    func zero() throws {
        let (v, n) = try Varint.decodeSignedLEB128([0x00] as [UInt8])
        #expect(v == 0)
        #expect(n == 1)
    }

    @Test("[0x7F] decodes to (-1, 1)")
    func minusOne() throws {
        let (v, n) = try Varint.decodeSignedLEB128([0x7F] as [UInt8])
        #expect(v == -1)
        #expect(n == 1)
    }

    @Test("[0xC0, 0x00] decodes to (64, 2)")
    func sixtyFour() throws {
        let (v, n) = try Varint.decodeSignedLEB128([0xC0, 0x00] as [UInt8])
        #expect(v == 64)
        #expect(n == 2)
    }

    @Test("[0x40] decodes to (-64, 1)")
    func negSixtyFour() throws {
        let (v, n) = try Varint.decodeSignedLEB128([0x40] as [UInt8])
        #expect(v == -64)
        #expect(n == 1)
    }

    @Test("[0xE5, 0x8E, 0x26] decodes to (624485, 3)")
    func positiveCanonical() throws {
        let (v, n) = try Varint.decodeSignedLEB128([0xE5, 0x8E, 0x26] as [UInt8])
        #expect(v == 624485)
        #expect(n == 3)
    }

    @Test("[0xC0, 0xBB, 0x78] decodes to (-123456, 3)")
    func negativeCanonical() throws {
        let (v, n) = try Varint.decodeSignedLEB128([0xC0, 0xBB, 0x78] as [UInt8])
        #expect(v == -123456)
        #expect(n == 3)
    }

    @Test("truncated input throws .truncated")
    func truncated() {
        #expect(throws: VarintError.truncated) {
            try Varint.decodeSignedLEB128([0x80] as [UInt8])
        }
        #expect(throws: VarintError.truncated) {
            try Varint.decodeSignedLEB128([UInt8]())
        }
    }

    @Test("overflow: more than 10 bytes throws .overflow")
    func overflowLength() {
        let bytes: [UInt8] = [0x80, 0x80, 0x80, 0x80, 0x80, 0x80, 0x80, 0x80, 0x80, 0x80, 0x00]
        #expect(throws: VarintError.overflow) {
            try Varint.decodeSignedLEB128(bytes)
        }
    }
}
