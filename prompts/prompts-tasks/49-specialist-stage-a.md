# Task: Run Stage A specialist evaluations

## TASK-DESCRIPTION

- Modify: `documents/02-rule-ownership.md`
Record observations from one authorized headless run per harness for cases 15–18 with the approved development pins and selected native preferences.
Preserve failed attempts, avoid retries and keep human decisions pending. Exclude case 19 and consumer pilot sessions.
- Modify: `tests/03-artifacts-check.sh`
Validate this plan without invoking models.

## TASK-OUTPUT

Report launcher results, artifact discrepancies and evidence locations for human scoring.

## TASK-FILES

| Operation | Path |
|---|---|
| modify | `documents/02-rule-ownership.md` |
| modify | `tests/03-artifacts-check.sh` |

## TASK-VERIFY

- Run: `sh tests/03-artifacts-check.sh` and compare retained snapshots, action extracts, response artifacts and launcher statuses for the eight attempts.
- Expected: the plan passes and each observed outcome is traceable without rerunning a worker.

OUTPUT: Report Stage A evidence and outstanding human decisions.
