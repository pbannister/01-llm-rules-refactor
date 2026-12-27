# Task: Render verified role launches for both harnesses

## TASK-DESCRIPTION

- Modify: `bin/harness-launch.sh`
Add dry-run selection and shared profile, bundle and composition checks, writing private artifacts only beneath ignored state and reporting the literal command.
- Create: `adapters/opencode/render.sh`
Render one V2 primary agent with explicit model, file prompt and ordered permissions for the role and exact state path.
- Create: `adapters/opencode/launch.sh`
Invoke a fresh standalone OpenCode session with the rendered configuration.
- Create: `adapters/dsh/render.sh`
Render a Cordis patch for the selected role, including a complete persona, bounded ambient instructions, default model and web preset where requested.
Preserve local provider constraints.
- Create: `adapters/dsh/launch.sh`
Pass the selected patch to the requested dsh profile.
- Modify: `MANIFEST`
Include all four adapter files.
- Modify: `tests/04-harness-launch.sh`
Check commands, both rendering modes, scope, overrides, path rejection, selected prompt bytes and unchanged tracked files through the installed bootstrap.
- Modify: `tests/03-artifacts-check.sh`
Validate this plan.
- Modify: `README.md`
Document dry runs and model selection.
- Modify: `prompts/prompts-features/03-harness-startup-injection.md`
Record the adapter interface and enforcement matrix with limitations.

## TASK-OUTPUT

Report both rendered forms and evidence boundaries.

## TASK-CONTEXT

<constraint>
Do not start a model or claim runtime enforcement from fixture results.
</constraint>

## TASK-FILES

| Operation | Path |
|---|---|
| modify | `bin/harness-launch.sh` |
| create | `adapters/opencode/render.sh` |
| create | `adapters/opencode/launch.sh` |
| create | `adapters/dsh/render.sh` |
| create | `adapters/dsh/launch.sh` |
| modify | `MANIFEST` |
| modify | `tests/04-harness-launch.sh` |
| modify | `tests/03-artifacts-check.sh` |
| modify | `README.md` |
| modify | `prompts/prompts-features/03-harness-startup-injection.md` |

## TASK-VERIFY

- Run: `sh tests/04-harness-launch.sh` and `make test`.
- Expected: exit 0 including both offline renderers.

## TASK-FEATURES

- `prompts/prompts-features/03-harness-startup-injection.md`

## TASK-ACCEPTANCE

- `HARNESS-INJECT-R005`
- `HARNESS-INJECT-R006`
- `HARNESS-INJECT-R008`
- `HARNESS-INJECT-R009`

OUTPUT: Report adapter evidence and pending live checks.
