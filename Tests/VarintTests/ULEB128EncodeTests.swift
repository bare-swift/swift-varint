// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception

import Testing
@testable import Varint

@Suite("Varint.encode (unsigned LEB128)")
struct ULEB128EncodeTests {
    @Test("0 encodes to [0x00]")
    func zero() {
        #expect(Varint.encode(0) == [0x00])
    }

    @Test("1 encodes to [0x01]")
    func one() {
        #expect(Varint.encode(1) == [0x01])
    }

    @Test("127 (max single-byte) encodes to [0x7F]")
    func maxSingleByte() {
        #expect(Varint.encode(127) == [0x7F])
    }

    @Test("128 (min two-byte) encodes to [0x80, 0x01]")
    func minTwoByte() {
        #expect(Varint.encode(128) == [0x80, 0x01])
    }

    @Test("624485 encodes to [0xE5, 0x8E, 0x26] (canonical Wikipedia example)")
    func canonical() {
        #expect(Varint.encode(624485) == [0xE5, 0x8E, 0x26])
    }

    @Test("UInt32.max encodes to 5 bytes")
    func uint32Max() {
        let bytes = Varint.encode(UInt64(UInt32.max))
        #expect(bytes == [0xFF, 0xFF, 0xFF, 0xFF, 0x0F])
    }

    @Test("UInt64.max encodes to 10 bytes ending with 0x01")
    func uint64Max() {
        let bytes = Varint.encode(UInt64.max)
        #expect(bytes.count == 10)
        #expect(bytes == [0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0x01])
    }
}
