# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/).

## [Unreleased]

### Changed
- Minimum toolchain raised to Swift 6.4 (`swift-tools-version: 6.4`), per [RFC-0044](https://github.com/bare-swift/bare-swift/blob/main/rfcs/0044-swift-6.4-toolchain-floor.md). CI now builds and tests on Swift 6.4 on macOS and Linux. No source or API changes.

## [0.1.0] - 2026-05-05

### Added
- `Varint.encode(_:)` / `Varint.decode(_:)` — unsigned LEB128 codec for `UInt64`. Wire-compatible with protobuf `varint`, DWARF unsigned LEB128, and WebAssembly's unsigned varuint.
- `Varint.encodeSignedLEB128(_:)` / `Varint.decodeSignedLEB128(_:)` — signed LEB128 codec for `Int64` (sign-extension semantics). Wire-compatible with DWARF and WebAssembly signed LEB128.
- `Varint.ZigZag.encode(_:)` / `Varint.ZigZag.decode(_:)` for both `Int32` and `Int64`. Combine with `Varint.encode` for the protobuf `sint32` / `sint64` wire form.
- `VarintError` typed error enum (`truncated`, `overflow`).
- DocC documentation, full README example, NOTICE crediting upstream `leb128` and `integer-encoding` Rust crates.

### Limitations (out of scope for v0.1)
- Generic encode/decode over arbitrary `FixedWidthInteger` widths. v0.1 fixes the surface to `UInt64` / `Int64`; callers cast smaller types.
- Streaming `AsyncSequence` API.
- Protobuf wire-type tags / full protobuf encoder.
