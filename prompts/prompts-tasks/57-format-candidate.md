# Task: Verify the project review format candidate

## TASK-DESCRIPTION
- Modify: `documents/03-candidate-verification.md`
Record the approved archives and cold and warm verification results.
- Modify: `tests/fixtures/specialists/prepare.py`
- Modify: `prompts/prompts-gates/gates-behavior/README.md`
Select rules 2026-12-27.8 with unchanged guidance for new isolated fixtures.

## TASK-OUTPUT
Report cache and fixture verification separately from behavioral results.

## TASK-FILES
| Operation | Path |
|---|---|
| modify | `documents/03-candidate-verification.md` |
| modify | `tests/fixtures/specialists/prepare.py` |
| modify | `prompts/prompts-gates/gates-behavior/README.md` |

## TASK-VERIFY
- Run: `make test-live` on the approved pair and prepare case 15 offline.
- Expected: both cold and warm installs verify and the two adapter previews agree.

OUTPUT: Report verification.
