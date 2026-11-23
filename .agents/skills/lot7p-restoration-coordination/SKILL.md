---
name: lot7p-restoration-coordination
description: Coordinate bounded Lot7P-RE restoration probes, reviews, evidence checks, writing, and exact-SHA CI watching with disjoint ownership.
---

Read `docs/RESTORATION-AGENTS.md` for profiles and task packets. Configuration work does not advance the restoration phase or resume an explicit pause.

- Default to 0-2 useful children; do not fill a quota. Use `fork_turns="none"`, the selected profile's supported model/effort, and a fresh worker when changing roles or tiers. Follow its tool restrictions.
- Send at most 150 words plus paths: active/paused status, one objective, owned paths, frozen inputs, scratch, runtime paths, hypothesis, budget, acceptance, and forbidden actions. Supply bounded excerpts if a role cannot read files. Never send full inventories/history by default.
- Scouts, probes, verifiers, writers, and CI monitors use the Luna routes in profiles. Research uses Sol-high; independent review uses Sol-medium. Escalate a concrete ambiguity, not the entire task. Report unavailable routes; do not silently upgrade.
- Separate scratch does not isolate shared source. Workers edit only assigned scratch or explicitly isolated paths. The integrator owns shared sources/registrations/layouts, builds, acceptance, coverage, commits, and unsigned pushes.
- Default to one specified probe; at most three explicitly budgeted variants. Stop at the first decisive result. Failed experiments need a new hypothesis before widening. Compiler and DOSBox runs require the integrator's exclusive lease and windowless operation; skip gameplay smoke.
- Freeze sources during validation. The writer may change named docs/scripts/tests only from frozen evidence; it cannot accept code or invent coverage. Revalidate affected inputs after its edits.
- Returns are at most 150 words (research/review 200), with decisive status, first meaningful mismatch, and artifact paths. Save long logs to scratch. Use notifications rather than unchanged status polling.
- After active-work pushes, assign `lot7p-ci-monitor` the exact SHA and bounded watch budget. Parent fixes failures and verifies new SHAs. Missing/pending/skipped workflows are unverified, not passing. Configuration alone does not start a watch.
- On pause, stop new assignments/hypotheses and all restoration workers/watchers; preserve a concise resume packet. Do not reinterpret a configuration request as permission to resume restoration.
