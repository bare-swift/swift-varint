# swift-varint

Sendable, Foundation-free LEB128 (unsigned + signed) and ZigZag codecs for Swift 6.

The wire format is shared with protobuf varints, DWARF, and WebAssembly.

Part of the [bare-swift](https://github.com/bare-swift) ecosystem.

## Install

Add to your `Package.swift`:

```swift
.package(url: "https://github.com/bare-swift/swift-varint.git", from: "0.1.0")
```

Then depend on the `Varint` product:

```swift
.product(name: "Varint", package: "swift-varint")
```

## Usage

```swift
import Varint

// Unsigned LEB128 (== protobuf varint, == DWARF/WASM unsigned LEB128)
let bytes = Varint.encode(624485 as UInt64)
// → [0xE5, 0x8E, 0x26]
let (value, n) = try Varint.decode(bytes)
// → value: 624485, n: 3

// Signed LEB128 (DWARF/WASM signed LEB128 — sign-extension semantics)
let signed = Varint.encodeSignedLEB128(-123456)
// → [0xC0, 0xBB, 0x78]
let (sv, sn) = try Varint.decodeSignedLEB128(signed)
// → sv: -123456, sn: 3

// ZigZag (used by protobuf sint32 / sint64; combine with Varint.encode for the wire form)
let zz: UInt64 = Varint.ZigZag.encode(Int64(-1))
// → 1
let back: Int64 = Varint.ZigZag.decode(zz)
// → -1

// Protobuf sint32 round-trip:
let wire = Varint.encode(UInt64(Varint.ZigZag.encode(Int32(-12345))))
let (decoded, _) = try Varint.decode(wire)
let original: Int32 = Varint.ZigZag.decode(UInt32(decoded))
```

## Documentation

Full DocC documentation: <https://bare-swift.github.io/swift-varint/>

## Source

Translated from the Rust crates [`leb128`](https://crates.io/crates/leb128) and [`integer-encoding`](https://crates.io/crates/integer-encoding).

## License

Apache 2.0 with LLVM exception. See [LICENSE](./LICENSE) and [NOTICE](./NOTICE).
