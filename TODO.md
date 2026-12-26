# TODO

## Phase 1 — Bootstrap Scaffold and Budget Checks

* [ ] Execute `prompts/tasks/01-scaffold-and-budget-tests.md`: create `Makefile`, `MANIFEST`, `tools/rules-test.sh`, `tests/lib/test_helpers.sh`, `tests/00-manifest.sh`, and `tests/01-role-budgets.sh`.

## Phase 2 — Shared Kernel, Recorder Role, and Deterministic Gates

* [ ] Execute `prompts/tasks/02-kernel-and-recorder.md`: extract kernel and Recorder, start the rule inventory and enforce ownership markers.
* [ ] Execute `prompts/tasks/03-manifest-and-state-readers.md`: implement restricted YAML parsing and episode state validation.
* [ ] Execute `prompts/tasks/04-phase-artifact-gates.md`: implement the four phase gates and test Git scope and verification policy.

## Phase 3 — Planner and Supervisor Roles

* [ ] Extend the rule inventory for both roles and evaluate ambiguous scope, untrusted task context, failed gates, and manual commit pauses.
* [ ] Exercise code, documentation, and mixed transitions, cancellation, retry, and independent incident and handoff routes against the state contract.

* [ ] Extract `roles/10-rules-planner.md` from `../00-project-rules/prompts/how-to-write-tasks.md`, `02-workflow.md` sections 2 and 3, and `03-conventions.md` section 3.1, keeping within the 10,240-byte budget.
* [ ] Author `roles/00-rules-supervisor.md` under 50 lines and 3,072 bytes covering role routing, `logs/harness/active-episode.env`, bounded delegation, and mandatory `scripts/artifacts-check.sh` gates.
* [ ] Begin with Task 05 and add planner and supervisor fixtures to `tests/01-role-budgets.sh` and `tests/03-artifacts-check.sh`.
* [ ] Establish reusable `tests/fixtures/` consumers for all profiles, custom paths, manual commits and legacy imports.

## Phase 4 — Implementor Role, Writer Role, and Rule Composer

* [ ] Complete the ownership inventory and evaluate unauthorized edits, failed verification reporting, missing work commits, incomplete records, and independent Writer review.
* [ ] Report composed bytes by component and total using fixture profiles, including project extensions and guidance.
* [ ] Check composition completeness and deterministic output per `HARNESS-INJECT-R015`, overlay authority, deviation anchors and role permissions.

* [ ] Extract `roles/20-rules-implementor.md` from `../00-project-rules/prompts/02-workflow.md` sections 3.1 through 7.1 and `03-conventions.md`, keeping within the 14,336-byte budget.
* [ ] Migrate optional `capabilities/` and `flavors/` overlays into `MANIFEST` so `20-rules-implementor.md` loads them only when declared by a project.
* [ ] Author `roles/30-rules-writer.md` (at most 8,192 bytes) wiring pass-1 drafting and prose supervision (`01-prose-scoring.md`, `02-prose-improvement.md`, `03-prose-supervision.md`) to pass-2 `00-guidance-writing` review.
* [ ] Implement `scripts/rules-compose.sh` to assemble `common/00-rules-kernel.md` + one `<NN>-rules-<role>.md` + declared overlays into a single self-contained prompt, with tests.

## Phase 5 — Minimal `AGENTS.md` Spec and Startup Injector

* [ ] Implement launcher-owned transitions and test interrupted episodes, isolated worktrees, manual commits, and actual role permissions under both harnesses.

* [ ] Define `profiles/code-standard.yaml`, `profiles/docs-only.yaml`, and `profiles/full-stack.yaml` and document the minimal consumer `AGENTS.md` frontmatter contract.
* [ ] Install and version the independent bootstrap, test verified delegation and implement `harness-launch status`.
* [ ] Resolve named bundles using `skills.in/<name>.lock` and `$HOME/.cache/project-skills/skill-<name>-v<version>/`; test ignored optional imports, missing pins and invalid cache entries.
* [ ] Define and test compatibility across the manifest schema, launcher protocol and pinned skill bundle versions, including rejection of unsupported combinations before dispatch.
* [ ] Build reproducible development bundles using `tools/rules-bundle.sh` and test cold and warm caches with the intended release format.
* [ ] Implement `scripts/episode-state.sh`, optional JSON gate diagnostics, and a shared workflow for interactive routing and direct headless execution.
* [ ] Implement `adapters/opencode/`, `adapters/dsh/`, and `bin/harness-launch.sh` supporting interactive and headless role launches plus `agent-plan`, `agent-implement`, `agent-write`, and `agent-record` workflows.
* [ ] Validate rendered OpenCode V2 and `dsh` configurations in `tests/04-harness-launch.sh` and record the harness capability matrix with evidence per enforcement layer.
* [ ] Add `make test-integration`, `make test-live`, `make test-all` and `make bundle`; keep default tests offline and live runs explicitly authorized.

## Phase 6 — Single-Repository End-to-End Pilot

* [ ] Compare both harnesses with the legacy workflow using the same tasks and the acceptance measures in Episode F; propose profile budgets from measured prompt sizes.
* [ ] Inventory import-dependent checks, verify synthetic consumers and `00-project-skeleton` compatibility, and rehearse pin migration before the active consumer pilot.

* [ ] Pilot the minimal `AGENTS.md` manifest and `bin/harness-launch.sh` in an isolated git worktree of one existing consumer repository.
* [ ] Run code, documentation and mixed episodes on both harnesses with the Phase 5 bundles, verify every applicable gate and record the comparative results in `records/`.

## Phase 7 — Bundle Packaging and Fleet Migration

* [ ] Require reviewed rule coverage, passing compatibility results, and a tested rollback procedure before migrating consumers.
* [ ] Migrate in stages after the active pilot: documentation-heavy consumer, varied small cohort, then remaining repositories with independent acceptance and rollback checks at each stage.

* [ ] Promote the piloted bundle format to production packaging and publication compatible with `00-project-rules` SHA-256 lockfiles.
* [ ] Prepare the breaking-change release plan and `rules-pin.sh` migration update to roll the multi-role corpus back into `00-project-rules` across all 17 consumer repositories.

## Follow-up — Skill bundle split

* [ ] After the pilot, review the initial `rules` and `guidance` bundles for skills with independent owners, release schedules or consumer needs.
    Use pilot measurements and consumer feedback to select candidates such as shell, Python, Rust or documentation skills.
* [ ] Split selected skills into independently versioned bundles, update profile dependencies and pins, and verify compatibility, composition and rollback before rollout.

## Open Questions

* [ ] Decide which consumer repository in `$HOME/work/` (for example `gnome-vcard-integration` or `00-project-skeleton`) should serve as the Phase 6 worktree pilot target.
* [ ] Confirm default model identifiers for `recorder`, `planner`, `implementor`, and `writer` routes across OpenCode V2 and local `beast` / cloud `dsh` providers before Phase 5 freezes `profiles/*.yaml`.

## Recently Completed

* [x] Inspect `00-project-rules`, `00-project-skeleton`, `00-guidance-writing`, `00-homelab`, OpenCode V2, and `deepseek-harness`, and establish initial bootstrap and human planning artifacts (`01-plan.md`, `documents/01-plan-start.md`, `TODO.md`, `prompts/features/01..03`, and `prompts/tasks/01..02`) (2026-12-26).
