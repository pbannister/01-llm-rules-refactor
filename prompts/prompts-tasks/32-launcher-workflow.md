# Task: Integrate the launcher with authorized workers and verified manual commits

## TASK-DESCRIPTION

- Modify: `bin/harness-launch.sh`
Delegate explicit lifecycle requests to a shared workflow, retaining read-only and dry-run behavior and preserving interactive input.
- Create: `scripts/episode_workflow.py`
Coordinate trusted launches, gate capture, pause, retry, cancellation and archival with exact identity checks, worktree exclusion and Git revalidation.
Use real gates and require separate project and model authorization.
- Modify: `scripts/episode-state.sh`
Publish combined worker and gate results atomically after verification and archive only confirmed terminal state.
- Modify: `scripts/artifacts-check.sh`
Report observed project test results to the workflow and support revalidation of paused plans.
- Modify: `MANIFEST`
Register the workflow module.
- Modify: `tests/03-artifacts-check.sh`
Validate the plan.
- Modify: `tests/04-harness-launch.sh`
Exercise packaged lifecycle orchestration with fixture harness executables and actual Git history, tests and gates.
- Modify: `prompts/prompts-features/02-phase-artifact-gates.md`
Define combined results and terminal archival.
- Modify: `prompts/prompts-features/03-harness-startup-injection.md`
Document operational authorization, phase routing and recovery.
- Modify: `README.md`
Document operator commands and limitations.

## TASK-OUTPUT

Report lifecycle, gate, worktree and regression evidence.

## TASK-CONTEXT

<constraint>
Use only synthetic harness processes, private test projects and disposable Git commits.
Do not contact providers or automatically commit work in consumers.
</constraint>

## TASK-FILES

| Operation | Path |
|---|---|
| modify | `bin/harness-launch.sh` |
| create | `scripts/episode_workflow.py` |
| modify | `scripts/episode-state.sh` |
| modify | `scripts/artifacts-check.sh` |
| modify | `MANIFEST` |
| modify | `tests/03-artifacts-check.sh` |
| modify | `tests/04-harness-launch.sh` |
| modify | `prompts/prompts-features/02-phase-artifact-gates.md` |
| modify | `prompts/prompts-features/03-harness-startup-injection.md` |
| modify | `README.md` |

## TASK-VERIFY

- Run: `sh tests/04-harness-launch.sh` and `make test`.
- Expected: exit 0 with real fixture gate outcomes and no live execution.

## TASK-FEATURES

- `prompts/prompts-features/02-phase-artifact-gates.md`
- `prompts/prompts-features/03-harness-startup-injection.md`

## TASK-ACCEPTANCE

- `ARTIFACT-GATE-R007`
- `ARTIFACT-GATE-R009`
- `HARNESS-INJECT-R007`
- `HARNESS-INJECT-R009`
- `HARNESS-INJECT-R014`

OUTPUT: Report launcher integration and remaining verification boundaries.
