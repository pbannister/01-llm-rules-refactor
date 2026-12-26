# Prompts index

Project-local rules, terminology, feature specifications, task specifications, and episode plans for `01-llm-rules-refactor` live in this directory.
The shared role corpus under construction lives at the repository root (`common/`, `roles/`, `profiles/`, `capabilities/`, `flavors/`, `adapters/`, `scripts/`, and `bin/`).

## Directory layout

- `10-project.md` — declared repository structure, role byte budgets, and authoring rules.
- `common/03-glossary.md` — project terminology; defines terms and states no rule.
- `features/` — capability requirement specifications following `../00-project-rules/prompts/how-to-write-features.md`.
- `tasks/` — bounded executable work orders following `../00-project-rules/prompts/how-to-write-tasks.md`.
- `episodes/` — seed episode plan and dispatched episode files following `../00-project-rules/prompts/how-to-write-episodes.md`.

## Loading order

Follow `AGENTS.md` and `01-plan.md`:

1. Read `AGENTS.md`, `01-plan.md`, and `prompts/10-project.md`.
2. Read the active task in `prompts/tasks/` and only the feature files listed in its `TASK-FEATURES` section (plus transitive dependencies).
3. Load `prompts/common/03-glossary.md` when a term's definition decides the work.
