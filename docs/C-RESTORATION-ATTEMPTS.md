# Unresolved C restoration attempts

All routines below remain assembly. Profiles are defined in the
[workflow](RESTORATION-WORKFLOW.md); detailed sources, commands, objects and
comparisons are in the listed ignored `work/` paths. Those local artifacts may
be absent from a fresh checkout. Earlier prose is recoverable from Git history.
New probes should explain the remaining mismatch rather than repeat closed
source/flag permutations. Failed compilations and partial matches earn no credit.

## Sample-file loader — 73 bytes (`load_sample_file`)

Preserve the three stack arguments to open, caller cleanup, and unconditional
seek/read/close sequence, including error paths. 9.5b 386 and 9.01 reach a
73-byte instruction body but hoist seek arguments before open and copy the handle
after stack cleanup. A conservative open clobber plus ECX identity changes the
saved offset register and hoists other setup instead; buffer/count scheduling
also differs. Callee contracts remain unqualified. Next: period call-result and
argument-lifetime policy before more hints. Evidence:
`work/sample-loader-research/EVIDENCE.JSON`.

## Sound-effect playback dispatcher 07 — 248 bytes (`fx_operation_07`)

Preserve seven arguments and `RET 12`; backend calls consume three, four, six
or seven arguments. `watcom-9.5b-386` reaches the native size but chooses different
argument homes, LEA instead of selector SHL, and a memory push instead of the
native EBP load/push. Register constraints add a spill and grow the span to 280
bytes. An EBP parameter constraint fails with E1122; its partial object is invalid.
Next: period argument-lifetime and selector-scaling policy before further hints.
Evidence: `work/fx07-research/EVIDENCE.JSON`.

## Sound-effect playback dispatcher 08 — 280 bytes (`fx_operation_08`)

Preserve six arguments, `RET 8`, and wrapping `255 - value`. Pinned 9.5b 386
and 486/time trials emit 284/288 placed bytes; both use selector LEA instead of
SHL. The inverse is computed before the bounds check with different argument
homes. The 386 form uses four locals versus native eight; an ECX argument
constraint retains four locals and grows the span. Next: source/control-flow and
argument-lifetime evidence, rather than more target flags. Evidence:
`work/fx08-research/EVIDENCE.JSON`.

## Sound-effect callback dispatch — 116 bytes (`fx_operation_02`)

The four backend entries are six-byte callback setters preserving all registers;
the incoming EAX callback must remain explicit. `watcom-9.5b-386` emits 108–132
placed bytes. Modeling the preserved EDX result adds saves/copies or moves zeroing
into each case; a plain result local spills to the stack. Matching size alone
does not recover the native common zero and separate returns. Next: period
result-lifetime policy before further source variants. Evidence:
`work/fx02-research/EVIDENCE.JSON`.

## Sound-effect dispatcher 06 — 132 bytes (`fx_operation_06`)

Both backend calls consume the incoming EAX handle and EDX value. Preserve the
second case's comparison of the original handle with -1, independent of the
returned result. `watcom-9.5b-386` reproduces the prefix but emits an extra
EAX-to-EDX result copy after that call, shifting the remaining table targets;
the placed span is 136 bytes. EAX return identities retain the copy; a case-local
result removes it but adds a separate epilogue and inverts the branch. Next:
establish backend clobbers and result-lifetime policy
before more variants. Evidence: `work/fx06-research/EVIDENCE.JSON`.

## Timer frequency limiter — 36 bytes (`limit_timer_frequency`)

9.5b 486/time reproduces the layout except four register MOV encodings; 9.01
386 and 10.5 size emit 32 bytes with CDQ. Neighboring task routines also use
load-form MOV/CMP/XOR, while nearby music code and its accepted C object use
store forms. Duke's `TS_SetTimer` corroborates the arithmetic, not the emitter.
Next: inspect a period prebuilt `TASK_MAN` member with this encoding fingerprint
before more register/flag variants. Evidence: `work/timer-limit-research/EVIDENCE.JSON`,
`work/timer-encoding-research/EVIDENCE.md`.

## FLI frame reader — retail 149 / patched 139 bytes (`read_fli_frame`)

Retail-only `watcom-9.5b-386-stack` trials recover the 44-byte stack check and
native register saves. A shared abort label reduces the main span from 172 to
148 bytes, but argument scheduling differs. Empty register barriers recover some
ordering and add spills; separating the cursor expression removes the count spill
but spills the framebuffer instead, retaining 24 locals versus native 20. Preserve
the six-byte return shared with the delta decoder. Next: period stack/register
lifetime policy, using the existing `stream.h` ABI. Evidence:
`work/fli-reader-research/EVIDENCE.JSON`, `work/fli-reader-lifetime-research/EVIDENCE.md`.

## Music note-selection clear — 56 bytes (`music_operation_33908`)

Use the setter's packed 32-entry, stride-18 record with a volatile integer field.
An earlier 54-byte body plus two padding bytes had wrong zero/base ordering and
an incompatible nonvolatile pointer field. Type-correct 386-frame loops emit 48
bytes with merged epilogues; a pointer-return constraint emits 52 with an extra
ESI save. Cursor hints have not preserved both native returns and base-before-zero
setup. Next: period loop/return lifetime evidence before further hints. Evidence:
`work/music-note-updates-research/EVIDENCE.JSON`, `work/music-owner-research/EVIDENCE.JSON`.

## Music callback installer 0 — 180 bytes (`configure_music_callbacks_0`)

`watcom-9.5b-386` emits 168–196 placed bytes. Register-only constraints recover
the native EBX device and ECX zero/result, but the switch either loses its unused
comparison or gains conditional/zero-distance jumps. The 176-byte form retains
the correct prefix; making the final case/default share an identity instead adds
ESI/EDI saves. The native callee contracts remain unqualified. Next: preserved
period source or control-flow/lifetime evidence before more identity/flag variants.
Evidence: `work/config0-research/EVIDENCE.JSON`, `work/config0-probe{1,2,3,4,5}/`.

## Music shutdown — 128 bytes (`stop_music_device`)

`watcom-9.5b-386` emits 144, 132 or 124 placed bytes. Explicit EDX state
hoists the zero and changes the switch register; pointer/null identities retain
the duplicate null guards but add an ECX save/copy and merge return paths.
The narrowed backend clobber contracts in the latter probes remain unqualified.
Next: establish the native shutdown contracts and a period register-lifetime
policy before trying further source variants. Evidence:
`work/stop-music-research/EVIDENCE.JSON`, `work/stop-music-probe{1,2,3}/`.

## Command-line splitter — 218 bytes (`parse_command_arguments`)

`watcom-9.01-386` recovers LEAVE but emits 220 bytes, first differing at `+0x0a`
with an extra `MOV ESI,EAX`. Flat/time flags, cursor identities and vector hints
leave wrong homes or grow the routine (230/242 bytes); size profiles use ENTER.
Next: identify the preserved `_SplitParms` member and its compiler/debug metadata.
Evidence: `work/command-parser-research/`, `work/command-parse-*-probe/`.

## Handle-flag setter — 17 bytes (`set_handle_flags`)

9.01 getter is accepted; setter forms emit 19/21 bytes with a different address
register. Preserving the handle adds an ECX copy/save; 386 targeting changes
nothing. Next: inspect the runtime member's return/clobber contract and index type.
Evidence: `work/handle-flags-set-probe{1,2,3,4}/`, `work/handle-flags-set-386-probe/`.

## Scanner character destination — 109 bytes (`scan_read_characters`)

9.01 486/386 emits 115 bytes: `+3` saves EDI instead of ES. ES:ECX identities,
based pointers and explicit ES preservation emit 134/136 or keep selector copies
and ES reloads. The argument cursor must be `char **`; wide destinations need
compatible typed slots. Next: period pointer/segment/varargs evidence across the
branch join and indirect call. Evidence: `work/scanner-character-candidates/`,
`work/character-segment-research/FINDINGS.md`.

## FLI byte-run decoder — retail 200 / patched 190 bytes (`decode_fli_byte_runs`)

Retail includes a ten-byte stack-check prefix. Legal 10.5/9.01/9.5b/experimental
10.0 trials emit 185–227 bytes with wrong frame, parameter homes and loop order.
9.01 flat/time emits 195; an explicit guard emits 221; both retain EBP where
the original uses ESP-relative homes. EBP-constrained E1122 partial objects are
invalid. Preserve control 128's no-advance case, zero-repeat input advance and
the dispatcher's 200-line count. Next: preserved FLI source/compiler context.
Evidence: `work/fli-frame-research/`, `work/fli-byte-run-candidates/`.

## Audio list removal — 90 bytes (`shared_library_2dc08`)

9.01/10.5 retain frames; 9.5b trials emit 92–98 bytes. Legal 386/volatile-snapshot
variants both emit 94: at `+2` they omit EBP allocation and forward EDX into EBX
instead of reloading the volatile stack slot. E1122 variants, including a partial
89-byte object, are not near matches. Removal requires alias-sensitive rereads.
Duke's `LL_RemoveNode` corroborates semantics; descendant compiler policy does
not explain the period reload. Next: legal EBP allocation plus stack-read policy.
Evidence: `work/list-remove-research/EVIDENCE.JSON`,
`work/list-remove-volatile-policy/EVIDENCE.md`.

## Packet checksum — 68 bytes (`packet_checksum`)

The table has 256 zero-extended 16-bit polynomial-`0x1021` dwords; signed low-16-bit
lengths at or below zero read nothing. 10.5/9.01 emit 71, 386 emits 66, and later
9.5b/9.01 trials emit 74/67/68 with wrong extension, homes or scheduling. Original
homes are EAX index, EDX accumulator, ECX byte and EBX table index. Next: historical
source/allocation evidence covering these lifetimes together; equal size failed.
Evidence: `work/checksum-candidates/`, `work/packet-checksum-research/EVIDENCE.JSON`.

## Decimal mantissa and shared return — 103 bytes

Combined with the accepted 162-byte exponent helper, 9.01 naturally shares its
POP ESI/RET tail. Expected module: 265 bytes. Straight C, goto and `-ol` emit the
same 266; at module `+201` an extra LEA moves the cursor ahead, and decrements
move to loop tails. Ordering identities grow it to 274. Next: loop-motion/source
sequencing evidence; the preserved FTOS member has different ordering.
Evidence: `work/mantissa-candidates/`, `work/mantissa-loop-probe/`.

## Task creation — 107 bytes (`create_task`)

9.01 emits 106, first differing at `+3` with an EBP frame, priority spill and CDQ.
9.5b emits 105 without that frame but uses ESI instead of EBP and different MOV
encoding, stores and padding. Duke task sources corroborate the 32-byte layout,
but differ in startup errors and lists. Next: period code-generation evidence
before another register/layout trial. Reference: Duke `task_man.c`/`.h` in
[historical sources](RECONSTRUCTION.md#historical-sources).
Evidence: `work/create-task-candidates/`, `work/create-task-probe{1,2}/`.

## Voice address packer — 92 bytes (`voice_support_35a9c`)

9.5b-386-frame emits 84/88/92-byte entries with extra stack storage at `+4`, MOVZX,
changed mode-byte lifetime or scheduling. Full-width masks and ECX/EDX identities
recover CH/DH masks but not allocation. Next: original mask/zero-extension and
mode lifetime policy. Evidence: `work/voice-address-pack-research/`.

## Patch pitch interpolation — 120 bytes (`music_operation_32384`)

Packed samples have stride 73, word inputs at `+0x18`/`+0x1c`. The lookup spans
129 volatile dwords: 127 pitch entries, limit at `+508`, live IRQ depth at `+512`;
index 127 reads both state words. Do not model only 127 elements. 386-frame
trials emit 112/116; corrected 486-frame/EAX-scale trials recover the first 22
bytes, then multiply in ECX instead of EDX and retain wrong index homes/padding.
Next: product/index liveness evidence, preserving wrapped arithmetic and bounds.
Evidence: `work/pitch-interpolation-research/{TABLE-AND-ABI,EVIDENCE}.JSON`.

## Voice runtime initializer — 216 bytes (`initialize_voice_runtime`)

32 records of 221 bytes end at ACTIVE_VOICE_COUNT; each contains fifteen ten-byte
subrecords at `+67` and a trailing dword at `+217`. The traced driver path proves
count 0..32; similarly named main/music VOICE_COUNT words are different addresses.
386-frame trials emit 208/212/240 plus companions; 486-frame retries emit 224+9.
At `+6` setup/saves differ; desired homes remain EAX record, EBX subindex, EDX
address, ECX outer count. Next: period allocation/scheduling evidence; count and
full-EAX callback contracts are resolved. Evidence:
`work/voice-runtime-init-research/{EVIDENCE,BOUND-REVIEW}.JSON`.

## DMA port routines — setup 216 / address 92 / count 107 bytes

Duke/ROTT DMA sources match structure; native unsigned `inp`/`outp` declarations
are confirmed by period CONIO.H. 9.5b-386 emits setup 208, address 92 with wrong
homes at `+4`, and count 104 missing EDI save at `+4`. A combined module retains
those failures. 486 targeting matches all 91 address-reader body bytes but emits
five padding bytes instead of one NOP (span 96); size flags change the body.
Next: original CPU scheduling/four-byte alignment and retained-width lifetimes.
Setup also needs defined wrapped length arithmetic or proven bounds.
Evidence: `work/dma-{current,count,module,port-header}-research/`.

## Cents pitch scaling — 167 bytes (`pitch_scale`)

The full-int model uses wrapped subtraction, normalized remainder 0..1199,
12×25 indexing and masked shifts; INT_MIN is included in the accepted bounds
analysis. 9.5b 386/486 emits 167/179 total CODE with companions at 164/176. First
meaningful mismatch `+75`: wrong EDI/ESI quotient homes, IMUL versus LEA scaling
and retained shift masks. Next: scheduling evidence without removing required
masks or assuming caller pitch bounds. Evidence: `work/pitch-scale-research/EVIDENCE.JSON`.

## Pitch table initializer — 128 bytes (`build_pitch_table`)

The 12×25 table uses exact doubles 2, 65536 and LE bits `4e1be8b4814e6b3f`
(one ULP below rounded 1/300). 386/486 `-ot`/`-ol` trials emit 111/127/147 total
CODE. Removing `-ot` with `-4r -mf -s -or -ol` removes loop alignment and recovers
the 126-byte body length, but ESI/EDI end/base homes differ at `+17` and the
two-byte post-return NOP is missing. Next: allocation/alignment policy; preserve
native x87 rounding and unsigned conversion. Evidence: `work/pitch-scale-research/EVIDENCE.JSON`.

## Command-line option lookup — presence 92 / value 96 bytes (`has_command_line_option / command_line_option_value`)

Argv slots can be unaligned after a copied string; lookup starts at argument one
and compares slash/dash options case-insensitively. Presence trials emit 87/85/97
total CODE: 9.5b-386 time flags scale indices; `-4r -mf -s -or -ol` restores byte
induction but loses the initial argc test; explicit guards/hints add saves/copies.
Value lookup was not compiled after the shared presence model failed. Next:
ESI option, EDI result, EBX index, ECX offset and EBP count lifetime evidence.
Evidence: `work/option-parser-research/EVIDENCE.JSON`.

## Tile animation offset — 144 bytes (`tile_animation_offset`)

Build `animateoffs` confirms signed tick shift, oscillating/forward/backward cases
and zero-frame guards. 10.5 and 9.01 emit 122/121 with wrong homes/merged returns.
9.5b-386 restores registers/returns but emits 152: at `+5` MOVSX precedes zeroing,
and scaled LEAs replace shorter shift/add forms. A 486 retry is byte-identical.
Next: source-lifetime/codegen evidence covering scheduling and arithmetic together.
Evidence: `work/tile-animation-research/EVIDENCE.JSON`.

## Voice idle predicate — 24 bytes (`voice_support_3608c`)

9.5b-frame matches 22 body bytes but lacks the two-byte MOV EAX,EAX alignment.
A companion goes to +32 with ten padding bytes; 386 targeting uses MOVZX and
places it at +20. Descendant policy relates 486/386 alignment and extension to
size/time weighting, but does not establish the historical +24 boundary/encoding.
Next: period alignment or original module context. Evidence:
`work/voice-idle-research/`, `work/voice-alignment-policy/EVIDENCE.md`.

## FPU port probe — 95 bytes (`runtime_platform_37680`)

9.5b-frame emits 101/91/95, retaining LEA setup, wrong port homes or copies.
Writes clobber EAX/EDX; reads clobber EAX; low-16-bit port wrapping is required.
Descendant Add4 policy can choose ADD for tied input/result, but current LEAs
still use EAX, so flags alone do not address the dataflow. A register-pair trial
fails E1009/E1020 on `unsigned __int64`, with no object. Next: truthful EBX/ECX
arithmetic-input mechanism or period compiler evidence. Evidence:
`work/fpu-port-probe-research/`, `work/fpu-probe-codegen-policy/EVIDENCE.md`,
`work/fpu-port-pair-research/EVIDENCE.JSON`.

## Real-mode driver wrapper — 43 bytes (`driver_function_20`)

9.01 `-3r -ms -fpc -od` emits 59 with segment saves/spill; `-or -of` emits 33
without a frame; `-or -of+` and an EDX identity emit 40 with EBP before __CHK
instead of after GP saves. None preserves original SUB ESP,0/epilogue. Next:
period prologue/frame policy, not synthetic stack effects.
Evidence: `work/driver-wrapper-research/EVIDENCE.JSON`.

## Formatted-output engine — 485 bytes (`shared_library_2ddae`)

9.01 clean trials emit 496/506/508. External ABI is correct; internally callback
ESI/arguments ECX replace original callback ECX/arguments ESI, with segment saves
and extra locals. Typedef aux annotation changes nothing. A mixed CALL ECX
primitive emits 512, recovering ES lifetime but adding ECX save/copies and a
format spill; its nine calls would retain 18 inline-ASM bytes. Next: period
indirect-call/register lifetime evidence. A future C engine also needs a full
28-byte state and compatible stream/buffer callback types; neither was integrated.
Evidence: `work/format-engine-research/{EVIDENCE,MIXED-EVIDENCE}.JSON`,
`work/format-callback-abi-research/EVIDENCE.md`.

## Floating-argument formatter — 215 bytes (`format_floating_argument`)

9.01 trials emit 211/223/242/228 with wrong segment saves, selector spills or
argument-cursor allocation. Period zero-instruction FP_SEG still changes setup.
A 217-byte `__segment`/`:>` candidate returns offset bits as selector and is
semantically invalid. A mixed DS getter emits 216 with wrong allocation/order;
four handwritten bytes would remain ASM. Next: period selector/lifetime codegen
evidence, not casts or byte rewriting. Evidence:
`work/float-argument-research/EVIDENCE.JSON`, `work/float-argument-segment-research/EVIDENCE.md`.

## Animation registration — 153-byte module (find 44 / set 109) (`animation_register`)

10.5 `-3r -mf -s -os` emits 155 with different find registers and a setter speed
spill/ENTER. Corrected init/use-site identities emit 168/172 and retain spills
and copies. An earlier pragma missing `=` emits real external calls (208), not
an identity experiment. Next: allocation/source-policy evidence; caller invariants
and full module qualification are still needed. Evidence:
`work/animation-register-research/EVIDENCE.JSON`.

## Packed voice channel setup — 140 bytes (`runtime_platform_36b20`)

9.5b-386-frame with `pack(1)` emits 140 placed bytes but moves the byte-to-word
conversion before the index store and swaps channel/port register homes. Moving
the mask after the store and restoring signed comparison keeps 140 bytes, but
clears CH after AND instead of BH before AND. Next: period byte-mask/lifetime policy
for the packed 17-byte record, rather than more casts. Evidence:
`work/voice-record-config-research/`.

## Voice driver reset — 36 bytes (`runtime_platform_37160`)

9.5b-386-frame emits the right placed size with immediate stores instead of
native register stores. The 486 frame profile recovers the EDX zero stores but
pads the companion to +48. An AH identity recovers the initial one-byte value,
but also uses AH for the final zero byte, retains different zeroing order, and
still places the companion at +48. Next: evidence for the original constant
register lifetimes and module alignment together. Evidence:
`work/voice-runtime-reset-research/`.

## Port-byte output — 14 bytes (`write_port_byte`)

9.5b-386's direct OUT model omits the native port temporary and changes upper
EAX state. BX/CX home identities move companions to +20/+24, add ESI saves,
and still change argument transfers. The native result retains the port's upper
24 EAX bits and substitutes the value byte in AL; EDX becomes the full port.
Next: period two-argument/partial-result lifetime evidence for BX=port and
CX=value. Evidence: `work/port-write-research/`.

## Music channel stop — 152 bytes (`music_operation_3338c`)

The IRQ callback supplies indices 0–31 into 32 packed 33-byte records.
9.5b-386-frame emits a 144-byte extent with swapped index/pointer homes and
MOVZX loads; forced-zeroing unions spill and expand it to 216. The 486 frame
profile recovers narrow loads but delays the BX home, reverses DATA-port/control
reads, and places the companion at +160. Next: stage each volatile port read
before its control read, then resolve allocation/zero-extension scheduling.
Preserve the delay's [incoming-ZF contract](RECONSTRUCTION.md#c-porting-pitfalls).
Evidence: `work/music-channel-stop-research/`.
