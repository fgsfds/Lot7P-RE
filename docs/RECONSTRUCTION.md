# Restoration reference

Current coverage and build commands are in [README](../README.md) and the
[workflow](RESTORATION-WORKFLOW.md). This file keeps technical findings useful
for further C restoration. Earlier checkpoint reports remain in Git history.

## Executable layout

References come from archive revision
[`38a920c6e8a4fdf8748a23a95ad40c6cd6764698`](https://github.com/fgsfds/dos-build-exe-archive/tree/38a920c6e8a4fdf8748a23a95ad40c6cd6764698/binaries/lot7p).
The November patch's internal version number is unknown. `tools/verify.py:TARGETS`
pins complete identities; `tools/game_build_manifest.json` records placements.

| Release | Program | File bytes | LE page data offset | CODE entry offset |
| --- | --- | ---: | --- | --- |
| Retail 1.00 | `LAART000.DAT` | 373,307 | `0x1aa00` | `0x255e8` |
| Retail 1.00 | `LTART000.DAT` | 325,067 | `0x16e00` | `0x1d8c0` |
| 1994-11-04 patch | `LAART000.DAT` | 381,163 | `0x1a800` | `0x25494` |
| 1994-11-04 patch | `LTART000.DAT` | 333,255 | `0x16c00` | `0x1d88c` |

Games share the DOS extender stub through file offset `0x28b8`. LE pages are
4 KiB; object 1 is CODE at logical `0x10000`, object 2 DATA at `0x50000`.
Object-relative offsets, file offsets and logical addresses are distinct.
Stored DATA ends at its final page extent; the remaining declared DATA includes BSS.
Relocations write dwords even when their target offsets use two-byte records.
Cross-page writes require the correct primary and signed-source continuation records.

Shared DATA includes a 4,008-byte resource/CRT text block with nonzero string
padding and a 2,044-byte sound-driver block. The 257-byte character-class table
starts at `shared_data.asm+3728`; its wrapped character+1 indexing matters.

Game startup copies the command tail, checks `no87`, clears BSS, then dispatches
initializers before main. Finalizers run in reverse priority order. There are
16 six-byte callback records; only 95 bytes are stored because the final pointer
byte comes from the loader's zero-filled tail. Corresponding callback targets
shift by `-0x130` in the patched campaign and `-0x20` in the patched prologue,
except the stack-selector callback, which needs its own displacement.

The shared 23,272-byte launcher is MZ with a 1 KiB header and 32 relocations.
Its runtime banner is Borland C++ 1991; games have a Watcom 1993 banner, which
does not identify an exact compiler version. The launcher runs LT then LA,
handles child result 99 specially, and otherwise uses a SETUP status byte:
9 after LT skips LA; 2 after LA returns to LT; a missing SETUP file supplies 9.

## Resources and gameplay landmarks

- `LVART000.DAT` has 135 little-endian offsets including EOF, with VOC/MIDI
  resources. `LMART000.DAT` has 36 including EOF and 35 version-4 maps; DOS startup
  reads the first 34 offsets. Map records are 32-byte sectors/walls and 40-byte sprites.
- `SETUP.dat` begins with 23 bytes, nine 39-byte records and six configuration
  bytes. Retail splits the third configuration byte into nibbles; patched code
  initializes two words before opening it. The campaign recognizes `AFILE=` and
  `MFILE=`; both prologue checks use `AFILE=`. Preserve release-specific `PSW=` behavior.
- `main_resources.asm` and `main_setup.asm` contain startup/resource differences.
  The patched campaign omits an explicit BIOS mode-setting call present elsewhere.
- `sprite_lists.asm` maintains free/sector/status chains over 4,096 slots.
  `animation_register.asm` stores pointer/goal/speed entries;
  `animation_advance.asm` removes completed entries by copying the last active one.
- `clip_build.asm`, `clip_trace.asm` and `clip_move.asm` form the collision path:
  reachable-sector clip lines, nearest obstruction/backoff, then up to three slide
  attempts and sector reassignment. Preserve fixed-point wrapping and shared exits.
- `music_playback.asm` reads eleven OPL parameters from each 33-byte `insts.dat`
  record and loads KSM channel/event data. `timer.asm` also drives display start,
  clocks and callback timing; audio callbacks/IRQ-visible state need volatile tracing.

In prologue 32-byte sectors, low tag is at `+0x1c`. Useful tag meanings:

| Tag | Behavior |
| --- | --- |
| Sector 1 / 2 | Activate matching high-tag targets; 1 clears trigger tags, 2 retains them |
| Sector 10 | Warp through the configured sector list, guarded against immediate repeats |
| Sector 77 / 78 | Start / stop train-related state and update a wall status byte |
| Sector 81 / 82 | Increment separate word counters |
| Wall 7 | Water tile change and timed sound |
| Wall 101–103 | Control-tile/resource dispatch; 102 uses tiles 810–819, 103 uses 820–829 |
| Wall 2 | Operate matching high-tag sectors, excluding low-tag-1 sectors |

## C porting pitfalls

- Reuse `src/c/stream.h` (packed 26-byte stream), `scanctx.h`, `fmtstate.h` and
  `strglob.h`. A repeated assembly symbol name can denote different physical
  words in separate subsystems; trace addresses before sharing a C declaration.
- The accepted formatter header describes a 24-byte prefix, not the whole
  workspace. A future complete formatter needs a common state/callback model;
  casting unrelated declared stream/buffer records is not a substitute.
  Refine address-only handler declarations before adding typed C definitions.
- Watcom 9.01's non-huge `STDARG.H` uses a `char *` cursor: advance by rounded size,
  then read the preceding slot. Int/near-pointer slots are four bytes; six-byte
  far pointers occupy eight-byte argument slots. The owner’s live cursor type
  determines the correct pointer-to-pointer type.
- Preserve upper-register state when only AL/AX/DX is specified. Near pointers
  and code addresses are four bytes on these profiles; qualified far pointers
  are six bytes. A `__segment` cast did not recover DS in the rejected floating
  helper; it returned buffer-offset bits as selector.
- Native x87 ST0 results need a native profile and the real stack cleanup/order.
  Software-FPU declarations can fail with E1121 while leaving a partial object.
  Watcom 9.5b rejected the tested `unsigned __int64` spelling; it is not a proven
  register-pair interface.
- Unaligned pointer slots and packed audio records require compatible packed
  types. The 18-byte note record has a dword at `+6`; distinguish symbol base
  from the already-added physical relocation target. Do not apply an addend twice.
- Heap state uses the sentinel at `engine_data` end minus 16, its previous-link
  slot at `runtime_initialized_state+24`, and the break at `sound_driver_data+1988`.
  The adjacent next link initially has the same pointer but is a different role.
- A byte selector can index beyond a nominal subtable. Voice configuration reads
  a 256-byte view spanning adjacent initialized DATA fields; a ten-byte C array
  would narrow native behavior. Trace the caller domain before choosing bounds.
- IRQ-visible stores and aliasing-dependent reloads must retain their order.
  The callback setters test the slot before saving 16-bit FLAGS and disabling
  interrupts for the store. Keep that boundary when restoring adjacent code.
  Volatile snapshots and empty register contracts have recovered some routines;
  they do not generally force a register lifetime or stop the compiler merging exits.
- The voice delay's LOOPNE consumes incoming ZF: set means one port read,
  clear means 21. Preserve flag-producing instructions across port writes,
  which leave flags unchanged.
- The line reader consumes incoming ECX on its no-read path. The music operation-04
  wrapper passes the stop routine's observable EDX output to the next native call.
  FX operation-01 returns preserved EDX on three cleanup paths; their EAX values
  are not the wrapper result. Apparently unused incoming/outgoing registers can
  therefore be part of the ABI.
- Shared returns are live control flow: the far/wide string pair shares a tail;
  the 250/70-byte output parsers share RET at combined offset 249. Keep complete
  contexts and their saved-register order. Compiler companions may generate real
  alignment instructions but their unplaced bodies earn no attribution.
- Formatter buffer contracts matter: fixed 16.16 output has 40-byte scratch and
  traced precision 0..32; the decimal exponent helper's traced finite magnitude
  is at most 330, writes no NUL, and needs capacity for sign plus digits. Hex output
  uses widths 4/8 and valid integer subscripts, never a pointer before the buffer.
- Runtime integer parsing preserves the older previous-value overflow check;
  newer Watcom threshold-table logic is different. Keep unsigned wrapping,
  byte-wrapped classification indices and the pinned signed-view conversion.

Per-routine layouts and executable guards live in `tools/omf_leaf.py`,
`tools/qualify_c.py` and their `tests/test_c_*.py` fixtures. Unresolved allocation,
padding and selector problems are summarized in [attempts](C-RESTORATION-ATTEMPTS.md).

## Historical sources

Use these to identify structure and semantics, then verify against Lot7P bytes.
Later shared-source versions and Open Watcom descendants do not prove the original
compiler or source. Retain copyright/license notices when adapting code; see
[license provenance](../LICENSES/README.md).

| Source | Useful area |
| --- | --- |
| [Duke 3D Apogee audiolib](https://github.com/icculus/duke3d/tree/f5145b2a745853fede7635d1a1704e69578809ea/source/audiolib) | DMA, lists, tasks, pitch and music |
| [Build engine](https://github.com/icculus/buildengine/blob/f3dce0a10bff90e1ed5cf8ec186b3731237a86da/engine.c) | `animateoffs` and engine algorithms |
| [LSPGDX sectors](https://gitlab.com/m210/LSPGDX/-/blob/b77dd5ef07713e6dd6e83cb49eccb234dcb88fc1/core/src/ru/m210projects/LSP/Sectors.java) | Gameplay tag names |
| [LSPGroup archive parser](https://github.com/atsb/NuBuildGDX/blob/main/src/ru/m210projects/LSP/Types/LSPGroup.java) | Resource/map offset tables |
| [Watcom startup source](https://github.com/open-watcom/open-watcom-v2/blob/6b9cb4438959d845a2b4dd4bf19f7908ecd608e9/bld/clib/startup/c/initargv.c) | `_SplitParms` family |
| [Watcom formatter source](https://github.com/open-watcom/open-watcom-v2/blob/b97dd4e41d5565caf7a114202961235caa070836/bld/clib/streamio/c/prtf.c) | Formatter structure and variadic flow |
| [Open Watcom code generator](https://github.com/open-watcom/open-watcom-v2/tree/dc1725f92cab73f92deec27a8d18c70bd3c96cfc/bld/cg/intel) | Descendant allocation/alignment/LEA policy |
| [Watcom 11.0c guide](https://openwatcom.org/ftp/archive/11.0c/docs/cuserguide.pdf#page=280) | Auxiliary declarations; verify effects on the actual older compiler |

Preserved Rise of the Triad `audiolib/SOURCE/DMA.C` at revision
`6ab87f2e96d7b57ce81fe0ccfcae2c2ad48ff7e4` has the same relevant DMA bodies, but
its `/5r /omaxnet /zp4` makefile flags are not Lot7P compiler evidence. Recovered
period `STDARG.H`, `I86.H` and `CONIO.H` under ignored research directories are
stronger ABI/intrinsic evidence than modern headers.
