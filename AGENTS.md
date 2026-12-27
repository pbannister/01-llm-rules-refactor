# Agent Entry Point

This file is the entry point for a coding agent working in `01-llm-rules-refactor`.
It is orientation only: it points at the authoritative files and defines no rule of its own.

This repository authors and validates the multi-role refactoring of `00-project-rules` and its startup integration with `00-guidance-writing`, OpenCode V2, and DeepSeek Harness (`dsh`).

## Read First

- `01-plan.md` — bootstrap driver for an LLM session executing the initial refactoring tasks.
- `README.md` — repository overview, directory map, and canonical root files.
- `prompts/10-project.md` — repository structure declarations, role byte budgets, and authoring rules.
- `TODO.md` — phased task status (status, not authorization).

## Then

- Feature requirements referenced by the active task: `prompts/prompts-features/`.
- Task definitions: `prompts/prompts-tasks/` (conforming to `../00-project-rules/prompts/how-to-write-tasks.md`).
- Episode plan: `prompts/prompts-episodes/02-episode-plan.md`.
- Project-wide glossary: `prompts/03-glossary.md` (definitions only; defines no rule).
- Human architectural plan and rationale: `documents/01-plan-start.md`.
- Record conventions: `records/README.md`.

## Upstream Reference Corpora (Read-Only)

- `../00-project-rules/` — current shared rules corpus being partitioned into mutually exclusive role modules.
- `../00-guidance-writing/` — shared writing checklist and guidance modules wired into `prompts/prompts-roles/30-rules-writer.md`.
- `$HOME/sources/deepseek-harness/` — DeepSeek Harness (`dsh`) CLI and Cordis preset schemas.

## Commands

- `make test` — run `tools/rules-test.sh` (manifest integrity, role byte budgets, single-home checks, phase-gate fixtures, and launcher adapter checks; added in Task 01).
- `sh scripts/artifacts-check.sh <plan|implement|write|record>` — run the deterministic phase gate (planned for Task 04).
