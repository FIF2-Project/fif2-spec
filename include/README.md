# Format definitions

Structures and constants of FIF2 (magic, version, header
offsets, field sizes and types, flags), ready to drop into your own code.
All files describe format version **3.3**. See the [specification](https://fif2.org/fif2-spec.html)
for what each field means.

| Language | File | Usage |
| --- | --- | --- |
| [C / C++](fif2format.h) | [`fif2format.h`](fif2format.h) | `#include "fif2format.h"` |
| [C#](fif2format.cs) | [`fif2format.cs`](fif2format.cs) | namespace `Fif2Format`, e.g. `MemoryMarshal.Read<Fif2Header>(bytes)` |
| [Java](fif2format.java) | [`fif2format.java`](fif2format.java) | class `fif2format`, e.g. `buf.getInt(fif2format.Offset.WIDTH)` on a little-endian `ByteBuffer` |
| [JavaScript](fif2format.js) | [`fif2format.js`](fif2format.js) | ES module: `import { FIF2 } from './fif2format.js';` (use with `DataView`) |
| [Pascal (Delphi, Free Pascal)](fif2format.pas) | [`fif2format.pas`](fif2format.pas) | `uses FIF2Format;` |
| [PHP](fif2format.inc.php) | [`fif2format.inc.php`](fif2format.inc.php) | `require 'fif2format.inc.php';` (codes for `pack()`/`unpack()`) |
| [Python](fif2format.py) | [`fif2format.py`](fif2format.py) | `from fif2format import FIF2` (codes for `struct.unpack_from('<' + code, ...)`) |
| [Rust](fif2format.rs) | [`fif2format.rs`](fif2format.rs) | `#[path = "fif2format.rs"] mod fif2format;` |
| [Swift](fif2format.swift) | [`fif2format.swift`](fif2format.swift) | add to your target, e.g. `FIF2.Offset.width` |

## Notes

- All multi-byte values are **little-endian**.
- The C, C#, Pascal and Rust structs map directly onto the file bytes only on
  little-endian systems (x86, x64, ARM LE). Big-endian systems must read the
  fields one at a time using the offsets.
- Java has no unsigned types, so convert `u8`/`u16`/`u32` values with
  `Byte.toUnsignedInt()`, `Short.toUnsignedInt()` and
  `Integer.toUnsignedLong()`.
- Swift does not guarantee struct layout, so the Swift file provides offsets
  only.

These files are released under the [MIT License](../LICENSE).
