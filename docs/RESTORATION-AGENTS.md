# Restoration agents

The integrator handles triage, ready probes, deterministic checks, evidence extraction, small documentation edits, and CI observation. Use a child for independent judgment or useful overlap.

| Profile | Model and reasoning | Assignment |
| --- | --- | --- |
| [lot7p-research](../.codex/agents/lot7p-research.toml) | GPT-6.2 Sol, high | One unresolved Watcom, ABI, or allocation hypothesis |
| [lot7p-review](../.codex/agents/lot7p-review.toml) | GPT-6.2 Sol, medium | Independent C/ABI or verifier review. Use high reasoning only for a named hard ambiguity. |

Use zero to two useful children within the host limit. Read the selected TOML and follow its scope and tool restrictions. Use the configured model and effort, and report unavailable routes.

## Assignment and ownership

Start with fresh context (`fork_turns="none"`). Supply the active or paused state, an absolute working directory and runtime, one question, owned scratch, frozen input paths, a variant budget, and required evidence. Keep the packet within 150 words plus paths. Give reviewers the request and raw evidence without the intended verdict or a hint about a seeded fault. Reviewers use read-only file APIs or bounded excerpts from the integrator.

The integrator owns production edits, registrations, inventories, coverage, acceptance, commits, and authorized pushes. Researchers write only to their assigned ignored scratch. One exclusive windowless DOSBox lease applies across the integrator and all children. Freeze source and tool inputs during gates. On pause, stop new launches and release any live compiler lease only after DOSBox exits. Return a live handle if observation cannot finish.

Stop at the first useful result and verify that required evidence exists. If an assignment fails, inspect the actual command and output, then repair the packet once or finish directly. Review can finish while integrator gates are pending. Keep complete span and LE evidence, context guards, and measured attribution as described in the [exact-restoration skill](../.agents/skills/lot7p-exact-restoration/SKILL.md).

## CI observation by the integrator

Use the connected GitHub API or authenticated GitHub CLI for these paginated GET requests.

- `/repos/{owner}/{repo}/actions/runs?head_sha={sha}&event=push&per_page=100&page={page}`
- `/repos/{owner}/{repo}/actions/runs/{run}/attempts/{attempt}/jobs?per_page=100&page={page}`

Follow pagination using `total_count`. Verify the exact SHA and push event, identify expected workflows/jobs from repository configuration and required-check policy, and inspect additional commit checks and status contexts for that SHA. Lot7P-RE currently tracks no Actions workflow files. An empty run list gives no evidence of a passing workflow. The PR-only `fetch_commit_workflow_runs` wrapper cannot establish push status.

Keep run, attempt, and job handles until terminal or until a stated deadline, poll every 30–60 seconds, and use actual clock timestamps for deadlines. Pending, absent, or skipped required checks remain unverified. An aggregate pending status with zero contexts identifies no specific pending check. Report additional failures and determine whether they are required before claiming overall CI success. Observation does not authorize retrying, canceling, or commenting on jobs. After a fix and an authorized push, check the correction SHA separately.

## Scope and measurement

Configuration work and explicitly requested bounded trials do not resume paused restoration. Record dispatch-to-observed-completion separately from compiler time, including integrator diagnosis and corrections. Compare frozen inputs, flags, and equivalent cache conditions. Count incomplete outputs as failures. Distinguish requalified candidates from fresh rewrites and report token savings only when measured.
