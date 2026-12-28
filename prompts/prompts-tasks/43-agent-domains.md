# Task: Use one-word domains for harness agent IDs

## TASK-DESCRIPTION

- Modify: `bin/harness-launch.sh`
Select `agent-prose-writer` for Writer and `agent-project-<role>` for Supervisor, Planner, Implementor and Recorder.
Keep logical roles, native model keys and permissions unchanged.
- Modify: `tests/04-harness-launch.sh`
Check all five IDs and isolate the new Writer preference from bare and previous IDs.
- Modify: `tests/opencode-integration.sh`
Verify headless selection and terminal defaults under the new IDs.
- Modify: `tests/dsh-integration.sh`
Verify the renamed web presets and unchanged headless permissions.
- Modify: `tests/03-artifacts-check.sh`
Validate this plan.
- Modify: `prompts/prompts-features/03-harness-startup-injection.md`
Define the domain mapping at the harness boundary.
- Modify: `README.md`
Document preference migration, model selection by role and the explicit `dsh` profile default.

## TASK-OUTPUT

Report the identifiers, configuration guidance and verification results.
Leave operator settings and approved pilot pins unchanged.

## TASK-FILES

| Operation | Path |
|---|---|
| modify | `bin/harness-launch.sh` |
| modify | `tests/04-harness-launch.sh` |
| modify | `tests/opencode-integration.sh` |
| modify | `tests/dsh-integration.sh` |
| modify | `tests/03-artifacts-check.sh` |
| modify | `prompts/prompts-features/03-harness-startup-injection.md` |
| modify | `README.md` |

## TASK-VERIFY

- Run: `make test` and `make test-integration`.
- Expected: both exit 0 with the identifier checks and all 40 native permission combinations passing.

## TASK-FEATURES

- `prompts/prompts-features/03-harness-startup-injection.md`

## TASK-ACCEPTANCE

- `HARNESS-INJECT-R005`
- `HARNESS-INJECT-R006`

OUTPUT: Report identifiers, configuration guidance and results, ending with the `VERIFICATION:` line.
