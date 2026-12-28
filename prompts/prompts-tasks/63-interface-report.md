# Task: Define the interface review report and facilitator assessment

## TASK-DESCRIPTION
- Create: `interface-dev/checklist/interface-review.md`
- Modify: `interface-dev/README.md`
- Modify: `interface-dev/guidance/08-evaluation-and-testing.md`
Provide a reusable advisory report with evidence references and stable findings.
- Create: `documents/06-interface-assessment.md`
- Modify: `documents/05-interface-review.md`
Separate assessment criteria and worked rounds from reviewer materials.
- Modify: `tests/12-interface-guidance.sh`
Check the report structure, example references and packet separation.

## TASK-OUTPUT
Report rehearsal results separately from independent human calibration.

## TASK-FILES
| Operation | Path |
|---|---|
| create | `interface-dev/checklist/interface-review.md` |
| modify | `interface-dev/README.md` |
| modify | `interface-dev/guidance/08-evaluation-and-testing.md` |
| create | `documents/06-interface-assessment.md` |
| modify | `documents/05-interface-review.md` |
| modify | `tests/12-interface-guidance.sh` |

## TASK-VERIFY
- Run: `make test`
- Expected: both worked reports preserve finding IDs and reviewer packets omit the assessment.

OUTPUT: Report verification.
