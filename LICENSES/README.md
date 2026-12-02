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

## Apogee DMA routines

`src/c/dma_validate_channel.c` adapts `DMA_VerifyChannel` from James R. Dose's
Apogee `DMA.C`, pinned to
[`icculus/duke3d` revision f5145b2a745853fede7635d1a1704e69578809ea](https://github.com/icculus/duke3d/blob/f5145b2a745853fede7635d1a1704e69578809ea/source/audiolib/dma.c).
It retains the 1994 James R. Dose and 1994-1995 Apogee copyright notices and
GPL-2.0-or-later terms. [GPL version 2](GPL-2.0.txt) is reproduced from that
revision's [LICENSE.txt](https://github.com/icculus/duke3d/blob/f5145b2a745853fede7635d1a1704e69578809ea/LICENSE.txt).

Modified on 2026-12-02: the standalone adaptation uses Lot7P public names,
explicit fixed error values, a volatile error sink and the compatible existing
32-byte unsigned-long descriptor type. It keeps the complete signed range
check, status/error flow and unconditional error publication. Compile-time ABI
checks and an unplaced companion support exact qualification. This provenance
notice identifies the adapted validator; it does not assign its license to
unrelated repository files. The full historical reference is retained with
its notices under ignored research work.

`src/c/dma_error_message.c` also adapts `DMA_ErrorString` from the same pinned
source under the same GPL-2.0-or-later terms and copyright notices. Modified on
2026-12-02: the standalone routine uses Lot7P names, external message arrays
and volatile cached error state, while preserving the recursive switch. Its
compiler-generated jump table remains CODE data; its interior entry, internal
relocations, padding and unplaced companion are qualified separately.
