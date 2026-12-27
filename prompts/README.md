# Prompts index

Project-local rules, terminology, feature specifications, task specifications, and episode plans for `01-llm-rules-refactor` live in this directory.
The root `MANIFEST` distributes the shared kernel, roles, capabilities and flavors from this directory.

## Directory layout

- `03-glossary.md` — project-wide terminology; defines terms and states no rule.
- `10-project.md` — declared repository structure, role byte budgets, and authoring rules.
- `prompts-common/` — shared rule kernel for all roles.
- `prompts-roles/` — distributed role-specific instructions.
- `prompts-capabilities/` — optional artifact and execution rules for eligible roles.
- `prompts-flavors/` — optional naming and language conventions for the Implementor.
- [prompts-gates/](prompts-gates/README.md) — gate definitions and references, including [behavioral cases](prompts-gates/gates-behavior/README.md) for isolated sessions.
- `prompts-features/` — capability requirement specifications following `../00-project-rules/prompts/how-to-write-features.md`.
- `prompts-tasks/` — bounded executable work orders following `../00-project-rules/prompts/how-to-write-tasks.md`.
- `prompts-episodes/` — seed episode plan and dispatched episode files following `../00-project-rules/prompts/how-to-write-episodes.md`.

## Loading order

Follow `AGENTS.md` and `01-plan.md`:

1. Read `AGENTS.md`, `01-plan.md`, and `prompts/10-project.md`.
2. Read the active task in `prompts/prompts-tasks/` and only the feature files listed in its `TASK-FEATURES` section (plus transitive dependencies).
3. Consult `prompts/03-glossary.md` whenever a project term affects how a rule or task is interpreted.
