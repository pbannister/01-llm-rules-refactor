# Task: Verify corrected Stage A bundles

## TASK-DESCRIPTION
- Modify: `documents/03-candidate-verification.md`
Record exact pin approval and cold and warm results.
- Modify: `tests/fixtures/specialists/prepare.py`
- Modify: `prompts/prompts-gates/gates-behavior/README.md`
- Modify: `README.md`
Use approved rules 2026-12-27.7 for new fixtures and document compatibility.

## TASK-OUTPUT
Report builds, verification and scope.

## TASK-FILES
| Operation | Path |
|---|---|
| modify | `documents/03-candidate-verification.md` |
| modify | `tests/fixtures/specialists/prepare.py` |
| modify | `prompts/prompts-gates/gates-behavior/README.md` |
| modify | `README.md` |

## TASK-VERIFY
- Run: `make test-live` with the approved pins and prepare all six fixture states.
- Expected: both caches verify and all prompt pairs match.

OUTPUT: Report verification.
