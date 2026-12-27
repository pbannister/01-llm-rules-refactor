# Task: Publish validated episode transitions and verification evidence atomically

## TASK-DESCRIPTION

- Modify: `prompts/prompts-features/02-phase-artifact-gates.md`
Extend `ARTIFACT-GATE-R007` with the internal state writer contract, legal operations, conflict checks and saved evidence below.
Keep the existing phase routes, manual pauses, retry prerequisites, cancellation behavior and distinction between work and record commits authoritative.
Document that this increment supplies the storage and transition mechanism for trusted launcher callers.
Checking actual Git history, authorizing a worker, running gates and capturing their outcomes remain prerequisites for enabling operational transitions in a later task.

Add an optional all-or-none group of literal state fields: `REVISION`, `WORKER_RESULT`, `GATE_RESULT` and `TEST_RESULT`.
Keep files without the entire group readable with their existing semantics and report no invented historical evidence for them.
Require a positive canonical decimal revision starting at 1 for new episodes and increasing by exactly one per accepted update.
Use `PENDING`, `PASSED`, `FAILED` and `NOT_APPLICABLE` for worker and gate results where applicable, and additionally allow `DISABLED` for project tests only.
Define a complete status and evidence matrix before coding, including a pre-existing plan verified without a worker, a failed worker before a gate, a failed gate after a passed or disabled project test, and a gate that failed before reaching the test.
Report a failure at the stage where it occurred and preserve independently known earlier results.
Use `NOT_APPLICABLE` for project tests outside implementation and never infer a historical test result from the current manifest.
Permit a passed implementation gate only with a passed or explicitly disabled project test.
Require a passed gate for verification, manual pauses and completion.
Retain evidence across pauses in the same phase and reset it for a fresh phase, writing pass or authorized retry.
Keep evidence and phase identity in the same atomic file, representing the current attempt only.

- Modify: `scripts/episode-read.sh`
Extend the existing validator with the optional revision and evidence group, legal combinations and strict rejection of partial, duplicate, unknown and contradictory fields.
Provide an internal validation mode for an unpublished candidate under the configured state directory, with the same manifest, path, phase, pass, record and commit validation as published state.
Constrain candidate selection to a single private staging filename under the configured directory and reject traversal, links and nonregular files.
Keep the existing explicit phase and status reader interfaces, their absent-state behavior and existing legacy outputs intact.
Do not accept any saved `TEST_POLICY` field.

- Create: `scripts/episode-state.sh`
Implement a private launcher helper using the existing shell and isolated Python 3 conventions, with closed stdin and no model or project-command execution.
Specify the exact internal argument grammar in the feature contract and usage header, with named operations, explicit physical project root, episode ID, expected revision and operation-specific literal inputs.
Use the sibling manifest parser and episode reader as the configuration and validated-state authorities.
Never source state, evaluate shell fragments, accept an arbitrary output filename or accept a wholesale replacement state supplied by the caller.
Derive the next state from the validated current state and the operation's allowed inputs.
Reject unknown, repeated, malformed, missing and irrelevant arguments.
Require an explicit expected episode ID, revision, phase and applicable writing pass for updates.
Treat a valid legacy file as revision zero for a first explicitly matched update, preserving its identity and requiring sufficient supplied evidence for any historical result that cannot be established.
Reject ambiguous legacy updates without rewriting the file.

Support the following internal operations and reject all unlisted transitions:

1. Start a new `ACTIVE` plan for an authorized task or a separate `ACTIVE` incident or handoff record with its required record baseline.
    Require absent state and expected revision zero, and reject any occupied file including terminal state.
    Defer archival, replacement and episode ID reuse to a later explicit lifecycle operation.
2. Record trusted worker and gate outcomes for the current `ACTIVE` phase, enforcing ordering, evidence consistency and failure attribution.
    Permit `VERIFIED` only following successful phase verification and `FAILED` only with corresponding failure evidence.
    A missing prerequisite may block the current active phase without fabricating a failed check.
3. Pause a verified plan at `AWAITING_BASELINE`, verified implementation or final writing at `AWAITING_WORK_COMMIT`, and verified recording at `AWAITING_RECORD_COMMIT`.
    Never pause for a work commit between writing passes.
4. Advance only along the existing route table using explicit trusted confirmation of the applicable baseline or committed result and the required phase-specific fields.
    Allow a verified plan with a confirmed clean committed baseline to proceed directly or after its baseline pause.
    Advance verified writing pass 1 to fresh pass 2 with the same target and baseline.
    Require the appropriate commit pause before consuming a work or record commit.
    Preserve the task and original baseline, use the mixed implementation commit for `WRITE_BASE`, bind outcome `RECORD_BASE` to the final `WORK_COMMIT` and complete only after a separate confirmed record commit.
    Reject unchanged or inconsistent commit identifiers and clear obsolete phase-only fields.
5. Permit explicit retry from `BLOCKED` or `FAILED` only with trusted confirmation of prerequisite revalidation, retaining the same episode, phase, writing pass and scope.
    Permit explicit cancellation of a nonterminal episode while preserving its work and known evidence.
    Reject all updates to `CANCELLED` and `COMPLETE`.

Treat supplied results and confirmations as trusted internal inputs, never as proof of actual gate execution, clean Git history, ancestry or human approval.
Do not expose a public launcher command that accepts asserted success, arbitrary results or commit confirmations.
Do not grant worker roles write access to state.

Resolve only the physical consumer's configured state directory, including custom paths with spaces, without fallback or cross-worktree lookup.
Require safe, owner-controlled storage, reject linked components and unsafe occupied files, create missing directories privately only on start and preserve unrelated files and permissions.
Serialize cooperating writers with a directory lock covering current-state validation, expected identity and revision checks, transition construction, candidate validation and publication.
Recheck configuration and prior state bytes before publication and reject stale requests, including two operations racing from one revision.
Prepare a unique owner-only file in the destination directory, validate it with the shared reader and atomically rename it into place.
On handled failure or interruption before publication remove only the invocation's unpublished candidate and preserve prior state byte-for-byte.
Ignore unrelated or abandoned candidates and keep them outside the reader's normal selection.
After publication readers must see a complete valid state even if the writer exits before acknowledging success.
Document cooperating-writer and filesystem assumptions, including the difference between atomic visibility and power-loss durability.
On success emit only `EPISODE_ID`, `REVISION`, `PHASE` and `STATUS` as ordered LF-terminated records.
On rejection return nonzero, empty stdout and an actionable stage-specific diagnostic without exposing paths under HOME, raw state or pin contents.

- Modify: `bin/harness-launch.sh`
Extend read-only `status` to report the validated evidence group in the order `REVISION`, `WORKER_RESULT`, `GATE_RESULT`, `TEST_RESULT` after `TEST_POLICY` and before `NEXT_ACTION` only when present.
For evidence-bearing state report `VERIFICATION` from the saved gate result and use the separate worker result to identify worker failure.
Preserve the current manifest's test policy independently, including when it changed after verification.
Keep the existing legacy status reports, advisory actions, absent-state report and `check` output byte-identical.
Keep public mutation, retry, approval and dispatch commands unavailable in this increment.
- Modify: `prompts/prompts-features/03-harness-startup-injection.md`
Document the extended status output under `HARNESS-INJECT-R014`, its current-attempt scope and the trust boundary between internal persisted inputs and subsequent operational verification.
Retain bootstrap verification, launcher-only state ownership and read-only user commands.
- Modify: `MANIFEST`
Register `scripts/episode-state.sh` exactly once in sorted order, bringing the distribution to 31 payload files.
- Modify: `README.md`
Explain the state lifecycle, revision conflict behavior, manual pauses, evidence-bearing versus legacy status reports and recovery after interruption.
Identify the writer as an internal launcher component and keep user examples limited to supported read-only commands.
- Modify: `tests/03-artifacts-check.sh`
Include Task 29 in isolated plan validation and exercise the unchanged artifact gate on valid evidence-bearing state plus rejection of inconsistent evidence before project commands run.
- Modify: `tests/02-manifest-and-state.sh`
Exercise legacy compatibility, strict evidence validation, candidate confinement and parity between staged and published validation.
- Modify: `tests/04-harness-launch.sh`
Use the verified packaged installation to read evidence-bearing fixtures through the installed bootstrap.
Check exact output for worker failure, gate failure, pending, successful and disabled tests, differing saved results and current policy, malformed evidence and unchanged legacy reports.
Retain the complete eligibility matrix, worktree isolation and rejection of public state-changing commands.
- Create: `tests/11-episode-state.sh`
Use the numbered scratch helpers, disposable projects, bounded subprocesses, cleared overrides, private HOME and isolated linked Git worktrees.
Drive the real internal helper with synthetic trusted inputs, independently calculating expected complete states and revision increments for code, documentation, mixed, incident and handoff routes.
Cover both writing passes, manual pauses, blocking, failure, retry, cancellation, completion, legacy update handling, custom paths, permission checks and isolation between worktrees.
Reject skipped phases, stale identities or revisions, inconsistent outcomes, mismatched baselines, malformed state, duplicate starts, terminal updates, linked paths and unsupported options without altering existing state.
Exercise concurrent starts, competing transitions from the same revision, failed candidate validation, changed configuration and interruption before publication.
Use bounded deterministic synchronization in scratch copies, with no sleeps or production testing switches.
Prove that ordinary readers see only complete prior or new states and verify preservation of unrelated files, abandoned candidates, work products and Git history.

## TASK-OUTPUT

Report changed files, transition and evidence matrices, atomicity and conflict evidence, legacy compatibility, status examples, regression results and remaining operational trust requirements.
End with the `VERIFICATION:` line.

## TASK-CONTEXT

<constraint>
Keep all mutable test installations, pins, archives, Git repositories, worktrees, episodes and logs inside numbered test scratch directories.
Allow only disposable fixture Git history without external hooks or signing.
Do not change real consumer state, operator installations, upstream sources, worker permissions, gate implementation, bootstrap, provider configuration or distributed Markdown instructions.
Do not run models, add automatic commits, start a real episode, publish, commit or push.
Keep operator gates, test fixtures and behavioral evidence outside distributed bundles.
</constraint>

<note>
This task implements the state storage and transition foundation, including persisted evidence supplied by a trusted internal caller.
The writer cannot authenticate a local caller merely by its arguments or permissions.
Actual gate capture, commit and baseline revalidation, operational retries, role enforcement and terminal archival require separate implementation and tests before enabling public lifecycle operations.
Do not count synthetic results as evidence of real worker execution or final human acceptance.
</note>

## TASK-FILES

| Operation | Path |
|---|---|
| modify | `prompts/prompts-features/02-phase-artifact-gates.md` |
| modify | `scripts/episode-read.sh` |
| create | `scripts/episode-state.sh` |
| modify | `bin/harness-launch.sh` |
| modify | `prompts/prompts-features/03-harness-startup-injection.md` |
| modify | `MANIFEST` |
| modify | `README.md` |
| modify | `tests/03-artifacts-check.sh` |
| modify | `tests/02-manifest-and-state.sh` |
| modify | `tests/04-harness-launch.sh` |
| create | `tests/11-episode-state.sh` |

## TASK-VERIFY

- Run: `sh tests/11-episode-state.sh` from the repository root.
- Expected: exit 0 and `PASS 11-episode-state` covering all routes, atomic publication, conflict rejection and preservation on failure.
- Run: `make test` from the repository root.
- Expected: exit 0, `PASS 04-harness-launch.sh`, `PASS 11-episode-state.sh` and `rules-test: 12 passed, 0 failed, 0 skipped`.
- Run: `git diff --check` and compare tracked and non-ignored untracked paths and contents against the pre-task inventory and declared operations.
- Expected: clean whitespace, 31 sorted unique payload paths and only the eleven declared paths plus workflow status changed.

## TASK-FEATURES

- `prompts/prompts-features/02-phase-artifact-gates.md`
- `prompts/prompts-features/03-harness-startup-injection.md`

## TASK-ACCEPTANCE

- `ARTIFACT-GATE-R002`
- `ARTIFACT-GATE-R003`
- `ARTIFACT-GATE-R007`
- `ARTIFACT-GATE-R008`
- `HARNESS-INJECT-R007`
- `HARNESS-INJECT-R009`
- `HARNESS-INJECT-R014`

OUTPUT: Report transition semantics, evidence and legacy handling, atomicity and conflict tests, regression results and remaining operational prerequisites, ending with the `VERIFICATION:` line.
