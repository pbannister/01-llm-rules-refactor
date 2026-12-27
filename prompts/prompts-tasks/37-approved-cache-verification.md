# Task: Verify approved candidates in a private cold and warm cache

## TASK-DESCRIPTION

- Modify: `tests/03-artifacts-check.sh`
Validate this plan.
- Create: `documents/03-candidate-verification.md`
Record the reviewed source revisions, exact approved pins, verification results, approval scope and remaining Writer prerequisites.

## TASK-OUTPUT

Report cold installation and unchanged warm reuse for the approved local candidates only.
Keep all installations under disposable test state and do not launch a live model.

## TASK-FILES

| Operation | Path |
|---|---|
| modify | `tests/03-artifacts-check.sh` |
| create | `documents/03-candidate-verification.md` |

## TASK-VERIFY

- Run: `make test-all` with the operator-approved candidate pins and archives and scoped release-test approval.
- Expected: portable and native checks pass, both cold installations verify and the warm installations remain unchanged.

## TASK-FEATURES

- `prompts/prompts-features/03-harness-startup-injection.md`

## TASK-ACCEPTANCE

- `HARNESS-INJECT-R011`

OUTPUT: Report approved candidate verification separately from human evaluation.
