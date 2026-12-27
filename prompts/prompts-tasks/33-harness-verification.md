# Task: Separate portable, local harness and opt-in release checks

## TASK-DESCRIPTION

- Modify: `Makefile`
Add integration, explicitly authorized live and combined targets while keeping the portable target independent.
- Create: `tests/opencode-integration.sh`
Test the rendered agent with the installed OpenCode V2 standalone binary, a disposable local scripted provider, isolated HOME and worktree, default and custom state paths and real tool results.
Exercise exact reads, denied neighboring environment reads and denied state edits for each role without providing state contents to the request.
- Create: `tests/release-live.sh`
Require explicit authorization, supplied release archives and approved pins for cold installation and verified reuse in a disposable cache.
Keep paid model evaluations separately authorized.
- Modify: `adapters/opencode/render.sh`
Align the rendered V2 permissions with observed local behavior if required.
- Modify: `adapters/opencode/launch.sh`
Align private configuration selection with the installed CLI if required.
- Modify: `tests/03-artifacts-check.sh`
Include this plan in validation.
- Modify: `README.md`
Document targets, prerequisites and limitations.
- Modify: `prompts/prompts-features/03-harness-startup-injection.md`
Record the capability matrix and precise evidence boundary.

## TASK-OUTPUT

Report actual integration results, pending prerequisites and offline regressions.

## TASK-CONTEXT

<constraint>
Use a loopback fixture only for model-free integration and never copy credentials, use paid providers or invent production pins.
</constraint>

## TASK-FILES

| Operation | Path |
|---|---|
| modify | `Makefile` |
| create | `tests/opencode-integration.sh` |
| create | `tests/release-live.sh` |
| modify | `adapters/opencode/render.sh` |
| modify | `adapters/opencode/launch.sh` |
| modify | `tests/03-artifacts-check.sh` |
| modify | `README.md` |
| modify | `prompts/prompts-features/03-harness-startup-injection.md` |

## TASK-VERIFY

- Run: `make test-integration` and `make test`.
- Expected: local integration and portable suites exit 0; `make test-live` refuses missing authorization.

## TASK-FEATURES

- `prompts/prompts-features/03-harness-startup-injection.md`

## TASK-ACCEPTANCE

- `HARNESS-INJECT-R005`
- `HARNESS-INJECT-R011`

OUTPUT: Report capability evidence and remaining live requirements.
