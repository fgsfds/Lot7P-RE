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

## FLI byte-run decoder

The complete decoder remains assembly: 200 bytes in retail editions, 190 in
patched editions. All four original spans match, no LE writes intersect them,
the retail 10-byte stack-check wrappers resolve to stack_probe, and the actual
dispatcher passes 200 lines. Preserve the control-128 no-advance case and the
zero-length repeat's input advance. Evidence is in ignored
`work/fli-frame-research/EVIDENCE.JSON` and `work/fli-byte-run-candidates/`.

Legal baseline probes emitted 201 bytes with Watcom 10.5 size flags, 185 with
9.01, 227 with recovered 9.5b time flags and 212 with experimental 10.0 time
flags. They differ in frame/parameter homes, register allocation and loop order.
The 204-byte ESP-frame result and two related 10.5 variants reported E1122 for
an illegal EBP constraint; those objects are failed-compilation diagnostics,
not candidates. Removing that constraint gave the legal 9.01 result. Explicit
register locals and pointer-association variants did not match either.
The bounded 9.01 flat/time trial (`-4r -mf -fpc -s -ot -or`) emitted
195 bytes; an explicit packet guard and original expression grouping emitted
221. Both compiled without errors but kept an EBP frame at byte four instead
of the original ESP-relative homes. Their evidence is in ignored
`work/fli-byte-run-{flat,guard}901/`; this hypothesis is exhausted.

The previously pinned 9.5b tools were missing and are now reproducible using
[tool recovery](TOOLCHAIN-RECOVERY.md); both final hashes match the existing
profile. The locally preserved 10.0 trial stays experimental scratch only.
Next hypothesis: identify the matching original compiler/options or preserved
FLI source before another allocation variant. In particular, distinguish the
engine's ESP-relative parameter homes from the accepted runtime-library EBP
frames. No decoder probe is registered or earns C attribution.

## Hexadecimal pointer-field padding

The complete 102-byte shared_library_2e116 helper remains assembly. Its callers
pass width 4 for a masked 16-bit selector or width 8 for a 32-bit offset.
Watcom 9.01 with -4r -ms -fpc -s -or and the original _inline_strlen intrinsic
emits 94 or 99 bytes from direct candidates. A conservative ESI clobber on the
integer-converter call recovers the exact first 38 bytes, including parameter
PUSH homes and the ES-preserving intrinsic scan, but the full result is 98
bytes. One follow-up using empty allocation identities emits 104. Both first
differ at byte 38, where the original loads EDI/EBX/EDX bases and EAX width
from their homes.

The probes use integer endpoint addresses so an exactly full field never forms
a C pointer before the destination. Evidence is in ignored
work/hex-padding-candidates and work/hex-padding-probe1 through probe4. No probe
is registered or attributed to C. Next hypothesis: establish register lifetimes
at the loop backedge, rather than only at initialization, while preserving the
remaining-digit counter and defined address arithmetic. Inspect that allocation
question before another bounded compiler batch.
