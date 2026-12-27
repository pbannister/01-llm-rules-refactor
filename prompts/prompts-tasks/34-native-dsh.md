# Task: Check native DeepSeek Harness tool permissions

## TASK-DESCRIPTION

- Create: `adapters/dsh/permissions.mjs`
Restrict native dispatch to project file operations for the selected role.
- Modify: `adapters/dsh/render.sh`
Mount the policy for web and headless profiles.
- Modify: `bin/harness-launch.sh`
Pass the physical root to the adapter.
- Modify: `MANIFEST`
Ship the policy.
- Create: `tests/dsh-integration.sh`
Check the installed binary with private settings and scripted loopback responses.
- Modify: `Makefile`
Run both native checks.
- Modify: `tests/03-artifacts-check.sh`
Validate this plan.
- Modify: `tests/04-harness-launch.sh`
Expect the installed provider's declared-route reasoning setting.
- Modify: `README.md`
Document native requirements.
- Modify: `prompts/prompts-features/03-harness-startup-injection.md`
Record observed enforcement boundaries.

## TASK-OUTPUT

Report observed file operations and profile composition.

## TASK-FILES

| Operation | Path |
|---|---|
| create | `adapters/dsh/permissions.mjs` |
| modify | `adapters/dsh/render.sh` |
| modify | `bin/harness-launch.sh` |
| modify | `MANIFEST` |
| create | `tests/dsh-integration.sh` |
| modify | `Makefile` |
| modify | `tests/03-artifacts-check.sh` |
| modify | `tests/04-harness-launch.sh` |
| modify | `README.md` |
| modify | `prompts/prompts-features/03-harness-startup-injection.md` |

## TASK-VERIFY

- Run: `make test-integration` and `make test`.
- Expected: exit 0 without model credentials.

## TASK-FEATURES

- `prompts/prompts-features/03-harness-startup-injection.md`

## TASK-ACCEPTANCE

- `HARNESS-INJECT-R006`
- `HARNESS-INJECT-R009`

OUTPUT: Report permission evidence and remaining limits.
