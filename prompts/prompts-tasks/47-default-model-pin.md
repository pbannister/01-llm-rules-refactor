# Task: Prepare the shared model fallback candidate

## TASK-DESCRIPTION

- Modify: `documents/03-candidate-verification.md`
Record the candidate, comparison with the approved pair and native model preflight. Verify cache reuse only after exact pin approval.
- Modify: `tests/03-artifacts-check.sh`
Validate this plan.

## TASK-OUTPUT

Report the proposed pin and distinguish offline checks from live evaluation.

## TASK-FILES

| Operation | Path |
|---|---|
| modify | `documents/03-candidate-verification.md` |
| modify | `tests/03-artifacts-check.sh` |

## TASK-VERIFY

- Run: `make test` and compare duplicate builds from the recorded source with the approved pair.
- Expected: portable suites pass, the guidance archive is unchanged and only the rules resolver changes outside version and checksum metadata.
- Run: Resolve native preferences for all eight agents without overrides or provider calls.
- Expected: report any missing preferences separately by harness and mode.

OUTPUT: Report verification evidence and outstanding approvals.
