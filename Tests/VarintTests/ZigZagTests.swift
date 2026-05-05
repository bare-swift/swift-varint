// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception

import Testing
@testable import Varint

@Suite("Varint.ZigZag")
struct ZigZagTests {
    @Test("ZigZag.encode(Int32) canonical mapping: 0→0, -1→1, 1→2, -2→3, 2→4")
    func encodeInt32Canonical() {
        #expect(Varint.ZigZag.encode(Int32(0)) == 0)
        #expect(Varint.ZigZag.encode(Int32(-1)) == 1)
        #expect(Varint.ZigZag.encode(Int32(1)) == 2)
        #expect(Varint.ZigZag.encode(Int32(-2)) == 3)
        #expect(Varint.ZigZag.encode(Int32(2)) == 4)
    }

    @Test("ZigZag.encode(Int32.max) == UInt32(4_294_967_294)  // 2*Int32.max")
    func encodeInt32Max() {
        #expect(Varint.ZigZag.encode(Int32.max) == UInt32(4_294_967_294))
    }

    @Test("ZigZag.encode(Int32.min) == UInt32.max  // 2*|Int32.min| - 1")
    func encodeInt32Min() {
        #expect(Varint.ZigZag.encode(Int32.min) == UInt32.max)
    }

    @Test("ZigZag.decode(Int32) is inverse of encode")
    func decodeInt32IsInverse() {
        let values: [Int32] = [0, 1, -1, 2, -2, 100, -100, Int32.max, Int32.min]
        for v in values {
            let encoded = Varint.ZigZag.encode(v)
            let decoded = Varint.ZigZag.decode(encoded)
            #expect(decoded == v)
        }
    }

    @Test("ZigZag.encode(Int64) canonical mapping")
    func encodeInt64Canonical() {
        #expect(Varint.ZigZag.encode(Int64(0)) == 0)
        #expect(Varint.ZigZag.encode(Int64(-1)) == 1)
        #expect(Varint.ZigZag.encode(Int64(1)) == 2)
    }

    @Test("ZigZag.encode(Int64.max) == UInt64(0xFFFFFFFFFFFFFFFE)")
    func encodeInt64Max() {
        #expect(Varint.ZigZag.encode(Int64.max) == 0xFFFFFFFFFFFFFFFE)
    }

    @Test("ZigZag.encode(Int64.min) == UInt64.max")
    func encodeInt64Min() {
        #expect(Varint.ZigZag.encode(Int64.min) == UInt64.max)
    }

    @Test("ZigZag.decode(Int64) is inverse of encode")
    func decodeInt64IsInverse() {
        let values: [Int64] = [0, 1, -1, 2, -2, 100, -100, Int64.max, Int64.min,
                                123456789, -123456789]
        for v in values {
            let encoded = Varint.ZigZag.encode(v)
            let decoded = Varint.ZigZag.decode(encoded)
            #expect(decoded == v)
        }
    }
}
