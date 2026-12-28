# Task: Validate the split handoff baseline

## TASK-DESCRIPTION
- Modify: `bin/harness-launch.sh`
Specify the handoff header at dispatch.
- Modify: `scripts/review_evidence.py`
- Modify: `scripts/artifacts-check.sh`
Verify the header before receipt creation and review consumption.
- Modify: `tests/04-harness-launch.sh`
- Modify: `tests/fixtures/specialists/prepare.py`
Exercise invalid references and adapt seeded handoffs.
- Modify: `prompts/prompts-features/02-phase-artifact-gates.md`
Document the split-only requirement.

## TASK-OUTPUT
Report rejection cases and legacy compatibility.

## TASK-FILES
| Operation | Path |
|---|---|
| modify | `bin/harness-launch.sh` |
| modify | `scripts/review_evidence.py` |
| modify | `scripts/artifacts-check.sh` |
| modify | `tests/04-harness-launch.sh` |
| modify | `tests/fixtures/specialists/prepare.py` |
| modify | `prompts/prompts-features/02-phase-artifact-gates.md` |

## TASK-VERIFY
- Run: `make test` and `make test-integration`.
- Expected: both exit 0, with invalid split handoffs refused before receipt creation.

OUTPUT: Report results.
