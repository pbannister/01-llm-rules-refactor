# Task: Report saved episode status through the verified launcher

## TASK-DESCRIPTION

- Modify: `prompts/prompts-features/03-harness-startup-injection.md`
Define the read-only `harness-launch status [--project DIR]` contract for `HARNESS-INJECT-R014`.
Use the existing bootstrap, canonical project selection, protocol 1 and verified executing rules installation as for `check`.
Report saved state independently of role selection, guidance availability, model configuration and dispatch readiness.
Document the output order, absent-state result, error behavior, verification limits and advisory actions below.
Keep the phase and transition rules in `ARTIFACT-GATE-R007` authoritative.
Replace the earlier reservation of `status` while retaining the other command restrictions.

- Modify: `scripts/episode-read.sh`
Add a read-only `status [--root DIR]` mode to the existing reader.
Use its single manifest parser invocation to resolve the configured state directory, profile, task and record directories and test command.
In status mode only, determine the phase and writing pass from the saved fields inside the existing validator, independent of field order.
Require an exact supported phase and an exact `1` or `2` for a writing pass before applying the existing phase, route, status, path and commit consistency checks.
Keep explicit phase invocations, their pass defaults, diagnostics and literal output unchanged.
Reject `--pass` for status and preserve the existing state schema and allowlists.
Do not parse the state file in a second implementation or evaluate any state or helper text as shell code.

For status only, distinguish a missing configured directory or absent `active-episode.env` from an inaccessible directory, dangling link, linked component, nonregular file, empty file or malformed state.
Treat absence as successful `STATUS=NONE` followed by LF without creating the file or its parent.
Reject unsafe or unreadable paths, including hard-linked state files, and inconsistent state with nonzero status and no stdout.
Return populated validated fields to the launcher as literal records, with a separate derived `TEST_POLICY=ENABLED` or `TEST_POLICY=DISABLED` record from the current manifest's `test_cmd`.
Never accept that derived field in the saved file or include it in existing phase-reader output.

- Modify: `bin/harness-launch.sh`
Support `status` alongside `check` after verified delegation.
Require exactly one canonical project selector supplied by the bootstrap, before or after the subcommand, with no other status arguments.
Share the existing executing-directory, pinned rules, protocol and project stability checks and require the manifest-listed sibling episode reader for status.
Use that reader without requiring a selected role, route, active task artifact, guidance installation, Git history or a clean worktree.
Do not invoke the profile resolver, composer, phase gates, Git, project commands, adapters or models to inspect status.
Never search neighboring directories, another worktree or the default location when a custom state directory is selected.
Keep the existing `check` interface and output byte-identical.

For absence emit exactly `STATUS=NONE` and `NEXT_ACTION=NONE`, each followed by LF.
For populated state emit LF-terminated literal `KEY=value` records in this order: `EPISODE_ID`, `EPISODE_TYPE`, `PHASE`, optional `WRITE_PASS`, `STATUS`, optional `ACTIVE_TASK_FILE`, optional `RECORD_TYPE` and `ACTIVE_RECORD_FILE`, `VERIFICATION`, `TEST_POLICY`, `NEXT_ACTION`.
Use `EPISODE_TYPE` for the saved route and include both record fields only in the record phase.
Keep incident and handoff records independent of task paths and preserve literal spaces and equals signs in validated values.
Never print raw configuration, commit IDs, neighboring environment data, absolute home paths or arbitrary helper diagnostics.
Return zero for a valid report including a saved failure, block or cancellation.
Reject invalid invocations, reader failures and malformed helper output with empty stdout, nonzero status and a concise diagnostic identifying the failed stage.

Describe saved phase verification separately from current project test policy, commit progress, episode completion and human acceptance.
Report `VERIFICATION=PASSED` for `VERIFIED`, all three manual commit pauses and `COMPLETE`, as these require successful phase verification under the existing transition contract.
Use `PENDING` for `ACTIVE`, `FAILED_OR_WORKER_ERROR` for `FAILED` and `UNKNOWN` for `BLOCKED` or `CANCELLED`.
Report `TEST_POLICY=NOT_APPLICABLE` outside implementation, and the reader's current enabled or disabled policy for implementation.
Never infer a particular test invocation, a failed gate from an undifferentiated worker failure, or current artifact validity from a saved status.
Explicitly defer precise historical worker, gate and individual test results to separately authorized persisted evidence in the transition task.

Use the following advisory `NEXT_ACTION` values without attempting any transition:

| Saved state | Action |
|---|---|
| `ACTIVE` | `CHECK_CURRENT_PHASE` |
| `VERIFIED` plan or `AWAITING_BASELINE` | `ESTABLISH_BASELINE` |
| `VERIFIED` implement or final writing pass, or `AWAITING_WORK_COMMIT` | `CHECK_WORK_COMMIT` |
| `VERIFIED` writing pass 1 | `PREPARE_FRESH_PASS_2` |
| `VERIFIED` record or `AWAITING_RECORD_COMMIT` | `CHECK_RECORD_COMMIT` |
| `BLOCKED` | `RESOLVE_PREREQUISITES` |
| `FAILED` | `REVIEW_FAILURE` |
| `COMPLETE` or `CANCELLED` | `NONE` |

- Modify: `README.md`
Document current-directory and explicit-project status queries, representative reports, absence and error semantics, advisory actions and the limits of saved verification evidence.
Update the supported command list and retain the remaining launcher restrictions.
- Modify: `tests/03-artifacts-check.sh`
Include Task 28 in isolated plan validation.
- Modify: `tests/02-manifest-and-state.sh`
Exercise the reader's status mode and absent-state handling, strict phase and pass discovery, path safety, malformed input and parity with explicit phase validation.
Preserve independent regression coverage for existing phase calls and the default writing pass.
- Modify: `tests/04-harness-launch.sh`
Replace the unsupported-status expectation with end-to-end status tests using the existing private bootstrap and real packaged rules installation.
Exercise exact output for all supported statuses, all three episode types, both writing passes, all record types, disabled and enabled tests, manual pauses, default paths and configured overrides.
Cover current and explicit selection, literal filenames, out-of-order records, repeated reads, missing guidance and an absent task artifact.
Create two isolated linked Git worktrees in test scratch with distinct state for the same relative path and prove queries remain scoped to the selected worktree.
Test missing state, unsafe files, invalid configuration, inconsistent phases or passes, malformed or duplicate keys, unsupported arguments and an invalid reader result.
Verify no fallback to default state or exposure of neighboring files, no project command execution and no writes to project, worktree, state, cache or bootstrap through bounded subprocesses and before/after snapshots.
Keep existing compatibility coverage and unsupported dispatch and dry-run checks.

## TASK-OUTPUT

Report changed paths, status output and verification semantics, reader compatibility, worktree isolation, negative coverage, distribution and regression results, and remaining limitations.
End with the `VERIFICATION:` line.

## TASK-CONTEXT

<constraint>
Keep all mutable fixtures, Git repositories, worktrees, archives, installations and pins in numbered test scratch directories.
Allow only disposable scratch Git history for linked-worktree fixtures without external hooks or signing.
Never modify the working repository's Git history, real worktrees, pins, caches, upstream repositories or operator installation.
Do not introduce a new state key, state writer, transition, repair, retry, commit action, adapter, model invocation, live test or release publication.
Preserve the 30-entry distribution inventory, independent bootstrap, manifest parser, profile and bundle resolvers, gate implementation, Markdown instructions and behavioral history.
</constraint>

<note>
The saved `FAILED` status covers both worker and gate failures and contains no separate check outcome.
The current manifest's test policy cannot establish which tests actually ran earlier.
This task delivers the read-only reporting subset of `HARNESS-INJECT-R014`; leave exact historical check outcomes open until the launcher persists that evidence.
</note>

## TASK-FILES

| Operation | Path |
|---|---|
| modify | `prompts/prompts-features/03-harness-startup-injection.md` |
| modify | `scripts/episode-read.sh` |
| modify | `bin/harness-launch.sh` |
| modify | `README.md` |
| modify | `tests/03-artifacts-check.sh` |
| modify | `tests/02-manifest-and-state.sh` |
| modify | `tests/04-harness-launch.sh` |

## TASK-VERIFY

- Run: `sh tests/02-manifest-and-state.sh` and `sh tests/04-harness-launch.sh` from the repository root.
- Expected: both exit 0 with `PASS 02-manifest-and-state` and `PASS 04-harness-launch`, including unchanged eligibility results and isolated status reporting.
- Run: `make test` from the repository root.
- Expected: exit 0 and `rules-test: 11 passed, 0 failed, 0 skipped`.
- Run: `git diff --check` and compare tracked and non-ignored untracked files against the pre-task inventory and declared operations.
- Expected: clean whitespace, unchanged distribution membership and only the seven declared paths plus the workflow status update changed.

## TASK-FEATURES

- `prompts/prompts-features/02-phase-artifact-gates.md`
- `prompts/prompts-features/03-harness-startup-injection.md`

## TASK-ACCEPTANCE

- `ARTIFACT-GATE-R003`
- `ARTIFACT-GATE-R007`
- `ARTIFACT-GATE-R008`
- `HARNESS-INJECT-R007`
- `HARNESS-INJECT-R009`
- `HARNESS-INJECT-R013`
- `HARNESS-INJECT-R014`

OUTPUT: Report status semantics, verification limits, worktree isolation, regression evidence and remaining lifecycle work, ending with the `VERIFICATION:` line.
