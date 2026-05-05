# Test-parity exceptions

Per [RFC-0002](https://github.com/bare-swift/bare-swift/blob/main/rfcs/0002-test-parity-policy.md), this file documents why some upstream test cases are not extracted as fixtures.

## Source: `leb128` (Rust crate)

The `leb128` crate's tests live as inline `#[test]` cases in `src/lib.rs` —
hand-coded vectors plus property tests. The Swift translation:

- Hand-coded vectors translate directly: ULEB128(0)=[0x00], ULEB128(127)=[0x7F],
  ULEB128(128)=[0x80, 0x01], ULEB128(624485)=[0xE5, 0x8E, 0x26], etc. Captured
  in `ULEB128EncodeTests.swift` and `SLEB128EncodeTests.swift`.
- Property tests (round-trip random values) translate to deterministic
  pseudo-random round-trip tests in `VarintRoundTripTests.swift`.

## Source: `integer-encoding` (Rust crate)

Same situation — inline tests over hand-coded vectors plus round-trips.
Translated to `ULEB128EncodeTests.swift` (since protobuf "varint" is wire-
identical to ULEB128) and `ZigZagTests.swift` (for the bit transformation).

## Refresh

When upstream releases new versions, re-read inline tests and add Swift
equivalents for any new cases. Record source commits here when refreshing:

- `leb128`: tracked at upstream commit (record at next refresh)
- `integer-encoding`: tracked at upstream commit (record at next refresh)
