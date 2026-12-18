// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Copyright (c) 2026 The bare-swift Project Authors.

/// Errors thrown by ``Varint`` decoders.
///
/// This enum is frozen: no cases will be added before 2.0, so an exhaustive
/// `switch` over it needs no `default:` case.
@frozen
public enum VarintError: Error, Equatable, Sendable {
    /// The input ended before the high (continuation) bit of a byte was
    /// cleared. The encoder should have produced a final byte with the high
    /// bit clear; the input is incomplete.
    case truncated

    /// The encoded value would exceed the bit width of the result type.
    /// For `UInt64` / `Int64`, the maximum LEB128 length is 10 bytes;
    /// longer encodings or 10-byte encodings whose final byte would
    /// shift bits out of range trigger this error.
    case overflow
}
