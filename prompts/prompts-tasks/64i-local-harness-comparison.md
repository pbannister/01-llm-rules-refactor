# Task 64I: Compare three installed clients against a local provider

## TASK-DESCRIPTION
- Create: `tools/interface-local.py`
Capture sanitized request characteristics and distinguish synthetic review and title responses in disposable clients.
- Create: `tests/fixtures/interface-local-v1.json`
- Create: `tests/15-interface-local.sh`
Preserve a baseline and compare candidate revisions offline.
- Create: `documents/12-local-harness-comparison.md`
Document observations, confounders and a separately priced repeatability proposal.

## TASK-OUTPUT
Report protocol, tool exposure, request counts and limits. No provider dispatch or personal configuration changes.

## TASK-FILES
| Operation | Path |
|---|---|
| create | `tools/interface-local.py` |
| create | `tests/fixtures/interface-local-v1.json` |
| create | `tests/15-interface-local.sh` |
| create | `documents/12-local-harness-comparison.md` |

## TASK-VERIFY
- Run: `make test` and `TMPDIR=/tmp/opencode CHECK_LOCAL_HARNESSES=yes sh tests/15-interface-local.sh`
- Expected: synthetic response markers and sanitized request summaries match the reviewed baseline.

OUTPUT: Distinguish offline observations from human assessment and live inference.
