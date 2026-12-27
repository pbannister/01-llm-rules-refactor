# 01 — LLM Bootstrap Driver (Phases 1 and 2)

This file drives an LLM coding session executing the bootstrap stages of `01-llm-rules-refactor`.
For human-oriented architectural rationale and the seven-phase roadmap, read `documents/01-plan-start.md`.

Phases 1–5 build the framework under this driver and the authorized tasks.
Use isolated consumer fixtures for gate tests; the framework's own orientation file and initial Git state are outside the consumer contract.
Mandatory operational gates begin with the Phase 6 consumer pilot.
Establish the initial planning commit after ratification and explicit commit authorization.

## 1. Session orientation and authority

Read these files in order before executing work:

1. `AGENTS.md` — repository orientation and command entry points.
2. `prompts/10-project.md` — declared repository structure, byte budgets, and house rules.
3. `TODO.md` — current phase status; select only the task authorized by the human or by `Execute the next TODO task`.
4. The dispatched task in `prompts/prompts-tasks/` and every feature listed in its `TASK-FEATURES` section (`prompts/prompts-features/`).

Reference sources outside this repository are read-only inputs:

- `../00-project-rules/` — upstream shared contract, workflow, conventions, task/feature schemas, prose prompts, and record schemas being refactored.
- `../00-guidance-writing/` — upstream technical writing checklist and guidance modules bridged by `prompts/prompts-roles/30-rules-writer.md`.
- `$HOME/sources/deepseek-harness/` — upstream DeepSeek Harness (`dsh`) CLI and Cordis preset schemas targeted by `adapters/dsh/`.

Never modify files in `../00-project-rules/`, `../00-guidance-writing/`, or `$HOME/sources/deepseek-harness/` during bootstrap tasks in this repository.

## 2. Confirmed naming and layout invariants

Apply these confirmed names across every task, script, and test:

- **Role rule files (`prompts/prompts-roles/`):**
    - `prompts/prompts-roles/00-rules-supervisor.md` (at most 3,072 bytes and fewer than 50 lines)
    - `prompts/prompts-roles/10-rules-planner.md` (at most 10,240 bytes)
    - `prompts/prompts-roles/20-rules-implementor.md` (at most 14,336 bytes)
    - `prompts/prompts-roles/30-rules-writer.md` (at most 8,192 bytes)
    - `prompts/prompts-roles/40-rules-recorder.md` (at most 6,144 bytes)
- **Shared kernel (`prompts/prompts-common/`):**
    - `prompts/prompts-common/00-rules-kernel.md` (at most 2,048 bytes)
- **Deterministic phase gate (`scripts/`):**
    - `scripts/artifacts-check.sh` supporting phases `plan`, `implement`, `write`, and `record`.
- **Startup composer and launcher:**
    - `scripts/manifest-parse.sh`
    - `scripts/episode-read.sh`
    - `scripts/bundle-resolve.sh`
    - `scripts/episode-state.sh`
    - `scripts/rules-compose.sh`
    - `bin/harness-launch.sh`
- **Default consumer artifact paths:**
    - `skills.in/<name>.lock` for tracked pins and `$HOME/.cache/project-skills/skill-<name>-v<version>/` for named bundles.
    - `TODO.md` at repository root
    - `prompts/prompts-tasks/<NN>-<name>.md` for conforming task specifications
    - `records/<NN>-<episode>.md` (or `records/<YYYY-MM-DD>-<NN>-<episode>.md`) for outcome, incident, and handoff records
    - `logs/harness/active-episode.env` for untracked episode handoff state, with `artifact_dir: "work/"` supported as an explicit `AGENTS.md` override.

## 3. Bootstrap execution order

Execute bootstrap work one conforming task at a time:

1. **Task 01 (`prompts/prompts-tasks/01-scaffold-and-budget-tests.md`):**
   Build `Makefile`, `MANIFEST`, `tools/rules-test.sh`, `tests/lib/test_helpers.sh`, `tests/00-manifest.sh`, and `tests/01-role-budgets.sh` so manifest completeness, role byte caps, `<50`-line supervisor limit, and single-home rule markers are enforced mechanically before rule extraction starts.
2. **Task 02 (`prompts/prompts-tasks/02-kernel-and-recorder.md`):**
    Extract the kernel and Recorder and start the ownership inventory.
3. **Task 03 (`prompts/prompts-tasks/03-manifest-and-state-readers.md`):**
    Implement restricted YAML configuration parsing and read-only episode state validation.
4. **Task 04 (`prompts/prompts-tasks/04-phase-artifact-gates.md`):**
    Implement the four gates and exercise isolated consumer fixtures using the shared readers.
5. **Task 05 onward (drafted from `TODO.md` Phase 3 onward per `prompts/prompts-episodes/02-episode-plan.md`):**
   Draft each conforming task under `prompts/prompts-tasks/<NN>-<name>.md` and ratify with the human before implementation when invoked via `Execute the next TODO task`.

## 4. Non-negotiable execution rules for every bootstrap task

- Declare all file operations including tests in the active task's `TASK-DESCRIPTION` and `TASK-FILES`; only authorized `TODO.md` status updates are exempt.
- Write one sentence per line in Markdown prose and use 4-space indentation in Markdown lists and shell scripts where configurable.
- Write workspace-relative or `$HOME`-relative paths; never commit an absolute home path.
- Ensure every shell script runs unattended (`set -eu`, never reading standard input) and writes test scratch files only under `tests.out/<test-name>/`.
- Run the task's `TASK-VERIFY` command and end the response with `VERIFICATION: <command> -> <result>`.
