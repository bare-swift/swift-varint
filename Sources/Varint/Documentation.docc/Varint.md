# ``Varint``

Sendable, Foundation-free LEB128 (unsigned + signed) and ZigZag codecs for Swift 6.

## Overview

`Varint` provides three small primitives:

- **Unsigned LEB128**: ``Varint/encode(_:)`` and ``Varint/decode(_:)`` for `UInt64`. The wire format is shared with protobuf varints, DWARF unsigned LEB128, and WebAssembly's unsigned varuint.
- **Signed LEB128**: ``Varint/encodeSignedLEB128(_:)`` and ``Varint/decodeSignedLEB128(_:)`` for `Int64`. Uses sign extension (different from ZigZag). Shared with DWARF signed LEB128 and WebAssembly's signed varint.
- **ZigZag**: ``Varint/ZigZag`` — the bit transformation used by protobuf `sint32` / `sint64`. Compose with ``Varint/encode(_:)`` for the protobuf wire form.

All public API is `Sendable`. Decoders return `(value, bytesConsumed)` so callers can stream from a byte buffer.

```swift
import Varint

let wire = Varint.encode(624485 as UInt64)        // [0xE5, 0x8E, 0x26]
let (v, _) = try Varint.decode(wire)              // 624485
```

## Topics

### Unsigned LEB128 (protobuf varint, DWARF, WASM)

- ``Varint/encode(_:)``
- ``Varint/decode(_:)``

### Signed LEB128 (DWARF, WASM signed)

- ``Varint/encodeSignedLEB128(_:)``
- ``Varint/decodeSignedLEB128(_:)``

### ZigZag (protobuf sint32 / sint64)

- ``Varint/ZigZag``

### Errors

- ``VarintError``
