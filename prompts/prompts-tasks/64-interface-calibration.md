# Task: Record the first interface calibration

## TASK-DESCRIPTION
- Create: `documents/07-interface-calibration.md`
Record the authorized sessions, evidence boundaries and unresolved comparison.
- Modify: `documents/05-interface-review.md`
- Modify: `tools/interface-walkthrough.py`
- Modify: `tests/12-interface-guidance.sh`
Preserve the two original packets and guard assembly of a follow-up with a prior report.

## TASK-OUTPUT
Report usable responses, missing evidence and human decisions outstanding.

## TASK-FILES
| Operation | Path |
|---|---|
| create | `documents/07-interface-calibration.md` |
| modify | `documents/05-interface-review.md` |
| modify | `tools/interface-walkthrough.py` |
| modify | `tests/12-interface-guidance.sh` |

## TASK-VERIFY
- Run: `make test` and compare generated requests with retained inputs.
- Expected: prior requests reproduce and the tool-only response cannot seed a follow-up.

OUTPUT: Report verification separately from reviewer assessment.
