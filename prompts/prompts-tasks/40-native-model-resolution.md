# Task: Resolve model preferences from native harness settings

## TASK-DESCRIPTION

- Create: `scripts/model_resolve.py`
Resolve one literal model from explicit options, native user preferences or the role tier environment variable.
Read OpenCode JSONC agent settings and supported Cordis default model patches as data only.
- Modify: `bin/harness-launch.sh`
Use the same resolver for previews and authorized execution without changing eligibility checks.
- Modify: `MANIFEST`
Ship the resolver in verified rules installations.
- Modify: `tests/04-harness-launch.sh`
Exercise precedence, OpenRouter aliases, malformed inputs, role isolation and both modes through the installed launcher.
- Modify: `tests/03-artifacts-check.sh`
Validate this task.
- Modify: `README.md`
Document supported preference sources, limitations and examples.
- Modify: `prompts/prompts-features/03-harness-startup-injection.md`
Specify model resolution and trust boundaries.

## TASK-OUTPUT

Report the active Writer preference and verification results without launching a live evaluation.

## TASK-CONTEXT

<constraint>
Use private configuration fixtures and preserve operator settings, previously approved archives and the provider-neutral profiles.
</constraint>

## TASK-FILES

| Operation | Path |
|---|---|
| create | `scripts/model_resolve.py` |
| modify | `bin/harness-launch.sh` |
| modify | `MANIFEST` |
| modify | `tests/04-harness-launch.sh` |
| modify | `tests/03-artifacts-check.sh` |
| modify | `README.md` |
| modify | `prompts/prompts-features/03-harness-startup-injection.md` |

## TASK-VERIFY

- Run: `make test` and `make test-integration`.
- Expected: portable and native checks pass without contacting a model provider.

## TASK-FEATURES

- `prompts/prompts-features/03-harness-startup-injection.md`

## TASK-ACCEPTANCE

- `HARNESS-INJECT-R002`
- `HARNESS-INJECT-R005`
- `HARNESS-INJECT-R006`
- `HARNESS-INJECT-R009`

OUTPUT: Report resolution precedence and remaining live prerequisites.
