# Task: Verify the approved native model resolution candidate

## TASK-DESCRIPTION

- Modify: `documents/03-candidate-verification.md`
Append the approved source, pin and cache evidence for the native model resolver.
- Modify: `tests/03-artifacts-check.sh`
Validate this plan.

## TASK-OUTPUT

Report the approved cache verification before the blind evaluation.

## TASK-FILES

| Operation | Path |
|---|---|
| modify | `documents/03-candidate-verification.md` |
| modify | `tests/03-artifacts-check.sh` |

## TASK-VERIFY

- Run: `sh tests/03-artifacts-check.sh` and `make test-live` with the approved archives.
- Expected: plan validation and both cold and warm checks exit 0.

## TASK-FEATURES

- `prompts/prompts-features/03-harness-startup-injection.md`

## TASK-ACCEPTANCE

- `HARNESS-INJECT-R011`

OUTPUT: Report verification evidence.
