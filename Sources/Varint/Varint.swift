// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Copyright (c) 2026 The bare-swift Project Authors.

/// Sendable, Foundation-free LEB128 (unsigned + signed) and ZigZag codecs.
///
/// The wire format is shared with protobuf varints, DWARF, and WebAssembly.
/// Decoders return `(value, bytesConsumed)` so callers can stream from a
/// byte buffer.
public enum Varint: Sendable {
    /// Encode an unsigned 64-bit integer as ULEB128 (also known as protobuf
    /// "varint" or DWARF/WASM unsigned LEB128). 7 bits per byte; high bit of
    /// every byte except the last is the continuation flag.
    public static func encode(_ value: UInt64) -> [UInt8] {
        var v = value
        var out: [UInt8] = []
        repeat {
            var byte = UInt8(v & 0x7F)
            v >>= 7
            if v != 0 {
                byte |= 0x80  // continuation
            }
            out.append(byte)
        } while v != 0
        return out
    }

    /// Decode a ULEB128-encoded unsigned integer from the start of `bytes`.
    /// Returns the decoded value and the number of bytes consumed.
    ///
    /// - Throws: ``VarintError/truncated`` if the input ends before a
    ///   continuation-clear byte is found. ``VarintError/overflow`` if the
    ///   encoding would exceed 64 bits (more than 10 bytes, or a 10th byte
    ///   whose value bits don't fit in the remaining 1 bit of the result).
    public static func decode(_ bytes: some Collection<UInt8>) throws(VarintError) -> (value: UInt64, bytesConsumed: Int) {
        var result: UInt64 = 0
        var shift: UInt64 = 0
        var consumed = 0
        for byte in bytes {
            consumed += 1
            // Bit width check: after consumed = 10 we have shift == 63 and only
            // 1 more bit fits. Reject any value byte that would overflow.
            if shift >= 64 {
                throw .overflow
            }
            let chunk = UInt64(byte & 0x7F)
            // Detect overflow on the 10th byte: the 7-bit chunk shifted left
            // by 63 must not have any bits beyond bit 63 set. That means the
            // chunk itself must be 0 or 1.
            if shift == 63 && chunk > 1 {
                throw .overflow
            }
            result |= chunk << shift
            if byte & 0x80 == 0 {
                return (result, consumed)
            }
            shift += 7
        }
        // Ran out of bytes with the continuation bit still set.
        throw .truncated
    }

    /// Encode a signed 64-bit integer as SLEB128 (DWARF / WASM signed LEB128).
    /// Uses sign extension to terminate; the high bit of the final 7-bit chunk
    /// is the sign bit of the value.
    public static func encodeSignedLEB128(_ value: Int64) -> [UInt8] {
        var v = value
        var out: [UInt8] = []
        var more = true
        while more {
            var byte = UInt8(UInt64(bitPattern: v) & 0x7F)
            v >>= 7  // arithmetic shift in Swift for SignedInteger
            let signBitOfByte = (byte & 0x40) != 0
            if (v == 0 && !signBitOfByte) || (v == -1 && signBitOfByte) {
                more = false
            } else {
                byte |= 0x80  // continuation
            }
            out.append(byte)
        }
        return out
    }

    /// Decode an SLEB128-encoded signed integer from the start of `bytes`.
    /// Returns the decoded value and the number of bytes consumed.
    ///
    /// - Throws: ``VarintError/truncated`` if the input ends before a
    ///   continuation-clear byte. ``VarintError/overflow`` if the encoding
    ///   exceeds 10 bytes (the maximum for `Int64`).
    public static func decodeSignedLEB128(_ bytes: some Collection<UInt8>) throws(VarintError) -> (value: Int64, bytesConsumed: Int) {
        var result: UInt64 = 0
        var shift: UInt64 = 0
        var consumed = 0
        for byte in bytes {
            consumed += 1
            if consumed > 10 {
                throw .overflow
            }
            let chunk = UInt64(byte & 0x7F)
            result |= chunk << shift
            shift += 7
            if byte & 0x80 == 0 {
                // Sign-extend: if the high bit of the final 7-bit chunk is 1
                // and we didn't fill all 64 bits, replicate the sign bit upward.
                if shift < 64 && (byte & 0x40) != 0 {
                    result |= UInt64.max << shift
                }
                return (Int64(bitPattern: result), consumed)
            }
        }
        throw .truncated
    }
}
