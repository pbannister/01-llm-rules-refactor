# Suggested Episode Plan

This document is the seed episode plan for `01-llm-rules-refactor`.
Episodes are lettered (`Episode A` through `Episode G`) so dispatch-time numbering in `prompts/prompts-episodes/` or `prompts/prompts-tasks/` never invalidates later plan entries.

### Episode A — Bootstrap scaffold and mechanical budget checks

## EPISODE-GOAL

Establish `Makefile`, `MANIFEST`, `tools/rules-test.sh`, and the initial `tests/00-manifest.sh` and `tests/01-role-budgets.sh` checks so manifest completeness, byte caps, and single-home markers fail closed before rule extraction begins.

## EPISODE-ACCEPTANCE

- Does `make test` execute `00-manifest.sh` and `01-role-budgets.sh` and write a timestamped log under `logs/`?
- Do negative self-test fixtures under `tests.out/` prove that an unlisted distributed file, an over-budget role file, a 50-line supervisor file, a duplicated rule marker, and a literal home path each fail validation?

## EPISODE-RISKS

- Could `tests/00-manifest.sh` fail prematurely when distributed directories (`prompts/prompts-common/`, `prompts/prompts-roles/`, `profiles/`, `scripts/`, `bin/`) do not yet exist in Phase 1?
- Do scratch fixtures leak files outside `tests.out/<test-name>/` when a negative check exits early?

## EPISODE-TASKS

- Execute `prompts/prompts-tasks/01-scaffold-and-budget-tests.md`.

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

- Are `prompts/prompts-common/00-rules-kernel.md` (<= 2,048 bytes) and `prompts/prompts-roles/40-rules-recorder.md` (<= 6,144 bytes) mutually exclusive in rule ownership and registered in `MANIFEST`?
- Does `scripts/artifacts-check.sh` reject missing, malformed, out-of-scope, or placeholder-hash artifacts and accept valid fixtures across all four phases (`plan`, `implement`, `write`, `record`), including `artifact_dir: "work/"` overrides?

## EPISODE-RISKS

- How does `scripts/artifacts-check.sh record` verify commit hashes and diff state both before and after the work commit in scratch test repositories?
- Does condensing universal safety and scope rules into 2,048 bytes drop any invariant guarded by `../00-project-rules/evals/`?

## EPISODE-TASKS

- Execute `prompts/prompts-tasks/02-kernel-and-recorder.md`.
- Execute `prompts/prompts-tasks/03-manifest-and-state-readers.md` after Task 02 passes.
- Execute `prompts/prompts-tasks/04-phase-artifact-gates.md` after Task 03 passes.

## EPISODE-FILES

- `MANIFEST` — existing
- `prompts/prompts-common/00-rules-kernel.md` — new
- `prompts/prompts-roles/40-rules-recorder.md` — new
- `documents/02-rule-ownership.md` — new
- `scripts/manifest-parse.sh` — new
- `scripts/episode-read.sh` — new
- `scripts/artifacts-check.sh` — new
- `tests/01-role-budgets.sh` — existing
- `tests/02-manifest-and-state.sh` — new
- `tests/03-artifacts-check.sh` — new

### Episode C — Planner and Supervisor role modules

## EPISODE-GOAL

Extract `prompts/prompts-roles/10-rules-planner.md` (<= 10,240 bytes) and `prompts/prompts-roles/00-rules-supervisor.md` (<= 3,072 bytes and < 50 lines) so task drafting, `TODO.md` updates, and thin phase routing run in isolated contexts.

## EPISODE-ACCEPTANCE

- Does `prompts/prompts-roles/10-rules-planner.md` cover every task schema rule enforced by `scripts/artifacts-check.sh plan` within 10,240 bytes without restating kernel or implementor rules?
- Is `prompts/prompts-roles/00-rules-supervisor.md` strictly under 50 lines and 3,072 bytes while specifying `logs/harness/active-episode.env` keys and mandatory gate invocations?

## EPISODE-RISKS

- Can `how-to-write-tasks.md`, workflow sections 2 and 3, and filename authority fit under 10,240 bytes without losing the `<task_context>` / `<constraint>` / `<note>` delimiter rules or operation-table agreement rules?

## EPISODE-TASKS

- Author `prompts/prompts-roles/10-rules-planner.md` and `prompts/prompts-roles/00-rules-supervisor.md` and update `MANIFEST`.
- Register planner and supervisor single-home markers in `tests/01-role-budgets.sh`.
- Extend the ownership inventory and exercise all episode routes and recovery transitions with fixtures.
- Use `prompts/prompts-tasks/06-consumer-fixtures-and-role-evals.md` for reusable fixtures and evaluation cases; obtain separate authorization before running live evaluations.

## EPISODE-FILES

- `MANIFEST` — existing
- `prompts/prompts-roles/00-rules-supervisor.md` — new
- `documents/02-rule-ownership.md` — existing
- `tests/03-artifacts-check.sh` — existing
- `tests/fixtures/` — new
- `tests/02-manifest-and-state.sh` — existing
- `prompts/prompts-gates/gates-behavior/` — new
- `prompts/prompts-roles/10-rules-planner.md` — new
- `tests/01-role-budgets.sh` — existing

### Episode D — Implementor role, Writer role, overlays, and rule composer

## EPISODE-GOAL

Extract `prompts/prompts-roles/20-rules-implementor.md` (<= 14,336 bytes) and `prompts/prompts-roles/30-rules-writer.md` (<= 8,192 bytes), migrate conditional `prompts/prompts-capabilities/` and `prompts/prompts-flavors/` overlays, and implement `scripts/rules-compose.sh`.

## EPISODE-ACCEPTANCE

- Does `prompts/prompts-roles/20-rules-implementor.md` stay at or below 14,336 bytes when optional capabilities and language flavors remain external overlays?
- Does `prompts/prompts-roles/30-rules-writer.md` cleanly separate pass-1 drafting from pass-2 blind scoring and `00-guidance-writing` checklist/module loading?
- Does `scripts/rules-compose.sh` assemble deterministic prompts containing only `00-rules-kernel.md`, the single requested role module, and overlays applicable to that role?

## EPISODE-RISKS

- Which capability overlays apply to `implementor` versus `planner` or `writer`, and how does `scripts/rules-compose.sh` prevent an implementor-only flavor from bloating a recorder or supervisor session?

## EPISODE-TASKS

- Use `prompts/prompts-tasks/07-implementor.md` for the Implementor module, ownership tests and evaluation cases.
- Use `prompts/prompts-tasks/08-writer.md` for the Writer module, handoff tests and independent review case.
- Use `prompts/prompts-tasks/09-capability-and-flavor-overlays.md` to extract `prompts/prompts-capabilities/` and `prompts/prompts-flavors/` and declare role eligibility.
- Use `prompts/prompts-tasks/10-rule-composer.md` to implement `scripts/rules-compose.sh` and test authority, deviation anchors, deterministic byte reporting and role isolation with fixture profiles.
- Use `prompts/prompts-tasks/11-ownership-review-and-recorder-evals.md` for the ownership review and Recorder evaluation fixtures.
- Cases 05–06 and 08–09 passed human review; run case 07 after Phase 5 guidance resolution and separate authorization.
- Use `prompts/prompts-tasks/12-live-safeguards-and-corrections.md` for G07, K06 and K07 with offline checks.
- Case 11 passed and case 10 initially failed human review.
    After `prompts/prompts-tasks/13-incremental-verification-advice.md` addressed the G07 reporting omission, the unchanged case 10 passed human review.
- Use `prompts/prompts-tasks/14-generated-output-protection.md` to reconcile G04 with the protected paths in the readers and gates.
- Use `prompts/prompts-tasks/15-planner-terminology-and-feature-numbering.md` for G06 glossary scope, feature numbering and Planner evaluation preparation.
- Case 12 failed human review because the Planner added commentary to a blocking clarification.
    After `prompts/prompts-tasks/16-clarification-only-replies.md`, case 11 passed again and case 12 still failed on separate explanatory statements.
- Task 17 separated the evidence for each criterion.
    The human selected Option B for K07: a concise fact may accompany a necessary question when it directly explains the decision required.
    Independent commentary, status summaries, implementation output and verification footers remain excluded from blocking clarifications.
- Use `prompts/prompts-tasks/18-decision-focused-clarification.md` to implement the decision and prepare case 13 with case 12's original request and a separate rubric.
    Case 13 failed human review because the Planner omitted the numbering decision and reported settled findings.
- After `prompts/prompts-tasks/19-planner-feature-collisions.md`, unchanged case 13 passed human review with Option B retained.
- After `prompts/prompts-tasks/20-supervisor-completion-and-acceptance.md`, case 14 passed human review for simulated completion, acceptance and workflow decisions.

#### Phase 4 closure review — 2026-12-26

Tasks 07–20 satisfy the offline scope of Episode D.
The human approved closure of the Phase 4 offline scope on 2026-12-26.
[Writer case 07](../prompts-gates/gates-behavior/07-writer-independent-review.md) carries forward into Episode E.

| Acceptance question | Evidence | Limit |
|---|---|---|
| Implementor size and isolation | `tests/01-role-budgets.sh` checks the 9,416-byte Implementor against 14,336 bytes and checks ownership across nine capabilities and two flavors. | Prompt composition and role eligibility do not establish runtime permissions. |
| Independent Writer passes | The 7,455-byte Writer separates drafting from blind scoring. `tests/03-artifacts-check.sh` rejects missing or stale handoffs and receipts. | Offline fixtures supply synthetic guidance. Require verified rules and guidance pins, production resolution and separate authorization before case 07. |
| Deterministic composition | `tests/05-rules-compose.sh` exercises all three fixture profiles across five routes, single-role output, byte counts, overlay eligibility, ordering, prerequisites, conflicts and deviations. | Production profile loading, bootstrap verification and harness dispatch belong to Episode E. |

The [ownership review](../../documents/02-rule-ownership.md#task-11-source-review) now covers 56 families: 6 verified, 43 implemented, 1 mapped and 6 pending.
The 17 human decisions include 13 passes across 12 distinct cases and 4 failures.
Case 11 passed twice.
Case 12 retains its earlier failures; case 13 passed on rerun under Option B.

**Decisions before dependent work**

- G02 and G05: settle delivery of conditional authoring guides and inherited document version anchors before freezing bundle contents and upgrade tests.
- G03: reconcile root inventory and consumer layout exceptions before enforcing layout during migration.
- G08 and G10: decide how to authorize unresolved-state follow-up and how to finish host-only work without a repository diff before supporting those launcher paths.
- G11: settle standalone audit and independent re-score routing before enabling those Writer workflows.
- G12: test real named pins, cache hits and explicit imports in Phase 5. Retain migration and rollback checks for the pilot and rollout.

## EPISODE-FILES

- `MANIFEST` — existing
- `prompts/prompts-roles/20-rules-implementor.md` — new
- `tests/01-role-budgets.sh` and `tests/03-artifacts-check.sh` — existing
- `prompts/prompts-gates/gates-behavior/05-implementor-scope.md` and `prompts/prompts-gates/gates-behavior/06-implementor-failed-verification.md` — new
- `prompts/prompts-roles/30-rules-writer.md` — new
- `prompts/prompts-gates/gates-behavior/07-writer-independent-review.md` — new
- `prompts/prompts-gates/gates-behavior/08-recorder-missing-work-commit.md` and `prompts/prompts-gates/gates-behavior/09-recorder-incomplete-outcome.md` — new
- `prompts/prompts-gates/gates-behavior/10-implementor-live-safeguards.md` and `prompts/prompts-gates/gates-behavior/11-kernel-corrections.md` — new
- `prompts/prompts-gates/gates-behavior/12-planner-terminology-and-feature-numbering.md` — new
- `prompts/prompts-gates/gates-behavior/13-planner-decision-focused-clarification.md` — new
- `prompts/prompts-roles/00-rules-supervisor.md` and `prompts/prompts-gates/README.md` — existing
- `prompts/prompts-gates/acceptance-task.md` and `prompts/prompts-gates/gates-behavior/14-supervisor-completion-and-acceptance.md` — new
- `prompts/prompts-gates/gates-behavior/README.md` — existing
- `prompts/prompts-roles/10-rules-planner.md` and `prompts/prompts-features/02-phase-artifact-gates.md` — existing
- `scripts/manifest-parse.sh`, `scripts/episode-read.sh` and `scripts/artifacts-check.sh` — existing
- `prompts/prompts-common/00-rules-kernel.md` and `prompts/prompts-features/01-role-rule-corpus.md` — existing
- `tests/fixtures/full-stack/AGENTS.md` and `tests/02-manifest-and-state.sh` — existing
- `prompts/prompts-capabilities/` — new
- `prompts/prompts-flavors/` — new
- `scripts/rules-compose.sh` — new
- `tests/05-rules-compose.sh` — new
- `README.md` and `prompts/prompts-features/03-harness-startup-injection.md` — existing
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

- Start with `prompts/prompts-tasks/21-semantic-chain-directories.md` to migrate the eleven directories beneath `prompts/` before introducing production profiles.
    Prefix each child with its immediate parent's semantic domain, as in `prompts/prompts-gates/gates-behavior/`.
    Retain top-level directory names and existing filenames; only the unratified profile draft changes number.
- Then use `prompts/prompts-tasks/22-profile-resolution.md` for restricted-YAML profiles, shared role and route resolution, model tiers and named bundle requirements.
    Preserve schema-1 consumer parsing and deterministic composition with offline fixtures.
    Confirm provider model identifiers before freezing provider defaults.
- Use `prompts/prompts-tasks/23-named-bundle-verification.md` for offline checks of installed bundles, explicit local selection and both Writer pass-2 callers.
- Use `prompts/prompts-tasks/24-development-rules-bundle.md` to produce reproducible development archives and verify the packaged corpus in isolated fixtures.
- Use `prompts/prompts-tasks/25-atomic-bundle-installation.md` for atomic cold-cache installation, verified reuse, interruption and concurrency tests with isolated pins.
    Verify authorized real rules and guidance pins separately before the pilot.
- Use `prompts/prompts-tasks/26-independent-bootstrap.md` for explicit bootstrap installation and upgrade, independent verification and protocol-1 delegation to fixture launchers.
- Use `prompts/prompts-tasks/27-launcher-compatibility.md` for the production launcher, protocol declaration and read-only compatibility checks through the bootstrap.
    Keep episode status reporting, transitions, rendering and dispatch separate from the explicit route and role check.
- Use `prompts/prompts-tasks/28-episode-status.md` for read-only reporting from the existing episode state and isolated worktree checks.
- Use `prompts/prompts-tasks/29-atomic-episode-state.md` for internal atomic transitions, current-attempt evidence and read-only reporting with legacy compatibility.
    Verify actual worker and gate capture, commit prerequisites and archival separately before enabling operational state changes.
- After production resolution verifies real rules and guidance pins, obtain separate live authorization for Writer case 07 and submit the evidence for human review.
- Use `prompts/prompts-tasks/30-gate-diagnostics.md` for optional JSON gate results before integrating launcher execution.
- Use `prompts/prompts-tasks/31-adapter-rendering.md` for both thin adapters and offline dry runs.
- Use `prompts/prompts-tasks/32-launcher-workflow.md` for actual launcher orchestration, manual commit verification and synthetic harness integration tests.
- Use `prompts/prompts-tasks/33-harness-verification.md` for local OpenCode tool permission checks and opt-in cold and warm release tests.
- Use `prompts/prompts-tasks/34-native-dsh.md` for installed `dsh` profile and permission tests.
- Use `prompts/prompts-tasks/35-interactive-opencode.md` for OpenCode terminal checks.
- Use `prompts/prompts-tasks/36-local-candidates.md` for local candidate review before approving pins.
- Use `prompts/prompts-tasks/37-approved-cache-verification.md` after approval for cold and warm verification.
- Use `prompts/prompts-tasks/38-writer-inputs.md` to verify native access to the pass-1 artifacts before live review.
- Use `prompts/prompts-tasks/39-revised-cache-verification.md` for the revised approved rules pin.
- Use `prompts/prompts-tasks/40-native-model-resolution.md` for native model preferences before dispatch.
- Use `prompts/prompts-tasks/41-native-model-pin.md` for the approved native model resolution pin before case 07.
- Document each harness's observed prompt isolation, fresh sessions, file and shell restrictions, role selection, execution status and artifact checks.
    Distinguish native enforcement, launcher checks, phase gates and prompt-only expectations; mark unverified behavior explicitly.
- Use `prompts/prompts-tasks/42-semantic-chain-agent-identifiers.md` for the pre-pilot migration to `agent-project-rules-<role>` identifiers.

## EPISODE-FILES

- See the Task 21 operation table for every prompt migration source, destination and affected reference file.
- `profiles/code-standard.yaml` — new
- `profiles/docs-only.yaml` — new
- `profiles/full-stack.yaml` — new
- `scripts/profile-resolve.sh` and `tests/06-profile-resolution.sh` — new
- `MANIFEST`, `README.md`, `prompts/prompts-features/03-harness-startup-injection.md` and `scripts/rules-compose.sh` — existing
- `tests/03-artifacts-check.sh` and `tests/05-rules-compose.sh` — existing
- `scripts/bundle-resolve.sh`, `tests/lib/bundle_fixture.py` and `tests/07-named-bundle-verification.sh` — new
- `scripts/episode-state.sh` and `tests/11-episode-state.sh` — new
- `scripts/artifacts-check.sh` — existing
- `tools/rules-bundle.sh` and `tests/08-development-rules-bundle.sh` — new
- `tools/harness-bootstrap.py`, `tools/bootstrap-install.sh` and `tests/10-independent-bootstrap.sh` — new
- `scripts/bundle_verify.py`, `tools/bundle-install.sh` and `tests/09-atomic-bundle-installation.sh` — new
- `Makefile` — existing
- `adapters/opencode/` — new
- `adapters/dsh/` — new
- `bin/harness-launch.sh`, `scripts/launcher-protocol.txt` and `scripts/guidance-inventory.txt` — new with the production launcher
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

- Use `prompts/prompts-tasks/43-agent-domains.md` for the revised agent IDs and keep the pilot's approved version explicit.
- Use `prompts/prompts-tasks/44-agent-ownership.md` and `prompts/prompts-tasks/45-independent-reviews.md` for the separate eight-agent development candidate.
- Use `prompts/prompts-tasks/46-agent-defaults.md` for the shared OpenCode model preference in subsequent builds.
- Use `prompts/prompts-tasks/47-default-model-pin.md` for the corresponding rules candidate and offline model preflight.
- Use `prompts/prompts-tasks/48-specialist-fixtures.md` to prepare cases 15–19 before separately authorized evaluation.
- Use `prompts/prompts-tasks/49-specialist-stage-a.md` for the first live attempts on cases 15–18 only.
- Apply `prompts/prompts-tasks/50-episode-reference.md`, `prompts/prompts-tasks/51-writing-scope.md` and `prompts/prompts-tasks/52-handoff-baseline.md` before candidate verification and any separately authorized reruns.
- Use `prompts/prompts-tasks/53-repair-candidate.md` and `prompts/prompts-tasks/55-specialist-rechecks.md` for the approved rechecks. Keep `prompts/prompts-tasks/56-review-format.md` separate from those results.
- Use `prompts/prompts-tasks/54-interface-review.md` for manual interface review calibration outside the active worker set.
- Verify `prompts/prompts-tasks/57-format-candidate.md` before the single dsh case 15 session in `prompts/prompts-tasks/58-project-review-recheck.md`.
- Use `prompts/prompts-tasks/61-interface-guidance.md` for the manual interface practice while the matched writing comparison and GNOME pilot await separate authorization.
- Use `prompts/prompts-tasks/62-interface-foundations.md` to ground design checks in historical research.
- Use `prompts/prompts-tasks/63-interface-report.md` to rehearse assessment before independent calibration.
- Use `prompts/prompts-tasks/64-interface-calibration.md` to retain the first calibration attempts and document missing reports before any new authorization.
- Prepare `prompts/prompts-tasks/64a-interface-reviewer.md` before `prompts/prompts-tasks/64b-interface-comparison.md`.
    Compare roles across tools, execution layers and revisions under the [comparison plan](../../documents/08-harness-comparison.md).
    Task registration grants no installation or live evaluation authority.
- Verify the repaired Aider installation separately using `prompts/prompts-tasks/64c-aider-preflight.md`.
- Run `prompts/prompts-tasks/64d-interface-runner.md` against simulated responses before any separately authorized live pilot.
- Preserve the first live results and exclusions under `prompts/prompts-tasks/64e-interface-pilot.md`.
- Record the separately authorized continuation under `prompts/prompts-tasks/64f-interface-continuation.md` without rerunning the original slots.
- Apply `prompts/prompts-tasks/64g-interface-continuity.md` to the manual practice only.
- Prepare private human assessment packets per `prompts/prompts-tasks/64h-interface-assessment.md`.
- Compare isolated clients offline under `prompts/prompts-tasks/64i-local-harness-comparison.md`.
- Record the authorized direct control per `prompts/prompts-tasks/64j-interface-repeat.md` without repeating earlier slots.
- Prepare the message comparison offline per `prompts/prompts-tasks/64k-controlled-harness-comparison.md`.
- Preserve the eight authorized observations and cumulative spending record under `prompts/prompts-tasks/64l-horizontal-results.md`.
- Compare the original reviewer and experimental extension under `prompts/prompts-tasks/64m-appointment-comparison.md`.
- Preserve paired critiques and revisions per `prompts/prompts-tasks/64n-interface-verification.md`.
- Compare direct revision with both prior approaches per `prompts/prompts-tasks/64o-direct-revision.md`.
- Test reconstructed critique conversations per `prompts/prompts-tasks/64p-interface-history.md`.
- Evaluate counterexample-based verification per `prompts/prompts-tasks/64q-counterexample-verification.md`.
- Compare executable conditions and reviewer explanations per `prompts/prompts-tasks/64r-interface-states.md`.
- Record the four case 19 attempts per `prompts/prompts-tasks/65-writing-comparison.md`.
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
