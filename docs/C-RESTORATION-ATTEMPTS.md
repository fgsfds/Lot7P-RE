# Current C restoration attempts

Only the bounded comparison below remains unresolved in this group. The 55-byte unbounded comparison now qualifies under the pinned `watcom-9.5b` profile; its accepted findings are recorded in [Reconstruction notes](RECONSTRUCTION.md). See [README](../README.md) for measured production coverage.

## `compare_string_prefix_ignore_case` — 66 bytes

The original preserves ECX, accepts pointers in EAX/EDX and a count in EBX, performs no load for count zero, and stops on NUL. It uses CL/CH for the left/right bytes and shares one return epilogue between zero and mismatch paths. Every byte and the complete zero-fixup span must match before replacing it.

Watcom 9.5b with `-4r -mf -s -ot -or`, empty EAX/EDX integer identities at the return, and an equal-path left-byte NUL test produces the correct byte registers and XOR/byte-move/subtract sequence. The remaining problem is control flow:

| Probe | Bytes | First mismatch | Remaining behavior |
| --- | ---: | ---: | --- |
| Common C result and `break` exits | 74 | 7 | Duplicates POP ECX/RET on separate exits and rotates the count test |
| Same source with `-oc` | 74 | 7 | Disabling call/return optimization leaves the output unchanged |
| Explicit `check_count`, `zero_result`, and `done` labels | 70 | 7 | Keeps the common zero target for NUL, but still duplicates the epilogue and count test |

Mismatch offsets are zero-based. In the last candidate, byte 7 starts `POP ECX; RET`; the original has a jump to its shared epilogue. The candidate also retests EBX near the loop backedge, whereas the original jumps to the existing count check. Equal behavior or a correct subtraction suffix does not qualify the complete routine.

Next: inspect the optimizer's epilogue duplication/jump-threading rules or the corresponding historical runtime-library object before another source or flag probe. Do not repeat declaration-order changes, physical-ABI-preserving argument permutations, `-oc`, or the explicit common-zero CFG without a new mechanism explaining a different result. Bound the next experiment to one hypothesis and retain the assembly until the entire 66-byte span qualifies.

## Eliminated version clue

The verified 9.5c maintenance archive has SHA-256 `7ee16c24114884c8a7554cfc6338d28ae1f062286ed925e20464f45ac6a66d33`. Its byte-conversion fix concerns a two-byte destination and its own high byte (`MOVZX DX,DH`), not these 32-bit return conversions. The notes do not establish a relevant byte-allocation or shared-exit change. No 9.5c compiler probe was run merely because a newer patch was available.

Detailed source snapshots, objects, commands, tool identities and first mismatches remain in ignored `work/c-phase/` (a sibling of the checkout), including `string-prefix-probe-17-common-exit`, `string-prefix-probe-18-shared`, and `string-prefix-probe-19-explicit-cfg`. Media/compiler provenance and the accepted production profile are described in [the workflow](RESTORATION-WORKFLOW.md#qualified-compiler-profiles).
