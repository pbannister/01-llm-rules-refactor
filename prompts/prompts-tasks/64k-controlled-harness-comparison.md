# Task 64K: Prepare a controlled comparison of harness messages

## TASK-DESCRIPTION
- Modify: `tools/interface-local.py`
Exercise the frozen reviewer input with disposable controlled configurations for OpenCode, dsh and Aider. Verify normalized request bodies offline and retain the original probe.
- Modify: `tests/15-interface-local.sh`
Verify controls, rejected changes, previous fingerprints and synthetic answer handling.
- Create: `documents/14-controlled-harness-comparison.md`
Record effective differences, limitations, a priced comparison and the separate live authorization boundary.

## TASK-OUTPUT
Report the controlled observations and proposed trial budget. No paid requests, personal configuration changes or publication.

## TASK-FILES
| Operation | Path |
|---|---|
| modify | `tools/interface-local.py` |
| modify | `tests/15-interface-local.sh` |
| create | `documents/14-controlled-harness-comparison.md` |

## TASK-VERIFY
- Run: `make test` and `TMPDIR=/tmp/opencode CHECK_LOCAL_HARNESSES=yes sh tests/15-interface-local.sh`
- Expected: preserved native baselines, one controlled synthetic review per client, zero tool definitions and validated body fingerprints.

OUTPUT: Keep observations separate from future authorization and assessment.
