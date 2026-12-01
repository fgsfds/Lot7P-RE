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

## Audio list removal

The complete 90-byte `shared_library_2dc08` remains assembly. All four original
spans match; no LE writes intersect them. Caller link offsets select aligned
pointer fields (usually 0 and 4). The helper repairs predecessor/successor links,
updates the list endpoints and clears both fields in the removed node. Aliasing
requires rereading the fields after each endpoint or neighbor write.

A C reconstruction with an explicit volatile pointer temporary emitted 91 bytes
under regular 9.01, 93 under 10.5 size flags; marking the stack parameter register
did not change the 9.01 object. They retain EBP frames instead of the original
ESP frame. The first meaningful 9.01 mismatch is byte 3.

Duke 3D's [Apogee LL_RemoveNode source](https://github.com/icculus/duke3d/blob/f5145b2a745853fede7635d1a1704e69578809ea/source/audiolib/ll_man.c)
provides the same link operations with nested OFFSET expressions and signed
integer offsets. Its copyright/license notice and pinned revision are retained
in ignored work/list-unlink-candidates/. It is semantic corroboration, not a
matching original object. That structure emitted 79 bytes with 9.01. Pinned
9.5b time flags recovered the ESP frame but emitted 92 bytes with different
parameter homes/spills; the explicit-temporary variant emitted 94. Both first
differ at byte 7. No candidate is registered. Next hypothesis: establish the
audio library's original compiler/options using preserved metadata before
another allocation variant. The port's GCC makefile does not establish them.
Evidence: work/list-unlink-probe{1,2,3}/, work/list-unlink-duke-probe/,
work/list-unlink-{duke95,local95}-probe/, work/runtime-next-evidence/REFERENCES.JSON.

## Packet checksum

The complete 68-byte packet checksum remains assembly. The initializer writes
256 four-byte entries for polynomial 0x1021, each zero-extended from 16 bits.
The reader's signed loop limit is the low 16 bits of EDX; nonpositive lengths
read no packet bytes. All four canonical spans and the single table LE tuple
per edition were independently checked.

The straightforward C expression emitted 71 bytes with both 10.5 size and
regular 9.01 flags. Empty EAX/EDX initial-value identities did not change the
9.01 object. Its extra address LEA and 16-bit parameter move differ from the
original full-width parameter capture and indexed byte load. One follow-up
with a full-width parameter, explicit short loop-limit cast, ordered checksum
statements and the 386 runtime profile emitted 66 bytes, but allocated the
accumulator/index oppositely and used MOVZX. The strict extractor also rejects
the undeclared table external: none of these raw OMF diagnostics qualifies.
Next hypothesis: find the historical checksum source and CPU/optimization flags
before more scheduling constraints. Evidence: work/checksum-candidates/,
work/checksum-probe{1,2,3}/, work/checksum-width386-probe/ and the reference report.

## Decimal exponent field

The complete 162-byte `runtime_float_3ae5c` remains assembly, with four exact
canonical spans and no intersecting LE writes. Its sole formatter caller requests
three digits and supplies remaining capacity from a 39-byte output allowance.
Nonpositive remaining capacity causes no write. Finite binary64 conversion and
the bounded decimal-power adjustment imply a conservative exponent magnitude
at most 330; inf/NaN bypass this path. The helper writes sign plus three digits
only when four bytes fit, leaves termination to the driver, and inherits the
caller's valid mantissa/scratch-capacity precondition.

The 386 runtime profile emitted 168 bytes initially. Empty cursor, exponent and
requested-width identities plus explicit loop order gave 160 bytes. The backend
combined the incoming capacity spill with stack allocation (`sub esp,8; push ecx`)
instead of allocating twelve bytes then storing ECX. A conservatively declared
ECX clobber alone did not change it. Independent review identified a separately
sequenced volatile capacity copy; that recovered all 162 bytes of layout and
the exact first 38 bytes, leaving only ECX/EDX choices for digit count and
temporaries. One explicit ECX counter identity worsened this to 166 bytes with
an extra move at byte 11. This bounded follow-up is exhausted; no registration
or C attribution changed. Next hypothesis: inspect register-lifetime evidence
from the preserved runtime source/object before another identity variant.
Evidence: work/exponent-candidates/, work/exponent-probe{1,2,3}/,
work/exponent-{capacity,counter}-probe/ and work/runtime-next-evidence/.

## Music fade predicate

The complete 16-byte predicate remains assembly. All four spans and the global
pointer LE tuples match. Simple pointer-nonzero C compiles cleanly to 14 bytes
under 10.5 size, regular 9.01, and an isolated 10.5 time trial. All emit MOVZX
EAX,AL instead of the original AND EAX,0xff; switching size to time did not fix
it. The undeclared external remains rejected by the production extractor.
Next hypothesis: establish the audio library CPU/options, rather than fabricate
partial-register semantics in an identity declaration. No candidate is accepted.
Evidence: work/music-fade-candidates/, work/music-fade-probe{1,2,3}/ and the
reference report. The experimental time tuple is scratch only.
