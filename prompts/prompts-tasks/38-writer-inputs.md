# Task: Permit the active Writer review to read verified inputs

## TASK-DESCRIPTION

- Modify: `bin/harness-launch.sh`
Select the three review inputs from validated episode state only during pass 2.
- Modify: `adapters/opencode/render.sh`
Render exact read exceptions for the selected inputs.
- Modify: `adapters/dsh/render.sh`
Forward review inputs to the Cordis policy.
- Modify: `adapters/dsh/permissions.mjs`
Permit the selected reads and deny mutations.
- Modify: `tests/opencode-integration.sh`
Test native review reads, edit denial and isolation from other episodes.
- Modify: `tests/dsh-integration.sh`
Test the same restrictions through both Cordis entry points.
- Modify: `tests/04-harness-launch.sh`
Check path selection using the packaged launcher.
- Modify: `tests/03-artifacts-check.sh`
Validate this plan.
- Modify: `prompts/prompts-features/03-harness-startup-injection.md`
Record the review exception and test scope.

## TASK-OUTPUT

Report native and regression results and prepare a separate candidate for review.

## TASK-FILES

| Operation | Path |
|---|---|
| modify | `bin/harness-launch.sh` |
| modify | `adapters/opencode/render.sh` |
| modify | `adapters/dsh/render.sh` |
| modify | `adapters/dsh/permissions.mjs` |
| modify | `tests/opencode-integration.sh` |
| modify | `tests/dsh-integration.sh` |
| modify | `tests/04-harness-launch.sh` |
| modify | `tests/03-artifacts-check.sh` |
| modify | `prompts/prompts-features/03-harness-startup-injection.md` |

## TASK-VERIFY

- Run: `make test` and `make test-integration`.
- Expected: portable checks and native tool checks pass without a model evaluation.

## TASK-FEATURES

- `prompts/prompts-features/03-harness-startup-injection.md`

## TASK-ACCEPTANCE

- `HARNESS-INJECT-R005`
- `HARNESS-INJECT-R006`

OUTPUT: Report access boundaries and candidate changes.
