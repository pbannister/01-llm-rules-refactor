# Task: Verify interactive OpenCode file permissions

## TASK-DESCRIPTION

- Modify: `tests/opencode-integration.sh`
Exercise the standalone interactive command in a private pseudo-terminal with the existing loopback provider and path-only requests.
- Modify: `tests/03-artifacts-check.sh`
Validate this plan.
- Modify: `README.md`
Describe terminal prerequisites.
- Modify: `prompts/prompts-features/03-harness-startup-injection.md`
Update the native evidence matrix.

## TASK-OUTPUT

Report observed tool results by role and mode.

## TASK-FILES

| Operation | Path |
|---|---|
| modify | `tests/opencode-integration.sh` |
| modify | `tests/03-artifacts-check.sh` |
| modify | `README.md` |
| modify | `prompts/prompts-features/03-harness-startup-injection.md` |

## TASK-VERIFY

- Run: `sh tests/opencode-integration.sh` and `sh tests/03-artifacts-check.sh`.
- Expected: exit 0 with ten terminal and ten headless checks.

## TASK-FEATURES

- `prompts/prompts-features/03-harness-startup-injection.md`

## TASK-ACCEPTANCE

- `HARNESS-INJECT-R005`

OUTPUT: Report permission evidence.
