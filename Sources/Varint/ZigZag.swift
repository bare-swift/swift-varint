// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Copyright (c) 2026 The bare-swift Project Authors.

extension Varint {
    /// ZigZag bit transformation used by protobuf `sint32` / `sint64`.
    ///
    /// Maps signed integers to unsigned by interleaving positive and negative
    /// values (0 → 0, -1 → 1, 1 → 2, -2 → 3, 2 → 4, ...). This makes small-
    /// magnitude negative numbers encode in few varint bytes; without ZigZag,
    /// negative numbers would always take 10 bytes due to sign extension.
    ///
    /// Compose with ``Varint/encode(_:)`` for the protobuf wire form.
    public enum ZigZag: Sendable {
        /// Encode a signed 32-bit integer as a 32-bit unsigned via ZigZag.
        public static func encode(_ value: Int32) -> UInt32 {
            // Use bitPattern to avoid overflow on Int32.min.
            // Formula: (value << 1) XOR (value >> 31) where >> is arithmetic.
            let shifted = UInt32(bitPattern: value &<< 1)
            let signMask = UInt32(bitPattern: value >> 31)
            return shifted ^ signMask
        }

        /// Inverse of ``encode(_:)-(Int32)``.
        public static func decode(_ encoded: UInt32) -> Int32 {
            // Formula: (encoded >> 1) XOR -(encoded & 1)
            let half = encoded >> 1
            let signMask = (encoded & 1 == 1) ? UInt32.max : UInt32(0)
            return Int32(bitPattern: half ^ signMask)
        }

        /// Encode a signed 64-bit integer as a 64-bit unsigned via ZigZag.
        public static func encode(_ value: Int64) -> UInt64 {
            let shifted = UInt64(bitPattern: value &<< 1)
            let signMask = UInt64(bitPattern: value >> 63)
            return shifted ^ signMask
        }

        /// Inverse of ``encode(_:)-(Int64)``.
        public static func decode(_ encoded: UInt64) -> Int64 {
            let half = encoded >> 1
            let signMask = (encoded & 1 == 1) ? UInt64.max : UInt64(0)
            return Int64(bitPattern: half ^ signMask)
        }
    }
}
