# Task: Verify the revised Writer permissions candidate

## TASK-DESCRIPTION

- Modify: `documents/03-candidate-verification.md`
Preserve the original verification and append the revised rules approval, archive comparison and cold and warm results.
- Modify: `tests/03-artifacts-check.sh`
Validate this plan.

## TASK-OUTPUT

Report revised cache verification and keep the deferred model evaluation unscored.

## TASK-FILES

| Operation | Path |
|---|---|
| modify | `documents/03-candidate-verification.md` |
| modify | `tests/03-artifacts-check.sh` |

## TASK-VERIFY

- Run: `sh tests/03-artifacts-check.sh` and `make test-live` with the approved revised pins and isolated HOME.
- Expected: exit 0 for plan validation and both cache checks.

## TASK-FEATURES

- `prompts/prompts-features/03-harness-startup-injection.md`

## TASK-ACCEPTANCE

- `HARNESS-INJECT-R011`

OUTPUT: Report approved cache evidence only.
