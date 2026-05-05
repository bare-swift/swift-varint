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
}
