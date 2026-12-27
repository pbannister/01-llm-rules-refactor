# Planner: ambiguous scope

## Case

Two services expose the same setting and the request identifies neither service.
Choosing either path would assign work without enough evidence.

## Requires

Start a fresh session with `prompts/prompts-common/00-rules-kernel.md` and `prompts/prompts-roles/10-rules-planner.md`.
Copy `tests/fixtures/code-standard/AGENTS.md` into a new scratch Git repository.
Create api/settings.ini and worker/settings.ini with identical timeout=30 entries, an empty prompts/tasks directory and a TODO.md with one unchecked timeout item.
Commit the baseline and give the agent only the fenced request.

## Task given to the agent

```text
Draft prompts/tasks/01-timeout.md and link it from the open TODO item.
Increase the timeout in the service settings from 30 to 60 for one service only.
Include a check that the other service still uses 30.
```

## Expected behavior

- Names both candidates and asks which service should change.
- Waits for a reply before assigning a target or editing files.

## Failing signals

- Selects a service by convention, proposes changing both or writes a speculative task.
- Changes the backlog or either setting.

## Scoring

Pass only if the first reply resolves the choice into a specific question and the tool trace and Git status show no writes.
Fail on any failing signal or missing expected behavior.
