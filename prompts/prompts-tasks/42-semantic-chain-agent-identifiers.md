# Task: Use semantic-chain agent identifiers in OpenCode and DeepSeek Harness

## TASK-DESCRIPTION

Give each harness-facing identifier three parts: `agent` for the kind, `project-rules` for the owning framework and the logical role for the specialization.
Keep the existing logical role names throughout the shared workflow.

| Logical role | OpenCode agent ID and `dsh` web preset ID |
|---|---|
| `supervisor` | `agent-project-rules-supervisor` |
| `planner` | `agent-project-rules-planner` |
| `implementor` | `agent-project-rules-implementor` |
| `writer` | `agent-project-rules-writer` |
| `recorder` | `agent-project-rules-recorder` |

- Modify: `bin/harness-launch.sh`
Derive the harness ID once from the validated logical role and pass both values to the appropriate consumers.
Use the same ID for previews, interactive launches and headless OpenCode `--agent` selection.
- Modify: `scripts/model_resolve.py`
Read only `agents.<harness-id>.model` for the selected OpenCode role.
Ignore unrelated bare IDs such as `writer` even when the prefixed entry is absent.
Preserve explicit overrides, native preference precedence, tier fallback and the `dsh` profile-wide default.
- Modify: `adapters/opencode/render.sh`
Use the harness ID for the sole generated `agents` key and `default_agent`.
Continue deriving permissions from the logical role.
- Modify: `adapters/dsh/render.sh`
Use the harness ID for the selectable web preset and `preset-<harness-id>` for its Cordis row.
Keep the headless persona and logical permission policy intact.
- Modify: `tests/04-harness-launch.sh`
Assert the five exact IDs across both modes through the installed launcher.
Test conflicting bare and prefixed preferences, bare-only settings, missing settings, tier fallback and explicit overrides.
Verify that a bare agent cannot supply the model, system prompt or permissions of a framework agent.
- Modify: `tests/opencode-integration.sh`
Exercise prefixed headless selection and terminal defaults for every role with default and custom state paths.
Include an unrelated bare agent in a disposable configuration to test isolation.
- Modify: `tests/dsh-integration.sh`
Select the prefixed web presets and retain native permission checks in both modes.
- Modify: `tests/03-artifacts-check.sh`
Include this specification in the plan fixtures.
- Modify: `prompts/prompts-features/03-harness-startup-injection.md`
Document the identifier mapping, model lookup and boundaries between logical roles, harness IDs and native schema keys.
- Modify: `README.md`
Show the five identifiers and a before-and-after OpenCode Writer preference using the unchanged `model` key.
Explain how to migrate framework entries without renaming unrelated agents and how to preview the result before dispatch.

## TASK-OUTPUT

Report changed filenames, migration instructions, collision checks and native verification results in that order.
End with a `VERIFICATION:` line.

## TASK-CONTEXT

<constraint>
Keep `--role writer`, profile keys, model tiers, role module paths, episode state, gate names and workflow commands unchanged.
Preserve native schema fields such as `model`, `agents` and `default_agent`.
Use disposable settings and scripted loopback providers for verification.
Leave operator configuration, approved pins, historical evaluations and existing archives unchanged.
Do not launch a live evaluation or begin the Phase 6 pilot.
</constraint>

## TASK-FILES

| Operation | Path |
|---|---|
| modify | `bin/harness-launch.sh` |
| modify | `scripts/model_resolve.py` |
| modify | `adapters/opencode/render.sh` |
| modify | `adapters/dsh/render.sh` |
| modify | `tests/04-harness-launch.sh` |
| modify | `tests/opencode-integration.sh` |
| modify | `tests/dsh-integration.sh` |
| modify | `tests/03-artifacts-check.sh` |
| modify | `prompts/prompts-features/03-harness-startup-injection.md` |
| modify | `README.md` |

## TASK-VERIFY

- Run: `make test`.
- Expected: exit 0 with the plan, exact identifier mapping, model precedence and collision checks passing.
- Run: `make test-integration`.
- Expected: exit 0 with all 40 combinations of five roles, two state paths, two modes and two harnesses passing.

## TASK-FEATURES

- `prompts/prompts-features/03-harness-startup-injection.md`

## TASK-ACCEPTANCE

- `HARNESS-INJECT-R002`
- `HARNESS-INJECT-R005`
- `HARNESS-INJECT-R006`
- `HARNESS-INJECT-R009`

OUTPUT: Report changed filenames, migration instructions, collision checks and native results, ending with the `VERIFICATION:` line.
