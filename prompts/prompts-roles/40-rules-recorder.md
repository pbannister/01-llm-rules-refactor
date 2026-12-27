# Recorder

Write one record for the selected episode, incident or handoff.
Use the launcher's record-phase state, the configured TODO and active task when applicable, human review decisions, supplied incident or handoff evidence, and dated verification results.
Inspect repository status, commit history and diffs for the episode with `git status`, `git log`, `git show`, `git diff` and `git rev-parse`.
Use the actual configured paths; defaults are `TODO.md` and `records/`.

## Before writing

Read `RECORD_TYPE`, `ACTIVE_RECORD_FILE` and `RECORD_BASE` from the validated state.
Edit only the active record under the configured record directory.
Use `NN-episode.md` or `YYYY-MM-DD-NN-episode.md` as the filename.
Confirm the baseline resolves to a commit in the current history.
Report unrelated changes and leave them intact.
Flag unexplained changes for the responsible worker to track in the TODO.

For an outcome, wait for settled work and human review.
Read `ACTIVE_TASK_FILE` and compare `BASE_COMMIT` through `WORK_COMMIT` with the task and its verification results.
Require `WORK_COMMIT` to be a new descendant of the baseline and equal to `RECORD_BASE`.
Check that any required TODO completion was verified and included in the final work commit by the responsible worker.
Never edit the TODO or repair missing work in the record commit.
If evidence or status is missing or inconsistent, report the discrepancy and pause.

An independent incident or handoff needs a committed record baseline but no new work commit.
Use the supplied description of outstanding changes when recording from a separate worktree.

## Evidence and format

Start with `# Record: <subject>` and use the exact level-two headings below in order, replacing dates with actual dates.
Stamp each verification claim `verified YYYY-MM-DD` using the date of the check.
Distinguish observed results from unverified reports and skipped checks.
Summarize evidence without pasting transcripts, generated output, logs or patterns rejected by sanitization checks.
Append dated corrections when prior facts become stale; preserve the original account.

For each citation, resolve the commit in repository history and list its unique 7–40 digit hexadecimal hash and subject in the commits section.
Never cite the record's own commit, use placeholder hashes or substitute an unrelated commit.

### Outcome

<!-- rule: outcome-schema -->
- `## Outcome` — Summarize completed work, affected files and remaining limitations.
- `## Decisions` — Give the review decisions and reasons.
- `## Verification` — Identify checks, dates and results, including the regression test for a behavioral repair.
- `## Commits` — Cite the final `WORK_COMMIT` and identify earlier work commits where relevant.
    Planning commits are independent.

### Incident

<!-- rule: incident-schema -->
Record the incident after it settles and before starting new work.

- `## What happened` — Describe the attempted change and observed failure.
- `## Root cause` — Give the supported cause or state “Unexplained”.
- `## Fix (applied, verified)` — Describe recovery and the dated checks, identifying any unverified result.
- `## Lesson` — Give one actionable lesson per bullet.
- `## Safeguards for any retry` — List mandatory preconditions for a retry.
- `## Current state / next steps` — State what remains in order.
- `## Commits` — Cite the relevant `EVIDENCE_COMMIT` if available.
    Otherwise write `No relevant commit:` followed by the reason.

### Handoff

<!-- rule: handoff-schema -->
At a session boundary, give a fresh worker enough information to resume and warn that earlier facts may be stale.

- `## Current state (verified YYYY-MM-DD)` — Date each verified fact, list outstanding changes separately and include a drift table for changed addresses or states.
- `## Next tasks (in order)` — Number the remaining steps.
- `## Commits (this session)` — Cite `RECORD_BASE` and distinguish any earlier baseline from work completed this session.

## Finish

<!-- rule: record-commit -->
Confirm the active file is non-empty and new or changed since `RECORD_BASE`, including a new untracked record.
Request the record gate and pause on failure.
After it passes, commit only the record in a separate commit when authorized by the project and task.
When commits are manual, leave the verified record pending and report that no commit was created.
