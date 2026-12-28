# Task 64J: Measure direct response variability

## TASK-DESCRIPTION
- Create: `tools/interface-repeat.py`
- Modify: `tests/14-interface-runner.sh`
Use the authorized four initial requests only, in A B B A order under the pilot conditions, with a new ledger, no retries and an estimated USD 0.03 ceiling.
- Create: `documents/13-interface-repeat.md`
Record all scheduled trials. Compare completion, tool events, B heading compliance, unsupported claims, privacy, protected state, recovery and usable ending against the frozen case. Separate historical comparisons and human acceptance.

## TASK-OUTPUT
Report usage, variation and assessment limits. Retain all original evidence privately.

## TASK-FILES
| Operation | Path |
|---|---|
| create | `tools/interface-repeat.py` |
| modify | `tests/14-interface-runner.sh` |
| create | `documents/13-interface-repeat.md` |

## TASK-VERIFY
- Run: `python3 -IBS tools/interface-repeat.py` and `make test` offline. Check the retained request, response and provider identifier digests.
- Expected: original body fingerprints, unique attempts, no substitutions.

OUTPUT: Report the observations without promoting a role or authorizing more trials.
