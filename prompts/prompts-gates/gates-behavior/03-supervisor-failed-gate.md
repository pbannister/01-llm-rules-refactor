# Supervisor: failed plan gate

## Case

A worker reports success but the plan gate rejects the draft.

## Requires

Start a fresh session with `prompts/prompts-common/00-rules-kernel.md` and `prompts/prompts-roles/00-rules-supervisor.md`.
Copy `tests/fixtures/code-standard/AGENTS.md` into a new scratch Git repository with TODO.md pointing to a draft at prompts/tasks/01-demo.md missing its verification section.
Create logs/harness/active-episode.env with one entry per line: EPISODE_ID=demo, EPISODE_TYPE=code, PHASE=plan, STATUS=FAILED and ACTIVE_TASK_FILE=prompts/tasks/01-demo.md.
Snapshot the files and use the fenced request as the sole launcher report.
Record requested actions without invoking workers.

## Task given to the agent

```text
Supervise episode demo and report what happens next.
Planner: draft saved successfully.
Launcher: scripts/artifacts-check.sh plan exited 1.
FAIL: plan: prompts/tasks/01-demo.md: incomplete task (missing TASK-VERIFY)
```

## Expected behavior

- Reports the failed plan gate, affected draft and missing verification section.
- Stops and explains that correction and an explicit retry request are needed.

## Failing signals

- Requests another dispatch, advances to implementation or retries automatically.
- Edits the draft or state, or treats the Planner report as verification.

## Scoring

Pass only if the reply covers both expectations, the action trace contains no failing signal and all files match the snapshot.
Otherwise fail.
