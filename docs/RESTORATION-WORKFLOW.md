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
--wcc386-95b <watcom-9.5b/binw/wcc386.exe> --dosbox <dosbox.exe>` in addition to the existing output and NASM arguments.
`tools/build_c.py` pins tool hashes and flags and rejects unsupported OMF binding.
`tools/qualify_c.py <references> <fresh-scratch> --wcc386 <compiler> --wcc386-95b <legacy-compiler> --dosbox <emulator>`
separately compares complete C routines/constants and LE tuples against the pinned originals.
Set `LOT7P_TEST_WCC386`, `LOT7P_TEST_WCC386_95B`, and `LOT7P_TEST_DOSBOX` to enable the additional isolated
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

Freeze tracked inputs during builds. Save long diagnostics, source snapshots/hashes, tool identities, commands, and first mismatches in ignored scratch. Update `README.md` and `docs/RECONSTRUCTION.md` from current measured evidence. The integrator stages only the intended files, checks that the commit tree equals the verified source tree, and creates an unsigned commit. Use a normal fast-forward push; with a connector, require `force=false` and the freshly inspected expected head. Do not use force pushes or force-with-lease. Stop and reconcile unexpected remote advancement or a non-fast-forward rejection. Verify the remote SHA and signature status afterward. Hand an active restoration push's exact SHA to a bounded CI monitor; absence of workflows does not prove CI success. A configuration-only change does not start restoration or a CI watch by itself.

The isolated prefix integration test requires `LOT7P_TEST_NASM` (or NASM on PATH). It builds all four MZ-plus-LE prefixes from a minimal copied source tree containing neither the archive nor the parser/verifier. Fragment SHA-256 checks do not qualify complete game images.

The shared DOS stub and full MZ-plus-LE prefixes also build without references. The isolated integration test now builds all four prefixes. Prefixes still exclude the object payloads and do not qualify whole-game hashes.

## Qualified compiler profiles

The default `watcom-10.5` profile retains `-3r -mf -s -os` and checks the
compiler and W32RUN hashes. The `watcom-9.5b` profile uses `-4r -mf -s -ot -or`
and checks the compiler and DOS/4GW hashes instead. Both use the pinned emulator.
Each registry entry selects its profile; all required profiles validate before any
compilation. Each profile stages only its verified compiler/runtime bytes in a
fresh private tool root, checking the copied buffers again before mounting them.
DOS filename aliases or later changes to the input tools cannot select a different
executable. No profile shares mutable flags or runtime metadata with another.

For a legacy-profile probe, use the regular probe CLI with
`--profile watcom-9.5b --wcc386 <watcom-9.5b/binw/wcc386.exe>`; no second compiler
is needed for that single-entry probe. Full C production and qualification use
both `--wcc386 <10.5-compiler>` and `--wcc386-95b <9.5b-compiler>`.

The 9.5b compiler SHA-256 is
`5e6a7b26b2016eb979ead2d6874100aed9da1ddee1047a7a104824f8afbd19dc`;
its DOS/4GW runtime is
`580f164bd05b438262267a7e03984529b56e3096ee158d5d2b0e6f159520d4c3`.
Place these as `binw/wcc386.exe` and `binw/dos4gw.exe` under the supplied legacy
tool root. W32RUN is neither required nor validated for this profile.

The input media is the preservation archive
[Sybase - Watcom C++ 9.5b.zip](https://archive.org/download/watcom-c-cpp-compilers-collection/watcom-9.5/discmaster/Sybase%20-%20Watcom%20C++%209.5b.zip),
SHA-256 `7844d74f6f6f3ce95c7a0c92f7393c5d8fa200ecf26e5069ba7e93051e21672f`.
It contains base packs plus A/B patches. Original WPACK unpacks `WCC386.DOS`,
`DOS4GW.WPK`, and `BPATCH.WPK`; BPATCH applies the available A/B compiler/runtime
patches in their original order. Check the resulting file hashes above, rather
than trusting the ZIP label. See the [preservation project](https://github.com/second-impressions/watcom-compilers)
for media checksums and original-driver extraction details. No compiler media
or extracted binaries are tracked in this repository.
