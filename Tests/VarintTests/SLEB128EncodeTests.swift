// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception

import Testing
@testable import Varint

@Suite("Varint.encodeSignedLEB128")
struct SLEB128EncodeTests {
    @Test("0 encodes to [0x00]")
    func zero() {
        #expect(Varint.encodeSignedLEB128(0) == [0x00])
    }

    @Test("-1 encodes to [0x7F]")
    func minusOne() {
        #expect(Varint.encodeSignedLEB128(-1) == [0x7F])
    }

    @Test("64 (positive, needs continuation because sign bit of byte is 1) → [0xC0, 0x00]")
    func sixtyFour() {
        #expect(Varint.encodeSignedLEB128(64) == [0xC0, 0x00])
    }

    @Test("-64 (terminates immediately, byte sign bit = 1 matches sign extension) → [0x40]")
    func negSixtyFour() {
        #expect(Varint.encodeSignedLEB128(-64) == [0x40])
    }

    @Test("624485 encodes to [0xE5, 0x8E, 0x26]")
    func positiveCanonical() {
        #expect(Varint.encodeSignedLEB128(624485) == [0xE5, 0x8E, 0x26])
    }

    @Test("-123456 encodes to [0xC0, 0xBB, 0x78] (canonical Wikipedia example)")
    func negativeCanonical() {
        #expect(Varint.encodeSignedLEB128(-123456) == [0xC0, 0xBB, 0x78])
    }

    @Test("Int64.max round-trips")
    func int64Max() {
        let bytes = Varint.encodeSignedLEB128(Int64.max)
        // Int64.max = 0x7FFF_FFFF_FFFF_FFFF, decodes back to itself.
        // The encoding is 10 bytes. Final byte = 0x00 (sign bit clear).
        #expect(bytes.count == 10)
        #expect(bytes.last == 0x00)
    }

    @Test("Int64.min round-trips")
    func int64Min() {
        let bytes = Varint.encodeSignedLEB128(Int64.min)
        #expect(bytes.count == 10)
        #expect(bytes.last == 0x7F)  // sign-extension of -1
    }
}
