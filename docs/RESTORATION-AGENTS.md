# Restoration agents

The profiles in [`.codex/agents/`](../.codex/agents/) are adapted from Fate-RE. Read a selected profile before spawning and apply its model, effort, instructions, and tool restrictions through the host's subagent API. These files are project role presets; they do not change global Codex settings or register a new tool provider.

| Role | Model and effort | Bounded assignment |
| --- | --- | --- |
| lot7p-scout | gpt-6-luna, low | Read-only candidate triage |
| lot7p-probe | gpt-6-luna, medium | Specified transformations and experiments |
| lot7p-verify | gpt-6-luna, low | Frozen evidence and artifact checks |
| lot7p-ci-monitor | gpt-6-luna, low | Exact-SHA CI observation |
| lot7p-writer | gpt-6-luna, medium | Named docs/scripts/tests from frozen evidence |
| lot7p-research | gpt-6.2-sol, high | Novel compiler/ABI questions in the C phase |
| lot7p-review | gpt-6.2-sol, medium | Independent validity, ABI, and evidence review |

Default to zero to two useful children within the host limit. Use fresh context (`fork_turns="none"`), disjoint ownership, and unique ignored scratch directories. Changing a worker's task name does not clear its context or change its model. Do not silently substitute an unsupported or more expensive route.

## Task packet

Send at most 150 words plus paths: active/paused status, role, one objective, owned paths, frozen evidence, scratch, discovered Python/runtime/PYTHONPATH, hypothesis, probe/watch budget, acceptance, and prohibited actions. Supply excerpts when a read-only role lacks file access. Returns are at most 150 words (review/research 200) plus decisive artifact paths. Use meaningful notifications; do not poll idle children for unchanged status.

The integrator owns shared source, verifier/layout registrations, inventories, production acceptance, coverage, commits, and unsigned pushes. Separate scratch is not isolation from shared tracked edits. Freeze sources during validation. Serialize compiler/DOSBox jobs under an exclusive lease, run windowlessly, and skip gameplay smoke. Writer output is reviewed before acceptance and cannot create evidence claims.

## CI

After each active-work push, assign the exact repository/branch/SHA and bounded watch budget to the CI monitor. Query push runs and checks for that SHA, including pagination. Failed runs produce a concise error and link; pending, skipped, missing, or absent workflows remain unverified. No retries, cancellations, workflow changes, public comments, or commits by the monitor. Parent fixes failures and verifies the correction SHA. Configuration alone does not start a watcher.

An explicit pause stops restoration workers and watchers. Configuration requests remain allowed and do not resume a paused goal.

Use the [coordination skill](../.agents/skills/lot7p-restoration-coordination/SKILL.md) and [workflow](RESTORATION-WORKFLOW.md). The repository currently has span verification and a standalone launcher builder, not Fate's `restore.py`/doctor/handoff/inventory suite.
