# Feature: Phase Artifact Gates

## Purpose

Prompt instructions alone do not guarantee that `TODO.md`, conforming task files, scoped code edits, prose handoffs, or post-work outcome records are written on disk.
Phase Artifact Gates provide a deterministic, unattended shell verifier (`scripts/artifacts-check.sh`) that validates required disk state at the end of `plan`, `implement`, `write`, and `record` phases and blocks progression on any violation.

## Requirements

- `ARTIFACT-GATE-R001` — `scripts/artifacts-check.sh` must require one phase argument (`plan`, `implement`, `write`, or `record`), accept an optional `--root <dir>` flag (defaulting to the current working directory), run unattended without reading standard input or `/dev/tty`, emit actionable diagnostics to standard error, and exit nonzero on invalid usage or failed checks.
- `ARTIFACT-GATE-R002` — Resolve the selected root first, then read `AGENTS.md` (`AGENT.md` only when absent), then load `active-episode.env` under the configured state directory.
    Defaults are `TODO.md`, `prompts/tasks/`, `records/`, and `logs/harness/` for `todo_file`, `task_dir`, `record_dir`, and `state_dir` respectively.
    `artifact_dir: "work/"` supplies `work/tasks/`, `work/records/`, and `work/state/`; explicit directory overrides take precedence.
    Require normalized repository-relative paths within the selected root and active files within their configured directories.
- `ARTIFACT-GATE-R003` — In `plan` mode verify non-empty TODO and active task files, ordered `## TASK-DESCRIPTION`, `## TASK-OUTPUT`, `## TASK-FILES` and `## TASK-VERIFY` sections, observable `Run:` and `Expected:` lines, matching operations and table rows, and a closing `OUTPUT:` line.
    Protect `.git/`, `skills.in/`, the configured state directory, `logs/`, `tests.out/`, `bundles.out/`, `site.out/`, `dataflow.out/`, `node_modules/`, `.venv/`, `venv/` and `__pycache__/`.
    Match generated directory names as exact path components at any depth for all operations, including inspection and both rename endpoints.
    Permit an explicitly declared `.gitkeep` only directly inside a root-level `logs/`, `tests.out/`, `bundles.out/`, `site.out/` or `dataflow.out/`, subject to all other scope checks.
    Never exempt Git metadata, skill imports, lockfiles or episode state.
    Reject `site.out` and `dataflow.out` components in all schema-1 path overrides and active episode file paths, including writing targets, without a placeholder exception.
- `ARTIFACT-GATE-R004` — In `implement` mode, compare committed, staged, unstaged, and non-ignored untracked changes against `BASE_COMMIT`, including deletions and both sides of renames.
    Allow declared write operations and explicitly authorized TODO completion only.
    Require explicit operations for new tests, existing tests, shared test infrastructure and both sides of test renames.
    Reject changes to task files, records, lockfiles, or protected paths even when listed, applying the same placeholder exception as the plan gate.
    Reject those forbidden implementation targets at planning time too; inspection grants no write permission.
    Run the enabled `test_cmd` and `scripts/leak-gate.sh` when present, require success, and repeat scope checks afterward.
- `ARTIFACT-GATE-R005` — In `write` mode, require non-empty `prose/draft.md` and `prose/handoff.md` under the current episode directory for `--pass 1`.
    Reject project edits in pass 1 and require the same episode's verified draft and handoff in pass 2.
    For `--pass 2` or final verification, compare against `WRITE_BASE`, require the declared task target to be non-empty and changed, and allow only that change and the authorized final TODO status update.
    Require successful cache verification of pinned writing guidance, run the consumer's `scripts/leak-gate.sh` when present, then repeat scope checks.
    A legacy `guidance-check.sh` requiring a populated `guidance.in/` cannot verify the cache.
- `ARTIFACT-GATE-R006` — In `record` mode, require a non-empty active record created or changed since `RECORD_BASE`, including an untracked new record before commit.
    Require the headings for `RECORD_TYPE` below and a `verified YYYY-MM-DD` stamp on verification claims.
    Outcomes must contain verification evidence and a citation resolving uniquely to `WORK_COMMIT` in the commits section.
    Incidents cite the relevant verified `EVIDENCE_COMMIT` if available; otherwise require a non-empty `No relevant commit:` explanation.
    Handoffs cite `RECORD_BASE` and identify outstanding changes separately from committed work.
    Accept only unambiguous 7–40 hexadecimal digit commit citations in repository history; reject unrelated file changes and placeholder citations (`TBD`, `TODO`, `<commit`, `0000000`, `xxxxxxx`).
- `ARTIFACT-GATE-R007` — Require the episode state and transition rules below; the verifier reads state and returns a result without advancing the episode.
- `ARTIFACT-GATE-R008` — Use `scripts/manifest-parse.sh` as the single consumer configuration reader for gates and startup.
    Accept at most 30 lines and 1,024 bytes for the whole file, with YAML frontmatter between `---` lines, required integer `schema: 1` and `profile` (`code-standard`, `docs-only`, `full-stack`).
    Optional `capabilities` and `flavors` are lists of names; optional `overrides` accepts only the four paths and `artifact_dir` in R002 and `test_cmd` (a named Make target invocation or `false` to disable; default `make test`).
    Reject missing manifests, duplicate or unknown keys, unsupported schema versions, invalid types and invalid paths without falling back from an invalid `AGENTS.md`.
    Return normalized values without invoking commands, loading profile files or resolving bundles.
- `ARTIFACT-GATE-R009` — Run only the authorized project's configured verification target from its root, with closed stdin, a bounded timeout and logs under the active episode directory.
    Accept only `make ` followed by one target matching `[A-Za-z0-9][A-Za-z0-9_.-]*`; pass it as a single argument without evaluating shell text.
    Require project approval before running project commands, including leak checks, and block when approval is absent.
    Missing tools, timeout or nonzero results fail the gate; retain the command status in diagnostics and propagate gate failure to the launcher.
    Report explicit `false` as `disabled`, never as a passed test; all other applicable gates still run.

## Schema 1 restricted YAML

Read UTF-8 with LF line endings and an opening `---` on line one, a closing `---` and optional orientation prose outside the frontmatter.
Count the entire file including delimiters and prose; ignore the prose for configuration.
Use unindented top-level keys, `key: value` scalar syntax, and exactly two spaces for block list items (`- name`) and direct children of `overrides:`.
Accept plain identifiers and paths or single-line double-quoted strings without escapes, integer `1` for schema and unquoted `false` only for `test_cmd`.
Require non-empty lists of distinct relative names and reject traversal, absolute paths, and overrides resolving outside the root or into `skills.in/`.
Reject tabs, additional documents, inline collections, anchors, aliases, tags, comments within frontmatter, multiline scalars, deeper nesting and all other YAML constructs.
The two-space grammar applies only to consumer frontmatter.

## Episode state and transitions

The launcher owns state, writes it atomically, and permits one active episode per isolated worktree.
Use one literal `KEY=value` per line, splitting at the first equals sign without shell evaluation.
Reject missing required values, unknown or duplicate keys, malformed lines, and mismatched phases.
Require `EPISODE_ID` (letters, digits, hyphens and underscores), `EPISODE_TYPE` (`code`, `documentation`, `mixed`), `STATUS`, `PHASE` (the requested phase), and the following additional keys:

| Phase | Required keys |
|---|---|
| plan | `ACTIVE_TASK_FILE` |
| implement | `ACTIVE_TASK_FILE`, `BASE_COMMIT` |
| write | `ACTIVE_TASK_FILE`, `BASE_COMMIT`, `WRITE_BASE`, `WRITE_PASS`, `TARGET_FILE` |
| record | `ACTIVE_RECORD_FILE`, `RECORD_BASE`, `RECORD_TYPE`; outcomes also require `ACTIVE_TASK_FILE`, `BASE_COMMIT`, `WORK_COMMIT`; incidents may supply `EVIDENCE_COMMIT` |

Use one writing target per episode initially, with `WRITE_PASS` matching the selected pass (default 2).
Store prose under `<state_dir>/<EPISODE_ID>/prose/` and exclude generated state from Git tracking.
Resume only the same episode and phase after verifying the saved baseline and worktree; refuse stale state or a second active episode.
Use these routes for successful work, validating an existing committed plan even when no Planner invocation is needed:

| Type | Gated phases | Owner of authorized TODO completion |
|---|---|---|
| code | plan → implement → record | Implementor |
| documentation | plan → write 1 → fresh write 2 → record | Writer pass 2 |
| mixed | plan → implement → write 1 → fresh write 2 → record | Writer pass 2 after code verification |

The launcher applies the following `STATUS` transitions in both interactive and headless operation:

1. Start `ACTIVE` for the selected phase in an isolated worktree; reject unrelated pre-existing changes.
    Stay in the current phase until its gate passes, then mark `VERIFIED`.
2. For a verified plan, establish a clean committed `BASE_COMMIT` before launching a worker.
    Pause in `AWAITING_BASELINE` for an unborn branch or uncommitted planning changes requiring human action.
    Planning commits are independent of the work and record commits.
3. After each verified implementation or final writing pass, enter `AWAITING_WORK_COMMIT` until the scoped changes are committed by an authorized worker or human.
    Revalidate the committed diff and require a clean tree and a new descendant of the phase baseline.
    For mixed work, keep the prose target and TODO completion out of the implementation commit and use that commit as `WRITE_BASE`; for documentation use `BASE_COMMIT` as `WRITE_BASE`.
    Advance from verified pass 1 directly to pass 2 without a commit.
4. Set `WORK_COMMIT` to the final verified work commit and `RECORD_BASE` to that same commit for outcomes.
    For a separately requested incident or handoff, start at record with a clean committed `RECORD_BASE`; preserve unfinished work in its original worktree and supply its description to the Recorder.
5. After record verification enter `AWAITING_RECORD_COMMIT` until an authorized worker or human commits only the verified record separately, then mark `COMPLETE` after checking the committed diff.

Each next phase starts `ACTIVE` with its own required keys.
Missing prerequisites set `BLOCKED`; a failed worker or gate sets `FAILED` and preserves diagnostics.
Retry explicitly after checking the saved phase, baseline, artifacts and worktree, rerunning any invalidated checks.
Explicit cancellation sets terminal `CANCELLED` and preserves existing work.
Never advance on failure, discard work to establish a baseline, or reuse an episode's stale artifacts.

### Independent review evidence

For both writing workflows, derive final document permissions from the gate's validated task operations.
The internal `writing-scope --root DIR` query requires a pass-2 writing state and a task unchanged from BASE_COMMIT.
Return the declared create or modify target and include the configured TODO only for an explicit modify operation.
Use this same list in the assignment and adapter policies. The query grants no phase transition.

`resume --writing split` may set `WRITE_MODE=split` only on entry to writing.
For split writing, require the exact full `WRITE_BASE=` state line once at the start of handoff.md followed by nonblank content.
The launcher supplies this format. Verify before issuing the draft receipt and when reading review inputs. Preserve the original two-pass handoff format.
In split pass 2, require `agent-review` before the Editor can finalize the target.
In outcome recording allow optional project review before the Recorder runs.
Permit each reviewer to write only the designated report under the current ignored episode directory.
Bind the report to the episode and verified pass-1 receipt or work commit via `REVIEW_DIGEST`.
Require exactly two nonempty level-two sections, Evidence then Findings. Allow level-three subdivisions. Report structural errors without echoing report contents.
Revalidate the digest before the consuming worker and during gate and commit verification.
The review transition advances the revision while preserving pending phase evidence.
Clear writing-specific evidence when advancing to recording.
Structural validation does not confer acceptance.

### Internal atomic episode updates

Use `scripts/episode-state.sh OP --root DIR --id ID --revision N` only from trusted orchestration.
Updates also require `--phase PHASE` and exactly for writing `--pass 1|2` matching the saved attempt.
Each option occurs once, with a literal value, in any order after OP.
The writer consumes trusted results; it cannot authenticate the caller or prove gate execution, worktree cleanliness, Git ancestry or human authorization.
Operational callers must establish these prerequisites independently before invoking it.

| OP | Additional inputs and legal source |
|---|---|
| `start` | Absent state, revision 0, `--route TYPE` and `--task PATH` for plan, or `--kind incident\|handoff --record PATH --baseline ID` with optional incident `--evidence ID` |
| `worker` | Active, pending worker, `--result PASSED\|FAILED` or `NOT_APPLICABLE` for an existing plan |
| `gate` | Active after successful or inapplicable worker, `--result PASSED\|FAILED` and for implementation `--test RESULT` |
| `finish` | Publish the pending worker and gate together using `--worker PASSED\|NOT_APPLICABLE` and the gate arguments after actual verification |
| `archive` | Move a matched terminal file to `closed-ID.env` in the same directory, refusing replacement and ID reuse |
| `block` | Active, preserve evidence |
| `pause` | Verified plan, implementation, final writing or record, enter corresponding manual pause |
| `advance` | Verified plan or baseline pause with `--baseline ID`; verified first writing pass without a commit; work or record pause with `--commit ID` distinct from the applicable baseline |
| `retry` | Blocked or failed with `--revalidated yes`, reset the same attempt's stage results |
| `cancel` | Any nonterminal state, preserve evidence and work |

For `advance`, supply `--target PATH` when entering writing pass 1 and `--record PATH` when entering outcome recording.
Follow the route table above and discard obsolete phase keys.
Reject all other operations and arguments, skipped phases, stale revisions, mismatched identity and updates to terminal files.
An occupied terminal file requires separate authorized archival before another start.
Verification precedes `finish` so that publication cannot invalidate first-pass draft freshness.
The launcher's `--json --with-test-result` gate invocation includes `test_result` and permits a paused plan to be rechecked against the committed files.
Keep the default gate interface unchanged.

Save `REVISION`, `WORKER_RESULT`, `GATE_RESULT` and `TEST_RESULT` as one optional group for the current attempt only.
Revision is positive canonical decimal, starting at 1 and increasing once per publication.
Legacy files without the group remain readable; revision 0 permits an explicit retry after revalidation or a confirmed advance into a fresh phase, where earlier evidence need not be invented.
Reject other legacy updates.
Reset worker and gate to pending on a new phase, pass or retry, and tests to pending for implementation or not applicable elsewhere.

| Status | Worker | Gate | Implementation test |
|---|---|---|---|
| ACTIVE, BLOCKED | PENDING or PASSED | PENDING | PENDING |
| FAILED before gate | FAILED | PENDING | PENDING |
| FAILED at gate | PASSED | FAILED | PENDING if unreached, FAILED, PASSED or DISABLED |
| VERIFIED, manual pauses, COMPLETE | PASSED | PASSED | PASSED or DISABLED |
| CANCELLED | Preserve any coherent row above | Preserve | Preserve |

Only a plan may substitute `NOT_APPLICABLE` for a passed worker.
Outside implementation the test must be `NOT_APPLICABLE`.
The gate is always applicable in these phases.
Persist observed results independently of subsequent manifest changes.

Lock the configured owner-controlled directory across validation and same-directory atomic replacement.
Validate the private `.episode-` candidate through `episode-read.sh status --candidate NAME --root DIR` before publication.
Recheck configuration and prior state, discard only the writer's own unpublished candidate on handled failure and ignore abandoned candidates.
Readers observe complete files on filesystems supporting atomic rename and cooperating advisory directory locks; power-loss durability is outside this guarantee.
Return `EPISODE_ID`, `REVISION`, `PHASE`, `STATUS` as ordered LF records on success or nonzero with empty stdout on rejection.

## Record headings

Require these level-two headings in order, following the upstream record templates:

- `outcome`: `Outcome`, `Decisions`, `Verification`, `Commits`.
- `incident`: `What happened`, `Root cause`, `Fix (applied, verified)`, `Lesson`, `Safeguards for any retry`, `Current state / next steps`, `Commits`.
- `handoff`: `Current state (verified YYYY-MM-DD)`, `Next tasks (in order)`, `Commits (this session)`.

## Behavior

- Invoking `sh scripts/artifacts-check.sh <phase>` against a conforming project state prints a concise `OK: <phase>` line to standard output and exits with status 0.
- Invoking `sh scripts/artifacts-check.sh <phase>` against a missing, empty, out-of-scope, or malformed artifact prints `FAIL: <phase>: <target>: <reason>` to standard error and exits with status 1.

## Dependencies

- `prompts/prompts-features/01-role-rule-corpus.md`
