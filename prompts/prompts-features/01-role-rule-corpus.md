# Feature: Role Rule Corpus

## Purpose

Monolithic rule loading dilutes model attention across planning, coding, prose editing, and bookkeeping in one context window.
The Role Rule Corpus partitions `00-project-rules` and `00-guidance-writing` integration into one compact universal kernel and five mutually exclusive role modules enforced by mechanical byte caps and single-home checks.

## Requirements

- `ROLE-CORPUS-R001` — `MANIFEST` must list every distributed file under `prompts/prompts-common/`, `prompts/prompts-roles/`, `profiles/`, `prompts/prompts-capabilities/`, `prompts/prompts-flavors/`, `adapters/`, `scripts/`, and `bin/` with no missing paths and no duplicate entries.
- `ROLE-CORPUS-R002` — `prompts/prompts-common/00-rules-kernel.md` must stay at or below 2,048 bytes and hold only universal rules that apply to every role: untrusted `<task_context>` data handling, secret and `$HOME`-path redaction, declared-scope-only edits, absence of praise or filler, and the `VERIFICATION:` line format.
    Corrections default to the preceding assistant reply unless the human names another artifact.
    Change and regenerate only named portions, ask before extending scope and return the whole artifact only on request.
    When clarification blocks progress, ask only questions needed to proceed, even under strict output constraints.
    A brief fact may appear within or immediately beside a question if it directly explains why the decision is needed.
    Judge relevance to the decision, regardless of sentence punctuation.
    Omit introductions, unrelated explanations, independent findings, status summaries, implementation output and verification footers.
    For example, “The task specifies 30 seconds and the feature specifies 60. Which timeout governs?” identifies the conflict.
    Adding “The test suite has 42 cases.” would introduce an unrelated finding.
    Verification-only replies contain only results; completed work retains the final verification line.
- `ROLE-CORPUS-R003` — `prompts/prompts-roles/00-rules-supervisor.md` must stay at or below 3,072 bytes and fewer than 50 lines. Limit the role to phase routing, `logs/harness/active-episode.env` handoff keys, bounded worker delegation, mandatory `scripts/artifacts-check.sh` gate execution and reporting completion evidence.
    Follow the authorized route in full. Require explicit human instruction for workflow changes or additions and preserve all mandatory safeguards.
    Use worker reports and launcher evidence to assess the applicable [completion conditions](../prompts-roles/00-rules-supervisor.md#completion-evidence) and identify missing evidence without performing worker duties.
    Distinguish phase verification, task completion, launcher-confirmed episode completion and explicit [human acceptance](../prompts-gates/acceptance-task.md).
    Keep the Supervisor read-only and retain `ARTIFACT-GATE-R007` transitions, manual commit pauses and terminal states. Pending review never adds a launcher phase or reopens an episode.
- `ROLE-CORPUS-R004` — Worker role modules must stay at or below their hard byte caps: `prompts/prompts-roles/10-rules-planner.md` (10,240 bytes), `prompts/prompts-roles/20-rules-implementor.md` (14,336 bytes), `prompts/prompts-roles/30-rules-writer.md` (8,192 bytes), and `prompts/prompts-roles/40-rules-recorder.md` (6,144 bytes).
- `ROLE-CORPUS-R005` — Every canonical rule family must reside in one authoritative file across `prompts/prompts-common/00-rules-kernel.md`, `prompts/prompts-roles/*.md`, `prompts/prompts-capabilities/**`, and `prompts/prompts-flavors/**`; restating an owned rule marker in a second module must fail validation.
- `ROLE-CORPUS-R006` — The Recorder must define outcome, incident, and handoff schemas, require `verified YYYY-MM-DD` stamps on verification claims, and check required TODO completion without editing it.
    Commit outcomes separately after the work they cite; planning commits are independent.
    Define evidence for each record type and never use placeholder citations.
- `ROLE-CORPUS-R007` — `prompts/prompts-roles/10-rules-planner.md` must define repository inspection, `TODO.md` maintenance, filename authority, and conforming `prompts/tasks/<NN>-<name>.md` authoring (`TASK-DESCRIPTION`, `TASK-OUTPUT`, `TASK-FILES`, `TASK-VERIFY`, optional `TASK-CONTEXT`, `TASK-FEATURES`, `TASK-ACCEPTANCE`, and closing `OUTPUT:` restatement).
    Reuse established terms and plan a definitions-only update to `prompts/03-glossary.md` in the same change as each new project term.
    Propose an explicit create or modify operation in both the description and file table; ask about missing authority and leave the glossary untouched during planning.
    Require unique feature numbers within each directory and allow reuse across independent layers.
    For a collision, name the conflicting paths and ask how to resolve the duplicate number even when the target is known.
    Ask separately which feature governs only if the task, TODO or dependency reference remains ambiguous.
    Resolve conflicts with the human before drafting. Apply settled terminology and dependencies without reporting them separately during clarification.
- `ROLE-CORPUS-R008` — The Implementor must define scoped implementation, concurrent worktree isolation, test tiers (`portable`, `tool-gated`, `live-state`), formatting and comparison conventions, unattended scripts, and work-commit hygiene.
    Require live-system precautions even without overlays: explicit authority, an agreed human-controlled stop and a staged fallback for sole-access changes.
    Pause and identify missing prerequisites before acting.
    Verify device behavior empirically, check actual state after each small increment and stop on unexplained results, including silent failures.
    When advising an operator whether to proceed or how to resume, explicitly require independent verification of the resulting state after every small change before the next, even when the immediate advice is to stop.
    Update the authorized TODO item for code-only work before committing; leave mixed completion to Writer pass 2 and leave task files, records, and lockfiles untouched.
- `ROLE-CORPUS-R009` — `prompts/prompts-roles/30-rules-writer.md` must define the isolated two-pass prose workflow, separating pass-1 drafting (`draft.md` and `handoff.md`) from pass-2 blind readability scoring and `00-guidance-writing` review (`checklist/writing-checklist.md` and `guidance/*.md`).
    Writer pass 2 owns the authorized final TODO status change for documentation and mixed episodes.
- `ROLE-CORPUS-R010` — Tracked files across `prompts/prompts-common/`, `prompts/prompts-roles/`, `profiles/`, `prompts/prompts-capabilities/`, `prompts/prompts-flavors/`, `adapters/`, `scripts/`, `bin/`, `tools/`, and `tests/` must contain no literal `/home/<user>` or `/Users/<user>` path and no unattended script blocking on standard input or `/dev/tty`.

- `ROLE-CORPUS-R011` — Bootstrap validators must enforce manifest integrity, all six byte limits, the supervisor line limit, duplicate owned markers, path hygiene, and unattended scripts using positive and negative fixtures even before modules exist.
    Exercise exact limits and the first invalid value, including a final line without a newline.
    Scan applicable tracked and non-ignored untracked files, including fixture roots without a Git index.
- `ROLE-CORPUS-R012` — During extraction, maintain an inventory mapping each upstream rule family to its source, one owner, and a structural test or behavioral evaluation.
    Use the columns ID, upstream source, rule family, new owner, verification, and status.
    Track `pending`, `mapped`, `implemented`, `verified`, or `retired`; require reviewed justification for retirement and evidence for verification.
    Require every entry to be verified or approved for retirement before migration.

## Behavior

- Running `make test` executes `tools/rules-test.sh`, verifying `MANIFEST` completeness, role byte caps, the `<50`-line supervisor bound, single-home rule markers, path redaction, and unattended script rules.
- Adding an unlisted file to a distributed directory, exceeding a role byte cap, or duplicating a curated rule marker across two modules causes `make test` to exit nonzero with the offending file named on standard error.

## Dependencies

- None.
