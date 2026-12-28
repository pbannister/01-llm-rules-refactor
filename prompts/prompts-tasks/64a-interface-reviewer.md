# Task 64A: Specify and test the evidence-only interface reviewer

## TASK-DESCRIPTION
- Create: `interface-dev/agents/interface-reviewer.md`
Define a portable advisory role for reviewing supplied evidence in prose.
Distinguish descriptions, static images, recordings, source and authorized runtime observations.
For the text exercise use only supplied evidence, request no tools and make no changes.
Follow the person's goal, link findings to observations, separate inference from unknowns and check for contradictions before delivery.
Preserve prior findings and revise them only as new evidence warrants.
- Modify: `interface-dev/README.md`
- Modify: `tools/interface-walkthrough.py`
Expose the role and frozen request as distinct, explicitly selected inputs for offline comparison.
Preserve existing extraction and never insert facilitator material, case answers or scores into the role.
- Modify: `tests/12-interface-guidance.sh`
Check deterministic composition, packet isolation, compatibility with both original requests and rejection of invalid follow-up inputs.

## TASK-OUTPUT
Report the role path, request digests, offline results and unresolved evidence limits.

## TASK-CONTEXT
Use `documents/08-harness-comparison.md` for experiment design only.
This task neither registers a ninth agent nor changes the approved bundles or any runtime configuration.
No live calls or installations.

## TASK-FILES
| Operation | Path |
|---|---|
| create | `interface-dev/agents/interface-reviewer.md` |
| modify | `interface-dev/README.md` |
| modify | `tools/interface-walkthrough.py` |
| modify | `tests/12-interface-guidance.sh` |

## TASK-VERIFY
- Run: `make test`
- Expected: both historical packets reproduce byte for byte and the opt-in role contains no case-specific answers or evaluation criteria.

OUTPUT: Report offline evidence and limits.
