# Task: Restrict writing permissions to the committed task

## TASK-DESCRIPTION
- Modify: `scripts/artifacts-check.sh`
Expose the verified writing target and authorized TODO through a read-only query.
- Modify: `bin/harness-launch.sh`
Apply the same outputs to both messages and policies.
- Modify: `tests/04-harness-launch.sh`
Check declared, read-only and changed task cases.
- Modify: `prompts/prompts-features/02-phase-artifact-gates.md`
Document the query.

## TASK-OUTPUT
Report permission verification.

## TASK-FILES
| Operation | Path |
|---|---|
| modify | `scripts/artifacts-check.sh` |
| modify | `bin/harness-launch.sh` |
| modify | `tests/04-harness-launch.sh` |
| modify | `prompts/prompts-features/02-phase-artifact-gates.md` |

## TASK-VERIFY
- Run: `sh tests/04-harness-launch.sh`
- Expected: both harnesses omit read-only TODO from the edit list and refuse a changed task.

OUTPUT: Report results.
