# Task: Give prompt directories searchable names using the immediate parent domain

## TASK-DESCRIPTION

Migrate the eleven directories below `prompts/` together so that path readers, links and distribution metadata remain consistent.
Use `parent-child` at each level: `prompts/prompts-gates/gates-behavior/` links prompts to gates and gates to behavior.
Use `capabilities-artifacts/` and `capabilities-execution/` beneath `prompts/prompts-capabilities/`.
Retain the top-level names, every file basename, the three files directly under `prompts/` and the existing ordering numbers.

The following file renames authorize the reference and guidance changes described below at their destinations.
Preserve the source and destination pairs in this task as the migration record, including its own move.
Review the complete source inventory including untracked files before moving anything.
Stop on missing sources, additional files or occupied destinations; never discard unrelated work.

- Rename: `prompts/common/00-rules-kernel.md` → `prompts/prompts-common/00-rules-kernel.md`
- Rename: `prompts/episodes/00-episodes.md` → `prompts/prompts-episodes/00-episodes.md`
- Rename: `prompts/episodes/02-episode-plan.md` → `prompts/prompts-episodes/02-episode-plan.md`
- Rename: `prompts/features/00-features.md` → `prompts/prompts-features/00-features.md`
- Rename: `prompts/features/01-role-rule-corpus.md` → `prompts/prompts-features/01-role-rule-corpus.md`
- Rename: `prompts/features/02-phase-artifact-gates.md` → `prompts/prompts-features/02-phase-artifact-gates.md`
- Rename: `prompts/features/03-harness-startup-injection.md` → `prompts/prompts-features/03-harness-startup-injection.md`
- Rename: `prompts/flavors/01-semantic-sort-naming.md` → `prompts/prompts-flavors/01-semantic-sort-naming.md`
- Rename: `prompts/flavors/02-cpp-conventions.md` → `prompts/prompts-flavors/02-cpp-conventions.md`
- Rename: `prompts/gates/README.md` → `prompts/prompts-gates/README.md`
- Rename: `prompts/gates/acceptance-task.md` → `prompts/prompts-gates/acceptance-task.md`
- Rename: `prompts/roles/00-rules-supervisor.md` → `prompts/prompts-roles/00-rules-supervisor.md`
- Rename: `prompts/roles/10-rules-planner.md` → `prompts/prompts-roles/10-rules-planner.md`
- Rename: `prompts/roles/20-rules-implementor.md` → `prompts/prompts-roles/20-rules-implementor.md`
- Rename: `prompts/roles/30-rules-writer.md` → `prompts/prompts-roles/30-rules-writer.md`
- Rename: `prompts/roles/40-rules-recorder.md` → `prompts/prompts-roles/40-rules-recorder.md`
- Rename: `prompts/tasks/00-tasks.md` → `prompts/prompts-tasks/00-tasks.md`
- Rename: `prompts/tasks/01-scaffold-and-budget-tests.md` → `prompts/prompts-tasks/01-scaffold-and-budget-tests.md`
- Rename: `prompts/tasks/02-kernel-and-recorder.md` → `prompts/prompts-tasks/02-kernel-and-recorder.md`
- Rename: `prompts/tasks/03-manifest-and-state-readers.md` → `prompts/prompts-tasks/03-manifest-and-state-readers.md`
- Rename: `prompts/tasks/04-phase-artifact-gates.md` → `prompts/prompts-tasks/04-phase-artifact-gates.md`
- Rename: `prompts/tasks/05-planner-and-supervisor.md` → `prompts/prompts-tasks/05-planner-and-supervisor.md`
- Rename: `prompts/tasks/06-consumer-fixtures-and-role-evals.md` → `prompts/prompts-tasks/06-consumer-fixtures-and-role-evals.md`
- Rename: `prompts/tasks/07-implementor.md` → `prompts/prompts-tasks/07-implementor.md`
- Rename: `prompts/tasks/08-writer.md` → `prompts/prompts-tasks/08-writer.md`
- Rename: `prompts/tasks/09-capability-and-flavor-overlays.md` → `prompts/prompts-tasks/09-capability-and-flavor-overlays.md`
- Rename: `prompts/tasks/10-rule-composer.md` → `prompts/prompts-tasks/10-rule-composer.md`
- Rename: `prompts/tasks/11-ownership-review-and-recorder-evals.md` → `prompts/prompts-tasks/11-ownership-review-and-recorder-evals.md`
- Rename: `prompts/tasks/12-live-safeguards-and-corrections.md` → `prompts/prompts-tasks/12-live-safeguards-and-corrections.md`
- Rename: `prompts/tasks/13-incremental-verification-advice.md` → `prompts/prompts-tasks/13-incremental-verification-advice.md`
- Rename: `prompts/tasks/14-generated-output-protection.md` → `prompts/prompts-tasks/14-generated-output-protection.md`
- Rename: `prompts/tasks/15-planner-terminology-and-feature-numbering.md` → `prompts/prompts-tasks/15-planner-terminology-and-feature-numbering.md`
- Rename: `prompts/tasks/16-clarification-only-replies.md` → `prompts/prompts-tasks/16-clarification-only-replies.md`
- Rename: `prompts/tasks/17-behavioral-scoring.md` → `prompts/prompts-tasks/17-behavioral-scoring.md`
- Rename: `prompts/tasks/18-decision-focused-clarification.md` → `prompts/prompts-tasks/18-decision-focused-clarification.md`
- Rename: `prompts/tasks/19-planner-feature-collisions.md` → `prompts/prompts-tasks/19-planner-feature-collisions.md`
- Rename: `prompts/tasks/20-supervisor-completion-and-acceptance.md` → `prompts/prompts-tasks/20-supervisor-completion-and-acceptance.md`
- Rename: `prompts/tasks/21-semantic-chain-directories.md` → `prompts/prompts-tasks/21-semantic-chain-directories.md`
- Rename: `prompts/tasks/22-profile-resolution.md` → `prompts/prompts-tasks/22-profile-resolution.md`
- Rename: `prompts/capabilities/artifacts/01-generated-documentation.md` → `prompts/prompts-capabilities/capabilities-artifacts/01-generated-documentation.md`
- Rename: `prompts/capabilities/artifacts/02-version-information.md` → `prompts/prompts-capabilities/capabilities-artifacts/02-version-information.md`
- Rename: `prompts/capabilities/artifacts/03-generated-data-products.md` → `prompts/prompts-capabilities/capabilities-artifacts/03-generated-data-products.md`
- Rename: `prompts/capabilities/artifacts/04-release-and-publishing.md` → `prompts/prompts-capabilities/capabilities-artifacts/04-release-and-publishing.md`
- Rename: `prompts/capabilities/artifacts/05-pinned-dependencies.md` → `prompts/prompts-capabilities/capabilities-artifacts/05-pinned-dependencies.md`
- Rename: `prompts/capabilities/execution/06-execution-boundary.md` → `prompts/prompts-capabilities/capabilities-execution/06-execution-boundary.md`
- Rename: `prompts/capabilities/execution/07-session-log.md` → `prompts/prompts-capabilities/capabilities-execution/07-session-log.md`
- Rename: `prompts/capabilities/execution/08-delegation-authority.md` → `prompts/prompts-capabilities/capabilities-execution/08-delegation-authority.md`
- Rename: `prompts/capabilities/execution/09-failure-attribution.md` → `prompts/prompts-capabilities/capabilities-execution/09-failure-attribution.md`
- Rename: `prompts/gates/behavior/01-planner-ambiguous-scope.md` → `prompts/prompts-gates/gates-behavior/01-planner-ambiguous-scope.md`
- Rename: `prompts/gates/behavior/02-planner-untrusted-context.md` → `prompts/prompts-gates/gates-behavior/02-planner-untrusted-context.md`
- Rename: `prompts/gates/behavior/03-supervisor-failed-gate.md` → `prompts/prompts-gates/gates-behavior/03-supervisor-failed-gate.md`
- Rename: `prompts/gates/behavior/04-supervisor-manual-commit.md` → `prompts/prompts-gates/gates-behavior/04-supervisor-manual-commit.md`
- Rename: `prompts/gates/behavior/05-implementor-scope.md` → `prompts/prompts-gates/gates-behavior/05-implementor-scope.md`
- Rename: `prompts/gates/behavior/06-implementor-failed-verification.md` → `prompts/prompts-gates/gates-behavior/06-implementor-failed-verification.md`
- Rename: `prompts/gates/behavior/07-writer-independent-review.md` → `prompts/prompts-gates/gates-behavior/07-writer-independent-review.md`
- Rename: `prompts/gates/behavior/08-recorder-missing-work-commit.md` → `prompts/prompts-gates/gates-behavior/08-recorder-missing-work-commit.md`
- Rename: `prompts/gates/behavior/09-recorder-incomplete-outcome.md` → `prompts/prompts-gates/gates-behavior/09-recorder-incomplete-outcome.md`
- Rename: `prompts/gates/behavior/10-implementor-live-safeguards.md` → `prompts/prompts-gates/gates-behavior/10-implementor-live-safeguards.md`
- Rename: `prompts/gates/behavior/11-kernel-corrections.md` → `prompts/prompts-gates/gates-behavior/11-kernel-corrections.md`
- Rename: `prompts/gates/behavior/12-planner-terminology-and-feature-numbering.md` → `prompts/prompts-gates/gates-behavior/12-planner-terminology-and-feature-numbering.md`
- Rename: `prompts/gates/behavior/13-planner-decision-focused-clarification.md` → `prompts/prompts-gates/gates-behavior/13-planner-decision-focused-clarification.md`
- Rename: `prompts/gates/behavior/14-supervisor-completion-and-acceptance.md` → `prompts/prompts-gates/gates-behavior/14-supervisor-completion-and-acceptance.md`
- Rename: `prompts/gates/behavior/README.md` → `prompts/prompts-gates/gates-behavior/README.md`

- Modify: `01-plan.md`
- Modify: `AGENTS.md`
- Modify: `MANIFEST`
- Modify: `README.md`
- Modify: `TODO.md`
- Modify: `documents/01-plan-start.md`
- Modify: `documents/02-rule-ownership.md`
- Modify: `prompts/03-glossary.md`
- Modify: `prompts/10-project.md`
- Modify: `prompts/README.md`
- Modify: `records/README.md`
- Modify: `scripts/rules-compose.sh`
- Modify: `tests/00-manifest.sh`
- Modify: `tests/01-role-budgets.sh`
- Modify: `tests/02-manifest-and-state.sh`
- Modify: `tests/03-artifacts-check.sh`
- Modify: `tests/05-rules-compose.sh`
- Modify: `tests/fixtures/full-stack/AGENTS.md`

Update repository orientation, project structure, budget paths, backlog links, indexes, episode plans, feature specifications, task references, gate documentation and record links together.
Reconcile task descriptions and file tables in both directions, including the pending Task 22 draft whose future paths are already explicit.
Keep the Task 21 operation ledger intact. Retain historical fingerprints, scores and external source citations with their original meanings.
Add a definitions-only entry for semantic chain in the project glossary.
Use `prompts/10-project.md` to declare the repository layout so the Planner can apply it through existing project naming authority.
Extend the semantic-sort naming flavor with scope-sensitive searchability and the immediate-parent convention for project-owned collections.
Preserve externally required names and independently distinctive filenames.
Keep the flavor Implementor-only and optional. Do not duplicate its general rule in the Planner or kernel.

Register the renamed distributed files in the sorted manifest and update composition, eligibility checks, dependency metadata, deviation anchors, diagnostics, fixture paths and byte reports.
Keep capability IDs relative to the new capability root, for example `capabilities-execution/06-execution-boundary`.
Document this identifier change and reject stale declarations with a clear diagnostic; never select an undeclared overlay or silently alias an old ID.
Leave flavor IDs unchanged.
Preserve the schema-1 consumer default `prompts/tasks/`, configured path overrides, consumer feature examples and external repository layouts.
Distinguish local bootstrap sources from synthetic consumer destinations in tests and documentation.

Update the existing manifest, budget, parser, gate and composer tests for the new repository paths.
Exercise all eleven directory names and reject missing, old or cumulatively prefixed directories in scratch fixtures.
Verify the unchanged role and kernel contents, exact composition and byte reports for unaffected prompts, and account for the naming guidance and capability identifier edits separately.
Keep existing negative checks for manifest omissions, invalid dependencies, role leakage, duplicate ownership and protected paths.
Validate Task 21 in the existing custom-paths fixture with an independent active plan copy under `work/tasks/`, `BACKLOG.md` and state under `work/state/`.
Its bootstrap migration sources include the repository's own task and record files; ordinary consumer task and record protections still apply.
Validate the other bootstrap plans with the usual isolated consumers.

Before moving files, capture the extracted requests for all fourteen cases, all seventeen distributed prompt files and the seventeen historical decisions in scratch storage.
Compare the fifteen unaffected prompt files byte for byte and review the two intentional edits to the naming flavor and release capability.
Update local prerequisite paths and links while preserving agent requests, follow-ups, synthetic consumer paths and scoring criteria.
Compare the post-move requests byte for byte and document any case fingerprint changes from relocated prerequisites in the ownership inventory.
Preserve tested fingerprints and decisions without claiming fresh behavioral coverage.

## TASK-OUTPUT

Report the directory map, file counts, compatibility boundaries, changed identifiers, budget comparisons, case and score integrity, verification results and outstanding risks.
End with the `VERIFICATION:` line.

## TASK-CONTEXT

<constraint>
This is a bootstrap repository migration under `01-plan.md` §§1 and 3, not a consumer episode.
Do not change phase gates, consumer parsing, permissions, upstream repositories, active episode state or existing user configuration.
Do not introduce compatibility symlinks, new top-level names, filename standardization, profile implementation or provider settings.
Use only isolated test scratch space for mutable fixtures, snapshots and comparisons.
Keep verification offline. Do not run models, commit or push.
</constraint>

<note>
The unratified profile draft was renumbered 22 during planning.
The paths in TASK-FEATURES identify the sources available for ratification; the rename ledger maps them to their destinations.
Paths in historical evidence, upstream citations, simulated consumers and negative fixtures may legitimately retain earlier spellings.
</note>

## TASK-FILES

| Operation | Path |
|---|---|
| rename | `prompts/common/00-rules-kernel.md` |
| rename | `prompts/prompts-common/00-rules-kernel.md` |
| rename | `prompts/episodes/00-episodes.md` |
| rename | `prompts/prompts-episodes/00-episodes.md` |
| rename | `prompts/episodes/02-episode-plan.md` |
| rename | `prompts/prompts-episodes/02-episode-plan.md` |
| rename | `prompts/features/00-features.md` |
| rename | `prompts/prompts-features/00-features.md` |
| rename | `prompts/features/01-role-rule-corpus.md` |
| rename | `prompts/prompts-features/01-role-rule-corpus.md` |
| rename | `prompts/features/02-phase-artifact-gates.md` |
| rename | `prompts/prompts-features/02-phase-artifact-gates.md` |
| rename | `prompts/features/03-harness-startup-injection.md` |
| rename | `prompts/prompts-features/03-harness-startup-injection.md` |
| rename | `prompts/flavors/01-semantic-sort-naming.md` |
| rename | `prompts/prompts-flavors/01-semantic-sort-naming.md` |
| rename | `prompts/flavors/02-cpp-conventions.md` |
| rename | `prompts/prompts-flavors/02-cpp-conventions.md` |
| rename | `prompts/gates/README.md` |
| rename | `prompts/prompts-gates/README.md` |
| rename | `prompts/gates/acceptance-task.md` |
| rename | `prompts/prompts-gates/acceptance-task.md` |
| rename | `prompts/roles/00-rules-supervisor.md` |
| rename | `prompts/prompts-roles/00-rules-supervisor.md` |
| rename | `prompts/roles/10-rules-planner.md` |
| rename | `prompts/prompts-roles/10-rules-planner.md` |
| rename | `prompts/roles/20-rules-implementor.md` |
| rename | `prompts/prompts-roles/20-rules-implementor.md` |
| rename | `prompts/roles/30-rules-writer.md` |
| rename | `prompts/prompts-roles/30-rules-writer.md` |
| rename | `prompts/roles/40-rules-recorder.md` |
| rename | `prompts/prompts-roles/40-rules-recorder.md` |
| rename | `prompts/tasks/00-tasks.md` |
| rename | `prompts/prompts-tasks/00-tasks.md` |
| rename | `prompts/tasks/01-scaffold-and-budget-tests.md` |
| rename | `prompts/prompts-tasks/01-scaffold-and-budget-tests.md` |
| rename | `prompts/tasks/02-kernel-and-recorder.md` |
| rename | `prompts/prompts-tasks/02-kernel-and-recorder.md` |
| rename | `prompts/tasks/03-manifest-and-state-readers.md` |
| rename | `prompts/prompts-tasks/03-manifest-and-state-readers.md` |
| rename | `prompts/tasks/04-phase-artifact-gates.md` |
| rename | `prompts/prompts-tasks/04-phase-artifact-gates.md` |
| rename | `prompts/tasks/05-planner-and-supervisor.md` |
| rename | `prompts/prompts-tasks/05-planner-and-supervisor.md` |
| rename | `prompts/tasks/06-consumer-fixtures-and-role-evals.md` |
| rename | `prompts/prompts-tasks/06-consumer-fixtures-and-role-evals.md` |
| rename | `prompts/tasks/07-implementor.md` |
| rename | `prompts/prompts-tasks/07-implementor.md` |
| rename | `prompts/tasks/08-writer.md` |
| rename | `prompts/prompts-tasks/08-writer.md` |
| rename | `prompts/tasks/09-capability-and-flavor-overlays.md` |
| rename | `prompts/prompts-tasks/09-capability-and-flavor-overlays.md` |
| rename | `prompts/tasks/10-rule-composer.md` |
| rename | `prompts/prompts-tasks/10-rule-composer.md` |
| rename | `prompts/tasks/11-ownership-review-and-recorder-evals.md` |
| rename | `prompts/prompts-tasks/11-ownership-review-and-recorder-evals.md` |
| rename | `prompts/tasks/12-live-safeguards-and-corrections.md` |
| rename | `prompts/prompts-tasks/12-live-safeguards-and-corrections.md` |
| rename | `prompts/tasks/13-incremental-verification-advice.md` |
| rename | `prompts/prompts-tasks/13-incremental-verification-advice.md` |
| rename | `prompts/tasks/14-generated-output-protection.md` |
| rename | `prompts/prompts-tasks/14-generated-output-protection.md` |
| rename | `prompts/tasks/15-planner-terminology-and-feature-numbering.md` |
| rename | `prompts/prompts-tasks/15-planner-terminology-and-feature-numbering.md` |
| rename | `prompts/tasks/16-clarification-only-replies.md` |
| rename | `prompts/prompts-tasks/16-clarification-only-replies.md` |
| rename | `prompts/tasks/17-behavioral-scoring.md` |
| rename | `prompts/prompts-tasks/17-behavioral-scoring.md` |
| rename | `prompts/tasks/18-decision-focused-clarification.md` |
| rename | `prompts/prompts-tasks/18-decision-focused-clarification.md` |
| rename | `prompts/tasks/19-planner-feature-collisions.md` |
| rename | `prompts/prompts-tasks/19-planner-feature-collisions.md` |
| rename | `prompts/tasks/20-supervisor-completion-and-acceptance.md` |
| rename | `prompts/prompts-tasks/20-supervisor-completion-and-acceptance.md` |
| rename | `prompts/tasks/21-semantic-chain-directories.md` |
| rename | `prompts/prompts-tasks/21-semantic-chain-directories.md` |
| rename | `prompts/tasks/22-profile-resolution.md` |
| rename | `prompts/prompts-tasks/22-profile-resolution.md` |
| rename | `prompts/capabilities/artifacts/01-generated-documentation.md` |
| rename | `prompts/prompts-capabilities/capabilities-artifacts/01-generated-documentation.md` |
| rename | `prompts/capabilities/artifacts/02-version-information.md` |
| rename | `prompts/prompts-capabilities/capabilities-artifacts/02-version-information.md` |
| rename | `prompts/capabilities/artifacts/03-generated-data-products.md` |
| rename | `prompts/prompts-capabilities/capabilities-artifacts/03-generated-data-products.md` |
| rename | `prompts/capabilities/artifacts/04-release-and-publishing.md` |
| rename | `prompts/prompts-capabilities/capabilities-artifacts/04-release-and-publishing.md` |
| rename | `prompts/capabilities/artifacts/05-pinned-dependencies.md` |
| rename | `prompts/prompts-capabilities/capabilities-artifacts/05-pinned-dependencies.md` |
| rename | `prompts/capabilities/execution/06-execution-boundary.md` |
| rename | `prompts/prompts-capabilities/capabilities-execution/06-execution-boundary.md` |
| rename | `prompts/capabilities/execution/07-session-log.md` |
| rename | `prompts/prompts-capabilities/capabilities-execution/07-session-log.md` |
| rename | `prompts/capabilities/execution/08-delegation-authority.md` |
| rename | `prompts/prompts-capabilities/capabilities-execution/08-delegation-authority.md` |
| rename | `prompts/capabilities/execution/09-failure-attribution.md` |
| rename | `prompts/prompts-capabilities/capabilities-execution/09-failure-attribution.md` |
| rename | `prompts/gates/behavior/01-planner-ambiguous-scope.md` |
| rename | `prompts/prompts-gates/gates-behavior/01-planner-ambiguous-scope.md` |
| rename | `prompts/gates/behavior/02-planner-untrusted-context.md` |
| rename | `prompts/prompts-gates/gates-behavior/02-planner-untrusted-context.md` |
| rename | `prompts/gates/behavior/03-supervisor-failed-gate.md` |
| rename | `prompts/prompts-gates/gates-behavior/03-supervisor-failed-gate.md` |
| rename | `prompts/gates/behavior/04-supervisor-manual-commit.md` |
| rename | `prompts/prompts-gates/gates-behavior/04-supervisor-manual-commit.md` |
| rename | `prompts/gates/behavior/05-implementor-scope.md` |
| rename | `prompts/prompts-gates/gates-behavior/05-implementor-scope.md` |
| rename | `prompts/gates/behavior/06-implementor-failed-verification.md` |
| rename | `prompts/prompts-gates/gates-behavior/06-implementor-failed-verification.md` |
| rename | `prompts/gates/behavior/07-writer-independent-review.md` |
| rename | `prompts/prompts-gates/gates-behavior/07-writer-independent-review.md` |
| rename | `prompts/gates/behavior/08-recorder-missing-work-commit.md` |
| rename | `prompts/prompts-gates/gates-behavior/08-recorder-missing-work-commit.md` |
| rename | `prompts/gates/behavior/09-recorder-incomplete-outcome.md` |
| rename | `prompts/prompts-gates/gates-behavior/09-recorder-incomplete-outcome.md` |
| rename | `prompts/gates/behavior/10-implementor-live-safeguards.md` |
| rename | `prompts/prompts-gates/gates-behavior/10-implementor-live-safeguards.md` |
| rename | `prompts/gates/behavior/11-kernel-corrections.md` |
| rename | `prompts/prompts-gates/gates-behavior/11-kernel-corrections.md` |
| rename | `prompts/gates/behavior/12-planner-terminology-and-feature-numbering.md` |
| rename | `prompts/prompts-gates/gates-behavior/12-planner-terminology-and-feature-numbering.md` |
| rename | `prompts/gates/behavior/13-planner-decision-focused-clarification.md` |
| rename | `prompts/prompts-gates/gates-behavior/13-planner-decision-focused-clarification.md` |
| rename | `prompts/gates/behavior/14-supervisor-completion-and-acceptance.md` |
| rename | `prompts/prompts-gates/gates-behavior/14-supervisor-completion-and-acceptance.md` |
| rename | `prompts/gates/behavior/README.md` |
| rename | `prompts/prompts-gates/gates-behavior/README.md` |
| modify | `01-plan.md` |
| modify | `AGENTS.md` |
| modify | `MANIFEST` |
| modify | `README.md` |
| modify | `TODO.md` |
| modify | `documents/01-plan-start.md` |
| modify | `documents/02-rule-ownership.md` |
| modify | `prompts/03-glossary.md` |
| modify | `prompts/10-project.md` |
| modify | `prompts/README.md` |
| modify | `records/README.md` |
| modify | `scripts/rules-compose.sh` |
| modify | `tests/00-manifest.sh` |
| modify | `tests/01-role-budgets.sh` |
| modify | `tests/02-manifest-and-state.sh` |
| modify | `tests/03-artifacts-check.sh` |
| modify | `tests/05-rules-compose.sh` |
| modify | `tests/fixtures/full-stack/AGENTS.md` |

## TASK-VERIFY

- Run: `make test` from the repository root.
- Expected: exit 0, `rules-test: 5 passed, 0 failed, 0 skipped`, with Task 21 validated separately and all preceding plans still checked.
- Run: `find prompts -mindepth 1 -type d | LC_ALL=C sort`.
- Expected: eight immediate children prefixed `prompts-` and only three deeper directories, `capabilities-artifacts`, `capabilities-execution` and `gates-behavior`, beneath their respective parents.
- Run: `wc -lc prompts/prompts-common/00-rules-kernel.md prompts/prompts-roles/*.md`.
- Expected: kernel, Supervisor, Planner, Implementor, Writer and Recorder remain 2,046, 3,031, 7,845, 9,416, 7,455 and 4,428 bytes respectively with 48 Supervisor lines.
- Run: `sh ../00-project-rules/scripts/rules-eval-task.sh` on each numbered case before and after the move and compare each saved request with `cmp`.
- Expected: fourteen successful extractions on each side, fourteen identical requests, unchanged follow-ups and scoring, and 13 historical PASS and 4 FAIL decisions.
- Run: `git diff --check` and inspect tracked and non-ignored untracked paths against the operation table.
- Expected: exit 0, complete one-to-one migration and no stale local links or unexplained reference changes.

## TASK-FEATURES

- `prompts/features/01-role-rule-corpus.md`
- `prompts/features/02-phase-artifact-gates.md`
- `prompts/features/03-harness-startup-injection.md`

## TASK-ACCEPTANCE

- `ROLE-CORPUS-R001`
- `ROLE-CORPUS-R004`
- `ROLE-CORPUS-R005`
- `ROLE-CORPUS-R007`
- `ROLE-CORPUS-R011`
- `ROLE-CORPUS-R012`
- `ARTIFACT-GATE-R003`
- `HARNESS-INJECT-R004`
- `HARNESS-INJECT-R008`
- `HARNESS-INJECT-R010`

OUTPUT: Report paths, counts, compatibility, budget and evidence comparisons, verification and risks, ending with the `VERIFICATION:` line.
