---
name: lot7p-compiler-research
description: Investigate bounded compiler and ABI hypotheses for byte-identical Lot7P-RE C replacements after the standalone matching assembly stage is complete.
---

Use with `lot7p-exact-restoration`. Respect the assembly-first gate in `AGENTS.md`; loading this skill does not authorize starting C conversion early.

- Require a pinned executable identity, routine span and callers, accepted assembly, LE records, candidate source, compiler/tool hashes, flags, prior mismatch, owned scratch, and explicit budget.
- Start from filenames, strings, dispatch slots, or interrupt calls. Confirm data layouts through readers and consumers before naming them. Source similarity is a hypothesis; preserve historical attribution and licenses.
- Separate semantics from ABI, register allocation, scheduling, and encoding. State the expected instruction change and a falsifiable experiment. Run ready probe matrices directly within the compiler lease. Delegate one independent unresolved hypothesis when it needs separate investigation.
- Prefer a complete defined C routine and documented register-only ABI contracts before handwritten instructions. Never depend on signed overflow, invalid shifts, out-of-bounds pointers, fabricated results, or untracked stack effects. Preserve partial-register poison, carry, full-width divide numerators, and actual callee clobbers.
- Use an exclusive compiler lease. Pin inputs, compile windowlessly, compare the first meaningful instruction or relocation mismatch, and save source/commands/flags/hashes/logs. Default one probe; stop after three distinct failed variants unless explicitly budgeted further.
- For one candidate using the currently pinned flag set, use `tools/probe_c.py` as documented in `docs/RESTORATION-WORKFLOW.md`. It keeps probe entries separate from the production registry and records the first byte mismatch. A matching probe still has `production_qualified=false`; complete reference and whole-image acceptance follow separately.
- Accept only entire code spans and all LE sites/objects/targets/record widths. Behavioral fixtures localize errors; they do not establish exact restoration. Object timestamps may differ: inspect linked bytes/fixups before blaming object hash differences.
- Hand off a stable exact candidate or restore the baseline. Keep one current unresolved note per routine in `docs/C-RESTORATION-ATTEMPTS.md` only when evidence changes the next probe. The integrator owns integration, current-source whole-image acceptance, attribution, and authorized publication.
