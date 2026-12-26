# Project Rules and Structure

## Project Structure

- `01-plan.md` — bootstrap driver for LLM refactoring sessions.
- `LICENSE` — the license this project ships under.
- `MANIFEST` — authoritative list of shared role, profile, overlay, script, and launcher files packaged by this repository.
- `bundles.out/` — deterministic release bundle build output; not version-controlled.
- `common/` — shared rule kernel (`00-rules-kernel.md`) concatenated ahead of each role module.
- `roles/` — mutually exclusive role rule files (`00-rules-supervisor.md`, `10-rules-planner.md`, `20-rules-implementor.md`, `30-rules-writer.md`, `40-rules-recorder.md`).
- `profiles/` — named startup profile definitions (`code-standard.yaml`, `docs-only.yaml`, `full-stack.yaml`).
- `capabilities/` — optional capability overlays (`artifacts/`, `execution/`).
- `flavors/` — language-specific overlays loaded only for the Implementor role.
- `adapters/` — OpenCode V2 (`adapters/opencode/`) and DeepSeek Harness (`adapters/dsh/`) templates.
- `bin/` — startup launcher (`bin/harness-launch.sh`).
- `skills.in/` — reserved consumer path for tracked skill pins and optional ignored imports; excluded from the published corpus.
- `tests/fixtures/` — immutable consumer examples copied into per-test scratch directories for mutable Git and cache fixtures.

## Role Byte Budgets

Every role file and the shared kernel must stay at or below its hard byte cap, enforced by `tests/01-role-budgets.sh`:

- `common/00-rules-kernel.md`: 2048 bytes.
- `roles/00-rules-supervisor.md`: 3072 bytes, and fewer than 50 lines.
- `roles/10-rules-planner.md`: 10240 bytes.
- `roles/20-rules-implementor.md`: 14336 bytes.
- `roles/30-rules-writer.md`: 8192 bytes.
- `roles/40-rules-recorder.md`: 6144 bytes.

## Authoring Rules

- Every distributed file under `common/`, `roles/`, `profiles/`, `capabilities/`, `flavors/`, `adapters/`, `scripts/`, or `bin/` must appear in `MANIFEST` in the same change that creates it.
- Each rule has one authoritative home across `common/00-rules-kernel.md`, `roles/*.md`, `capabilities/**`, and `flavors/**`.
    `tests/01-role-budgets.sh` detects duplicated markers; review the ownership inventory for paraphrases and omissions.
- Apply one sentence per line in Markdown prose and 4-space indents where configurable.
- Keep human-facing documents and error messages aligned with `../00-guidance-writing/checklist/writing-checklist.md`.
- Write workspace-relative or `$HOME`-relative paths; never write an absolute home path in a tracked file.
- Every script in `scripts/`, `bin/`, `tools/`, and `tests/` must complete unattended (`set -eu`, never reading standard input) and fail closed on invalid input.
- Every test writes scratch state only under `tests.out/<test-name>/`, clears that directory before running, and removes it only when the test passes.
