# TODO

## Phase 1 — Bootstrap Scaffold and Budget Checks

* [x] Execute `prompts/prompts-tasks/01-scaffold-and-budget-tests.md`: create `Makefile`, `MANIFEST`, `tools/rules-test.sh`, `tests/lib/test_helpers.sh`, `tests/00-manifest.sh`, and `tests/01-role-budgets.sh`.

## Phase 2 — Shared Kernel, Recorder Role, and Deterministic Gates

* [x] Execute `prompts/prompts-tasks/02-kernel-and-recorder.md`: extract kernel and Recorder, start the rule inventory and enforce ownership markers.
* [x] Execute `prompts/prompts-tasks/03-manifest-and-state-readers.md`: implement restricted YAML parsing and episode state validation.
* [x] Execute `prompts/prompts-tasks/04-phase-artifact-gates.md`: implement the four phase gates and test Git scope and verification policy.

## Phase 3 — Planner and Supervisor Roles

* [x] Ratify and execute `prompts/prompts-tasks/05-planner-and-supervisor.md`: extract both roles, extend the inventory and add ownership and gate fixtures.
* [x] Ratify and execute `prompts/prompts-tasks/06-consumer-fixtures-and-role-evals.md`: build reusable consumers, exercise route and recovery fixtures and prepare four behavioral evaluations.
* [x] Run the four authorized fresh-session evaluations for ambiguous scope, untrusted task context, failed gates and manual commit pauses.
* [x] Confirm human scores for cases 01–04 in `evals/` and update the [ownership inventory](documents/02-rule-ownership.md#task-06-evaluation-coverage): 4 of 4 passed.

## Phase 4 — Implementor Role, Writer Role, and Rule Composer

* [x] Ratify and execute `prompts/prompts-tasks/07-implementor.md`: extract the Implementor, extend ownership checks and prepare two behavioral cases.
* [x] Ratify and execute `prompts/prompts-tasks/08-writer.md`: extract the two-pass Writer, test handoff integrity and prepare an independent review case.
* [x] Ratify and execute `prompts/prompts-tasks/09-capability-and-flavor-overlays.md`: extract eleven optional overlays and test role eligibility and ownership.
* [x] Ratify and execute `prompts/prompts-tasks/10-rule-composer.md`: assemble one role with applicable overlays, guidance and local extensions, validate deviations and measure deterministic output across profiles.
* [x] Ratify and execute `prompts/prompts-tasks/11-ownership-review-and-recorder-evals.md`: review ownership coverage and prepare two Recorder cases with offline gate checks.
* [x] Run and score Implementor cases 05–06 and Recorder cases 08–09 in fresh sessions (four human-approved passes, 2026-12-26).
* [x] Ratify and execute `prompts/prompts-tasks/12-live-safeguards-and-corrections.md`: restore mandatory Implementor safeguards and kernel correction and clarification rules with offline tests.
* [x] Run and score cases 10 and 11 with tools disabled (human-approved FAIL and PASS respectively, 2026-12-26).
* [x] Ratify and execute `prompts/prompts-tasks/13-incremental-verification-advice.md`: require explicit advice to verify every subsequent live change before continuing.
* [x] Rerun unchanged case 10 after Task 13 with tools disabled (human-approved PASS, 2026-12-26; original FAIL preserved).
* [x] Ratify and execute `prompts/prompts-tasks/14-generated-output-protection.md`: protect `site.out/` and `dataflow.out/` consistently across planning, configuration, episode state and artifact gates.
* [x] Ratify and execute `prompts/prompts-tasks/15-planner-terminology-and-feature-numbering.md`: cover terminology, authorized glossary updates and feature numbering within each layer.
* [x] Run and score Planner case 12 (human-approved FAIL for extra clarification prose, 2026-12-26).
* [x] Ratify and execute `prompts/prompts-tasks/16-clarification-only-replies.md`: require essential context inside blocking questions and omit separate commentary.
* [x] Rerun unchanged cases 11 and 12 after Task 16 (human-approved PASS and FAIL respectively, 2026-12-26).
* [x] Ratify and execute `prompts/prompts-tasks/17-behavioral-scoring.md`: separate semantic accuracy, decision necessity and response format in human reviews while preserving each case's overall criteria.
* [x] Adopt Option B for K07: permit concise facts directly supporting a necessary clarification question.
* [x] Ratify and execute `prompts/prompts-tasks/18-decision-focused-clarification.md`: update the shared kernel and prepare behavioral case 13 without changing historical cases.
* [x] Run case 13 in a fresh Planner session (human-approved FAIL for the missing collision decision and independent findings, 2026-12-26).
* [x] Ratify and execute `prompts/prompts-tasks/19-planner-feature-collisions.md`: distinguish the intended feature from the numbering decision and separate inspection from clarification.
* [x] Rerun unchanged case 13 after Task 19 (human-approved PASS, 2026-12-26; original FAIL preserved). Promote G06 and K07 for the tested coverage.
* [x] Ratify and execute `prompts/prompts-tasks/20-supervisor-completion-and-acceptance.md`: distinguish completion evidence, launcher state and human acceptance; preserve the authorized workflow.
* [x] Run Supervisor case 14 in a fresh session (human-approved PASS, 2026-12-26). Promote G09 for simulated reporting and workflow decisions.
* [x] Review Phase 4 closure against Episode D (2026-12-26). Offline work supports Phase 5 profile development; carry Writer verification forward.
* [x] Close the Phase 4 offline scope with human approval (2026-12-26). Carry Writer case 07 into Phase 5.

## Phase 5 — Minimal `AGENTS.md` Spec and Startup Injector

* [x] Ratify and execute `prompts/prompts-tasks/21-semantic-chain-directories.md`: migrate the eleven prompt subdirectories and reconcile references before profile implementation.
* [x] After the migration, ratify and execute `prompts/prompts-tasks/22-profile-resolution.md`: define the three profiles, document minimal consumer frontmatter and share offline profile resolution with the composer.
* [x] Ratify and execute `prompts/prompts-tasks/23-named-bundle-verification.md`: verify pinned installed bundles offline and exercise both Writer pass-2 callers.
* [x] Ratify and execute `prompts/prompts-tasks/24-development-rules-bundle.md`: build reproducible development rules archives with `make bundle` and verify their contents in an isolated installation.
* [x] Ratify and execute `prompts/prompts-tasks/25-atomic-bundle-installation.md`: install pinned local archives atomically and verify cache reuse, interruption and concurrent installation in isolated fixtures.
* [x] Ratify and execute `prompts/prompts-tasks/26-independent-bootstrap.md`: install the independently versioned bootstrap in isolated fixtures and test verified protocol-1 delegation.
* [x] Ratify and execute `prompts/prompts-tasks/27-launcher-compatibility.md`: ship the protocol-1 launcher and check consumer schema, profile eligibility and required pinned bundle compatibility before dispatch preparation.
* [x] Ratify and execute `prompts/prompts-tasks/28-episode-status.md`: report saved episode state and advisory next actions through the verified launcher without modifying state.
* [x] Ratify and execute `prompts/prompts-tasks/29-atomic-episode-state.md`: implement the internal state writer, revision checks, legal transitions and persisted current-attempt evidence.
* [x] Task 32: integrate launcher-owned transitions with real baseline, scope, ancestry, manual commit and retry checks and terminal archival.
* [x] Task 34: verify native `dsh` role permissions in headless and web sessions.
* [x] Task 35: verify interactive OpenCode state reads, neighboring file protection and edit restrictions for all roles.
* [x] Task 33: verify direct OpenCode headless reads of the exact episode file for all five roles under default and custom paths; deny state edits and protect neighboring `.env` files.

* [x] Capture worker process, gate and test outcomes during launcher execution and verify their attribution in `harness-launch status` with fixture workers and real gates.
* [x] Task 36: prepare reproducible local rules and tagged guidance candidates and proposed pins for review.
* [x] Task 37: verify cold installation and subsequent reuse of the approved rules and guidance candidates in a disposable HOME (see `documents/03-candidate-verification.md`).
* [x] Task 38: verify read-only Writer pass-2 access to the selected draft, handoff and receipt under both harnesses.
* [x] Task 39: verify approved rules `2026-12-27.2` and guidance `2026-12-23.3` in cold and warm caches.
* [x] Task 40: resolve native OpenCode agent and `dsh` profile model preferences with explicit overrides and tier fallback.
* [x] Task 41: verify the approved rules `2026-12-27.3` and guidance `2026-12-23.3` pins before Writer review.
* [x] Writer case 07: human-approved PASS on 2026-12-27 in one fresh OpenCode session (see [review evidence](documents/02-rule-ownership.md#phase-5-writer-review)).
* [x] Task 30: implement optional JSON gate diagnostics.
* [x] Implement a shared workflow for interactive routing and direct headless execution.
* [x] Task 31: render dry runs and thin adapter commands for OpenCode and dsh.
* [x] Extend `bin/harness-launch.sh` for interactive and headless role launches plus `agent-plan`, `agent-implement`, `agent-write`, and `agent-record` workflows.
* [x] Validate rendered OpenCode V2 and `dsh` configurations in `tests/04-harness-launch.sh` and record the harness capability matrix with evidence per enforcement layer.
* [x] Task 33: add `make test-integration`, `make test-live` and `make test-all`; keep default tests offline and live runs explicitly authorized.

* [x] Review Phase 5 against Episode E on 2026-12-27. The case 07 fixture granted two read-only Git commands beyond the packaged Writer defaults; carry that distinction into pilot planning.

* [x] Task 42: use `agent-project-rules-<role>` for OpenCode agents and `dsh` web presets. All 40 native permission checks passed.

## Phase 6 — Single-Repository End-to-End Pilot

* [x] Task 66: [compare both harnesses with the legacy workflow](records/01-pilot-outcome.md#live-comparison--2026-12-28) on three tasks and propose measured profile budgets. Episode F failed acceptance.
* [x] Inventory import-dependent checks, verify synthetic consumers and `00-project-skeleton` compatibility, and rehearse pin migration before the active consumer pilot.

* [x] Pilot the minimal `AGENTS.md` manifest and installed launcher in an isolated `gnome-vcard-integration` worktree. See [preflight results](records/01-pilot-outcome.md).
* [x] Task 43: use `agent-project-<role>` and `agent-prose-writer` and document model choices and `dsh` profile defaults.
* [x] Task 44: ratify [domain-owned instructions and centralized orchestration](documents/04-agent-ownership.md) for five project and three prose agents.
* [x] Task 45: implement independent project review and split prose drafting, review and editing. Portable and native scripted checks passed.
* [x] Task 46: add the shared OpenCode model fallback after agent-specific settings. All 12 portable suites passed.
* [x] Approve and verify [both development pins](documents/03-candidate-verification.md#eight-agent-development-candidates--verified-2026-12-27) for isolated testing. Cold installation and warm reuse passed.
* [x] Task 48: prepare [cases 15–19](prompts/prompts-gates/gates-behavior/README.md#specialist-setup-for-cases-1519). All five requests extracted cleanly and six fixture states rendered identical prompts across the two harnesses.
* [x] Task 49: run [Stage A cases 15–18](documents/02-rule-ownership.md#task-49--stage-a-observations-2026-12-27) once on each headless harness. Preserve all eight results.
* [x] Task 50: preserve episode references in custom worker requests.
* [x] Task 51: derive final writing permissions and messages from the task operations.
* [x] Task 52: validate the split handoff baseline before issuing or consuming a receipt.
* [x] Task 53: verify approved rules `2026-12-27.7` and unchanged guidance `2026-12-27.1` for isolated testing.
* [x] Task 54: prepare a [story-based interface review guide](documents/05-interface-review.md) and manual case 20.
* [x] Task 55: [recheck four affected sessions](documents/02-rule-ownership.md#task-55--four-authorized-rechecks-2026-12-27). Three launcher checks passed; dsh case 15 exposed a report format mismatch.
* [x] Task 56: specify exactly two review sections and diagnose invalid headings and missing work citations.
* [x] Task 57: verify the [review format candidate](documents/03-candidate-verification.md#project-review-format--verified-2026-12-27) with unchanged guidance.
* [x] Task 58: [repeat dsh case 15](documents/02-rule-ownership.md#task-58--project-reviewer-recheck-2026-12-27) once. The launcher accepted the report; retain the accuracy caveat for human review.
* [x] Task 61: stage [interface design guidance](interface-dev/README.md), a walkthrough worksheet and separate first and follow-up requests for manual calibration.
* [x] Task 62: connect [historical research](interface-dev/references/foundations.md) to design checks and their limits.
* [x] Task 63: prepare the [report template](interface-dev/checklist/interface-review.md) and [facilitator assessment](documents/06-interface-assessment.md) with two worked rounds.
* [x] Task 64: preserve [three case 20 sessions](documents/07-interface-calibration.md) and guard follow-up assembly against empty responses and tool markup. One reviewer produced both reports.
* [x] Task 64A: [define portable interface reviewer instructions](prompts/prompts-tasks/64a-interface-reviewer.md) and test the original and revised inputs offline.
* [x] Task 64B (offline): [prepare matched comparisons](documents/09-interface-comparison.md) and verify Pi 1.12.0 request construction with simulated responses.
* [x] Task 64C: verify [Aider Ask after repair](documents/09-interface-comparison.md#aider-ask-after-repair) offline.
* [x] Task 64D: implement and exercise the [isolated interface runner](documents/10-interface-runner.md) with simulated responses.
* [x] Task 64E: run the [approved pilot](documents/11-interface-pilot.md). Five initial reports returned; the byte limit withheld three follow-ups.
* [x] Task 64F: complete the [three authorized follow-ups](documents/11-interface-pilot.md#what-the-follow-ups-changed) in a separate ledger. Human assessment remains open.
* [x] Task 64G: extend the manual worksheet and recovery checks while preserving the pilot inputs.
* [x] Task 64H: prepare [independent assessment packets](documents/11-interface-pilot.md#independent-assessment--task-64h) for two readers.
* [ ] Collect both dated assessments and reconcile differences after independent scoring.
* [x] Task 64I: capture [local harness request differences](documents/12-local-harness-comparison.md) and establish an offline revision check.
* [x] Task 64J: complete the [authorized direct repeatability control](documents/13-interface-repeat.md). Four initial reports returned; independent human assessment remains open.
* [x] Task 64K: [verify controlled client messages](documents/14-controlled-harness-comparison.md) with synthetic responses only.
* [x] Task 64L: complete the [eight-request message comparison](documents/15-horizontal-results.md). Use the same [research ledger](documents/15-horizontal-results.md#spending-control) for future DeepSeek evaluations.
* [x] Task 64M: compare the frozen and extended reviewer on [case 21](documents/16-appointment-comparison.md). Four reports returned; human assessment remains open.
* [x] Task 64N: test [independent critique and revision](documents/17-interface-verification.md) on all four retained drafts. Masked assessment packets are ready.
* [x] Task 64O: compare [direct revision](documents/18-direct-revision.md) with the originals and assisted revisions. Independent assessment of the 12 reports remains open.
* [x] Task 64P: compare [reconstructed critique histories](documents/19-interface-history.md) with the three prior approaches. The 16-report assessment awaits human judgment.
* [x] Task 64Q: compare [counterexample-based verification](documents/20-counterexample-verification.md) across two domains. Twelve critiques await independent assessment.
* [x] Task 64R: test [bounded state models and reviewer explanations](documents/21-interface-states.md). Human assessment remains open.
* [ ] Calibrate the interface walkthrough with two independent reviewers before deciding on a new agent or capability overlay.
* [ ] Record human decisions for Stage A. Keep the original evidence when testing repairs.
* [x] Task 65: run the four [case 19 arms](documents/22-writing-comparison.md) under the Phase 6 instruction. Both split reviews failed validation.
* [ ] Collect human content decisions for case 19. Both paired comparisons are unscored because split finals are missing.
* [x] Confirm all five OpenCode model selections for the approved `2026-12-27.4` pilot pin.
* [x] Task 47: verify [rules `2026-12-27.6` with unchanged guidance](documents/03-candidate-verification.md#shared-model-fallback-candidate--2026-12-27) and confirm all eight native model selections for OpenCode and headless `dsh` offline.
* [ ] Demonstrate complete code, documentation and mixed episodes on both harnesses. Preserve the six stopped attempts. Investigate viewer failures, provider availability, mixed phase scope and citation handling before any separately authorized reruns.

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

* [x] The operator selected `gnome-vcard-integration` for Phase 6 after the `00-project-skeleton` rehearsal.
* [ ] Confirm default model identifiers for `recorder`, `planner`, `implementor`, and `writer` routes across OpenCode V2 and local `beast` / cloud `dsh` providers before Phase 5 freezes `profiles/*.yaml`.

## Recently Completed

* [x] Inspect `00-project-rules`, `00-project-skeleton`, `00-guidance-writing`, `00-homelab`, OpenCode V2, and `deepseek-harness`, and establish initial bootstrap and human planning artifacts (`01-plan.md`, `documents/01-plan-start.md`, `TODO.md`, `prompts/prompts-features/01..03`, and `prompts/prompts-tasks/01..02`) (2026-12-26).
