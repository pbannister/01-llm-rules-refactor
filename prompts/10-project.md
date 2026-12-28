# Project Rules and Structure

## Project Structure

- `01-plan.md` — bootstrap driver for LLM refactoring sessions.
- `prompts/03-glossary.md` — terminology shared by all project rules and roles.
- `prompts/prompts-features/` — numbered feature requirements for this repository.
- `prompts/prompts-episodes/` — episode plans and their index.
- `prompts/prompts-tasks/` — bootstrap task specifications and their index.
    Consumer projects retain the configured `task_dir`, defaulting to `prompts/tasks/`.
- `LICENSE` — the license this project ships under.
- `MANIFEST` — authoritative list of shared role, profile, overlay, script, and launcher files packaged by this repository.
- `bundles.out/` — deterministic release bundle build output; not version-controlled.
- `prompts/prompts-common/` — shared rule kernel (`00-rules-kernel.md`) concatenated ahead of each role module.
- `prompts/prompts-roles/` — mutually exclusive role rule files (`00-rules-supervisor.md`, `10-rules-planner.md`, `20-rules-implementor.md`, `30-rules-writer.md`, `40-rules-recorder.md`).
- `profiles/` — named startup profile definitions (`code-standard.yaml`, `docs-only.yaml`, `full-stack.yaml`).
- `guidance-dev/agents/` — staged prose agent modules for the separate development guidance bundle.
- `interface-dev/` — local interface guidance, worksheet and source notes for manual review, outside both bundles.
- `prompts/prompts-capabilities/` — optional capability overlays (`capabilities-artifacts/`, `capabilities-execution/`).
- `prompts/prompts-flavors/` — language-specific overlays loaded only for the Implementor role.
- `prompts/prompts-gates/` — gate index and definitions, with human-scored cases under `gates-behavior/`, excluded from distributed prompts.
- `adapters/` — OpenCode V2 (`adapters/opencode/`) and DeepSeek Harness (`adapters/dsh/`) templates.
- `bin/` — startup launcher (`bin/harness-launch.sh`).
- `skills.in/` — reserved consumer path for tracked skill pins and optional ignored imports; excluded from the published corpus.
- `tests/fixtures/` — immutable consumer examples copied into per-test scratch directories for mutable Git and cache fixtures.

## Role Byte Budgets

Every role file and the shared kernel must stay at or below its hard byte cap, enforced by `tests/01-role-budgets.sh`:

- `prompts/prompts-common/00-rules-kernel.md`: 2048 bytes.
- `prompts/prompts-roles/00-rules-supervisor.md`: 3072 bytes, and fewer than 50 lines.
- `prompts/prompts-roles/10-rules-planner.md`: 10240 bytes.
- `prompts/prompts-roles/20-rules-implementor.md`: 14336 bytes.
- `prompts/prompts-roles/30-rules-writer.md`: 8192 bytes.
- `prompts/prompts-roles/40-rules-recorder.md`: 6144 bytes.
- `prompts/prompts-roles/50-rules-project-reviewer.md`: 6144 bytes.
- `guidance-dev/agents/prose-*.md`: 8192 bytes each, excluding injected checklist and guidance.

## Authoring Rules

- Every distributed file under `prompts/prompts-common/`, `prompts/prompts-roles/`, `profiles/`, `prompts/prompts-capabilities/`, `prompts/prompts-flavors/`, `adapters/`, `scripts/`, or `bin/` must appear in `MANIFEST` in the same change that creates it.
- Each rule has one authoritative home across `prompts/prompts-common/00-rules-kernel.md`, `prompts/prompts-roles/*.md`, `prompts/prompts-capabilities/**`, and `prompts/prompts-flavors/**`.
    `tests/01-role-budgets.sh` detects duplicated markers; review the ownership inventory for paraphrases and omissions.
- Apply one sentence per line in Markdown prose and 4-space indents where configurable.
- Keep human-facing documents and error messages aligned with `../00-guidance-writing/checklist/writing-checklist.md`.
- Write workspace-relative or `$HOME`-relative paths; never write an absolute home path in a tracked file.
- Every script in `scripts/`, `bin/`, `tools/`, and `tests/` must complete unattended (`set -eu`, never reading standard input) and fail closed on invalid input.
- Every test writes scratch state only under `tests.out/<test-name>/`, clears that directory before running, and removes it only when the test passes.
