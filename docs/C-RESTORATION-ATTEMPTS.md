# Current C restoration attempts

The string-comparison, bounded-copy, and scanner callback experiments are resolved.
These routines now
qualify with the pinned Watcom 9.01 frontend and code generator. Their accepted
findings are recorded in [Reconstruction notes](RECONSTRUCTION.md). No unresolved
probe from this batch is carried forward.

Full C conversion remains in progress; measured coverage is in [README](../README.md).

The stream-flush scheduling blocker is also resolved. An empty conservative
ESI-clobber declaration after the volatile errno write preserves the original
store/result order without emitting instructions. The accepted fix and its
fresh production evidence are recorded in [Reconstruction notes](RECONSTRUCTION.md).

The stream block writer's setup-order blocker is resolved as well. Empty cursor,
size, and count register identities plus a volatile saved-size local recover the
original ordering without handwritten instructions. The accepted complete
routine and three-record object contract are recorded in the reconstruction notes.

## Command-line splitter

The complete 218-byte parser remains assembly. Watcom 9.01 with
`-3r -ms -fpc -s -or` recovers the original LEAVE epilogue. The closest
220-byte source pins count in ECX and all three stack slots, but its first
mismatch is byte 0x0a, inside an extra entry MOV ESI,EAX. Cursor EAX
identities expanded the code to 242 bytes. The flat-model experiment kept
the 220-byte register/layout mismatch, as did explicit -ot selection.
Watcom 10.5 and Watcom 9.01 size profiles emitted ENTER instead.
All four original spans match the canonical assembly and have zero LE writes.
No candidate is registered or counted as C.

Evidence is in ignored `work/command-parser-research/RESULTS.md`,
`work/command-parser-research/REFERENCES.JSON`, and
`work/command-parse-{cursor,flat,time}-probe/`. The reference-identified
[Watcom startup parser](https://github.com/open-watcom/open-watcom-v2/blob/6b9cb4438959d845a2b4dd4bf19f7908ecd608e9/bld/clib/startup/c/initargv.c)
helps explain the historical counting/rewriting and assignment order, but
does not establish a compiler match. Next bounded hypothesis: remove the
initial ECX identity and constrain count only after the argv store, so the
incoming EAX cursor need not live across the initial inline ABI node.
Recheck the complete 218-byte shape under the measured 386 speed profile;
retain the baseline if any byte or register contract differs.
