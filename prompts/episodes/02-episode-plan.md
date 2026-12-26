# Suggested Episode Plan

This document is the seed episode plan for `01-llm-rules-refactor`.
Episodes are lettered (`Episode A` through `Episode G`) so dispatch-time numbering in `prompts/episodes/` or `prompts/tasks/` never invalidates later plan entries.

### Episode A — Bootstrap scaffold and mechanical budget checks

## EPISODE-GOAL

Establish `Makefile`, `MANIFEST`, `tools/rules-test.sh`, and the initial `tests/00-manifest.sh` and `tests/01-role-budgets.sh` checks so manifest completeness, byte caps, and single-home markers fail closed before rule extraction begins.

## EPISODE-ACCEPTANCE

- Does `make test` execute `00-manifest.sh` and `01-role-budgets.sh` and write a timestamped log under `logs/`?
- Do negative self-test fixtures under `tests.out/` prove that an unlisted distributed file, an over-budget role file, a 50-line supervisor file, a duplicated rule marker, and a literal home path each fail validation?

## EPISODE-RISKS

- Could `tests/00-manifest.sh` fail prematurely when distributed directories (`common/`, `roles/`, `profiles/`, `scripts/`, `bin/`) do not yet exist in Phase 1?
- Do scratch fixtures leak files outside `tests.out/<test-name>/` when a negative check exits early?

## EPISODE-TASKS

- Execute `prompts/tasks/01-scaffold-and-budget-tests.md`.

## EPISODE-FILES

- `Makefile` — new
- `MANIFEST` — new
- `tools/rules-test.sh` — new
- `tests/lib/test_helpers.sh` — new
- `tests/00-manifest.sh` — new
- `tests/01-role-budgets.sh` — new

### Episode B — Shared kernel, Recorder role, and deterministic phase gates

## EPISODE-GOAL

Extract the kernel and Recorder within their caps, start the inventory and deliver the shared configuration parser and four gates with adversarial tests.

## EPISODE-ACCEPTANCE

- Are `common/00-rules-kernel.md` (<= 2,048 bytes) and `roles/40-rules-recorder.md` (<= 6,144 bytes) mutually exclusive in rule ownership and registered in `MANIFEST`?
- Does `scripts/artifacts-check.sh` reject missing, malformed, out-of-scope, or placeholder-hash artifacts and accept valid fixtures across all four phases (`plan`, `implement`, `write`, `record`), including `artifact_dir: "work/"` overrides?

## EPISODE-RISKS

- How does `scripts/artifacts-check.sh record` verify commit hashes and diff state both before and after the work commit in scratch test repositories?
- Does condensing universal safety and scope rules into 2,048 bytes drop any invariant guarded by `../00-project-rules/evals/`?

## EPISODE-TASKS

- Execute `prompts/tasks/02-kernel-and-recorder.md`.
- Execute `prompts/tasks/03-manifest-and-state-readers.md` after Task 02 passes.
- Execute `prompts/tasks/04-phase-artifact-gates.md` after Task 03 passes.

## EPISODE-FILES

- `MANIFEST` — existing
- `common/00-rules-kernel.md` — new
- `roles/40-rules-recorder.md` — new
- `documents/02-rule-ownership.md` — new
- `scripts/manifest-parse.sh` — new
- `scripts/episode-read.sh` — new
- `scripts/artifacts-check.sh` — new
- `tests/01-role-budgets.sh` — existing
- `tests/02-manifest-and-state.sh` — new
- `tests/03-artifacts-check.sh` — new

### Episode C — Planner and Supervisor role modules

## EPISODE-GOAL

Extract `roles/10-rules-planner.md` (<= 10,240 bytes) and `roles/00-rules-supervisor.md` (<= 3,072 bytes and < 50 lines) so task drafting, `TODO.md` updates, and thin phase routing run in isolated contexts.

## EPISODE-ACCEPTANCE

- Does `roles/10-rules-planner.md` cover every task schema rule enforced by `scripts/artifacts-check.sh plan` within 10,240 bytes without restating kernel or implementor rules?
- Is `roles/00-rules-supervisor.md` strictly under 50 lines and 3,072 bytes while specifying `logs/harness/active-episode.env` keys and mandatory gate invocations?

## EPISODE-RISKS

- Can `how-to-write-tasks.md`, workflow sections 2 and 3, and filename authority fit under 10,240 bytes without losing the `<task_context>` / `<constraint>` / `<note>` delimiter rules or operation-table agreement rules?

## EPISODE-TASKS

- Author `roles/10-rules-planner.md` and `roles/00-rules-supervisor.md` and update `MANIFEST`.
- Register planner and supervisor single-home markers in `tests/01-role-budgets.sh`.
- Extend the ownership inventory and exercise all episode routes and recovery transitions with fixtures.

## EPISODE-FILES

- `MANIFEST` — existing
- `roles/00-rules-supervisor.md` — new
- `documents/02-rule-ownership.md` — existing
- `tests/03-artifacts-check.sh` — existing
- `tests/fixtures/` — new
- `roles/10-rules-planner.md` — new
- `tests/01-role-budgets.sh` — existing

### Episode D — Implementor role, Writer role, overlays, and rule composer

## EPISODE-GOAL

Extract `roles/20-rules-implementor.md` (<= 14,336 bytes) and `roles/30-rules-writer.md` (<= 8,192 bytes), migrate conditional `capabilities/` and `flavors/` overlays, and implement `scripts/rules-compose.sh`.

## EPISODE-ACCEPTANCE

- Does `roles/20-rules-implementor.md` stay at or below 14,336 bytes when optional capabilities and language flavors remain external overlays?
- Does `roles/30-rules-writer.md` cleanly separate pass-1 drafting from pass-2 blind scoring and `00-guidance-writing` checklist/module loading?
- Does `scripts/rules-compose.sh` assemble deterministic prompts containing only `00-rules-kernel.md`, the single requested role module, and overlays applicable to that role?

## EPISODE-RISKS

- Which capability overlays apply to `implementor` versus `planner` or `writer`, and how does `scripts/rules-compose.sh` prevent an implementor-only flavor from bloating a recorder or supervisor session?

## EPISODE-TASKS

- Extract `roles/20-rules-implementor.md`, `roles/30-rules-writer.md`, `capabilities/`, and `flavors/`.
- Implement `scripts/rules-compose.sh` and test authority, deviation anchors, deterministic byte reporting and role isolation with fixture profiles.
- Complete the ownership inventory and behavioral evaluations.

## EPISODE-FILES

- `MANIFEST` — existing
- `roles/20-rules-implementor.md` — new
- `roles/30-rules-writer.md` — new
- `capabilities/` — new
- `flavors/` — new
- `scripts/rules-compose.sh` — new
- `documents/02-rule-ownership.md` — existing

### Episode E — Profiles, development bundles, and OpenCode / `dsh` launcher

## EPISODE-GOAL

Use Phase 2 parsing, resolve profiles and verified development bundles, and build the shared launcher with thin harness adapters.

## EPISODE-ACCEPTANCE

- Does the installed bootstrap verify the pinned rules bundle before dispatch and reject incompatible launcher protocols?
- Does startup reject unsupported combinations of manifest schema, launcher protocol and required bundle versions before dispatch?
- Does `scripts/bundle-resolve.sh` verify the required `skills.in/<name>.lock` pins against cold and warm caches and explicitly selected local imports?
- Are only direct lockfiles under `skills.in/` visible to Git by default?
- Do interactive and direct headless routes apply identical gates, preserve manual commit pauses, and provide stable JSON diagnostic codes on failure?
- Does `bin/harness-launch.sh --dry-run` emit valid OpenCode V2 agent configs (with `{file:...}` prompts and role-scoped permissions) and valid `dsh` Cordis `.patch.yml` overlays (`complete: true` persona replacement and `beast` `compat` / non-reasoning settings)?

## EPISODE-RISKS

- Do OpenCode V2 permission glob rules or `dsh` `@deepseek-ai/dsh-persona` / `@deepseek-ai/dsh-agent-instructions` schema keys differ from template assumptions when validated against live binaries and `$HOME/sources/deepseek-harness/`?

## EPISODE-TASKS

- Create `profiles/code-standard.yaml`, `profiles/docs-only.yaml`, and `profiles/full-stack.yaml`.
- Implement bundle generation and resolution, state transitions, optional structured diagnostics, adapter rendering and launch, and integration tests.
- Document each harness's observed prompt isolation, fresh sessions, file and shell restrictions, role selection, execution status and artifact checks.
    Distinguish native enforcement, launcher checks, phase gates and prompt-only expectations; mark unverified behavior explicitly.

## EPISODE-FILES

- `profiles/code-standard.yaml` — new
- `profiles/docs-only.yaml` — new
- `profiles/full-stack.yaml` — new
- `scripts/bundle-resolve.sh` — new
- `scripts/episode-state.sh` — new
- `scripts/artifacts-check.sh` — existing
- `tools/rules-bundle.sh` — new
- `adapters/opencode/` — new
- `adapters/dsh/` — new
- `bin/harness-launch.sh` — new
- `tests/04-harness-launch.sh` — new
- `documents/03-harness-capabilities.md` — new

### Episode F — Single-repository worktree pilot

## EPISODE-GOAL

Validate the multi-role workflow end-to-end in an isolated git worktree of one real consumer repository across OpenCode V2 and `dsh`, verifying every phase gate and recording the outcome.

## EPISODE-ACCEPTANCE

- Does each harness complete code, documentation and mixed episodes with the Phase 5 bundle, two fresh Writer sessions where applicable, and every required gate passing?
- Does the default pilot pass the consumer suite with only tracked pins under `skills.in/` and all payloads in the shared cache?
- Have legacy import-dependent checks been identified and replaced in the pilot worktree with equivalent cache and project checks, including negative fixtures for missing and altered files?
- Does each harness pass every negative gate fixture, produce every required artifact, cite the intended commit, and leave zero unauthorized changes?
- For each matched task, report peak worker context, component and total prompt bytes, episode input/output tokens, elapsed time, model calls, corrective prompts, failed gate attempts, human interventions, missing artifacts, task compliance and completion.
    Record unavailable metrics explicitly and distinguish injected negative fixtures from actual workflow failures.

## EPISODE-RISKS

- Which existing tests in the pilot repository (such as `09-prompt-contract.sh` or `rules-check.sh`) assume `common.in/` is unpacked on disk and require a compatibility shim or updated check script?

## EPISODE-TASKS

- Create an isolated worktree on a chosen pilot repository, replace its verbose `AGENTS.md` with the minimal manifest, run the multi-role cycle under `bin/harness-launch.sh`, and record findings in `records/01-pilot-outcome.md`.

## EPISODE-FILES

- `records/01-pilot-outcome.md` — new

### Episode G — Deterministic bundle packaging and fleet migration

## EPISODE-GOAL

Package the validated multi-role corpus into deterministic SHA-256 release bundles and update `rules-pin.sh` so all 17 consumer repositories can migrate cleanly.

## EPISODE-ACCEPTANCE

- Does `tools/rules-bundle.sh` produce bit-reproducible tarballs, `MANIFEST.sha256`, and `SHA256SUMS` compatible with `skills.in/rules.lock`?
- Does migration preview and then move legacy root pins to `skills.in/`, install the ignore rules, verify the cache and support rollback?
- Does every rollout stage pass consumer tests and new gates, resolve overlays and deviations, confirm reviewed rule coverage and demonstrate rollback before advancing?

## EPISODE-RISKS

- How should repositories with local `prompts/20-deviations.md` line quotes migrate their anchors from monolithic `common.in/prompts/0*-*.md` files to the new role modules?

## EPISODE-TASKS

- Promote the Phase 5 builder after confirming reproducibility, reviewed inventory coverage and tested rollback, then prepare publication and staged `rules-pin.sh` migration.

## EPISODE-FILES

- `tools/rules-bundle.sh` — existing
