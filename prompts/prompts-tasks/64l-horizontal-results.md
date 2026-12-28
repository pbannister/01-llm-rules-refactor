# Task 64L: Compare four pinned reviewer message sequences

## TASK-DESCRIPTION
- Modify: `tools/interface-local.py`
Retain the verified message projection for the controller after offline client exit.
- Create: `tools/deepseek-budget.py`
- Create: `tools/interface-horizontal.py`
Reserve costs against the cumulative allowance, verify the pinned bodies and run the authorized eight initial requests in order without retries.
- Create: `tests/16-interface-horizontal.sh`
- Create: `documents/15-horizontal-results.md`
Test admission and accounting offline. Record costs, evidence, limitations and separate independent assessment materials.

## TASK-OUTPUT
Report actual usage counters and estimated costs. Keep raw records and assessments private.

## TASK-FILES
| Operation | Path |
|---|---|
| modify | `tools/interface-local.py` |
| create | `tools/deepseek-budget.py` |
| create | `tools/interface-horizontal.py` |
| create | `tests/16-interface-horizontal.sh` |
| create | `documents/15-horizontal-results.md` |

## TASK-VERIFY
- Run: `make test` and `TMPDIR=/tmp/opencode CHECK_LOCAL_HARNESSES=yes sh tests/15-interface-local.sh` offline. Check retained digests and ledger totals.
- Expected: original client baselines preserved, one disposition per slot, no repeat requests and no unresolved reservations after validated responses.

OUTPUT: Report observations separately from human acceptance.
