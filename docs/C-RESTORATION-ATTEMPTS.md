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
does not establish a compiler match. The follow-up without the initial ECX
identity still emitted 220 bytes. ESI vector constraints emitted 230 bytes,
or 220 when their return was assigned once; the latter keeps the vector in
ESI but moves the cursor to EDI. Evidence is in ignored
`work/command-parse-{late,vector,vector-init-fixed}-probe/`.
Next hypothesis: identify the matching _SplitParms member in the preserved
runtime library and inspect its compiler/debug metadata and variable types
before adding more register constraints. The 386 profile is now qualified for DOS error translation; the parser still
requires an exact complete match.

## Handle-flag setter

The 17-byte setter remains assembly. The Watcom 9.01 getter now matches,
but setter variants use a different address register: void/returned-handle
forms emit 19 bytes; an empty EBX flags identity emits 21. Preserving the
original handle result recovers the base-pointer load but adds an ECX copy
and save. Evidence is in ignored `work/handle-flags-set-probe1/` through
`work/handle-flags-set-probe4/`. Next hypothesis: inspect the matching runtime
member's return/clobber declarations and index type before another register
allocation variant. No setter bytes are counted as newly converted C.

The explicit 386-target setter probe retained the same 19-byte mismatch;
`work/handle-flags-set-386-probe/` preserves its source/object evidence.

## Scanner character destination

The complete 109-byte character conversion remains assembly. Initial Watcom
9.01 486/386 candidates emit 115 bytes: the first mismatch is PUSH EDI at +3,
where the original saves ES. A zero-byte ES:ECX identity recovers LES but still
copies the selector to EDI. A based-pointer variant with typed wide slots emits
134 bytes; an explicit ES-preserving entry contract adds PUSH/POP ES, giving
136 bytes without changing the selector strategy. Both reload ES before stores.
No probe is registered or counted as C.

The cursor must be char ** because scan_string owns a char * cursor object.
Narrow/wide destination slots need compatible pointer types or representation
copies, and wide arrays need typed pointer arithmetic. Earlier unsigned-char
cursor and generic slot casts are not accepted C. All four original 109-byte
spans match and have zero intersecting LE writes. Evidence is in ignored
work/scanner-character-probe1 through probe3, work/scanner-character-candidates,
and work/character-segment-research/FINDINGS.md. The related far-string length
routine establishes how to request ES preservation at the function boundary;
it does not establish ES allocation across a branch join and indirect call.
Next hypothesis: inspect the preserved scanner library member's pointer/segment
model and varargs handling before another allocation variant. A credible probe
must address both the selector lifetime and the defined argument-slot accesses.
