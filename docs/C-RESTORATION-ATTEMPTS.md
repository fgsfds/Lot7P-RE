# Current C restoration attempts

These are unresolved exact-code experiments. Neither string routine below is a production C replacement. Accepted C attribution remains **0.155425%**, with the assembly baseline and all five complete-image hashes unchanged.

## Shared compiler evidence

The accepted builder still uses its pinned Watcom 10.5 profile, `-3r -mf -s -os`. Private probes retained copied source, compiler commands, object files, expected/actual bytes, tool hashes, and first mismatches in ignored `work/c-phase/` (a sibling of this checkout). Alternate tool identities and flags were applied only in those private harnesses. The production hash gate was not weakened.

| Controlled probe | Unbounded comparison | Bounded comparison | Finding |
| --- | --- | --- | --- |
| 10.5, baseline profile | 54/55 bytes; mismatch 1 | 63/66 bytes; mismatch 1 | Copies the EAX pointer; uses AH/AL for bytes and MOVZX at return |
| 10.5, sequential folding and load-time pointer increments | 52/55; mismatch 1 | 63/66; mismatch 1 | Pointer increments move earlier; no exact match |
| 10.5, `-4r -mf -s -os` | Same as baseline | Same as baseline | CPU selection alone does not fix the conversion |
| 10.5, `-4r -mf -s -ot` | 57/55; mismatch 1 | 66/66; mismatch 1 | Changes zero extension, but preserves the wrong pointer/byte allocation |
| 10.5, same speed profile plus `-ol` | 57/55; mismatch 1 | 68/66; mismatch 0 | Loop optimization alone does not fix allocation |
| 10.0 GA, baseline profile | Byte-identical to 10.5 output | Byte-identical to 10.5 output | This version change alone is insufficient |
| 9.5 GA and 9.5b, baseline profile | 55/55; mismatch 2 | 64/66; mismatch 3 | Keeps pointers in EAX/EDX; byte-register allocation remains reversed |
| 9.5b, `-4r -mf -s -ot` and empty return-register identities | 55/55; mismatch 2 | 74/66; mismatch 7 | Unbounded return uses the desired XOR/byte-move/subtract forms, with reversed byte registers; bounded exits still differ |

Sizes are actual/expected; mismatches are zero-based. Equal lengths are not acceptance. Load-time empty register identities under 10.5 added moves and saves (63/73 bytes) and were rejected. Reversing local declaration order or explicitly reversing formal argument order while preserving the physical ABI did not fix the unbounded 9.5b allocation.

The modern [Open Watcom conversion table](https://github.com/open-watcom/open-watcom-v2/blob/master/bld/cg/intel/386/c/386conv.c) and [selection predicate](https://github.com/open-watcom/open-watcom-v2/blob/master/bld/cg/intel/c/x86ver.c) motivated the CPU/speed experiment. They describe a later compiler, so they do not establish how the historical compiler was configured. Modern [stricmp](https://github.com/open-watcom/open-watcom-v2/blob/master/bld/clib/string/c/stricmp.c) and [strnicmp](https://github.com/open-watcom/open-watcom-v2/blob/master/bld/clib/string/c/strnicmp.c) sources supplied semantic/control-flow comparisons; they do not identify the game's original compiler or prove a byte match. No upstream source implementation was imported into production.

## `compare_strings_ignore_case` — 55 bytes

The original preserves EBX, keeps the pointers in EAX/EDX, loads the left byte into BL and the right byte into BH, folds only ASCII A–Z, and subtracts the zero-extended right byte from the zero-extended left byte. It increments pointers only after equal nonzero bytes.

Watcom 9.5 and 9.5b improve the pointer allocation over 10.x but assign the left byte to BH and the right byte to BL. With the speed profile and empty integer identities at the return, the entire remaining instruction shape agrees, including the XOR/byte-move conversions and subtraction direction; the byte-register assignments still differ throughout. These identities emitted no handwritten instructions, but the complete routine failed and earns no attribution. Declaration order and formal-parameter order experiments did not alter those bytes.

Next: inspect the 9.5c patch notes and compiler changes relevant to byte allocation before another version probe. If they provide no useful clue, investigate one source-liveness hypothesis against the retained 9.5b object. Do not repeat the eliminated CPU-only, loop-only, or argument-order tests.

## `compare_string_prefix_ignore_case` — 66 bytes

The original preserves ECX, accepts the count in EBX, performs no load for count zero, and stops on NUL. It uses CL/CH for the left/right bytes and shares a return epilogue between the zero and mismatch paths.

The baseline 9.5/9.5b candidate uses CH/CL and places the zero exit differently. An explicit zero-count return moves the first mismatch to byte 7, but duplicates the epilogue; the combined speed-profile and return-register-identity probe produces 74 bytes. A correct subtraction suffix alone cannot qualify this routine.

Next: keep the byte-register and shared-exit questions separate. After selecting a justified compiler profile, try one explicit C result/common-exit structure and compare the complete CFG and bytes. Retain the original assembly until the entire 66-byte routine qualifies.

## Reusable historical tools

The [preservation project's checksums](https://github.com/second-impressions/watcom-compilers/blob/main/scripts/SHA256SUMS) identify these media. Full archive hashes were checked before extracting or executing tools. Original WPACK was used because the project's [modern decoder](https://github.com/second-impressions/watcom-compilers/blob/main/scripts/lib/wpack_decode.py) explicitly does not correctly decode 9.x streams.

| Verified artifact | SHA-256 |
| --- | --- |
| Watcom 10.0 GA ZIP | `8e5869e78cda5c42b1fd5aa0675abe52ed03217b4f835bfe4a9dc133d26158aa` |
| Watcom 9.5 media/patch ZIP | `7844d74f6f6f3ce95c7a0c92f7393c5d8fa200ecf26e5069ba7e93051e21672f` |
| Watcom 10.0a ISO containing WPACK | `f51ed9358e7eaf6a0d292268bbbc15832530489dd8239a98f6938c244f1736fc` |
| Original `DISK01/WPACK.EXE` | `bd223fac731fdb087aa4445077abfa78d6ab4adf4f345c73b44ac2e6a08ebf92` |
| Extracted 9.5 GA DOS compiler | `3fe098187af3ed4bccbf184b0f0d1a21a18cf976fe72c6178f19b8eea8b13e78` |
| Patched 9.5b DOS compiler | `5e6a7b26b2016eb979ead2d6874100aed9da1ddee1047a7a104824f8afbd19dc` |
| Patched DOS/4GW used with 9.5b | `580f164bd05b438262267a7e03984529b56e3096ee158d5d2b0e6f159520d4c3` |

The 9.5 media ZIP contains base installation packs plus A/B patches, rather than a ready-to-run 9.5b tree. WPACK unpacked `32/06/WCC386.DOS`, `32/06/DOS4GW.WPK`, and `32/03/BPATCH.WPK`. The original patch drivers identify `BPATCHB.A`, `WCC386D.A/B`, and `DOS4GW.A/B`; BPATCH validated and applied the available files in order. The resulting compiler reports **9.5b**. The optional `WC3DJ.B` named by the generic driver is absent and was skipped as its original conditional requires.

Tools, archives, private harnesses, and all 23 probe reports remain ignored. The 9.5 DOS compiler actually runs through the pinned DOS/4GW runtime; the existing helper also required a copied 10.5 W32RUN file for its preliminary identity check, although that loader was not used by the DOS compiler. These are research tools, not an accepted replacement production toolchain. Acquisition, extraction, and patch evidence lives in `work/c-phase/string-compare-research.json`, `watcom-95-unpack/`, and `watcom-95b-patch02/`.
