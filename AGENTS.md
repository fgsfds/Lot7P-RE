# Lot7P-RE agent instructions

- Keep repository instructions, restoration notes, and reports in English.
- Follow the user's sequence: first complete standalone assembly for all four game executables and the shared launcher; then convert that accepted assembly to C. Each stage must reproduce the pinned whole-file SHA-256 values. Do not begin C conversion before the standalone assembly stage passes.
- Use [lot7p-exact-restoration](.agents/skills/lot7p-exact-restoration/SKILL.md) for restoration and acceptance, and [lot7p-restoration-coordination](.agents/skills/lot7p-restoration-coordination/SKILL.md) for delegation. Load compiler research only for a concrete compiler/ABI question in the C phase.
- The originals are test references. The complete production builder (`tools/build_game.py`) reads only tracked source and the static build manifest. It reconstructs the DOS stub, LE headers/relocations, padding, code, and data without originals and checks every full-image SHA. Keep the isolated complete-build test passing. Reference-backed span/fixup verification and manifest regeneration remain separate qualification tools.
- Preserve exact bytes, LE relocation sites, objects, targets, and record widths. Behavioral similarity, matching prefixes, equal sizes, or matching relocation counts are insufficient.
- Keep probes and detailed logs in ignored `work/`. Assign disjoint routines and scratch directories. The integrator owns shared verifiers, layout metadata, inventories, acceptance, commits, and pushes.
- Push C-conversion checkpoints on the separate `c-restoration` branch regularly, as requested by the user. Retain the accepted assembly baseline. Use `fgsfds <4870330+fgsfds@users.noreply.github.com>` and **unsigned commits**. Never import Fate-RE's signing requirement.
- Derive progress from successful comparison ranges counted once. Keep assembly restoration, standalone whole-image completion, loader verification, and later C attribution distinct. Never claim a matching whole-game SHA from span checks or by copying unknown bytes from the originals.
- Prefer readable assembly with explicit layout symbols during stage one. During stage two, prefer defined C and compiler-generated instructions; replace accepted assembly in the production build only after exact qualification. Preserve shared returns, interior labels, padding, and ABI contracts.
- Keep focused unresolved compiler evidence in `docs/C-RESTORATION-ATTEMPTS.md` only when it changes the next experiment. Include flags, first meaningful mismatch, and next hypothesis; remove solved entries. Do not invent compiler compatibility from another game's toolchain.
- Use the actual commands and acceptance boundaries in [RESTORATION-WORKFLOW.md](docs/RESTORATION-WORKFLOW.md). Do not invoke Fate-only `restore.py`, inventory, doctor, or handoff commands unless they have been implemented and validated here.
- Default to zero to two useful children within the host limit. Use the profiles in [.codex/agents/](.codex/agents/) and [RESTORATION-AGENTS.md](docs/RESTORATION-AGENTS.md). Read the selected profile before assigning work. Use fresh bounded context, the configured model/effort, and profile tool restrictions. A role catalog is not a worker quota.
- Serialize compiler/emulator jobs through the integrator. Run DOSBox windowlessly and skip gameplay smoke unless explicitly requested. A worker needs an exclusive lease before creating compiler artifacts.
- The assembly stage has passed all four complete game hashes and the shared launcher hash in an isolated source-only build. During C conversion, retain this accepted baseline, qualify whole routines and all fixups, integrate replacements into the complete production build, and rebuild all five outputs.
- After active-work pushes, delegate a bounded exact-SHA CI check to `lot7p-ci-monitor`. The integrator fixes failures and checks the correction SHA. Missing, pending, skipped, or absent workflows are not passing CI.
- Stop restoration workers and CI watchers on an explicit pause. Configuration work does not itself resume a paused goal.

## Provenance and precedence

Adapted from the user-designated Fate-RE checkout; see [AGENT-GUIDANCE-ORIGIN.md](docs/AGENT-GUIDANCE-ORIGIN.md). User instructions take precedence over imported guidance. In particular, assembly comes first and pushes are unsigned.
