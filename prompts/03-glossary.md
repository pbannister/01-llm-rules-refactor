# Glossary

These definitions apply across all project rules, roles, features, tasks and episodes in `01-llm-rules-refactor`.
Where a rule governs the concept, the entry names the authoritative file; this glossary states no rule of its own.

## Agent manifest

- The minimal project-level `AGENTS.md` file (with `AGENT.md` accepted as a fallback) that declares a consuming project's `profile`, `capabilities`, `flavors`, and `overrides` without containing raw rule text.
- Requirements: `ARTIFACT-GATE-R008` for schema and `HARNESS-INJECT-R001` for startup.

## Episode state file

- The launcher's untracked data file (`logs/harness/active-episode.env` by default) identifying the active episode, phase, and phase-specific artifacts and commits.
- Requirements: `prompts/prompts-features/02-phase-artifact-gates.md`.

## Implementor

- The isolated worker role governed by `prompts/prompts-roles/20-rules-implementor.md` that applies authorized code and test edits from a validated task file and runs verification.
- Requirements: `prompts/prompts-features/01-role-rule-corpus.md`.

## Kernel

- The minimal shared rule module (`prompts/prompts-common/00-rules-kernel.md`) holding universal safety, untrusted-input, scope, and output invariants prepended to each role prompt at composition time.
- Requirements: `prompts/prompts-features/01-role-rule-corpus.md`.

## Phase gate

- A deterministic, unattended shell check executed by `scripts/artifacts-check.sh` between workflow phases (`plan`, `implement`, `write`, `record`) to verify required disk artifacts before advancing.
- Requirements: `prompts/prompts-features/02-phase-artifact-gates.md`.

## Planner

- The isolated worker role governed by `prompts/prompts-roles/10-rules-planner.md` that inspects the user request and repository structure to update `TODO.md` and write a conforming task specification under `prompts/prompts-tasks/`.
- Requirements: `prompts/prompts-features/01-role-rule-corpus.md`.

## Profile

- A named declaration under `profiles/` (`code-standard`, `docs-only`, `full-stack`) listing which role modules and default model routes are enabled for a consuming project.
- Requirements: `prompts/prompts-features/03-harness-startup-injection.md`.

## Recorder

- The worker governed by `prompts/prompts-roles/40-rules-recorder.md` that checks applicable TODO status and writes outcomes after work commits or independent incident and handoff records.
- Requirements: `prompts/prompts-features/01-role-rule-corpus.md`.

## Role rule file

- One of the five mutually exclusive Markdown prompt modules under `prompts/prompts-roles/` (`00-rules-supervisor.md`, `10-rules-planner.md`, `20-rules-implementor.md`, `30-rules-writer.md`, `40-rules-recorder.md`).
- Requirements: `prompts/prompts-features/01-role-rule-corpus.md`.

## Rule composition

- The startup step performed by `scripts/rules-compose.sh` that concatenates `prompts/prompts-common/00-rules-kernel.md`, one active role rule file, and role-applicable overlays into a single self-contained prompt.
- Requirements: `prompts/prompts-features/03-harness-startup-injection.md`.

## Semantic chain

- A hierarchy in which a child name carries the semantic domain of its immediate parent.
    In `prompts/prompts-gates/gates-behavior/`, the two links connect prompts to gates and gates to behavior.
- Naming guidance: `prompts/prompts-flavors/01-semantic-sort-naming.md`.

## Supervisor

- The thin routing role governed by `prompts/prompts-roles/00-rules-supervisor.md` (fewer than 50 lines) that delegates phases to isolated worker roles and enforces `scripts/artifacts-check.sh` at every phase boundary.
- Requirements: `prompts/prompts-features/01-role-rule-corpus.md`.

## Writer

- The isolated two-pass prose role governed by `prompts/prompts-roles/30-rules-writer.md` that produces a draft and handoff in pass 1 and applies `00-guidance-writing` and blind readability scoring in pass 2.
- Requirements: `prompts/prompts-features/01-role-rule-corpus.md`.

## Skill

- A reusable collection of instructions or supporting resources for a particular activity.

## Role

- An isolated worker responsibility with defined inputs, outputs and permissions.

## Named skill bundle

- An independently versioned collection of related skills and supporting files identified by a stable name and pinned by `skills.in/<name>.lock`.
- Requirements: `prompts/prompts-features/03-harness-startup-injection.md`.

## Pin

- A version-controlled lockfile identifying an exact bundle release and its integrity digests.

## Import

- An explicitly requested local bundle copy under `skills.in/skill-<name>-v<version>/`.

## Shared cache

- The default source for verified skill bundles at `$HOME/.cache/project-skills/skill-<name>-v<version>/`, shared by projects using the same release.
- Requirements: `prompts/prompts-features/03-harness-startup-injection.md`.
