# Task: Preserve episode references with custom requests

## TASK-DESCRIPTION
- Modify: `bin/harness-launch.sh`
Append configured episode paths independently of the operator request.
- Modify: `tests/04-harness-launch.sh`
Check both headless messages and the absolute dsh state path.
- Modify: `prompts/prompts-features/03-harness-startup-injection.md`
Document the handoff contract.

## TASK-OUTPUT
Report offline regression results.

## TASK-FILES
| Operation | Path |
|---|---|
| modify | `bin/harness-launch.sh` |
| modify | `tests/04-harness-launch.sh` |
| modify | `prompts/prompts-features/03-harness-startup-injection.md` |

## TASK-VERIFY
- Run: `sh tests/04-harness-launch.sh`
- Expected: both adapters retain the request and state path.

OUTPUT: Report results.
