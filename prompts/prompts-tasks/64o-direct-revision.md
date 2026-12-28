# Task 64O: Compare direct revision with a separate critique

## TASK-DESCRIPTION
- Create: `interface-dev/agents/interface-direct-revision.md`
- Modify: `interface-dev/README.md`
- Create: `tools/interface-direct-revision.py`
- Modify: `tests/16-interface-horizontal.sh`
- Create: `documents/18-direct-revision.md`
Apply the verification checklist directly to each original case 21 draft. Preserve prior records, separate scoring from generation and use the cumulative allowance without retries.

## TASK-OUTPUT
Compare matched findings and costs. Prepare private assessment copies of all three versions.

## TASK-FILES
| Operation | Path |
|---|---|
| create | `interface-dev/agents/interface-direct-revision.md` |
| modify | `interface-dev/README.md` |
| create | `tools/interface-direct-revision.py` |
| modify | `tests/16-interface-horizontal.sh` |
| create | `documents/18-direct-revision.md` |

## TASK-VERIFY
- Run: `make test` and reconcile retained requests, reports and costs offline.
- Expected: four distinct results, correct parent roles and drafts, no critique in the user payload, duplicate and oversized slots refused.

OUTPUT: Report provisional findings separately from human acceptance.
