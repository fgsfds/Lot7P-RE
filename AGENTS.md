# Lot7P-RE agent instructions

- Keep repository instructions, restoration notes, and reports in English.
- Keep triage, ready probes, deterministic checks, CI observation, and small documentation edits with the integrator. Delegate only an independent compiler hypothesis to [research](.codex/agents/lot7p-research.toml) or a meaningful C/ABI or verifier question to [review](.codex/agents/lot7p-review.toml). Follow [the routing guide](docs/RESTORATION-AGENTS.md) and the selected profile.
- Use [lot7p-exact-restoration](.agents/skills/lot7p-exact-restoration/SKILL.md) for restoration and acceptance. Load [coordination](.agents/skills/lot7p-restoration-coordination/SKILL.md) for delegation and [compiler research](.agents/skills/lot7p-compiler-research/SKILL.md) only for a concrete C-stage compiler or ABI question. Read the relevant skill once per task and follow links as needed.
- Preserve the accepted assembly-first baseline for all four game executables and the shared launcher. Qualify C replacements against complete spans and every LE relocation site, object, target, and record width. Integrate replacements in the same production build and rebuild all five current-source outputs against the pinned SHA-256 hashes.
- The production builder (`tools/build_game.py`) reconstructs the complete images from tracked source and the static build manifest. Originals are test references for span/fixup verification and manifest regeneration. Keep the isolated source-only build test passing.
- Prefer defined C and compiler-generated instructions. Retain the accepted assembly until its replacement qualifies. Preserve shared returns, interior labels, padding, and ABI contracts.
- Keep probes and detailed logs under ignored `work/`. Assign disjoint scratch and freeze shared inputs during acceptance. The integrator owns production edits, registrations, inventories, coverage, acceptance, commits, and pushes. Serialize compiler and DOSBox jobs under one exclusive lease, run DOSBox windowlessly, and skip gameplay smoke unless requested.
- Keep one concise note per unresolved compiler blocker in `docs/C-RESTORATION-ATTEMPTS.md` when evidence changes the next probe. Include flags, the first meaningful mismatch, and the next hypothesis. Remove the note when the exact fix lands.
- Follow the [documentation rules](docs/RESTORATION-WORKFLOW.md#documentation-rules) before editing tracked prose. Keep only information that changes a future restoration decision; update existing notes instead of appending progress reports.
- Use the commands in [RESTORATION-WORKFLOW.md](docs/RESTORATION-WORKFLOW.md). Count verified comparison ranges once and distinguish assembly span coverage, loader verification, whole-image acceptance, and C attribution. Update the README and reconstruction notes when measured coverage changes.
- Keep C-conversion checkpoints on `c-restoration` with focused commits. Use `fgsfds <4870330+fgsfds@users.noreply.github.com>` and sign commits with `141D19E46490A9B1`. Follow existing user authorization for publication.
- After an authorized active-work push, the integrator observes CI for the exact SHA using the [routing guide](docs/RESTORATION-AGENTS.md). Default to zero to two useful children within host limits. Stop new assignments on an explicit pause. Configuration work and explicitly requested bounded trials do not resume a paused restoration.

## Provenance

Adapted from the user-designated Fate-RE checkout. See [AGENT-GUIDANCE-ORIGIN.md](docs/AGENT-GUIDANCE-ORIGIN.md).
