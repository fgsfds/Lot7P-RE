# Restoration workflow

The user's order is binding: standalone matching assembly first, then matching C in the same production build. Originals are permitted as analysis and verification references, not as production build dependencies.

## Current acceptance commands

From the repository root, with Python 3.10+ and NASM:

```text
python tools/verify.py <archive/binaries/lot7p> --nasm <nasm-executable>
python tools/build_game.py <fresh-output-directory> --nasm <nasm-executable>
python tools/build_launcher.py <fresh-output/75.EXE> --nasm <nasm-executable>
python tools/build_game_prefix.py retail-1.00 LAART000.DAT <fresh-output/retail-LA.game-prefix.bin> --nasm <nasm-executable>
python -m unittest discover -s tests
git diff --check
```

Keep scratch and generated outputs in ignored `work/` when working within the repository. The archive path is supplied by the operator and may be outside this checkout; it must contain both `retail-1.00` and `patched-1994-11-04`. Check reference identities against `TARGETS` in `tools/verify.py`. Run checks appropriate to the changed code; broader testing is warranted for verifier/tooling changes, not every documentation edit.

The verifier assembles source spans, compares exact bytes and LE sites/objects/targets/record widths, and counts the union of successfully reproduced ranges. LE loader fragments are independently assembled from tracked typed declarations, hash-checked, and included in the source-coverage union. The verifier still parses reference metadata to locate/check payload spans. The separate `build_game.py` production builder assembles complete standalone images from tracked sources and a static manifest; it imports neither the verifier nor the LE parser. The launcher builder rebuilds and hash-checks the full launcher. An old output hash is not current-source acceptance.

## Stage-one completion gate

Reconstruct every required DOS stub, loader/header/fixup record, code/data region, and padding span. Add a real source-only whole-image builder; do not document a hypothetical command as implemented. Build all four game executables and the launcher in fresh output paths with the originals absent from the build environment. Verify every full SHA-256 against the pinned targets, and optionally compare with separately verified originals afterward. Missing or copied unknown bytes do not qualify.

Until that gate passes, report assembly restoration percentages as span coverage, loader contribution and code/data coverage separately, full game-image completion as incomplete, and C conversion as not started. Do not count generated files or line counts as progress.

The assembly-stage gate has now passed: all four game images and the shared
launcher match the pinned full SHA-256 values. `test_complete_source_build.py`
repeats the build from only `src/`, the manifest, and the required builder modules,
without the archive, `le.py`, or `verify.py`. The manifest recorder requires
pinned references for qualification; the production builder never calls it.

## Stage two

Develop and push C-conversion checkpoints on the separate `c-restoration` branch.
The accepted complete assembly baseline remains commit `95d1638e7067c37d363ccc94b3bad8846a7a3617`.

After stage one, establish and pin compiler/tool identities, flags, ABI and object-binding rules. Convert complete routines to C with defined semantics, retaining assembly until each replacement qualifies. Link replacements into the same production build and require fresh complete SHA matches. Distinguish assembly-free C, mixed C/inline assembly, remaining assembly, and unknown bytes through measured attribution. Consult the compiler-research skill only for a concrete question.

The optional C production path uses `build_game.py --wcc386 <watcom/binw/wcc386.exe>
--wcc386-901 <watcom-9.01/binw/wcc386.exe> --wcc386-95b <watcom-9.5b/binw/wcc386.exe> --dosbox <dosbox.exe>` in addition to the existing output and NASM arguments.
`tools/build_c.py` pins tool hashes and flags and rejects unsupported OMF binding.
`tools/qualify_c.py <references> <fresh-scratch> --wcc386 <compiler> --wcc386-901 <runtime-compiler> --wcc386-95b <legacy-compiler> --dosbox <emulator>`
separately compares complete C routines/constants and LE tuples against the pinned originals.
Set `LOT7P_TEST_WCC386`, `LOT7P_TEST_WCC386_901`, `LOT7P_TEST_WCC386_95B`, and `LOT7P_TEST_DOSBOX` to enable the additional isolated
C-mode whole-image test. A passing private probe is not production attribution.

The CLI writes `C-ATTRIBUTION.JSON` after every complete image hash passes.
It reports the actual build mode, compiler profile names, C instruction bytes, C data bytes, and their
share of complete file sizes. Overlapping placements count once; conflicting
code/data claims fail. An assembly-mode build overwrites the report with zero
C bytes. Typed constants require confirmed readers/layouts and actual compiler
object evidence, as described in the exact-restoration skill's C stage.

For a single candidate under the current pinned compiler flags, run:

```text
python tools/probe_c.py src/c/dma_channel_descriptors.c src/game/dma_channel_descriptors.asm _lot7p_dma_channels <fresh-scratch> --kind data --nasm <nasm> --wcc386 <compiler> --dosbox <emulator>
```

The command performs one windowless compile, preserving source copies, batch and
compiler logs, object bytes, and `PROBE.JSON`. The report includes expected/actual
sizes and hashes and the first differing byte. Optional `--define NAME=VALUE`
arguments affect the NASM reference assembly. Probe entries never alter the
production registry, and `production_qualified` remains false even on an exact
match. A fresh scratch directory is required; lease, budget, reference qualification
and complete-build requirements still apply.

The opt-in relative binder qualifies the five-byte external tail jump and the
16-byte random-seed leaf with one external call operand at byte four, plus the
36-byte random-next leaf with its call operand at byte two. Each form
has an exact zero-addend instruction template; other call shapes remain rejected.
An explicit `--rel32 <json-file>` probe argument uses the same declaration list as
the production entry, for example:

```json
[{"offset":1,"symbol":"lot7p_runtime_zero_result_","define":"FUNCTION_3BAC2","target_source":"src/game/runtime_zero_result.asm"}]
```

Supply the corresponding NASM definition with `--define FUNCTION_3BAC2=650`.
The probe compares the fully bound bytes; production binds each manifest invocation
and reference qualification checks the named destination in every edition. The
default extractor still rejects all external/fixup records. For the seed entry,
use offset 4, symbol `lot7p_random_state_address_`, definition
`RANDOM_STATE_ADDRESS=-42`, and target source `src/game/random_state_address.asm`.
For random-next use offset 2 and `RANDOM_STATE_ADDRESS=-6` with the same
getter symbol/source. Qualified PUBDEF32 records must also have a zero type index;
undeclared type references are rejected. Other relocation
shapes require their own compiler evidence, tests, and whole-image acceptance.

## Checkpoints and evidence

Include newly created source and test files in the preflight whitespace check:
`git diff --check` skips untracked files. Use intent-to-add or inspect the staged
diff before freezing inputs.
Compare each new external C declaration with existing callers and definitions,
in addition to tracing the assembly register contract, before freezing inputs.

Freeze tracked inputs during builds. Save long diagnostics, source snapshots/hashes, tool identities, commands, and first mismatches in ignored scratch. Update `README.md` and `docs/RECONSTRUCTION.md` from current measured evidence. The integrator stages only the intended files, checks that the commit tree equals the verified source tree, and signs the commit as specified in `AGENTS.md`. Use a normal fast-forward push; with a connector, require `force=false` and the freshly inspected expected head. Do not use force pushes or force-with-lease. Stop and reconcile unexpected remote advancement or a non-fast-forward rejection. Verify the remote SHA and signature status afterward. After an authorized active-work push, the integrator follows the [CI observation procedure](RESTORATION-AGENTS.md#ci-observation-by-the-integrator) for the exact SHA. A configuration-only change does not start restoration or a CI watch by itself.

The isolated prefix integration test requires `LOT7P_TEST_NASM` (or NASM on PATH). It builds all four MZ-plus-LE prefixes from a minimal copied source tree containing neither the archive nor the parser/verifier. Fragment SHA-256 checks do not qualify complete game images.

The shared DOS stub and full MZ-plus-LE prefixes also build without references. The isolated integration test now builds all four prefixes. Prefixes still exclude the object payloads and do not qualify whole-game hashes.

## Qualified compiler profiles

The default `watcom-10.5` profile retains `-3r -mf -s -os` and checks the
compiler and W32RUN hashes. The string comparisons and scanner callbacks select `watcom-9.01`,
using `-4r -ms -fpc -s -or`, its compiler frontend, and its separate code
generator. All profiles use the pinned emulator. All required tool identities
validate before compilation, then only verified bytes are staged under canonical
DOS filenames and mounted. Unrelated input files and subsequent tool changes
cannot alter the executed stage. Missing required profiles fail before any job.

Full C production and qualification need `--wcc386 <10.5-compiler>`,
`--wcc386-901 <9.01-compiler>`, `--wcc386-95b <9.5b-compiler>`, and `--dosbox <emulator>`. For one runtime-profile
probe, use `--profile watcom-9.01 --wcc386 <9.01-compiler>` with the regular
probe CLI. The older `watcom-9.5b` profile remains available for historical probes.

Normalize the 9.01 tool files under a `binw` directory:

| File | SHA-256 |
| --- | --- |
| `wcc386.exe` | `55c7fe3e85109317fc79bfb95f10305c98d94338ed18dbef2b95566cef416fac` |
| `386wcgl.exe` | `c049dae5cd704817158ecac53e1cc813060af447b9a5f2251030370298b2ba6e` |

The compiler runs its code generator directly; this profile does not require a
DOS/4GW or W32RUN binary. These files come from the checksum-pinned
[Watcom - C++ 9.01d media ZIP](https://archive.org/download/watcom-c-cpp-compilers-collection/watcom-9.01d/Watcom%20-%20C++%209.01d.zip),
SHA-256 `9fb9ab0a405859ad0ac59fc54b15f673155472a09e198101dd341c4bd9489630`.
Original WPACK unpacks `01/WCC386.DOS` and `01/386WCGL.WPK`. The actual compiler
banner reports 9.01; the complete file hashes, rather than the media label,
define the qualified profile. The [preservation project](https://github.com/second-impressions/watcom-compilers)
documents media checksums and extraction. Tools and media stay outside Git.

## Declared C headers

A replacement may declare a `headers` list of source paths. Headers must resolve
inside `src/`, have unique case-insensitive DOS 8.3 `.H` names, and validate before
any compiler job starts. Each job receives only its declared headers, copied from
captured bytes alongside `LEAF.C`; source and header hashes describe those staged
bytes. A single-source probe accepts repeated `--header <path>` arguments and
records the actual staged source/header hashes in `PROBE.JSON`. This keeps the
scanner callback layout shared without mounting an ambient SDK include tree.

## Absent release variants

A helper layout can explicitly declare an edition with `size: 0` when that
release has no corresponding code. C qualification excludes that edition from
span evidence and rejects relocation fields on an absent variant. Nonzero
edition sizes must still match the complete compiled leaf. The bounded string
copy has two 38-byte campaign placements and two empty, unreferenced prologue
manifest entries. The production builder visits placed pieces only; it needs
no empty replacement or assembly fallback for those entries. Attribution counts
only the two actual campaign placements.

## Writable initialized data and LE object 2

A replacement with `kind: data` and `storage: data` selects the strict
`_DATA`/`DATA` extractor. The default extractor still requires `_TEXT`/`CODE`.
Writable storage rejects externals, fixups, nonzero public type indices, holes,
overlap, nonzero entry offsets, BSS, and additional nonempty segments. Only one
complete initialized public at segment offset zero is extracted. The probe CLI
accepts `--kind data --storage data` and records the selected storage.

An explicit `le_object: 2` declaration selects reference qualification through
the static source-build manifest. Every selected placement must cover the
complete unsliced leaf inside both the physically stored and declared virtual
data object bounds, capped by the final stored page extent (`data_pages` and
`final_page_size`). Zero pages or unsupported final-page sizes fail. The reference and manifest identities must agree with the
pinned target. Duplicate placements, byte differences, and LE writes that
intersect the span (including writes starting before it) fail. Evidence records
`object_offset`, `page_offset`, and `file_offset`; these are not code offsets.
The production build retains the original data-object locations and writability.
It still reads no originals, and full current-source image hashes remain required.

## Bounded iterated zero initialization

Writable DATA extraction accepts the observed Watcom `LIDATA32` (`0xa3`) form
only when the caller supplies the exact expected segment size. The supported
record is a flat positive repetition count of a single zero byte; nested
blocks, other literals, and additional record payload stay rejected. Each
record must target the declared `_DATA`/`DATA` segment, remain within its size,
and fit the cumulative initialized-byte budget before allocation. The expected
size must be a positive integer no greater than 1 MiB and match `SEGDEF32`.
Holes, overlaps, fixups, externals, BSS, and other nonempty segments still fail.
The default CODE path and DATA extraction without a bound still reject LIDATA.
Production and probe DATA calls pass the pinned leaf size, which is validated
before compiler jobs. Compressed object size no longer limits an explicitly
bounded DATA segment; every expanded output byte must still be initialized
and reproduce the registered hash before reference/whole-image acceptance.

## CS digit-table absolute binding

The opt-in `abs32` entry uses the same four declaration keys as `rel32`
(`offset`, `symbol`, `define`, `target_source`). The modes cannot be mixed. It
currently accepts the complete 79-byte unsigned-conversion leaf with one
zero-addend CS load at offset 36. OMF must supply the exact `E4 24 56 01`
FIXUPP32 record, one declared external, the observed public/group layout, and
no additional linker work. Default extraction still rejects that external form.

The binder writes the NASM definition as an unsigned absolute dword. Reference
qualification independently resolves the named alphabet in each edition,
requires the matching complete field declaration, and compares the LE source
site, target object, target offset, and record width. The late routine targets
`src/game/scan_integer_digits.asm`, not the earlier identical alphabet. Writes
intersecting the span, including conflicting page-duplicate entries and writes
starting before it, must agree with the declared relocation.

A single probe accepts `--abs32 <declarations.json>` and a real-width NASM
definition, for example `--define INTEGER_DIGITS=215454` for the retail campaign.
A zero address can shorten the NASM instruction and is not the declared full
span. Probe success still grants no production attribution; all four references
and all five current whole-image hashes remain required.

## Watcom 9.01 relative call wrapper

The `rel32` binder also qualifies the 27-byte signed conversion wrapper, with
one zero-addend call operand at offset 19 and exact OMF record `A4 13 56 01`.
This observed TARGET-frame form has the same Watcom 9.01 module/group layout
as the absolute digit lookup. The older FLAT-frame forms at offsets 1, 2 and
4 retain their existing validation. Other sites, modes, frames, templates,
addends and additional fixups fail. Relative operand bounds are checked before
patching. No loader fixup belongs to this call: its encoded displacement is
-102, reaching the unsigned entry 79 bytes before the wrapper in every edition.
Reference qualification independently resolves the named callee and rejects
intersecting loader writes.

The wrapper treats its EAX argument as an unsigned 32-bit word and uses the
pinned compiler signed-view conversion only for the decimal sign test. A
compile-time assertion pins the INT32_MIN view. Magnitude negation uses unsigned
subtraction; the minimum signed value therefore introduces no signed overflow.
An empty register-only `modify [eax ebx edx]` declaration states the accepted
unsigned callee's ECX preservation; it contains no handwritten instructions.

## Scanner callback and engine binding

The opt-in `mixed32` mode qualifies only the observed 35-byte string-scanner
wrapper. Each declaration has `kind` plus the four keys used by `rel32`.
Its three entries are `abs32` at offsets 9 and 22 for the read/unread callbacks,
and `rel32` at offset 27 for the assembly formatted-input engine. The exact
zero-addend template and OMF FIXUPP32 payload `E4 09 56 01 E4 16 56 02 A4 1B 56 03`
are required, with three ordered externals and the observed Watcom 9.01
module/group layout. The default extractor and other explicit modes retain
their prior boundaries; combining mode declarations fails before compilation.

A probe accepts `--mixed32 <declarations.json>` together with the three NASM
definitions and `--header src/c/scanctx.h`. Absolute callback definitions are
code-object addresses; the engine definition is relative to the wrapper entry.
Reference qualification requires the canonical assembly paths, qualified C
callback symbols, and independently declared assembly-engine symbol. It checks
both complete callback LE tuples, rejects repeated or intersecting extra loader
writes, and resolves the relative call independently in every edition.

The wrapper initializes its callbacks and input cursor. The current assembly
engine establishes the EOF bit before callbacks, then conversion flags and
width before conversion helpers. A future C engine must establish valid C flag
values before any C read or read-modify-write; the wrapper does not claim to
initialize every byte of its private state.

## Watcom 9.01 386 target

`watcom-9.01-386` uses `-3r -ms -fpc -s -or` and the same pinned frontend/code
generator as `watcom-9.01`. The existing 486-target profile retains `-4r`.
The 103-byte DOS-error translator requires the 386 instruction-cost choices
for its exact zero extensions. This is an explicit per-entry profile, with no
arbitrary flag overrides or changes to previously accepted leaves.

Production and qualification continue to use `--wcc386-901`; no additional
compiler is needed. A one-leaf probe selects `--profile watcom-9.01-386` and
passes the pinned 9.01 frontend through `--wcc386`, as for other runtime probes.
Profile names and flags are recorded in the compiler evidence. The complete
source-only C build now reports three profiles from two compiler versions.

## Scanner tail helper boundaries

The original 2,678-byte scanner module contains a 205-byte format-specifier
parser, a 49-byte whitespace reader, a 39-byte hexadecimal digit decoder and a
30-byte width-limited reader. Production places the 535-byte entry with
`SCANNER_PREFIX_ONLY=1` and `SCANNER_ENTRY_ONLY=1`, the specifier parser, the
whitespace reader, the 1,820-byte conversion helpers and the two trailing
helpers as six contiguous disjoint pieces. Default assembly still emits all
2,678 original bytes. Entry calls retain original helper offsets; the conversion
source rebases local and external calls by 789 bytes. No interior entry or shared
fallthrough is replaced. The specifier parser uses `watcom-9.01`; the other three
C scanner helpers use `watcom-9.01-386`. The remaining scanner assembly is
2,355 bytes.

The digit decoder's only relative operand is at offset 15. Its exact 39-byte
zero-addend template, one ordered external, and TARGET-frame FIXUPP32 payload
`A4 0F 56 01` are required. Qualification resolves the lowercase target in each
reference. Every relative target must use its canonical `src/game/<name>.asm`
path; registered C targets must match the declared symbol and CODE/object-1
identity. Path aliases cannot bypass those registry checks.

The whitespace reader qualifies one absolute operand at offset 20 with the
complete 49-byte zero-addend template and TARGET-frame FIXUPP32 payload
`E4 14 56 01`. Its canonical external is `_lot7p_character_class`, from
`src/game/shared_data.asm` source offset 3728. Qualification checks all 257
stored table bytes and both uses in the pinned original 81-byte decimal
reader, including both width-2 DATA relocations. Table and reader bounds,
intersecting/duplicate writes, declared values and effective definitions must
agree. The table declaration is external and adds no C data attribution.

## Signed decimal parser and repeated table binding

The complete 81-byte `ascii_to_integer` routine uses the established Watcom
9.01 486-target profile. Whitespace indexing wraps to an unsigned byte before
widening; an optional sign precedes unsigned modulo-2^32 accumulation and
negation. A compile-time assertion pins the compiler's unsigned-to-signed bit
view for the return. Empty DL/EDX and EBX identities constrain allocation and
supply no instructions.

Its only two OMF operands are absolute locations 12 and 46 with the same
external symbol, definition and source. The exact 81-byte zero-addend template
and FIXUPP32 sequence `E4 0C 56 01 E4 2E 56 01` are required. Qualification
resolves the shared table once and groups both sites in the existing width-2
DATA field. It compares the complete original reader, both LE records, and
the independently placed and hashed 257-byte table. This remains sufficient
when the accepted C leaf is the decimal reader itself; it does not assume a
second independent reader routine. Existing single-use whitespace binding and
all other qualified shapes keep their original checks.

## Scanner format-specifier parser

The complete 205-byte parser sets assignment, near/far and size flags, preserving
the EOF bit. It defaults width to ULONG_MAX, accepts assignment suppression,
accumulates a decimal width modulo 2^32, consumes an optional N/F modifier and
one h/l/w/L modifier, and returns the next format character. It uses the existing
`scanctx.h` layout and needs no register identities or handwritten instructions.

Watcom 9.01 emits CODE records of 171 and 34 bytes with one repeated external.
The only operands are absolute locations 70 and 108, with FIXUPP32 sequence
`E4 46 56 01 E4 6C 56 01` attached to the first record. Extraction pins both
record boundaries, the complete 205-byte zero-addend template, CODE attribute
0x29, zero-length DATA/BSS segment attributes 0xA9, and empty overlays. These
attribute checks apply only to this newly observed form. Both bindings must
identify the same canonical character table; qualification retains the two
width-2 DATA records and uses the existing complete table/decimal-reader anchor.

## Far-string helper and the shared wide return

The complete 34-byte far-string length helper uses Watcom 9.01 with its existing
486-target flags. Its register-only `modify exact [eax ebx edx]` declaration
requires preservation of ES as well as the untouched general registers. Watcom
then emits the original PUSH/POP ES itself; no instruction bytes are supplied
by the pragma. The function reads before checking the limit, including zero,
so input must have a readable byte at the limit index unless a NUL occurs sooner.

The adjacent 33-byte wide-string assembly routine saves ECX/ESI/ES in the same
order and branches into byte 30 of this C-generated function. Qualification
retains all 34 bytes, including `07 5E 59 C3` at that shared tail; the wide
routine remains assembly. A four-edition NASM fixture checks adjacency, frame
order and both incoming branch targets, separately from real C qualification
and all five complete source-only hashes. The scanner character routine's ES
allocation and typed vararg slot accesses remain separate unresolved questions.

The [Watcom auxiliary pragma reference](https://github.com/open-watcom/open-watcom-v2/blob/b97dd4e41d5565caf7a114202961235caa070836/docs/doc/cmn/pragma.gml)
describes the modified-register contract. The pinned 9.01 object, rather than
that later reference, establishes this routine's exact emitted code.

## Stream line reader and incoming ECX

The complete 96-byte line reader uses the established Watcom 9.01 486 profile.
Its fourth C argument captures incoming ECX; the original assembly tests that
value when the unsigned decrement/signed limit comparison prevents any byte
read. `modify exact [eax edx]` preserves ECX while allowing the original EDX
cursor result. This is the machine entry contract, not a new public fgets API.
The byte-reader declaration allows only EAX modification, matching the accepted
callee and its nested calls. No handwritten instructions are supplied.

Its one TARGET-frame call operand is at byte 34. The extractor accepts only
the complete observed 96-byte zero-addend template, one matching external and
fixup, `_TEXT` attributes 0x29, four empty auxiliary segments with attributes
0xa9, and empty overlays. Synthetic tests mutate every instruction/addend byte,
fixup site/class/frame/target/count, segment attributes and overlays. These
record fixtures supplement real four-edition qualification of the complete
span, exact byte-reader destination, and absence of intersecting LE writes.

## Buffered character writer and repeated flush binding

The complete 153-byte buffered character writer retains the established
`lot7p_write_text_byte(int, struct stream *)` external symbol. Both current C
callers use that compatible pointer declaration. The writer compares the full
input integer with newline and truncates only for storage and successful return.
It preserves text-mode CRLF insertion, count/cursor updates, buffer fallback,
and both flush-error paths. Placing the shared C failure label inside the first
flush branch recovers the original branch order without handwritten instructions.

The strict mixed binder accepts the observed relative sites 11, 44, 94 and 138:
errno, allocation, flush and the same flush again. The first three identities
must differ in symbol, definition and target source; both flush identities must
agree. The full zero-addend body, external order, fixup records, five segment
attributes/overlays and the ordered five observed COMENT payloads are pinned.
Unobserved weak/lazy-external directives are rejected rather than discarded.
Synthetic parser fixtures cover those rejections; real four-edition qualification
still proves the complete spans, every destination and intersecting LE writes.

## Output specifier parser and vendor variadic contract

The complete 250-byte output specifier parser uses the shared 24-byte state
prefix in `fmtstate.h`, also used by the existing output callback. Stream and
count remain at offsets 0 and 16; the first prefix byte is at 23. Assembly owns
the larger formatter workspace. Width/precision arithmetic uses unsigned
32-bit wrapping, and valid `*` arguments are promoted int slots.

The actual non-huge Watcom 9.01 STDARG.H confirms a one-char-pointer va_list
and an advance-by-rounded-size, then read-the-preceding-slot va_arg operation.
With the pinned four-byte int this is the parser's advance-by-four/int-read
idiom. This target implementation contract, rather than stack bytes alone,
justifies the cursor operations. The original header stays in ignored research.

The strict call operand is at 16, inside the first 171-byte OMF code record;
the second record contains the final 79 bytes without fixups. The adjacent
70-byte flag parser remains assembly and branches backward to the C parser's
last RET at offset 249. It has no own frame; that RET consumes the flag-call
return address. The parser later restores ESI/ECX and returns normally. A real
four-edition NASM fixture checks adjacency, both destinations and saved frame;
full reference qualification and complete current-source hashes remain gates.

## Formatter uppercase helper

The complete 24-byte uppercase helper uses the established Watcom 9.01 profile
and a single TARGET-frame relative operand at 13. It passes a zero-extended
unsigned byte as the accepted ASCII converter's long argument, stores the low
byte, and preserves EDX. Both uppercase-X and uppercase-P callers overwrite
EAX before use, matching the helper's void C interface.

This relative form is separate from the existing mixed offset-13 mode helper.
It pins the entire 24-byte body, one external/fixup, exactly four segments
(_TEXT, CONST, CONST2, _DATA), DGROUP(2,3,4), observed attributes/empty overlays
and the ordered compiler comments. An extra BSS segment is rejected. The first
fixture assumed five segments; real qualification exposed that mismatch. The
corrected fixture and an actual exact probe cover the observed four-segment
shape before complete reference and source-only production acceptance.

## Hexadecimal field loop profile

The complete 102-byte pointer-field formatter selects `watcom-9.01-loops`:
`-4r -ms -fpc -s -or -ol`, with the same pinned 9.01 frontend/code generator
and existing `--wcc386-901` argument. The regular 486 and 386 runtime profiles
retain their old flags. The probe CLI accepts the new profile explicitly.

Actual callers pass width 4 with a masked 16-bit selector or width 8 with a
32-bit offset, and provide at least width+1 writable bytes. The signed conversion
entry takes an unsigned bit pattern and delegates unchanged for base 16. The
C helper uses signed integer subscripts: copying visits only valid digits,
zero padding visits nonnegative indices, and -1 is only an integer sentinel.
No C pointer before the buffer is formed. The vendor strlen intrinsic generates
the original ES save/restore. A conservative ESI call clobber retains parameter
homes; explicit C loop order plus -ol reproduces all bytes without instructions
in pragmas. Both callers ignore EAX after the call.

Relative operand 17 has one exact TARGET-frame fixup and canonical signed-entry
destination. Its strict extractor pins the entire template, five segments,
attributes/empty overlays, external order and observed comments. Full qualification
checks the destination independently in every edition; a direct unsigned-entry
declaration was rejected even though its zero-addend instruction template matched.

## Signed fixed-point formatting

The complete 205-byte signed 16.16 formatter uses the regular Watcom 9.01
486 profile. A four-byte union follows the pinned little-endian word layout;
unsigned subtraction handles the minimum signed bit pattern without signed
overflow. Character representation reads select fractional digits and the
half-unit rounding bit. The fractional multiply stays below 655351.

The sole caller supplies a 40-byte scratch buffer. Every signed 16.16 value
fits at precision 0 through 32, including sign, point, carry and terminator;
the default sentinel selects four digits. The C entry preserves the original
caller capacity precondition rather than adding a precision clamp. Rounding
backs over the point and stops after the sign; the all-nine case inserts a
leading digit. The caller ignores EAX after this void routine.

Two empty register contracts capture the cursor before placing the state in
ESI; neither emits handwritten instructions. The emitted object has two code
chunks of 172 and 33 bytes and one relative operand at 55, bound to the signed
integer converter. The extractor pins the entire template, chunk boundaries,
external, fixup, five segment attributes and ordered compiler comments.

## Decimal exponent field

The complete 162-byte decimal exponent helper uses the existing 386 runtime
profile, with no external object operands or LE writes. Its sole caller requests
three digits and supplies 39 minus preceding mantissa length as capacity.
Finite binary64 conversion bounds the decimal exponent magnitude conservatively
to 330; inf/NaN bypass this path. Capacity below four causes no writes. Sufficient
capacity produces sign plus three digits and returns four, without writing NUL;
the driver owns termination and must provide valid mantissa scratch capacity.
Default-width and smaller-explicit-width branches retain their original behavior.

A separately sequenced volatile capacity copy preserves the original stack
layout. Empty same-width register identities place cursor, magnitude, requested
width, divisor and digit count without emitting instructions. The sign test
uses the original signed input while the magnitude remains in EDI. For the
traced exponent range negation and all divisions are defined, and output
pointers stay within live scratch or one-past.

## Music fade predicate and 9.5b production profile

The complete 16-byte fade predicate selects the already pinned Watcom 9.5b
profile (`-4r -mf -s -ot -or`) with DOS/4GW. Full C production and qualification
now require `--wcc386-95b`; the recovered tool path and hashes are documented in
[tool recovery](TOOLCHAIN-RECOVERY.md). Existing profiles retain their flags.
The simple opaque-pointer comparison emits the original AND EAX,0xff; 10.5 and
9.01 instead emitted MOVZX and remain unqualified for this leaf.

The new absolute operand at two accepts only the observed complete 27-record
flat-model object, including all segment attributes, group order, one external,
one public and E4 02 16 02 01 fixup. Only four source-timestamp bytes vary. Other
absolute extraction still uses its previously qualified digit-table shape.
Qualification resolves the shared DATA pointer independently through both
accesses in the complete 30-byte cancel writer, verifies its task-removal call,
both original LE records, pointer extent/alignment and zero initial state.
The predicate must select that same object-2 offset and 16-bit target record;
the relocation writes a complete four-byte source operand. Duplicate or partly
overlapping writes fail. The actual task producer stores a complete EAX pointer.

## Music fade cancellation and IRQ-visible pointer

The complete 30-byte cancellation routine uses the pinned 9.5b time profile.
Both predicate and cancellation declare the shared slot as the same volatile
pointer object. Cancellation takes one snapshot, tests and passes it, then
clears the slot after the remover returns. The timer can clear the live slot
in between; the assembly remover compares the saved handle against live nodes
and preserves EBX/ECX/EDX/ESI/EDI on both return paths. The null value stays in
EBX across the call. Empty register identities and a conservative true-branch
EAX clobber preserve scheduling without handwritten instructions.

The 27-record flat module pins two absolute operands at 4 and 23 to the same
external ordinal, and one relative operand at 17 to the task remover. Only the
four timestamp bytes vary. The pointer is identified independently through the
complete 104-byte tick callback: every opcode, all nine DATA relocation tuples
and three calls are checked, including original widths and overlapping writes.
Other state targets use the verifier's existing DATA-base-plus-delta rule;
the saved pointer uses its per-edition stored DATA offset and a 16-bit target
record. The relative call must select the canonical remove_task entry.

## Complete IRQ fade callback module

The full 104-byte callback selects `watcom-9.5b-386`: `-3r -mf -s -ot -or`
with the existing pinned 9.5b compiler and DOS/4GW. The regular 9.5b profile
keeps its original flags. The probe CLI accepts the new profile; no extra
compiler path is needed beyond `--wcc386-95b`.

IRQ-visible fields are volatile and read once into register-constrained local
snapshots in the original order. Unsigned 32-bit addition and decrement preserve
wrapping, and logical shift by seven yields a value that fits the setter's int.
Completion calls the setter, removes the saved task and clears the shared slot.
All register contracts are empty; no machine instructions are written in C.

The compiler emits a 107-byte module with callback public at zero and a named
zero-returning layout companion at 104. That companion makes the compiler emit
the original three alignment bytes after the callback's RET. The extractor pins
the complete object: all 27 records, five segments, eight externals, twelve
FLAT-frame fixups, both public offsets, every callback byte and the companion's
31 C0 C3 body. Only then does it return the entire 104-byte callback. The final
three companion bytes are unplaced and receive no C attribution.

State targets are cross-checked through the complete independent 200-byte fade
producer, including all eleven DATA/CODE relocation tuples, four calls and a
normalized opcode-template hash. The shared task slot is also tied to the
independent cancel writer. Each callback call must select its canonical routine.
The backend setter is the interior entry named by the complete 32-byte public
wrapper tail branch, rather than that wrapper itself. Both branch and canonical
container offset 0x488 must agree. The existing single-public extractors retain their rejection rules.

## Complete music fade starter

The 200-byte starter selects regular `watcom-9.5b` (`-4r -mf -s -ot -or`).
Its register-only contracts emit no handwritten instructions. It snapshots the
volatile task pointer once, retains both adjacent pointer branches, clamps the
target, reads the selected backend, initializes the volatile state, publishes
the created task and activates the queue. Traced direct callers supply durations
100, 500, 1000 or 2000, giving positive divisors 4, 20, 40 or 80. Unsigned
32-bit subtraction and left shift preserve wrapping; the pinned 32-bit signed
interpretation preserves the subsequent signed division.

The extractor validates all 30 compiler records, with two CODE chunks of 151
and 49 bytes, two EXTDEF batches of nine and four names, and ten plus five
FLAT-frame fixups. It checks every byte and operand context before returning
the entire 200-byte routine. Generic extractors remain unchanged.

Qualification checks eleven DATA/CODE LE tuples and four canonical calls in
all four editions. The five state globals resolve through the complete independent
104-byte tick, and the task pointer through the complete cancel writer. The
device uses the complete public setter wrapper. The error uses the complete
20-byte reset writer. The backend getter is tied to the complete 16-byte public
query wrapper and fixed backend interior offset 0x4e4; the reset writer's call
must select interior offset 0x558. These helpers verify exact bytes, declared
fields, LE record widths, bounds and all intersecting fixups.

## Complete music volume wrappers

The 32-byte setter and 16-byte getter use regular `watcom-9.5b` with the pinned
flat 486 flags. Each compiler module has exactly 27 records, one complete CODE
segment, two external declarations, one absolute DATA operand and one relative
conditional tail transfer. Dedicated strict shapes pin all records, bytes,
frames, fixup ordinals and the public at zero before the whole leaf is returned.
The generic extractors retain their existing rejection rules.

The setter clamps signed int to 0..255; when disabled it preserves the clamped
EAX value, otherwise it returns the backend's EAX status. The getter returns
zero when disabled and the backend's EAX otherwise. Each volatile device access
is tied to the opposite complete wrapper, and each tail destination is tied to
the canonical backend interior: 0x488 for setter, 0x4e4 for getter. Qualification
checks the sole DATA LE tuple, its two-byte target record width and every
intersecting write in all four editions.

## Complete music reset module

The 20-byte reset uses `watcom-9.5b-386` and includes its original two compiler
alignment bytes. Empty EDX/EAX register identities preserve the service call,
zero/result setup and volatile error-clear order. The conservative backend
contract permits EAX and EDX clobbers; the wrapper preserves incoming EDX.

The full compiler module contains 23 code bytes with reset public at zero and
a named zero-returning companion at 20. All 27 records, five segments, two
externals, both FLAT fixups, exact public offsets and the companion's 31 C0 C3
body are pinned before extraction returns the complete 20-byte reset. The
companion remains unplaced and unattributed. The error slot resolves through
the complete independent 200-byte fade starter. The service call must select
backend container+0x558. All four spans, sole width-2 DATA LE records and
canonical relative targets qualify separately before full source-only hashes.

## Complete music tail entry modules

Four eight-byte music entry points now use `watcom-9.5b-386`. Each module has
a tail JMP, its three original compiler alignment bytes and a named three-byte
return-zero companion at offset eight. The extractor pins all eleven CODE
bytes, all 27 records, five segments, one external, its FLAT relative fixup and
both public offsets before returning the complete eight-byte entry. Companion
bytes remain unplaced and unattributed. Generic single-public extractors retain
their earlier rejection rules.

Each role must name its canonical symbol, NASM definition and backend source.
Qualification checks the entire public eight-byte tail and the complete selected
backend routine: offsets 0x510, 0x548, 0x518 and 0x52c, sizes 8, 8, 20 and 28.
It checks exact state operands, aligned DATA bounds, field metadata, all DATA LE
record widths and every intersecting write. Operation 03's local call must
select backend offset 0x328. Duplicate field declarations fail. The wrappers
have no LE records. All sixteen public spans and destinations qualify before
fresh source-only whole-image acceptance.

## Explicit forced-frame profile

`watcom-9.5b-386-frame` shares the pinned 9.5b frontend and DOS/4GW and uses
`-3r -mf -s -ot -or -of+`. The actual compiler help identifies `-of+` as always
generating traceable stack frames. The existing profiles retain their flags.
The probe CLI accepts the new profile through the existing `--wcc386` argument;
production builds still use the same `--wcc386-95b` path. Profile tests verify
flag isolation, both tool hashes and missing-tool rejection before any job.

The complete 11-byte shared-word setter uses a packed, byte-aligned prefix and
one volatile unsigned-short field at 0x1a. Compile-time model assertions require
int/pointer width four, short width two, prefix size 28 and outer alignment-test
size 29. This preserves an unaligned word store from DX without requiring an
aligned caller. No named direct caller or CODE LE target was found in the four
pinned images; this does not exclude arbitrary computed calls. The original
writable-record precondition remains. The existing plain-leaf extractor accepts
the entire 25-record, five-segment, relocation-free object and all eleven bytes.

The complete 12-byte no-argument runtime wrapper calls the canonical 106-byte
platform entry. Its strict object form has 25 records, four segments, no _BSS,
DGROUP(2,3,4), FLAT ordinal two, one external, one exact relative FIXUPP and one
public at zero. All code and records are pinned. The five-segment sibling is
explicitly rejected. Qualification checks every edition's complete span,
canonical runtime destination and absence of any intersecting LE write.

## Complete conditional platform caller

The 32-byte conditional caller uses the existing forced-frame profile. Equal
arguments invoke the platform helper once; unequal arguments invoke it for the
second argument, then the first. Both relative operands must identify the same
canonical helper. The complete 41-byte object has 27 records, five segments,
one external, two FLAT fixups and publics at zero and 32. Its nine-byte framed
return-zero companion is pinned in full and remains unplaced/unattributed.
The entire 32-byte routine, including two original alignment bytes, is extracted.
Every edition qualifies both canonical call targets and absence of any LE write.

## Complete runtime error-text lookup

The historical music_device_name.asm label is a runtime error-text lookup.
The new C name reflects its sixteen errno strings and unknown-error fallback;
the assembly filename, label and build-definition aliases remain compatible.
The data source's private table/limit labels and comments now describe errors.
Regular watcom-9.5b compiles the complete 23-byte function. Its full 27-record
module pins both absolute FLAT operands and the sole public at zero.

Both DATA addresses resolve independently from unique, full, unsliced stored
parents. The complete 4,008-byte shared block is hash-checked and forbids every
intersecting LE write. Its known message/fallback offsets define the text.
The complete sixteen-pointer array and preceding limit of 15 occupy the final
68 bytes of the 2,372-byte runtime data parent. All sixteen pointers and unique
DATA-object width-2 LE records must match those text offsets exactly. Joint
pointer/LE changes, wrong order, missing/duplicate/overlapping writes, sliced
parents and invalid DATA bounds fail. All four complete getter spans qualify
before fresh source-only whole-image hashes. Referenced existing C data is not
counted again; this entry contributes only 92 placed instruction bytes.

## Complete interrupt-vector wrapper

The complete 12-byte runtime vector wrapper uses the existing forced-frame
profile and observed four-segment, 25-record call-module shape. Explicit ABI
contracts pass full-width EAX, EBX and ECX values and permit EAX/ECX changes.
The underlying service consumes AL, EBX and the low selector word; it restores
EDX and DS and may change CL. The C call emits no argument-shuffling code.

The canonical destination is the complete 45-byte service at LE entry+0x283 in
runtime_entry.asm. Qualification pins every service byte and its two object-2,
width-2 mode-field LE records at relative offsets five and fourteen. Both operands
must select RUNTIME_GLOBALS stack base+34. CODE bounds, stored/virtual DATA bounds
and all intersecting/duplicate writes are checked. The wrapper itself has no LE
records. All four complete spans and relative targets qualify before fresh
source-only hashes; the DOS service remains assembly and earns no C credit.

## Packed note-record field addend

The complete 28-byte music_operation_33940 setter uses the existing
watcom-9.5b-386-frame profile. Its packed record is 18 bytes, with a volatile
DWORD at +6; compile-time guards pin 32-bit unsigned, long and pointer widths,
record size and byte alignment. Byte arithmetic starts at the whole declared
32-record array, so valid indices stay within its 576-byte representation.
An empty EAX identity preserves the compiler's observed LEA/add scheduling.
The configured MIDI program-change caller masks its channel to 0..15 before
passing it through EDX. The value is copied as 32 bits without dereferencing it.

Only this observed absolute operand at +18 admits symbol_addend=6. The actual
27-record/five-segment OMF module must encode six, one canonical external and
one FLAT FIXUPP; all other bytes and record order are pinned. Extraction clears
the operand. Binding receives the physical field target, already base+6, and
does not add six again. Qualification reports both symbol base and addend.
Other addend values, types and operand forms remain rejected.

The independent 216-byte music_operation_316d0 initializer validates all bytes,
eight LE sites/objects/targets/record widths and three direct calls. The complete
32-by-18 array must lie in bounded BSS, followed by its two known neighbor
fields, with no intersecting loader writes. Complete CODE bounds, unique
initializer edition metadata and pinned original identities are required. The
setter's single width-four object-two LE record must select initializer base+6
in each edition. The initializer remains assembly and earns no C attribution.

## Complete voice address arithmetic leaf

The 28-byte voice_support_35a80 function uses the existing forced-frame profile.
It preserves bits 18..31 and shifts the masked low 18-bit value right once.
The signed intermediate is in 0..0x3ffff, so its shift is defined for every
32-bit input. An empty EAX identity fixes register allocation without emitting
instructions. Both signed and unsigned long widths are checked at compile time.

Only the canonical public selects its observed 25-record/five-segment extractor.
It pins all 37 emitted bytes, two public offsets (0 and 28), groups, attributes,
empty storage segments and absence of every external/fixup before returning the
complete first 28 bytes. Only the four original routine placements are credited;
the 9-byte generated companion is never placed or attributed. Other publics and
the writable-data extractor do not accept this module. All four original spans
and absence of intersecting LE writes are qualified before source-only hashes.

## Complete radix-digit helper

The 80-byte runtime_platform_37530 helper maps byte digits and case-folded letters
to 0..35 and returns the original sentinel 37 for other bytes. It calls the
separately restored 14-byte ASCII lowercase routine, preserving EDX. The source
follows the historical radix_value structure in Open Watcom strtol.c. Its
copyright/license notice, complete license text, pinned source reference and
adaptation record are retained in [LICENSES](../LICENSES/README.md).

The canonical public and lowercase binding select one exact 23-record/five-
segment Watcom 9.01 module. Its only TARGET-frame relative call is at byte 25,
with a zero compiler addend. All 80 instruction bytes, public offset/type,
segment/group declarations, comments, LEDATA context and absence of additional
work are pinned before binding. Generic relative forms are unchanged. Reference
qualification checks the complete original span, direct destination and absence
of every intersecting LE write in each edition before fresh source-only hashes.

## Complete string-to-integer parser

The 302-byte runtime_platform_373f0 parser follows the historical _stol structure
with Lot7P's original incomplete previous-value overflow check. Arithmetic stays
unsigned and wraps at 32 bits. The newer source's threshold-table check is
omitted because it is absent from the original machine code. Whitespace uses
the byte-wrapped character+1 index, including the 0xff-to-zero case. Signed-mode
limits, errno 13/14, base handling, signs, prefix lookahead and end-pointer writes
retain the original ordering. Input text must remain readable and terminated
through the call; an optional end pointer names a valid char* output slot.
Historical attribution and license scope are recorded in [LICENSES](../LICENSES/README.md).

The existing Watcom 9.01 profile emits an exact 25-record module with two LEDATA
fragments at 0/174 of sizes 174/128, and the sole PUBDEF between those fragments.
The first context has the character-table absolute operand at 34 and relative
calls at 114/170; the second has the repeated errno call at local 69/absolute 243.
The whole module, external ordinals, public, split, TARGET frames and zero
addends are pinned. Qualification resolves STATE_14A0 through the existing
independent full character-table/data anchor. Its one LE tuple must be object 2,
width 2 at source 34; all three calls must select canonical errno/radix entries.
The prior generic binding forms remain unchanged. Full original spans, every
intersecting LE write and fresh source-only image hashes must pass.

## Shared signed and unsigned integer wrappers

The complete 18-byte runtime_platform_3751e span contains both conversion
wrappers. Their public entries are at offsets 0 and 10; the signed entry jumps
back to the shared call at offset 3, then both use the same POP ECX/RET. The
three-argument wrappers preserve incoming ECX while forwarding EAX/EDX/EBX and
selecting mode zero or one in ECX. The restored parser may modify all four
argument registers. Width checks and the pinned signed conversion model retain
the original EAX result bits. Historical source attribution/license coverage
includes the new source file.

A canonical-primary-public extractor pins the complete 23-record/five-segment
module, both public names/offsets/types, all 18 bytes and the sole TARGET-frame
relative fixup at 4. Generic single-public relative forms remain unchanged; a
second public is accepted only within this exact wrapper module. Full reference
qualification checks the canonical parser destination and absence of all
intersecting LE writes in all four images. Attribution counts the complete
18-byte union once per image, including the shared call/return only once.

## File-length and patch-seek wrappers

Both wrappers use the same unsigned 32-bit seek declaration as the existing
stream callers: unsigned long seek(int,unsigned long,int), with EAX/EDX/EBX
arguments and changes allowed in those registers. ECX is preserved by the
primitive. Patch seek converts its displacement to unsigned bits, interprets
the result through the pinned signed model and maps a negative result to 16.
File length returns -1 on the first failed seek; otherwise it seeks to the end,
always attempts restoration and returns the saved end result, ignoring restore
status. Signed/unsigned conversions and scalar widths are pinned explicitly.

The complete 28-byte patch wrapper is extracted only after all 27 records and 37
emitted bytes are pinned. Its nine-byte companion at 28 is unplaced. Its single
FLAT-frame call operand is 4. The full 61-byte file-length module pins all 23
records and three TARGET-frame operands at 15/36/49 to the same canonical seek
service. Both public identities, complete instruction streams, zero addends,
segment/group declarations and all record contexts are checked. Full reference
spans, direct targets and absence of intersecting LE writes qualify in all four
images before fresh source-only hashes. The seek primitive remains assembly.

## Patch-file open and close

The complete 44-byte open and 28-byte close wrappers publish a volatile unsigned
16-bit error field. Open returns its initialized handle on success or the
negated signed-short error after promotion to 32-bit int. Close maps a nonzero
low status word to 16 and otherwise preserves the complete result bit pattern.
Compile-time width and signed-representation guards pin these conversions.

Both exact 27-record/five-segment modules require their canonical public,
service/error externals, zero addends and full FLAT call/store fixups. The
complete independent 36-byte DOS service block pins close at offset 0 and open
at 15, both mapper calls and its publisher LE field. The complete 232-byte patch
header validator pins three fields, ten calls and every opcode. Its error word
must also equal the independent note-record initializer base+618 in bounded,
aligned BSS with no loader writes. Source LE record width 4 remains distinct
from the two-byte memory store. These checks alone earn no C attribution. The DOS service stays assembly;
the validator is separately qualified as C below.

## Complete patch-header validator

The complete 232-byte validator preserves all cleanup paths and the otherwise
unreachable -1 check. Unsigned negation preserves low error bits even for
INT_MIN. Its actual caller provides 192 stack bytes. Signature comparison reads
eight bytes; the version comparator reads only one 32-bit word against 110/NUL, so the
input version field needs no terminator. Foreign read results remain concrete
machine values without introducing an uninitialized C object read.

Two empty register identities fix computation/store and argument ordering,
emitting no instructions. The whole 29-record, 241-byte module is pinned before
extracting 232 bytes; the nine-byte companion is unplaced. LEDATA contexts
145/96, thirteen fixups and both public boundaries are exact. The independent
full shared-data/error-table anchor fixes signature/version at fallback+17/+29,
including their complete 12/4-byte contents. The immutable 204-byte runtime
string block with no LE writes fixes the prefix comparator at entry+31. Existing
BSS/service anchors and unique bounded callee entries fix every other target.
All ten direct calls and three LE tuples must qualify in all four images.

## Complete voice-state initializer

The 92-byte initializer clears eleven callback-region DWORDs, the separate IO
state DWORD, then interrupt depth, preserving the original volatile store order.
An empty EDX identity emits no instructions. Pin the complete 27-record object,
including all thirteen FLAT fixups, array addends 0..40, publics 0/92 and the
nine-byte unplaced companion before extracting the original span. The binding
schema accepts only the canonical thirteen declarations with explicit integer
addends and binds each physical target once. The complete independent
runtime_voice_music_fpu_data block (1336 or 1324 bytes) anchors the callback
region at +88 and depth at +84; full hashes, exact unsliced DATA placement,
bounds, alignment and absence of intersecting loader writes are required.
The independent note initializer anchors the four-byte IO state at base+640
inside aligned BSS. All thirteen original LE tuples must qualify in all editions.

## Complete callback-slot wrappers

The three 32-byte voice_support_356c8/356e8/35708 wrappers pass the original
callback bits to the alternate interrupt-guarded setter, returning zero on
success or eight for any nonzero result. Their compatible eleven-word array
declaration selects indices 10/9/0. Exact 27-record, 41-byte modules retain
canonical addends 40/36/0, one absolute field and one relative call, publics at
0/32 and nine-byte unplaced companions. Reuse the independent complete DATA
anchor for each slot. Independently qualify the full 40-byte alternate setter
and its unique unsliced manifest placement, not just an identical body at the
primary setter entry. Every original wrapper call and LE tuple must match in
all four images. The setter remains assembly and earns no C attribution.

## Complete paired callback installers and selector

The three 56-byte pair installers try callback indices 1/2, 3/4 and 5/6 through
the primary setter. They try the second slot only after failure and return eight
only when both attempts fail. The 68-byte selector uses indices 7/8 through the
alternate setter for types 1/2, returning thirteen for other types. Pin each
complete 27-record object (65/77 CODE bytes), both absolute fields and calls,
array addends 4..32, both public boundaries and nine-byte unplaced companion.
The pair source uses explicit cleanup flow and an empty EDX identity; its
conservative EAX/EDX clobber contract preserves the original reload even though
the actual primary setter preserves EDX. All declarations of each helper agree.
Qualify both complete setter bodies and their distinct named entries against
unique unsliced manifest placements. Reuse the independent full DATA anchor
for slot identity. All sixteen original complete spans, calls and LE tuples
must pass, followed by the fresh five-image isolated build and instruction audit.

## 486 target with a forced frame and complete startup callback

The additional watcom-9.5b-frame profile uses the same pinned frontend/DOS4GW
with -4r -mf -s -ot -or -of+. The seven previous profiles retain their flags.
The 386-target startup probe used MOVZX and emitted 88 entry/alignment bytes;
the 486 target recovers the original XOR/byte-load and AND sequences, giving
all 92 original bytes. Validate its complete 30-record,105-byte CODE module:
two EXTDEF records split 7/1, LEDATA contexts70/35, eight fixups and publics0/96.
Four alignment and nine companion bytes are unplaced and earn no attribution.

The wrapper treats configure results as unsigned bytes in AL, masks upper bits
before returning errors, passes the exact CODE callback to the accepted installer,
and clears its volatile state only on success. Full initialized DATA and note
initializer/BSS anchors fix all four globals; complete36/40/300/56-byte CODE
hashes and unique unsliced canonical placements fix the callback and callees.
All five LE tuples and three calls must match in all four editions, followed
by fresh eight-profile qualification, isolated whole-image builds and audit.

## Complete DMA channel validator

The complete 56-byte validator rejects signed channels outside 0..7 before
indexing the eight 32-byte descriptors. Unavailable channels return -1 with
error 2; out-of-range channels use error 1; success returns zero and clears
error. The error store occurs on every path. The read-only descriptor definition
is compatible with its existing C producer. Pin the full 27-record, 59-byte
module, both FLAT fixups, publics at 0/56 and three unplaced companion bytes.

The full independently qualified 256-byte CODE table and its unique unsliced
placement establish the channel source. The full 2372-byte DATA parent and its
canonical placement establish the aligned zero-initialized error slot at +120.
No loader write may intersect either target. CODE-table and DATA-error operands
retain different target objects and record widths in all four editions.
The historical Apogee counterpart supplies source context. Its notices and
GPL-2.0-or-later terms are preserved; see LICENSES/README.md. The upstream GPL
text is copied verbatim, with its original Git blob identity recorded. Only
that license's trailing-space check is disabled to preserve its text.

## Complete DMA error-message switch

The 76-byte switch span includes a 16-byte compiler-generated jump table before
the public function entry at +16. Its C handles explicit errors 0,1,2, unknown
values, and -1 by recursively looking up volatile cached state. The accepted
validator's tracked writes publish only 0,1,2. Preserve this recursion and the
compiler's duplicate dispatch, rather than replacing the table with instruction
bytes in a C initializer. The input and pointer result use EAX.

Pin the full 27-record object: 79 CODE bytes, both publics at 16/76, all five
external symbols and eleven fixups. Six internal relocations select CODE: four
table targets at +30,+49,+55,+61 and dispatch operands at +26/+45 selecting the
table start. Five external relocations select the separate DATA error slot
and four strings, all retaining their two-byte LE record target widths.
The three-byte companion remains unplaced. Full DATA/table parents, unique
unsliced placements, original texts and complete whole-image identities anchor
the targets independently. Every intersecting loader write must match exactly.

The fragment binds its internal CODE references from CODE_BASE, keeping the
interior function entry distinct from the span start. Its external declarations
and internal layout are a closed observed form. Compiler-generated table bytes
are data despite living in CODE: data_ranges [[0,16]] marks them explicitly.
Attribution applies those ranges through each placement's source offset,
counts overlap once, and rejects unordered, overlapping or out-of-bounds ranges.
The complete span contributes 60 instruction bytes and 16 data bytes per game.
Fresh all-profile qualification, isolated complete builds, listing audit and
source/object snapshot proof are required before publishing coverage changes.

## Complete music runtime error-message switch

The complete 277-byte switch has a nineteen-entry, 76-byte compiler-generated
jump table before its function entry. Signed input -1 selects the voice-limit
message; 0 selects success, 1..17 select the remaining explicit errors, and every
other input selects the fallback. This switch does not recurse through cached
state. Pin the full 36-record forced-frame object, four EXTDEF/LEDATA/FIXUPP
contexts, publics at 76/280 and all forty fixups. Three alignment bytes and a
nine-byte companion are unplaced. Each game gains 201 C instruction bytes and
76 C data bytes; data_ranges [[0,76]] keeps the table out of instruction totals.

Twenty internal fixups select CODE: nineteen distinct table destinations and
the dispatch operand. Twenty external operands select the exact message arrays
within the independently pinned complete 4008-byte shared DATA parent. Preserve
the canonical unsliced placement, original zero-terminated texts, stored DATA
bounds and two-byte LE target records. Full routine comparison and intersecting
loader-write checks remain mandatory in all four images.

Retail LAART000.DAT has forty logical relocation roles encoded by forty-one
physical LE records. The dword operand at span+143 starts at page offset 4095,
so its primary and continuation are page48/source4095 and page49/source-1,
with identical DATA target/offset/record width. The canonical projection check
requires exactly both adjacent-page entries for a crossing dword, exactly one
entry otherwise, and rejects missing, duplicate, mismatched or wrong-page
projections. It rejects even a relocated page/source pair that computes the
same address. This switch opts into the check explicitly; existing strict
uniqueness checks for other accepted forms remain unchanged. Qualification
reports forty logical roles separately from physical counts 41/40/40/40.

## Complete errno address and failure helpers

The six-byte errno getter returns the writable int slot in EAX, with one exact
absolute operand at +1 targeting DATA through a four-byte LE record. Pin its
complete Watcom 10.5 object, including the external symbol, public and FIXUPP.
The separate seventeen-byte Watcom 9.01 helper calls that exact getter, stores
runtime errno 9 (EINVAL in the recovered Watcom header), and returns -1. Its
single relative operand is at +1 and its complete span has no loader writes.
The getter changes only EAX, matching the explicit caller contract and the
existing int-pointer declarations used by other restored runtime functions.

The global's independent anchor is the complete 721-byte runtime_entry at the
LE entry, with its edition-specific full hash and unique unsliced placement.
Its BSS-zeroing constructor at +494 loads BSS_END and BSS_START through exact
DATA relocation records of widths four and two respectively. Errno is the
aligned word at BSS_END-39192 in all four layouts, inside cleared BSS and outside
stored DATA. Require the complete constructor, both loader tuples, DATA/BSS
extents and no loader write intersecting that word. A neighboring zero BSS
slot must fail even if the getter's declared target and relocation agree.

Pin both complete OMF modules, including the 9.01 long segment-index encoding;
reject changed module records, publics, declarations, frames and addends. Fresh
all-profile qualification, isolated whole-image builds, listing audit and
source/object snapshots remain required before publishing the 23 instruction
bytes per game. Neither helper contains inline assembly.

## Complete environment value lookup

The complete 81-byte lookup caches the environment vector, rejects NULL vector
or name pointers, computes the name length, and tests each entry with the exact
case-insensitive prefix comparator before checking its '=' byte. A successful
prefix comparison proves the checked index lies within the entry. The result
points directly after '=' and supports an empty value. Pointer slots use a
packed four-byte record; the model asserts both its stride and byte alignment.

The accepted Watcom 9.01-386 source uses a bottom-tested control flow, preserving
the saved name at EBP-4, EDI cursor, ESI length, ECX entry and LEAVE epilogue.
Pin all 23 object records and its complete 81 CODE bytes. The DATA pointer at +11
retains a two-byte LE target record. Calls at +24/+40 select the length entry
and full prefix comparator with their exact physical clobbers.

Independently anchor the vector at +32 within the complete 1336/1324-byte
runtime_voice_music_fpu_data block, including its original zero slot and stored
DATA bounds. Anchor strlen through the full 204-byte runtime_strings block and
its exact 25-byte entry at +124. Anchor the full 66-byte comparator and its C
symbol/size contract. Require unique unsliced placements and full hashes; reject
all loader writes intersecting either CODE anchor or the DATA slot. The caller
must still match its complete bytes, one DATA tuple and both resolved calls in
every edition. Wrong neighboring slots or interior entries must fail.

## Complete heap-tail size lookup

The 38-byte C routine reads the last free block's size only when the region
list is nonempty, then compares its unsigned 32-bit endpoint plus eight against
the program break. An empty free list points back to a live zero-sized sentinel.
The original HEAP_LAST_REGION label identifies the sentinel's previous link;
the C declaration names it last_free_block. Preserve EDX and return in EAX.

Accept only the canonical three absolute operands at +3/+11/+24 and the exact
23-record Watcom 9.01-386 object. Independently hash the complete 976-byte
engine_data, 864-byte runtime_initialized_state and 2044-byte sound_driver_data
parents in every edition, including unique unsliced placements and stored DATA
bounds. The head is engine_data end minus 16, the previous-link slot is
runtime_initialized_state plus 24, and the program break is sound_driver_data
plus 1988. Validate all 32 sentinel/cursor bytes and the exact three DATA loader
records at +0/+24/+28. Reject overlapping writes to the head/break and missing,
duplicate or changed sentinel records. Selecting the adjacent next link must
fail even though it initially contains the same pointer and target record.

## Native floating-input wrapper

The complete 14-byte scanner wrapper passes a NULL end-pointer to the native
parser, then stores and pops its ST0 result into the caller's eight-byte slot.
The parser preserves EBX/ECX/ESI/EDI/EBP and returns through the x87 stack.
Use the established Watcom 9.5b-386 profile. The 9.01 soft-float profile rejects
that return contract with E1121; its partial object does not qualify.

Pin all 28 OMF records, permitting only the existing source-timestamp variance.
The sole call operand at +6 must select offset +589 in the complete 1021-byte
runtime_float_3af65 parent. Require its unique unsliced CODE placement, full
per-edition hash, exact entry prologue and all four canonical DATA relocation
records, including every intersecting write. Reject entry shifts, added writes
and duplicate/missing records. The object also declares unused floating-point
support externals; they have no fixups and cannot add instructions or bindings.

## Registered stream reopen and compiler diagnostics

The complete 71-byte reopen routine searches the registered list, reports
EBADF for an unknown slot, conditionally closes a live slot, masks flags to
0x4000, and opens that same slot with sharing mode zero. The close helper
preserves the live path, mode and slot registers. Packed stream/global headers
are shared with their existing C producers and consumers.

Pin all 23 OMF records and the exact root operand at +7 plus calls at
+16/+48/+64. Reuse the independent initialized-data/BSS stream-root resolver
and canonical qualified C entries for errno, internal close and handle open.
Changing a root, callee, relocation role or declaration must fail.

Before extracting an object, require successful batch status and nonempty
compiler diagnostics without error/fatal diagnostics or nonzero error totals.
The captured 9.01 E1121 job was already marked FAILED and rejected; its partial
object and earlier zero-error summary are not successful compilation evidence.
Regression tests additionally simulate OK status with that late error and
assert that neither extraction nor accepted evidence runs. Do not describe
the synthetic status as an observed compiler success.

## Standard-stream startup initializer

The complete 61-byte initializer links the five initially active packed stream
records and stops at zero flags in slot 5 of the 20-record array. Startup clears
BSS and earlier callbacks leave these records unchanged. Each eight-byte node
allocation must succeed for valid original startup; the allocator can return
zero and the original has no recovery branch. Preserve that stated contract.

Use the existing packed stream/global headers and the allocator's physical
EAX-only clobber. Pin all 23 OMF records and six binding roles: array +3,
allocator call +15, list root +24/+34, and stderr flags +46/+53. The array and
flag relocations retain two-byte target records; the BSS root uses four-byte
records. Resolve stderr as array base +2*26+13, byte 1 of the third flags dword,
through the independently verified 20-record array and end marker. Reject a
neighboring slot/byte, changed relocation roles or noncanonical allocator.

When recording startup callback evidence, distinguish its 95 stored bytes from
the final pointer byte supplied by the LE zero-filled page tail. The complete
48-byte initializer table lies within the stored portion; do not claim the
entire 96-byte callback source is an unsliced stored placement.


## Shared stream-close helper and retained entries

Keep the two original entry thunks as nine assembly bytes. Their EAX arguments
0 and 5 converge on the genuine helper prologue at +9. Qualify the entire
61-byte C helper and compare the complete 70-byte original context; credit
only 61 C bytes. Require unique unsliced contiguous entry/helper placements,
exact thunk bytes, original bounds and no loader writes into the thunks.

Pin the 23-record Watcom 9.01-386 object, array/root fields +7/+16 and public
close call +44. Reuse the independently anchored standard-array/root and close
resolvers. Full-context DATA fields +16/+25 retain widths 2/4 and call +53.
Cache next before close unlinks/frees the current node; use unsigned address
comparison and preserve the original callee physical register contract.

Regeneration must verify the complete 70-byte assembly composition while
recording standalone entries/body provenance, adjusting CODE_BASE by +9 and
the relative close target by -9. Deduplicate only identical provenance at the
same placement. Compare canonical regenerated invocations and placements and
build all five hashes from that manifest in an isolated source-only tree.
Count placed invocations separately from unused manifest records.


## Floating-format callback initializer

Qualify the complete 21-byte initializer as two pointer assignments and RET.
Pin its 23 OMF records and four absolute fields +2/+6/+12/+16, with LE roles
DATA/width2, CODE/width4, DATA/width2, CODE/width4. Independently anchor the
complete initialized DATA parent and adjacent pointer slots +24/+28, plus the
complete 215-byte output formatter and 14-byte input scanner. Require unique
unsliced placements, stored-object bounds, full hashes, exact slot loader
records and no intersecting writes in either handler. Validate caller records
by physical page and signed source offset, rejecting a displaced-page alias
even when its flattened address is unchanged. The scanner C declaration must
agree with its existing definition. The output declaration is address-only;
do not infer its call ABI or credit the assembly formatter body to this C leaf.


## Exit callback registration

Qualify the entire 50-byte registrar and all six absolute operands. Pin the
23-record Watcom 9.01-386 module. Independently compare the full 44-byte exit
dispatcher, 864-byte initialized DATA parent and 721-byte startup constructor.
Require the stored dispatcher at parent+32, zeroed aligned BSS count followed
by 32 four-byte callback slots, and canonical physical records in all contexts.
The signed count is valid only under its traced 0..32 state invariant: startup
zeroes it, registration increments below capacity, and dispatch sets32 before
callbacks. Registration always installs dispatch even when capacity is full.
Validate the exact seven direct relocated references into count/table; describe
this as a direct-target check rather than proof against arbitrary pointers.
Reject shifted/sliced anchors, changed roles, missing/duplicate/wrong-page
records, intersecting writes and unexpected direct aliases. Keep the callback
function-pointer size asserted and compare the freshly compiled tracked source.


## Reverse exit callback dispatch

Qualify the complete 44-byte dispatcher, its 23 OMF records and three DATA/width4
operands at +4/+12/+32. Preserve count 0..32, set global count 32 before callbacks,
and call the valid registered prefix in reverse order. Character traversal uses
the representation of &whole_array, yielding aligned element offsets 0..124.
Keep the callback function-pointer type compatible with registration. Register-
only identities may retain EAX target and EBX index without handwritten code;
capture the target before the index decrement. Accept only the actual compiled
order, without extraction-time instruction rewriting.

For dispatcher-only qualification, the shared state anchor must compare the
entire 50-byte registrar and all six canonical physical records. Placement and
relocated aliases alone do not prove its increment/limit state transition.
Reject an INC-to-DEC mutation and wrong-page registrar records even with oracle
identity stubbed. Retain the complete startup/DATA/registrar context gates.


## Generic linked-list insertion

Qualify the entire 40-byte helper, including its 38-byte body and two original
compiler alignment bytes. Pin all 25 OMF records, CODE size 41 and companion
public at 40; exclude its single RET from placement and C attribution. Reject
companion/public mutations, added externals/fixups and noncanonical padding.
Only the four source-timestamp bytes vary.

The packed pointer-slot model must match caller storage and valid field bounds.
Preserve null-next store, old-tail read, previous store, chosen next/head store
and tail store, without restrict. The fourteen audio calls use EAX record,
EDX tail slot, EBX head slot, ECX previous+4 and pushed next+0. Preserve ESI and
Task sorting adds three calls, also reversing offsets/endpoints for prepend.
Preserve RET 4 cleanup. Register-only address/offset identities emit no handwritten code.
Compare all four complete helpers and twenty-four full caller contexts, including
68 direct calls to entry+0 and no intersecting loader writes.


## Native 9.01 binary64 helper

`watcom-9.01-386-native` uses `-3r -ms -fpi -s -or` with the existing pinned
9.01 frontend/code-generator pair. The software-FPU profiles retain `-fpc`.
The binary64 exponent helper has stack arguments, callee cleanup of 12 bytes,
a native ST0 result and preserved GPRs. Require its exact 23-record OMF form:
one full 79-byte CODE public at zero, two unused support EXTDEFs and no fixups.
No external code is linked. Any altered or additional records fail.

The typed union relies on the qualified little-endian binary64 target. Preserve
its asserted widths, nonnegative exponent shift, word masks and store order.
The decimal formatter excludes zero and unordered comparisons before calling;
this is a private bit-field split, not a general subnormal-normalizing frexp.
Compare all four full spans and caller contexts, reject every intersecting LE
write, and retain native x87 return/stack behavior. Fresh source-only five-image
hash acceptance is required before attribution.


## Native exponential and power stack wrappers

The two complete wrappers use the established `watcom-9.5b-386` profile.
Require exact 28-record OMF modules, zero public offsets, complete 12/16-byte
CODE spans and canonical FLAT-frame rel32 calls at operand offsets 5/9.
Permit only the recorded target declarations and unused support externals;
all additional linker work fails. Only four source-timestamp bytes vary.

Keep the power argument order: load stack+12 (exponent), then stack+4 (base),
leaving base ST0 and exponent ST1. Native calls leave one ST0 result; RET 8/16
removes arguments. The C declarations conservatively permit all six GP
clobbers and rely on EBP preservation. Compare every full wrapper, canonical
callee and intersecting LE record, then require five fresh source-only hashes.


## Combined specifier and flag parsers

Compile the 250-byte specifier parser and 70-byte flag scanner together under
the existing Watcom 9.01 profile. Strictly pin their full 23-record, 320-byte
module, LEDATA offsets 0/171, public offsets 0/250 and no externals/fixups.
Extract only the two complete compiler-bounded procedures. The compiler's
resolved call operand at 16 reaches 250; the scanner's short JNE at 311 reaches
RET 249 after the preceding function's POPs. No synthetic anchor is needed.

Both reference qualifications must independently check the entire module,
complete canonical layouts, unsliced adjacent placements, edition call/shared-
return declarations and all overlapping LE writes. Keep source/header/ABI
declarations identical for both registrations, ordered flag-byte operations
and no restrict. Count the shared RET once under its preceding procedure.
Require two fresh matching compiler modules and all five source-only hashes.


## Compiler-generated stack checks for pointer helpers

`watcom-9.5b-386-stack` uses `-3r -mf -ot -or` and the existing pinned
9.5b/DOS4GW tools. Other profiles retain `-s`. Require exact 37/46-byte
helpers and all 27 OMF records, compiler PUSH 8/12 plus __CHK, and canonical
FLAT rel32 operands 6/16 or 6/31. Bind compiler external __CHK only to the
complete stack_probe entry, then the declared allocation/release routine.
No manual prefix, custom stack effect or unobserved linker work is accepted.

Preserve pointer output/failure semantics and release-before-clear order.
The allocation size uses the existing unsigned-long declaration. Void** slots
must be live pointer objects, aligned and outside released allocations.
The initialized audio slot is the typed void* field at sound_driver_data+0x20;
its complete 2044-byte storage must remain exact. The other slot is assembly
BSS. Register-only EBX identities emit no instructions; a conservative EAX
clobber at the successful-call boundary prevents early argument copying.
Require all editions' full spans, call targets/caller state, no overlapping
LE writes, fresh typed-data compilation and all five source-only hashes.


## Native far-pointer vector getter and MIDI lengths

The 12-byte getter wrapper uses `watcom-9.5b-386-frame`. Its asserted six-byte
__far pointer return uses EAX offset/low DX selector. Preserve raw registers,
including unspecified upper EDX; the caller stores only DX and EAX. No pointer
arithmetic, construction or dereference is needed. Pin all 27 OMF records,
canonical public/native getter, and sole FLAT rel32 operand at 4. Added linker
work and any other record/byte changes fail; only source timestamps vary.

The MIDI table is 16 readonly four-byte unsigned-long counts in CODE under
Watcom 10.5, with no externals/fixups. Trace zero-extended status/running-status
provenance and nibble bounds; pin the full 64 bytes and each edition's table-
base CODE reference. Attribute its 256 placed bytes as C data, separate from
the wrapper's 48 instruction bytes. Require fresh five-image source-only
hashes and a listing audit before updating coverage.

## Music operation-04 native dispatch

Keep the entire 108-byte module: eight relocated table entries, public +32,
76 instruction/alignment bytes and no handwritten instructions. The qualified
9.5b-386 object contains 111 bytes, with an unplaced companion public at +108.
Pin all 27 records, four externals and fourteen internal/external fixup roles.
Count the 32-byte compiler table as C data and exclude the companion.

Model the native stop boundary as EDX input/return, forwarding its observable
result with the byte-buffer pointer to the backend. A distinct native symbol
avoids conflicting with the existing void stop declaration. Do not assume
EDX preservation or discard the second backend argument. Anchor both calls at
backend +0x558/+0x5b0 through the entire 2,365-byte parent and all 94 physical
LE records. Resolve device/error through independent anchors, and require all
twelve canonical public CODE/width4 and DATA/width2 relocation records.
Reject sliced/duplicate/displaced placements and wrong-page aliases even if
their flattened address is unchanged. Fresh five-image acceptance is required.

## Music-device selector

Qualify the whole 108-byte selector: 32 compiler table bytes and 76 instruction/
alignment bytes. Pin the complete 111-byte 9.5b-386 object, its 27 records,
six externals, seventeen fixup roles and publics +32/+108. Exclude the unplaced
three-byte companion. Preserve both full-width inputs and EBX save/restore.

Use the eleven-slot, size-asserted 44-byte callback-address model only by
address in C. Independently bracket its aligned BSS extent with FADE_STEP+4
and FADE_TICKS_REMAINING-44, beyond stored DATA and within the DATA object.
Check all three complete native installer placements, hashes and canonical
physical LE records. Keep public CODE/width4, configuration DATA/width4 and
device/error DATA/width2 roles distinct. Record declarations and unconverted
installer contexts earn no additional C attribution. Require all five fresh
source-only output hashes before updating coverage.
