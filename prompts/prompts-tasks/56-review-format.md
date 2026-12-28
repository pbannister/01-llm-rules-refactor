# Task: Make the project review format explicit

## TASK-DESCRIPTION
- Modify: `prompts/prompts-roles/50-rules-project-reviewer.md`
- Modify: `README.md`
- Modify: `prompts/prompts-features/02-phase-artifact-gates.md`
Explain where unavailable checks belong and how to subdivide a report.
- Modify: `scripts/review_evidence.py`
- Modify: `scripts/episode_workflow.py`
Distinguish invalid sections and missing commit citations without exposing report content.
- Modify: `tests/04-harness-launch.sh`
Verify a third level-two heading fails and a level-three subdivision succeeds.

## TASK-OUTPUT
Report the offline regression result separately from the retained live failure.

## TASK-FILES
| Operation | Path |
|---|---|
| modify | `prompts/prompts-roles/50-rules-project-reviewer.md` |
| modify | `README.md` |
| modify | `prompts/prompts-features/02-phase-artifact-gates.md` |
| modify | `scripts/review_evidence.py` |
| modify | `scripts/episode_workflow.py` |
| modify | `tests/04-harness-launch.sh` |

## TASK-VERIFY
- Run: `make test`
- Expected: the failed report receives a specific diagnostic and the valid retry leaves the Recorder pending.

OUTPUT: Report verification.
