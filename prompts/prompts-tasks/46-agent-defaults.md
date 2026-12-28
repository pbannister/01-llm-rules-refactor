# Task: Add a shared OpenCode model preference

## TASK-DESCRIPTION

- Modify: `scripts/model_resolve.py`
Use the shared model only when neither global file supplies the selected agent's model.
- Modify: `tests/04-harness-launch.sh`
Check precedence, conflicts, malformed settings and isolation in disposable homes.
- Modify: `tests/03-artifacts-check.sh`
Include this task in plan validation.
- Modify: `README.md`
- Modify: `prompts/prompts-features/03-harness-startup-injection.md`
Document the launcher convention and preserve existing tier and dsh behavior.

## TASK-OUTPUT

Report precedence and verification.

## TASK-FILES

| Operation | Path |
|---|---|
| modify | `scripts/model_resolve.py` |
| modify | `tests/04-harness-launch.sh` |
| modify | `tests/03-artifacts-check.sh` |
| modify | `README.md` |
| modify | `prompts/prompts-features/03-harness-startup-injection.md` |

## TASK-VERIFY

- Run: `make test` and `git diff --check`.
- Expected: both exit 0 and only the selected agent appears in rendered configuration.

OUTPUT: Report precedence and checks, ending with the `VERIFICATION:` line.
