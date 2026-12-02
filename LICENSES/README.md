# Historical source attribution

`src/c/radix_value.c` adapts the `radix_value` helper and
`src/c/string_to_integer.c` adapts the `_stol` helper from Open Watcom's
`bld/clib/convert/c/strtol.c`, retaining its Sybase copyright and license notice.
`src/c/integer_wrappers.c` adapts its signed and unsigned conversion wrappers.
The source is pinned to revision
[`6b9cb4438959d845a2b4dd4bf19f7908ecd608e9`](https://github.com/open-watcom/open-watcom-v2/blob/6b9cb4438959d845a2b4dd4bf19f7908ecd608e9/bld/clib/convert/c/strtol.c).

The accompanying [Sybase Open Watcom Public License version 1.0](Sybase-Open-Watcom-1.0.txt)
is reproduced from the upstream
[`license.txt` at revision b97dd4e41d5565caf7a114202961235caa070836](https://github.com/open-watcom/open-watcom-v2/blob/b97dd4e41d5565caf7a114202961235caa070836/license.txt).

Adaptations made on 2026-12-02: the restored helpers expose Lot7P public names, use
explicit external register contracts, omit unrelated conversion code and
headers, and have updated source descriptions. The radix helper takes an
unsigned byte and calls the separately restored ASCII lowercase routine.
Its digit ranges and invalid-digit sentinel retain the historical behavior.
The integer parser takes a character string and optional end-pointer slot,
uses the wrapped character-table index, and retains Lot7P's unsigned
previous-value overflow check. The newer upstream threshold-table check is
omitted. Error codes, limits and external declarations follow the pinned
32-bit Lot7P ABI. The two conversion wrappers forward three register arguments
and select mode zero or one; their signed conversion is pinned to the original
32-bit implementation. Git history records the modifications.

This notice identifies that source's provenance; it does not assign this license
to unrelated repository files.
