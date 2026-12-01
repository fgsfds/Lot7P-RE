---
name: lot7p-exact-restoration
description: Restore Lot7P-RE as standalone matching assembly, then convert the accepted assembly to matching C, with exact bytes, LE relocations, whole-image hashes, and honest coverage.
---

Read repository `AGENTS.md` and `docs/RESTORATION-WORKFLOW.md` once per task. Load the coordination skill for delegation; compiler research applies only when a concrete C-stage question exists.

## Assembly stage

- Check branch and working tree; preserve unrelated and in-progress edits. Identify each original by the pinned hashes in `tools/verify.py:TARGETS`, not its filename alone.
- Work on complete bounded routines in ignored scratch. Trace callers, field widths, record strides, dispatch tables, interior labels, and shared returns before assigning semantic names. Label uncertain names as hypotheses.
- Restore instruction source and explicit code/data/layout symbols. Reference files may guide analysis and verification; no production fallback may copy unknown spans or load original relocation records.
- Compare the entire proposed span and every LE relocation site, object, target, and record width in all affected builds. Integrate serially into the real source/verifier. A source or metadata change invalidates prior acceptance evidence.
- Run the current verifier and appropriate tests from the workflow. Record source revision, commands, tool identities, output, and first mismatch in scratch. Report only verified comparison ranges, with shared ranges counted once.
- The launcher and LE loader fragments have standalone hash-checked builds. Game span verification still parses references to locate payloads and check fixups. Loader fragments emit tracked declarations without reading those references. Do not confuse a green span verifier with completed game images.
- Before declaring stage one complete, build all four game images and the launcher from source without original files, then compare complete fresh outputs to every pinned whole-file SHA. Only after this passes may C conversion start.

## C stage

- Establish the actual compiler, flags, ABI, and object format through evidence. Do not assume Fate's Watcom version or helper contracts apply here.
- Prefer a whole readable, defined C routine. Preserve truncation, wrapping, carry/high products, partial registers, clobbers, stack cleanup, volatile accesses, continuations, and shared returns explicitly. Do not use undefined behavior to force a match.
- Convert data as typed declarations after tracing readers' field widths, strides and mutability. Confirm storage segment and public-symbol spelling from the actual object. Watcom's current readonly mask array emits in `_TEXT`/`CODE` with a leading-underscore public; this observation does not qualify other declarations. Do not hide machine instructions in C byte arrays.
- Keep the accepted assembly until the C object matches full code and LE evidence and is linked into the same production build. A private C demo build does not qualify.
- Rebuild complete current-source images and check all pinned hashes. Keep assembly-free C separate from mixed C/inline assembly in measured attribution.
- Count only compiled replacements actually used by the accepted whole-image build. Report C instruction bytes and C data bytes separately, with overlapping ranges counted once. `C-ATTRIBUTION.JSON` records the current CLI build mode and complete-file denominators; declarations or isolated probes alone earn no production attribution.

## Checkpoints

Update current coverage in `README.md` and findings in `docs/RECONSTRUCTION.md` only from frozen evidence. Keep commits focused, signed as specified in AGENTS.md, and on the requested branch. Preserve attribution/licenses for historical source references. Use an independent bounded review when ABI, coverage, or acceptance claims warrant it. After an authorized active-work push, the integrator observes CI for the exact SHA using the routing guide. Absent required checks remain unverified.
