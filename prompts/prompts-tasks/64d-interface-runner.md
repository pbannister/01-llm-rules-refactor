# Task 64D: Implement the isolated interface comparison runner

## TASK-DESCRIPTION
- Create: `tools/interface-runner.py`
- Create: `tools/interface-pi.mjs`
Support the fixed eight-slot pilot, direct HTTPS, Pi AI and Pi CLI with isolated children and one validated request per eligible slot.
Default to offline fixtures, bind follow-ups to reviewed reports and refuse repeat dispatch.
- Create: `tests/14-interface-runner.sh`
Exercise synthetic failures and the complete simulated matrix without contacting a provider.
- Create: `documents/10-interface-runner.md`
Document operator controls, retained evidence and budget limits.

## TASK-OUTPUT
Report simulated results separately from any future authorized model evaluation.

## TASK-CONTEXT
No billable dispatch, new role registration, distribution changes or personal configuration changes.

## TASK-FILES
| Operation | Path |
|---|---|
| create | `tools/interface-runner.py` |
| create | `tools/interface-pi.mjs` |
| create | `tests/14-interface-runner.sh` |
| create | `documents/10-interface-runner.md` |

## TASK-VERIFY
- Run: `make test` and `CHECK_PI_OFFLINE=yes sh tests/14-interface-runner.sh` separately.
- Expected: offline checks pass including all eight simulated slots and refusal of mismatched parents.

OUTPUT: Report the offline evidence and live approval boundary.
