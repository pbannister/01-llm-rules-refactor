# Task 64B: Compare interface review inputs, tools and versions

## TASK-DESCRIPTION
- Create: `documents/09-interface-comparison.md`
Prepare a costed experiment following `documents/08-harness-comparison.md` after 64A.
List eligible arms, input digests, versions, route constraints, controls, repetitions, session and request ceilings, estimated cost and stop conditions.
Include an original versus revised input comparison, a direct provider control, a lighter client or loop, and horizontal candidates OpenCode, dsh, Pi and Aider.
Specify the old versus candidate revision check and rollback criteria.
Record unsupported combinations and separate provider changes from tool changes.
- Create: `tests/13-interface-comparison.sh`
Exercise synthetic response replay and verify request and evidence isolation offline.
- Create: `tools/interface-comparison.py`
Prepare offline trial records and classify synthetic responses without network access, model calls or executing generated commands.
Support explicit missing reports and distinguish text, tool markup, structured requests, denials, empty output and truncation.

## TASK-OUTPUT
Report offline readiness and the exact proposed live matrix for authorization.
After separate approval, record only the authorized results, omissions, costs and outstanding human judgments in the comparison document.

## TASK-CONTEXT
Stop before installing tools, implementing a live adapter or making billable requests unless separately authorized.
Use only approved isolated runners and limits; mark missing adapters as prerequisites.
No automatic retries, replacement of historical attempts or redistribution of assessment materials.
Preserve the frozen case and first reports; send each eligible reviewer only its own report and the follow-up trace in round two.
Keep incomplete pairs visible and withhold a follow-up after any missing or irrelevant report.
Leave behavioral acceptance, agent registration and architecture selection to the human.

## TASK-FILES
| Operation | Path |
|---|---|
| create | `documents/09-interface-comparison.md` |
| create | `tests/13-interface-comparison.sh` |
| create | `tools/interface-comparison.py` |

## TASK-VERIFY
- Run: `make test`
- Expected: offline replay distinguishes output types, preserves failed attempts and blocks invalid follow-ups without external calls.

OUTPUT: Report offline checks, approval boundary and any separately authorized observations.
