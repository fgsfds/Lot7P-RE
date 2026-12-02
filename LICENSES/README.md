# Historical source attribution

`src/c/radix_value.c` adapts the `radix_value` helper from Open Watcom's
`bld/clib/convert/c/strtol.c`, retaining its Sybase copyright and license notice.
The source is pinned to revision
[`6b9cb4438959d845a2b4dd4bf19f7908ecd608e9`](https://github.com/open-watcom/open-watcom-v2/blob/6b9cb4438959d845a2b4dd4bf19f7908ecd608e9/bld/clib/convert/c/strtol.c).

The accompanying [Sybase Open Watcom Public License version 1.0](Sybase-Open-Watcom-1.0.txt)
is reproduced from the upstream
[`license.txt` at revision b97dd4e41d5565caf7a114202961235caa070836](https://github.com/open-watcom/open-watcom-v2/blob/b97dd4e41d5565caf7a114202961235caa070836/license.txt).

Adaptations made on 2026-12-02: expose the Lot7P routine's public name, declare
the input as an unsigned byte, call the separately restored ASCII lowercase
routine through its explicit register ABI, omit unrelated conversion code and
headers, and replace the source description. The digit ranges and invalid-digit
sentinel retain the historical behavior. Git history records the modifications.

This notice identifies that source's provenance; it does not assign this license
to unrelated repository files.
