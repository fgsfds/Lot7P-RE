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
work/scanner-character-probe1 through probe 3, work/scanner-character-candidates,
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

The complete 90-byte `shared_library_2dc08` remains assembly. All four originals
and sixteen complete caller contexts match; 36 direct calls select entry +0
and no LE write intersects the helper. It repairs neighboring links/endpoints
and clears both node fields. Aliasing requires rereads after each write.

Earlier 9.01/10.5 probes retained EBP frames. Earlier 9.5b 4r probes emitted
92/94 bytes with different homes and spills. Duke 3D's pinned
[Apogee LL_RemoveNode](https://github.com/icculus/duke3d/blob/f5145b2a745853fede7635d1a1704e69578809ea/source/audiolib/ll_man.c)
is semantic corroboration; its copyright/license and source remain in
work/list-unlink-candidates/. It is not matching-object/compiler evidence.

The accepted list insertion supplied a new 9.5b-386 leaf ABI and packed-slot
model. Its removal baseline compiles cleanly to 98 bytes. Three register-hint
variants emitted partial objects of 91/97/89 bytes, but all are compiler
failures: E1122 rejects the EBP pragma after an earlier zero-error summary.
The production guard rejected every one. Those raw sizes cannot establish a
near match, valid ABI or successful compilation; their earlier diagnostic-only
interpretation is corrected in work/list-remove-research/EVIDENCE.JSON.

Removing the illegal EBP interface and marking the fifth parameter register
compiles cleanly to 94 bytes. A policy-grounded volatile pointer member read
into a plain snapshot before the EBX identity also compiles cleanly to the
identical 94 bytes. Both first differ at byte 2, omitting original EBP allocation,
and copy EDX into EBX instead of reloading the volatile stack slot. No C bytes
are credited. The renewed four-job cycle and two-job follow-up are closed.

Pinned Open Watcom descendant dc1725f92cab73f92deec27a8d18c70bd3c96cfc excludes
properly tagged volatile reads from scoreboarding/copy forwarding. It also marks
EBP fixed and rejects that input register in CallState. It cannot establish
where the older 9.5b path loses the reload. Next work needs period compiler
policy or a legal source mechanism for both EBP allocation and the stack read,
not an invalid pragma, flags sweep, padding or byte rewriting. Primary links,
source/object/tool/log hashes and the negative follow-up are in
work/list-remove-volatile-policy/EVIDENCE.md. Full six-job diagnostics and exact
original/caller comparisons are in work/list-remove-research/EVIDENCE.JSON.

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

## Decimal mantissa and shared return

The complete 103-byte mantissa helper remains assembly. A combined translation
unit with the accepted 162-byte exponent helper demonstrates that Watcom 9.01
shares its predecessor's POP ESI/RET tail automatically, with public offsets
0 and 162 and no externals/fixups. The exponent stays exact; the expected module
is 265 bytes. Straight C and an explicit-goto spelling both emit the same 266
bytes, differing first at module offset 201: an extra LEA carries the output
cursor one iteration ahead. Counter decrements also move to loop ends. A
register-only ordering trial grows this to 274 bytes. One isolated -ol trial
does not change the 266-byte object. No multi-public extractor was added and
these objects remain unaccepted diagnostics. The preserved FTOS module confirms
the loop family but has different instruction ordering. Next hypothesis:
inspect the compiler's loop-motion controls or historical source sequencing
before another identity variant. Evidence: work/mantissa-candidates/,
work/mantissa-probe{1,2,3}/ and work/mantissa-loop-probe/.

## Task creation compiler context

The full 107-byte task creator remains assembly. A clean defined-C struct and
callee-preservation model emits 106 bytes under pinned Watcom 9.01
`-4r -ms -fpc -s -or`: its first mismatch at +3 is an EBP frame, followed by a
stack home for priority and CDQ instead of the original MOV/SAR numerator setup.
The same source under pinned 9.5b `-4r -mf -s -ot -or` removes the frame and
emits 105 bytes, but +3 is MOV ESI,EAX (`89 C6`) instead of MOV EBP,EAX
(`8B E8`). Register assignment, register-move encoding, field-store scheduling
and the final three alignment bytes still differ. Neither probe qualifies.
The newer Duke scheduler and task header corroborate the 32-byte layout under
the pinned 32-bit model and the scheduling
flow, but differs in startup-error handling and list representation; it is a
semantic reference, not an exact source match. Stop source permutations until
compiler/code-generation evidence explains the older encoding family; then
retest one bounded register/layout hypothesis against the whole routine.

The scheduler/header reference is `icculus/duke3d` commit
`f5145b2a745853fede7635d1a1704e69578809ea`,
[source/audiolib/task_man.c](https://github.com/icculus/duke3d/blob/f5145b2a745853fede7635d1a1704e69578809ea/source/audiolib/task_man.c)
and [task_man.h](https://github.com/icculus/duke3d/blob/f5145b2a745853fede7635d1a1704e69578809ea/source/audiolib/task_man.h).
Its copyright and GPL notices are retained with the ignored research copies.

## Music note-record loop return layout

The complete 56-byte compare/clear loop remains assembly. A packed 18-byte
record with a volatile DWORD at +6, a 32-element array and empty EAX/EDX
identities preserves the original unaligned field accesses and initial test.
Pinned `watcom-9.5b-386-frame` emits a 44-byte top-tested loop before companion
alignment. An explicit early return plus do/while recovers the bottom test but
shares the epilogue, emitting 47 bytes before one alignment byte. An empty EAX
clobber on the early path retains the initial JL but emits a JMP to the common
exit rather than the original seven-byte inline epilogue; the entry including
alignment is 52 rather than 56 bytes. All three clean probes are unqualified.
Stop source guard variants. The next experiment requires compiler evidence for
retaining separate return epilogues; the help's -oc disables CALL/RET to JMP and
is not evidence for this call-free loop. The record layout is independently
corroborated by the complete 216-byte initializer's 32 stride-18 iterations. A separate
one-probe experiment with explicit register locals and `-3r -mf -s -of+ -od`
also fails: it emits an 80-byte entry/alignment plus a 34-byte companion, uses
stack homes, and saves extra registers from byte +4. Disabling all optimization
does not preserve both the original allocation and return layout. Those flags
remain experimental and are not a production profile.

## Voice address packer

The complete 92-byte voice_support_35a9c remains assembly. Three clean probes
under pinned watcom-9.5b-386-frame emit entry/alignment spans of 84, 88 and 92
bytes, respectively, each followed by a nine-byte unplaced companion. Full-width
parameters and unsigned-short locals introduce a stack slot at byte four and
MOVZX where the original uses full-register masks. Narrow parameters also move
the mode byte to a stack home and change parameter allocation. Explicit ECX/EDX
identities with staged full-width masks recover the partial CH/DH masks but
retain the extra stack slot and different zero-extension/scheduling. Equal
entry size in the third probe does not qualify its different bytes.

Evidence: work/voice-address-pack-research/candidate{1,2,3}.c and
work/voice-address-pack-probe{1,2,3}/. Stop source permutations. The next probe
requires compiler or preserved-source evidence for the original full-register
mask/zero-extension choices and mode-byte lifetime. No packer bytes are counted
as C; the separately accepted address-halving helper is unchanged.

## Patch pitch interpolation register allocation

The complete 120-byte music_operation_32384 remains assembly. Its sole direct
caller in music_operation_327a8 passes a sample pointer in EAX and note bits in
EDX, selecting the helper when the sample's unsigned word at +0x1c differs from
0x400. The other input word is at +0x18. The sample record is packed with a
73-byte stride, so the typed 30-byte prefix must have byte alignment. Arithmetic
uses explicit 32-bit wrapping subtraction/multiplication and target-asserted
signed casts/arithmetic shifts. Negative indices clamp to zero; indices>=128
read the limit slot. Two return paths split at index 95 and preserve the original
arithmetic ordering.

Full independent DATA blocks in all four images establish a 129-word access
span: 127 pitch entries, the separate limit word at +508, then the live IRQ-depth
word at +512. Index 127 reads both state words; the shifted second lookup cannot
be represented by a 127-element C array. runtime_platform_375fc's physical
STATE_36E8 address is exactly table+512 in every edition. The corrected scratch
model uses one volatile 129-word region and bounded indices 0..128. Its first and
second access ordering is preserved. These are corrections to unaccepted probe
models; no prior production declaration or attribution depended on them.

Two initial 386-frame probes emitted 112/116 entry/alignment bytes plus a nine-byte
companion. MOVZX at +5, scale/product/index allocation and later table registers
differed. The newly qualified 486 forced-frame profile supplies separate compiler
evidence for the original clear/partial-load instruction family. One corrected
packed/129-word probe under that profile emits 137 total CODE bytes: 115 through
the final return, 13 alignment bytes and 9 companion bytes, with the next public
at 128. The first mismatch is +7, where scale preparation clears ECX instead of
using EAX. One separately budgeted EAX-scale identity recovers all first 22 bytes,
including the original partial AX load and AND, but +22 copies EDX to ECX and
multiplies there; the original multiplies in EDX first. Index/table register
allocation still differs. This probe has 120 bytes through its final return,
8 alignment bytes and 9 companion bytes, with the next public also at 128.
Neither 137-byte object qualifies; the strict extractor rejects undeclared
externals, and the original span/padding remain unchanged.

The extra bounded 486 hypotheses are exhausted. Stop source permutations until
compiler liveness or preserved-source evidence explains product/index lifetimes
and later table registers. Do not infer acceptance from the 22 matching bytes or
from total entry size. The full pinned DATA blocks and 129-word spans, all four
original 120-byte spans, packed sample-field producers/consumer and IRQ-word
identity are recorded in work/pitch-interpolation-research/TABLE-AND-ABI.JSON.
EVIDENCE.JSON covers all four probes and exact commands/tool hashes; raw records,
code/public bounds and compiler help are retained in the associated research and
probe directories. The pinned compiler help confirms CPU and optimization flags
but lists no explicit function-alignment option. Compiler/help jobs were
windowless serialized DOSBox Staging processes and reaped before the next launch.
No production code, builder, registration or C attribution changed.

## Voice runtime initializer loop allocation

The complete 216-byte initialize_voice_runtime remains assembly. Its 32-record
region ends exactly at ACTIVE_VOICE_COUNT: 32*221=7,072 bytes. Each record has
fifteen ten-byte subrecords at +67 and a trailing DWORD at +217. The packed C
model asserts both strides and preserves the original volatile store order.
Independent review now accepts the 0..32 bound for the traced invocation path
and the two int(unsigned) callback signatures.

All four pinned images have one direct constructor-walker call, at
music_operation_3429c+191. It follows successful 34050 setup, which calls 34580
and writes 32, then a count clamped to 14..32. The walker visits six-byte callback
records 10..15; priority-zero 11/13/14/15 precede priority-one initializer 10.
No intervening constructor or IRQ-side writer to the driver count was found.
main_resources and music_playback reuse the VOICE_COUNT symbol for different
physical words; their configuration values do not contradict the driver bound.
The IRQ dispatcher supplies full EAX 0/1 to timer callbacks and a zero-extended
voice index to interrupt callbacks, consuming full EAX status in both cases.
This bound is established for observed direct calls and relocated callbacks,
without assuming the walker is called only once.

The first three probes use watcom-9.5b-386-frame and emit 208/212/240 entry-plus-
alignment bytes, each followed by a nine-byte unplaced companion. Straight C
first differs at +6 by loading the record pointer before flag initialization.
Empty AH/DL/ECX/EAX identities recover the initial flag sequence, but the second
probe moves the record pointer to EBX at +35 and uses IMUL-based inner addressing.
Further inner-index/address constraints add an ESI save and extra LEAs in probe 3.
The strict extractor rejects undeclared externals; none earns C attribution.

The separately accepted 92-byte startup callback supplies new compiler evidence:
-4r with the same forced-frame/optimization flags recovers byte loads and casts
exactly. One separately budgeted candidate 1 retry with those 486 flags emits 224
entry/alignment bytes plus 9 companion bytes. It differs at +6 by saving ESI,
uses ECX/ESI for record/index and retains immediate flag stores. After the bound
review, the single named candidate 2 retry under the now-qualified
watcom-9.5b-frame profile also emits 224+9. It recovers AH/DL flag preparation and
LEA/add scaling, but still saves ESI at +6, moves the outer index from ECX to ESI
and the record pointer from EAX to ECX, and uses EAX/EDX for inner addressing.
The named probe budget is exhausted.

Stop source permutations. Further experiments need compiler or preserved-source
evidence for the EAX-record/EBX-subindex/EDX-address lifetime and scheduling,
while keeping the outer counter in ECX. Count-bound and callback questions are
resolved for the traced path; live register allocation remains the blocker.
All four full assembly spans still match their pinned full-image bytes. Source,
commands, tools, raw OMF/public boundaries and diagnostics are retained under
work/voice-runtime-init-research/ and work/voice-runtime-init-probe{1,2,3,4,5}/.
EVIDENCE.JSON covers all five probes; BOUND-REVIEW.JSON records distinct count
addresses, full driver-path span hashes, sole walker call and callback entry in
all four images. No production builder, C registration or attribution changed.

## Apogee DMA port routines: allocation and module context

The pinned icculus/duke3d source at
f5145b2a745853fede7635d1a1704e69578809ea, source/audiolib/dma.c and dma.h,
supplies a close primary-source comparison. Its channel validator has already
qualified separately. Lot7P's table and five routines occupy one contiguous
803-byte region, in the same order: table 256, error messages 76, validator 56,
transfer setup 216, current address 92, remaining count 107. Lot7P omits
DMA_EndTransfer and uses fixed auto-initialized read mode (0x58 | channel).
This correspondence supports shared-source research, not automatic acceptance.

Native compiler inp/outp intrinsics emit IN/OUT without handwritten instruction
bytes. The exact recovered Watcom 9.5b CONIO.H confirms unsigned arguments and
results and activation through __INLINE_FUNCTIONS__. Correcting the initial
int declarations to those primary declarations leaves the individual address
and count candidates byte-identical to their earlier mismatching versions.

Under watcom-9.5b-386 (-3r -mf -s -ot -or), the address reader emits a 92-byte
entry/alignment span plus a three-byte companion. At +4 it keeps the channel in
EBX rather than ECX; its accumulator consequently uses ECX rather than EBX.
Two targeted empty-identity/clobber hypotheses do not recover the original.
The count reader emits a 104-byte entry plus a three-byte companion, rather
than the original complete 107-byte routine. At +4 it omits the original EDI
save; channel, accumulator and width allocation also differ. One constrained
register variant does not resolve this. Neither equal aggregate object size
nor compiler-native port instructions qualify a replacement.

One separately budgeted full-module probe tests whether original source context
explains these differences. It preserves the primary source declarations,
removes EndTransfer, fixes setup mode, and uses the recovered native I/O header.
Its initial header-staging rejection occurs before compilation; amalgamating
the same declarations into the ignored candidate allows the single experiment
to run. The module emits 795 CODE bytes, including the unplaced three-byte
companion: table 256, error routine/table 76, validator 56, setup 208, address
92 and count 104. Setup first differs at +3 by omitting the EBP save; the
address and count allocation blockers remain. The strict extractor rejects
this unsupported full-module object. No production attribution changes.

Individual register-permutation and this module-context budgets are exhausted.
Further experiments need a preserved-source variant or concrete compiler
liveness evidence, especially setup's retained width register and the readers'
register allocation. Original signed setup length arithmetic in the diagnostic
also needs defined wrapping or independently proved bounds before acceptance.
Commands, source/header provenance, raw OMF/publics and compiler outputs remain
under work/dma-{current,count,module,port-header}-research/ and their associated
probe directories. The module public offsets are 0x110, 0x14c, 0x184, 0x254,
0x2b0 and companion 0x318; its code segment is 795 bytes. All compiler and
header-recovery jobs used serialized windowless DOSBox Staging and completed
before the next launch. No gameplay smoke test was run.

Preserved Rise of the Triad source at revision
6ab87f2e96d7b57ce81fe0ccfcae2c2ad48ff7e4, audiolib/SOURCE/DMA.C
(Git blob 64a1400bbf7b388ba1a2cb35a5106b44f80e71b9), has the same relevant
source bodies. Its production makefiles use /5r with /omaxnet and /zp4,
confirming that shared source does not establish Lot7P's compiler settings.
One unchanged-source watcom-9.5b 486 probe (-4r -mf -s -ot -or) now recovers
every one of the address reader's 91 body bytes, with its two external operands
normalized. The first mismatch is +91: compiler alignment is 8d40008bc9,
where Lot7P has one NOP. This 96-byte span still does not qualify as the
original 92-byte span. Setup and count retain other allocation differences.
One separately budgeted size-policy probe (-4r -mf -s -os -or), justified by
that padding-only result, changes the reader body to 87 bytes and does not
qualify. These two scheduling/alignment probes are exhausted. Further work
needs evidence for the original CPU scheduling plus four-byte alignment policy;
do not inject a NOP through a C constant or discard the padding mismatch.
Raw records, exact normalized comparison and hashes are retained in
work/dma-module-research/EVIDENCE.JSON. The error-message switch is a separate
candidate: its recursive C reproduces its full table/body/padding span under
the established 386 profile and does not resolve these port-reader blockers.

## Cents pitch scaling

The complete 167-byte pitch_scale remains assembly. Pinned Apogee PITCH_GetScale
in icculus/duke3d f5145b2a745853fede7635d1a1704e69578809ea and the corresponding
Rise of the Triad source identify the 12x25 table and cent normalization. The
diagnostic adaptation retains notices and uses a wrapped unsigned subtraction
before the pinned signed conversion/division, plus explicit shift masks.
For every signed int, the normalized remainder is 0..1199, row 0..11 and column
0..24. INT_MIN produces remainder 352, wrapped difference 2,147,483,296 and an upward
shift by one. The octave magnitude stays below 1.8 million, so negation is safe.
Independent review accepts this full-int model and the initializer's EAX-only
clobber; no bound on external caller pitches is assumed.

Two unchanged-source probes use Watcom 9.5b with -mf -s -ot -or, targeting 386
then 486. They emit 167/179 total CODE bytes, with the unplaced three-byte
companion at 164/176. Discounting relocated operands and the changed early jump
displacement, the first meaningful mismatch is +75: the original moves the note
quotient to EDI; the candidate loads 100 into EDI and keeps the note in ESI.
It uses IMUL by 100 instead of the original LEA for note*25 and scaling by four,
and retains both AND 31 shift masks. Table/scale allocation and subtraction scheduling differ.
Neither object qualifies. Further probes need compiler/liveness evidence that
addresses both index scheduling and defined masked shifts. Do not remove the
masks without independently established runtime bounds or compiler semantics.

## Pitch table initializer loops

The complete 128-byte build_pitch_table remains assembly. Apogee's preserved
PITCH_Init supplies the nested 12x25 computation, which remains active in Lot7P.
The candidate reads exact external double constants, uses compiler-native pow
and unsigned conversion, fills 300 entries and then publishes readiness. The
complete DATA parents fix the zero ready word at DMA_ERROR+4 and all three
constants; the 1200-byte aligned table fits BSS in every edition. The exponent
factor is 4e1be8b4814e6b3f, one ULP below normally rounded 1/300; the other doubles
are 2 and 65536. Positive finite results remain safely inside unsigned-long range.
Review accepts this conversion domain; exact stored values still require the
original compiled x87 sequence and control-word behavior.

Three probes emit 111/127/147 total CODE bytes and place the three-byte companion
at 108/124/144. Baseline -3r -mf -s -ot -or first differs at +4 by omitting PUSH EDI
and uses scalar inner counting. Adding -ol recovers byte-end induction, but
keeps the end in EDI and note base in ESI, adds loop alignment and changes the
store/increment order. The final -4r -mf -s -ot -or -ol probe recovers the original
explicit load/increment/store sequence while retaining the ESI/EDI exchange and
six extra outer-loop alignment bytes. The two -ol settings are research-only;
no production profile was added. This initializer's three-variant budget is
exhausted. More work needs evidence for the original allocation/alignment policy.

The option-parser experiments below supply new configuration evidence: removing
-ot eliminates alignment under default size/speed weighting. One separately
budgeted unchanged-source initializer retry with -4r -mf -s -or -ol emits129
CODE bytes, with the companion at126. It removes the extra loop alignment and
recovers the original 126-byte body length, but at +17 still initializes the
end in EDI rather than ESI; the exchanged counter lifetimes persist throughout.
It also lacks the original two-byte NOP after the return. This named retry is
exhausted too. The additional object/command hashes and mismatch are recorded
in work/pitch-scale-research/EVIDENCE.JSON; no new compiler profile qualifies.

work/pitch-scale-research/EVIDENCE.JSON records all five probes, full source and
object hashes, commands/flags, eight complete reference-span comparisons and LE
tuples, independent DATA anchors, table bounds and exact double bits in all four
pinned images. Full historical sources retain their notices in that ignored
directory. Compiler jobs were serialized windowless DOSBox Staging processes,
each reaped before the next launch. No production C, builder, registration or
coverage changed. Gameplay smoke remained skipped.

The later option-helper experiments establish an additional compiler-policy
observation: omitting -ot suppresses function/loop alignment in the tested
Watcom 9.5b objects. One separately budgeted initializer retry therefore uses
-4r -mf -s -or -ol with unchanged C. It emits 129 CODE bytes, with the companion
at 126. The six extra loop-alignment bytes disappear and the original explicit
load/increment/store order remains. At +17 it still loads the byte-end into EDI
instead of ESI; the base remains in ESI instead of EDI. The original two-byte
post-return NOP also remains unmatched. This new retry does not qualify and
exhausts its single named budget. Preserve the allocation and padding blockers;
no production profile or attribution changes.

## Command-line option lookup

The complete 92-byte has_command_line_option and 96-byte option-value helper
remain assembly. Their constructor allocates pointer slots after a variable-size
copied string buffer and publishes a final null slot. The diagnostic uses packed
four-byte pointer records, covering potentially unaligned argv storage. Its
ASCII comparator takes EAX/EDX, returns EAX and preserves the other registers.
The presence helper returns one on a case-insensitive slash/dash-prefixed match,
zero otherwise. Lookup starts at argument one.

Three presence probes emit 87/85/97 CODE bytes, with three-byte companions at
84/82/94. Straight C under -3r -mf -s -ot -or saves four registers, uses scaled
indexing and duplicates the return sequence. Unchanged C under the research-only
-4r -mf -s -or -ol policy recovers separate four-byte induction and one shared
return, but saves five registers, keeps index/stride in ECX/EBX and lacks the
original separate initial argc test. The final explicit initial-test/do-while
variant adds empty EBX-index/EDX-argument identities. It saves all six registers,
but first differs at +7 by preserving the option in EDI instead of ESI, and adds
argument copies and index scaling. No object qualifies; the value helper was
not compiled after the shared presence model failed. This three-variant budget
is exhausted. Further work needs compiler/source evidence for the original
ESI-option, EDI-result, EBX-index, ECX-byte-offset and EBP-count lifetimes.
Raw sources, commands and records remain under work/option-parser-research/
and work/option-has-probe{1,2,3}/. EVIDENCE.JSON includes sixteen complete original
span/LE checks covering both readers, their argument constructor and the exact
comparator in all four pinned images. These experiments earn no C attribution.

## Tile animation offset compiler scheduling

The complete 144-byte tile_animation_offset remains assembly. Build engine
animateoffs in icculus/buildengine f3dce0a10bff90e1ed5cf8ec186b3731237a86da,
engine.c, confirms the signed tick shift, oscillating/forward/backward cases
and nonzero frame-count guards. Its copyright notice, modification notice and
BUILDLIC.TXT accompany the diagnostic adaptation in ignored scratch.

Unchanged C under Watcom 10.5 -3r -mf -s -os emits 122 bytes, adds ESI, keeps
the result in EDX and tick in EBX, and merges returns. Watcom 9.01 with
-3r -ms -fpc -s -or emits 121 bytes, also keeps the result in EDX, and uses
CDQ rather than the original SAR EDX,31. Watcom 9.5b -3r -mf -s -ot -or
recovers the original registers and separate returns, but emits 152 bytes.
Its first meaningful mismatch is +5: MOVSX precedes the zero-result setup,
which is delayed until after the second flags load. Index-times-four uses a
seven-byte scaled LEA rather than three-byte SHL; doubled count likewise uses
a seven-byte scaled LEA instead of three-byte base-plus-index LEA.

One separately bounded unchanged-source -4r retry tested whether the CPU cost
model selects the original two shorter instructions. Its entire 152-byte CODE
is unchanged. These three initial profiles and one cost-model retry are
exhausted. Further probes need source-lifetime or compiler-policy evidence
addressing both scheduling and address arithmetic; CPU choice alone did not.
No external binding or production C attribution is claimed. Four full original
spans and all sixteen DATA relocation roles pass independent image checks.
work/tile-animation-research/EVIDENCE.JSON records the pinned primary source,
four commands, source/object hashes, raw OMF records, full CODE and references.

## Voice idle predicate alignment

The complete 24-byte voice_support_3608c remains assembly. Straight C under
Watcom 9.5b -4r -mf -s -ot -or -of+ matches its 22-byte body, but the single
function object omits the original two-byte MOV EAX,EAX alignment instruction.
Adding an unplaced empty C companion emits 39 CODE bytes and places the next
public at32, using ten bytes of LEA padding rather than the required two.
Changing only -4r to -3r emits27 CODE bytes with the companion at20: it replaces
AND EAX,255 with MOVZX EAX,AL, shortening the body before any padding.

The three-probe budget is exhausted. A further attempt needs compiler-policy
evidence that retains the 486 byte-extension choice while using the original
four-byte function boundary. Do not qualify the 22-byte prefix as the complete
24-byte original span. All four original spans and their DATA operand at+5
match the pinned images. The diagnostic source, three commands, full objects
and original checks remain under work/voice-idle-research/ and the combined
work/scan-float-research/EVIDENCE.JSON. No voice-predicate C credit is assigned.

Independent policy research pins Open Watcom descendant commit
dc1725f92cab73f92deec27a8d18c70bd3c96cfc. x86proc.c calls DepthAlign(PROC_ALIGN);
x86enc2.c selects byte alignment when OptForSize>0, otherwise16 for486+ and4
for386. x86ver.c keeps the AND extension only for486 through pre-P6 when
OptForSize<=50. coptions.c maps -ot to0, -os to100, and default to50. The
published policy therefore predicts that omitting -ot can preserve AND but
places the companion at+22, still missing the original+24 boundary and8B C0.
The existing9.5b objects confirm the two tested CPU/time branches; the source
is a descendant, so a historical override remains unverified. No additional
compiler probe ran. Source links, hashes and the bounded conclusion are saved
in work/voice-alignment-policy/EVIDENCE.md. Further work still needs direct
historical policy or module-placement evidence.


## Packet checksum: byte extension and allocation

The complete 68-byte packet_checksum remains assembly. The 95b4r probe emits
74 bytes: byte extension uses a mask and the table value is loaded separately
before XOR. A defined low-byte write plus compound operations emits67 bytes,
but moves the accumulator to EAX and index to EBX. The same source under9.01
4r emits68 bytes, yet starts with a word move into DI and retains different
allocation/scheduling. Equal length is not equality. All three are rejected;
the budget is closed. A new probe needs historical allocator/scheduling policy
or original source structure explaining the EAX index, EDX accumulator, ECX
zero-extended byte and EBX table index together, rather than another flag sweep.

All four complete68-byte checksum spans and87-byte table initializers match
the pinned images and exact physical LE records. The table generator writes
256 dword entries bounded0..65535 for polynomial0x1021; both checksum callers
sign-extend their16-bit lengths. Sources, commands, complete objects, first
mismatches and table model are in work/packet-checksum-research/EVIDENCE.JSON.
No C bytes are credited.

## Music note-selection clear: guard and setup order

The complete56-byte music_operation_33908 remains assembly. With packed18-byte
records and32 entries,95b4r forced-frame emits42 bytes, eliminating the entry
guard and first epilogue. An EDX register-only identity under386 forced-frame
retains both returns and gives a54-byte body plus the correct2-byte padding,
but moves zeroing before the array-base setup (absolute operand+10 versus+8).
A two-argument identity preserving an EAX cursor instead saves ECX, places the
cursor in EBX and moves the companion public to+60 instead of+56. All three
are rejected. The budget is closed; further work needs a source/allocator
hypothesis that retains the guard while loading EAX before zeroing EDX.

Four complete56-byte originals and DATA/width4 operands match, with the
independent216-byte initializer proving the bounded32-record BSS array.
Evidence: work/music-note-updates-research/EVIDENCE.JSON. Two separate setter
probes only requalify the already registered music_operation_33940 and earn
no new credit; their redundant status is recorded under music-note-set-research.


## FPU port probe: address dataflow and epilogue

The complete 95-byte runtime_platform_37680 remains assembly. All three probes
use the established 9.5b 486 forced-frame profile. The first emits 101 bytes,
including duplicated return epilogues and LEA address setup. A single-exit
source emits 91 bytes but swaps the two port registers and retains LEAs.
Register-only base identities emit 95 bytes yet leave both LEAs based on EAX
and add different register copies. Equal length does not qualify the routine.
The three-probe budget is closed; no prefix credit is assigned.

The physical write helper modifies EAX/EDX; read modifies EAX alone. The C
sources preserve unsigned low-16-bit port wrapping. Independent research pins
Open Watcom descendant dc1725f92cab73f92deec27a8d18c70bd3c96cfc: Add4 first
selects ADD when input/result registers coincide, then allows LEA for a
register plus absolute constant on 286+ regardless of size/time policy.
The observed LEAs still use EAX, so another flag-only sweep misses the proven
dataflow issue. A new probe needs a truthful source/ABI mechanism making EBX
and ECX the arithmetic inputs, or independently evidenced period compiler.
Primary source: [386table.c](https://github.com/open-watcom/open-watcom-v2/blob/dc1725f92cab73f92deec27a8d18c70bd3c96cfc/bld/cg/intel/386/c/386table.c)
and [x86ver.c](https://github.com/open-watcom/open-watcom-v2/blob/dc1725f92cab73f92deec27a8d18c70bd3c96cfc/bld/cg/intel/c/x86ver.c).
Evidence: work/fpu-port-probe-research/ and
work/fpu-probe-codegen-policy/EVIDENCE.md. The policy source is a descendant;
it does not establish the original compiler's identity. No compiler ran in
the independent policy investigation.


The register-pair follow-up to the FPU port probe is also closed without C
credit. Pinned 9.5b rejects the `unsigned __int64` declaration (E1009) and its
width assertion (E1020); no object is produced. This does not establish a
working pair-return ABI or general 64-bit-language support. No alternative
spelling/profile sweep ran. The production compile guard rejected the job;
the scratch diagnostic reader was corrected to check object existence before
reading. Evidence: work/fpu-port-pair-research/EVIDENCE.JSON.


## Real-mode driver wrapper frame

The complete 43-byte driver_function_20 remains assembly. Three clean 9.01
probes are closed: -3r -ms -fpc -od emits 59 bytes with segment saves/result
spill (first mismatch byte 1); -or -of emits 33 without a frame (byte 1);
-or -of+ plus a zero-instruction EDX packet identity emits 40, putting EBP
before __CHK rather than after GP saves (byte 0), with a different epilogue.
None reproduces original SUB ESP,0. All four reference spans are pinned.
Next work needs period compiler prologue/frame policy or source evidence,
not another flags sweep or synthetic stack effect. Diagnostic flags were
process-local; no accepted profile changed. Evidence: work/driver-wrapper-research/EVIDENCE.JSON.


## Formatted-output engine callback allocation

The complete 485-byte shared_library_2ddae remains assembly. The first model
assertion fails; corrected 28-byte state plus explicit padding compiles cleanly
under -4r -ms -fpc -s -or to 496 bytes. GP-only outer contracts emit 506;
typedef callback/direct-helper contracts leave that output unchanged, and a
typed callback parameter with preserved ECX emits 508. These four clean probes
receive the correct external ABI but keep callback ESI/arguments ECX instead
of original callback ECX/arguments ESI, with extra segment saves/local storage.
No header/callback unification or source registration was integrated.
The [vendor 11.0c guide](https://openwatcom.org/ftp/archive/11.0c/docs/cuserguide.pdf#page=280) documents typedef aux contracts, but applying that annotation in
this 9.01 source did not fix allocation. Next work needs period indirect-call
and segment-preservation policy evidence before another variant. All four
complete reference spans have no intersecting LE writes. Evidence and primary
source report: work/format-engine-research/EVIDENCE.JSON and
work/format-callback-abi-research/EVIDENCE.md.

The separate explicit CALL ECX mixed-boundary probe compiles cleanly to 512.
It removes FS/GS saves and repeated ES loads but still adds PUSH ECX, keeps
callback EDI with copies to ECX, and spills the format pointer. First mismatch
is byte zero. All nine call sites (18 bytes) would remain inline ASM; none is
accepted. This bounded mixed cycle is closed too. No callback/state refinement
or mixed-attribution support was integrated. Evidence:
work/format-engine-research/MIXED-EVIDENCE.JSON.


## Floating-argument formatter selector lifetime

The complete 215-byte format_floating_argument remains assembly. Under
-4r -ms -fpc -s -or, clean probes emit 211 bytes with segment saves, 223 with
GP-only callees/volatile flag/CH identity but a spilled far-result selector,
242 with period FP_SEG, and 228 with explicit no-clobber extraction. The
period I86.H lines 220-221 primitive is zero-instruction, but its EAX:DX argument
setup still spills the live argument cursor and changes allocation. An
independent 217-byte __segment/:> probe returns the buffer offset as selector,
so it is semantically rejected. A mixed DS-read intrinsic emits 216, still
differing in allocation/order; its four inline bytes per span would remain
ASM even on acceptance. Rejected syntax/assembler jobs earn no partial credit.
No state-header refinement, callback declaration or production registration
was integrated. Next work needs period selector/lifetime/codegen evidence;
no cast guessing, hidden opcodes or postcompile byte rewriting. Four complete
reference spans have no intersecting LE writes. Evidence:
work/float-argument-research/EVIDENCE.JSON and
work/float-argument-segment-research/EVIDENCE.md.


## Animation registration module allocation

The complete 153-byte animation_register module (44-byte find, 109-byte set)
remains assembly. Four full reference contexts and all eleven DATA/width4
loader writes are pinned. Under -3r -mf -s -os, the baseline compiles cleanly
to 155: find uses ECX/EDX/ESI instead of EBX/ECX/EDX, and set spills speed with
ENTER/LEAVE. Its first mismatch is byte zero. An incorrectly written pragma
probe emits actual external calls (208 bytes), so it is rejected as an identity
experiment. Corrected zero-instruction identities emit 168, then use-site
constraints emit 172; both retain spills and add copies. No variant matches
the complete module, and no production source or registration was changed.
Next work needs compiler allocation/source-policy evidence; caller invariants
and full qualification remain required before any acceptance. This cycle is
closed without a further flags or identity sweep. Evidence:
work/animation-register-research/EVIDENCE.JSON.
