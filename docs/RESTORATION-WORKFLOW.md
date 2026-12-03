# Restoration workflow

The standalone assembly stage is complete. Continue C restoration on
`c-restoration`, preserving exact bytes and loader behavior. Current coverage is
in [README](../README.md); failed hypotheses are in [attempts](C-RESTORATION-ATTEMPTS.md).

## Acceptance

1. Check the branch and working tree. Identify references by `tools/verify.py:TARGETS`.
2. Trace a complete routine/data span, callers, ABI, interior entries, shared
   returns, padding and all intersecting LE writes. Establish C types and bounds.
3. Run a bounded private probe with pinned tools. Check successful batch status
   and the entire compiler log before reading an object; even a late error after
   a zero-error summary invalidates it.
4. Integrate only the complete matching replacement into `tools/build_c.py`.
   Extend strict OMF extraction and reference qualification with meaningful
   rejection tests for newly accepted forms. Check declarations against existing
   C callers, definitions and shared headers.
5. Freeze source/tool/test inputs. Qualify all affected editions, run appropriate
   tests, and build all five current-source outputs in an isolated tree containing
   neither originals nor `verify.py`/`le.py`. Require every pinned whole-file hash.
6. Audit code/data/inline-assembly attribution, update current coverage, and prove
   the committed inputs equal the verified inputs. Sign and publish as directed
   by [AGENTS.md](../AGENTS.md); verify the remote SHA and observe
   [exact-SHA CI](RESTORATION-AGENTS.md#ci-observation-by-the-integrator).

No prefix, equal-size object, old build, synthetic fixture or private probe grants
production credit. Keep the assembly baseline until its replacement qualifies.
Do not copy unknown bytes/fixups from originals into production or rewrite emitted
instructions to force a match.

## Commands

Complete assembly verification and source-only build:

```text
python tools/verify.py <references> --nasm <nasm>
python tools/build_game.py <fresh-output> --nasm <nasm>
python -m unittest discover -s tests
git diff --check
```

Full C qualification and production build:

```text
python tools/qualify_c.py <references> <fresh-scratch> --wcc386 <105>/binw/wcc386.exe --wcc386-901 <901>/binw/wcc386.exe --wcc386-95b <95b>/binw/wcc386.exe --dosbox <dosbox>
python tools/build_game.py <fresh-output> --nasm <nasm> --wcc386 <105>/binw/wcc386.exe --wcc386-901 <901>/binw/wcc386.exe --wcc386-95b <95b>/binw/wcc386.exe --dosbox <dosbox>
```

Set `LOT7P_TEST_NASM`, `LOT7P_TEST_WCC386`, `LOT7P_TEST_WCC386_901`,
`LOT7P_TEST_WCC386_95B` and `LOT7P_TEST_DOSBOX` to enable the optional isolated
C integration test. If skipped, run a separate isolated C build for acceptance.

Single candidate, using a fresh ignored directory:

```text
python tools/probe_c.py <candidate.c> <src/game/routine.asm> <public-symbol> <fresh-scratch> --profile <profile> --wcc386 <compiler> --dosbox <dosbox> --nasm <nasm>
```

Use `--define NAME=VALUE` for the real-width NASM definitions, `--header` for
declared headers, and `--rel32`, `--abs32` or `--mixed32` for an existing canonical
binding declaration. The probe CLI does not normalize internal switch fixups;
for those objects use canonical production compilation and reference qualification.
A matching `PROBE.JSON` still has `production_qualified=false`.

Partial builders remain useful for diagnosis; they do not prove a complete game:

```text
python tools/build_launcher.py <75.EXE> --nasm <nasm>
python tools/build_dos_stub.py <stub.bin> --nasm <nasm>
python tools/build_le_loader.py retail-1.00 LAART000.DAT <loader.bin> --nasm <nasm>
python tools/build_game_prefix.py retail-1.00 LAART000.DAT <prefix.bin> --nasm <nasm>
python tools/record_game_build_manifest.py <references> --nasm <nasm>
```

Manifest regeneration is reference-backed analysis; `build_game.py` uses only
tracked source and the static manifest.

## Pinned compiler profiles

`tools/build_c.py` is authoritative for tool hashes, flags and registrations.
These profiles qualify existing replacements, not the game's original compiler identity.

| Profile | Flags |
| --- | --- |
| `watcom-10.5` | `-3r -mf -s -os` |
| `watcom-9.01` | `-4r -ms -fpc -s -or` |
| `watcom-9.01-386` | `-3r -ms -fpc -s -or` |
| `watcom-9.01-386-native` | `-3r -ms -fpi -s -or` |
| `watcom-9.01-loops` | `-4r -ms -fpc -s -or -ol` |
| `watcom-9.5b` | `-4r -mf -s -ot -or` |
| `watcom-9.5b-386` | `-3r -mf -s -ot -or` |
| `watcom-9.5b-386-frame` | `-3r -mf -s -ot -or -of+` |
| `watcom-9.5b-386-stack` | `-3r -mf -ot -or` |
| `watcom-9.5b-frame` | `-4r -mf -s -ot -or -of+` |

Required siblings are `w32run.exe` (10.5), `386wcgl.exe` (9.01), and `dos4gw.exe`
(9.5b). Only checksum-verified copies are mounted. See [recovery](TOOLCHAIN-RECOVERY.md).
Headers must be declared under `src/`, with unique case-insensitive DOS 8.3 `.H`
names; no ambient SDK include tree is mounted.

## ABI and object rules

- Preserve full/partial registers, caller cleanup, actual clobbers, carry,
  wrapping and native x87 returns. Use defined C and target assertions, including
  signed-view conversions and pointer widths. Reuse compatible shared types.
- Empty register-only auxiliary definitions can guide allocation without assembly:

  ```c
  int keep_eax(int);
  #pragma aux keep_eax = parm [eax] value [eax] modify exact []
  ```

  Inspect the output; an identity is not a promise about later variable homes.
  Omitting `=` declares a real external call instead.
- `omf_leaf.py` accepts only observed complete record shapes: segment/group/public
  identities, attributes, comments, chunk boundaries, external ordinals, fixup
  frames/addends and companion bytes. Only explicitly permitted timestamp bytes vary.
  New layouts need their own evidence; do not loosen a generic parser.
- Canonical `rel32`/`abs32`/`mixed32` declarations must identify the exact symbol,
  source, operand and destination. Interior entries, duplicate external uses and
  symbol addends need explicit qualification. `mixed32` means relocation kinds,
  not mixed C/inline-assembly attribution.
- Keep inline hardware blocks internally balanced, including stack/FLAGS saves.
  Qualify their source directive, object span and `inline_ranges` together.
  They count as assembly, excluded from C instruction and data credit.
- Default leaves use `_TEXT`/`CODE`; writable initialized data requires
  `kind: data`, `storage: data`, and `le_object: 2`. Check stored and virtual DATA
  bounds, including the final page. BSS, holes and extra linker work stay rejected
  unless a particular observed form explicitly supports them. Bounded DATA LIDATA
  accepts only flat repetition of a single zero byte, with exact size at most 1 MiB.
- Verify unique unsliced placements and full anchor contexts. An LE target-record
  width of two still writes four source bytes. Use canonical page projections to
  reject wrong-page aliases, missing continuations, duplicates and writes starting
  before or crossing a span. Compare object, target offset and record width.
- Keep compiler-generated switch tables, padding and shared returns. Multi-public
  objects must pin every procedure/companion before extracting qualified spans;
  unplaced companions earn no credit. Zero-size edition variants earn no credit.

Exact per-routine offsets and rejection cases belong in `omf_leaf.py`,
`qualify_c.py` and `tests/test_c_*.py`, rather than duplicated prose.

## Evidence and reporting

Keep source snapshots, commands, tool/header/object hashes, diagnostics, first
mismatches and detailed receipts under ignored `work/`. Preserve provenance and
licenses for historical source adaptations. Freeze inputs during gates; include
new files in whitespace checks and stage only intended changes.

Run compiler jobs under one exclusive lease, windowlessly, and wait/reap each
owned DOSBox process before another launch. Skip gameplay smoke unless requested.
An explicit pause stops new restoration work; documentation maintenance does not
resume it. Use [routing](RESTORATION-AGENTS.md) for independent research/review.

For aliased spans, keep one verified canonical production placement. Update the
manifest recorder so regeneration does not restore a redundant ASM writer.

Count only replacements used by the accepted complete build, taking the union
of placements. Keep C instructions, C data, handwritten inline assembly and
unclassified bytes separate. Report remaining assembly including the launcher
and inline code. Time estimates use actual instruction-acceptance timestamps
and active work intervals; data conversions do not enter instruction pace.

## Documentation rules

- Add text only when it helps a future restoration decision or reproduces a
  necessary procedure. A successful checkpoint alone does not require a new note.
- Keep one home for each fact: README for current coverage/build entry points;
  this workflow for procedures/profiles; reconstruction notes for durable layout,
  semantics and pitfalls; attempts for unresolved research blockers. Link instead
  of repeating information across files.
- Update or replace existing text. Do not append checkpoint journals, chronological
  probe narratives, repeated acceptance summaries or lists of completed routines.
- Keep one paragraph per unresolved attempt, normally 50–100 words plus evidence
  links: target/span, tested profile or unusual flags, first useful mismatch,
  ruled-out variants that affect the next step, and next hypothesis. Merge
  duplicates. Remove the failed note when resolved; retain only a reusable finding.
- Put probe command logs/results, test counts, compiler/object hashes, review transcripts,
  timings, budgets and per-turn estimates in ignored `work/` or chat. Use Git
  history for chronology. Keep input/tool pins and source attribution only where
  needed to identify, recover or license an input.
- Do not transcribe record dumps, offset inventories or invariants already clear
  in code/tests. Link to their authoritative implementation; explain only the
  non-obvious consequence for future work. Summarize commands/profiles once.
- Before committing docs, remove stale or duplicate material, check links and
  facts against current source, and ask whether each added paragraph changes the
  reader's next action. If it does not, omit it. Preserve necessary provenance
  and license notices.
