// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception

import Testing
@testable import Varint

@Suite("Varint round-trip")
struct VarintRoundTripTests {
    @Test("ULEB128: encode → decode is identity for many values")
    func unsignedRoundTrip() throws {
        let values: [UInt64] = [
            0, 1, 2, 100, 127, 128, 255, 256, 1000, 16383, 16384,
            624485, UInt64(UInt32.max),
            UInt64.max - 1, UInt64.max,
        ]
        for v in values {
            let bytes = Varint.encode(v)
            let (decoded, n) = try Varint.decode(bytes)
            #expect(decoded == v, "value \(v)")
            #expect(n == bytes.count, "value \(v)")
        }
    }

    @Test("SLEB128: encode → decode is identity for many values")
    func signedRoundTrip() throws {
        let values: [Int64] = [
            0, 1, -1, 64, -64, 100, -100, 12345, -12345,
            123456, -123456,
            Int64.max, Int64.min,
            Int64.max - 1, Int64.min + 1,
        ]
        for v in values {
            let bytes = Varint.encodeSignedLEB128(v)
            let (decoded, n) = try Varint.decodeSignedLEB128(bytes)
            #expect(decoded == v, "value \(v)")
            #expect(n == bytes.count, "value \(v)")
        }
    }

    @Test("Protobuf sint64 round-trip: ZigZag.encode → Varint.encode → Varint.decode → ZigZag.decode")
    func protobufSint64RoundTrip() throws {
        let values: [Int64] = [0, 1, -1, 100, -100, 123456, -123456,
                                Int64.max, Int64.min]
        for v in values {
            let zz = Varint.ZigZag.encode(v)
            let bytes = Varint.encode(zz)
            let (decodedU, _) = try Varint.decode(bytes)
            let final = Varint.ZigZag.decode(decodedU)
            #expect(final == v, "value \(v)")
        }
    }

    @Test("Pseudo-random ULEB128 round-trip across many values")
    func unsignedRandom() throws {
        var seed: UInt64 = 0x9E37_79B9_7F4A_7C15
        for _ in 0..<200 {
            // xorshift-ish PRNG, deterministic.
            seed ^= seed << 13
            seed ^= seed >> 7
            seed ^= seed << 17
            let bytes = Varint.encode(seed)
            let (decoded, _) = try Varint.decode(bytes)
            #expect(decoded == seed)
        }
    }

    @Test("Pseudo-random SLEB128 round-trip across many values")
    func signedRandom() throws {
        var seed: UInt64 = 0xDEAD_BEEF_CAFE_BABE
        for _ in 0..<200 {
            seed ^= seed << 13
            seed ^= seed >> 7
            seed ^= seed << 17
            let v = Int64(bitPattern: seed)
            let bytes = Varint.encodeSignedLEB128(v)
            let (decoded, _) = try Varint.decodeSignedLEB128(bytes)
            #expect(decoded == v)
        }
    }
}
