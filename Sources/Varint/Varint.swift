// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Copyright (c) 2026 The bare-swift Project Authors.

/// Sendable, Foundation-free LEB128 (unsigned + signed) and ZigZag codecs.
///
/// The wire format is shared with protobuf varints, DWARF, and WebAssembly.
/// Decoders return `(value, bytesConsumed)` so callers can stream from a
/// byte buffer.
public enum Varint: Sendable {}
