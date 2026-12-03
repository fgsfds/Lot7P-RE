# Restoration agents

The integrator owns triage, ready probes, deterministic checks, shared edits,
acceptance, attribution, commits, pushes and CI observation. Delegate an
independent hypothesis or meaningful review, not mechanical work.

| Profile | Model / effort | Scope |
| --- | --- | --- |
| [Research](../.codex/agents/lot7p-research.toml) | GPT-6.2 Sol / high | One unresolved compiler, ABI or allocation hypothesis; owned scratch only |
| [Review](../.codex/agents/lot7p-review.toml) | GPT-6.2 Sol / medium | Frozen C/ABI or verifier question; read-only APIs |

Use high review effort only for a named hard ambiguity. Read the selected
profile and [coordination skill](../.agents/skills/lot7p-restoration-coordination/SKILL.md).
Default to zero to two useful children within host limits; report unavailable routes.

## Handoff

Start with fresh context (`fork_turns="none"`). In at most 150 words plus paths,
supply goal state, absolute repo/runtime paths, one question, frozen inputs,
owned scratch, a variant budget, required evidence and a stop rule. Give reviewers
raw evidence without a preferred verdict. Verify the returned artifacts exist.

Hold one exclusive compiler/DOSBox lease across the integrator and children.
Freeze shared inputs during gates, run jobs windowlessly, and reap each owned
process before the next. On pause, stop new launches and observe any live handle
until it exits; an observation timeout is not process completion. Documentation
or configuration work does not resume a paused restoration.

## CI observation by the integrator

After an authorized active-work push, use the connected GitHub API or authenticated
CLI for the exact SHA:

```text
/repos/{owner}/{repo}/actions/runs?head_sha={sha}&event=push&per_page=100&page={page}
/repos/{owner}/{repo}/actions/runs/{run}/attempts/{attempt}/jobs?per_page=100&page={page}
/repos/{owner}/{repo}/commits/{sha}/check-runs?per_page=100&page={page}
/repos/{owner}/{repo}/commits/{sha}/status?per_page=100&page={page}
```

Follow pagination; verify run SHA/event and expected workflows/required checks.
Retain run/attempt/job handles, polling live jobs every 30–60 seconds to a clocked
deadline. No Actions workflows are currently tracked: empty lists are not a pass,
and aggregate `pending` with zero contexts identifies no running check. Pending,
absent or skipped required checks remain unverified. Do not retry/cancel/comment
without authorization. Check any correction SHA separately. Configuration-only
changes do not start restoration or a CI watch.
