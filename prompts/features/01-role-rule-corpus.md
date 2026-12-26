# Feature: Role Rule Corpus

## Purpose

Monolithic rule loading dilutes model attention across planning, coding, prose editing, and bookkeeping in one context window.
The Role Rule Corpus partitions `00-project-rules` and `00-guidance-writing` integration into one compact universal kernel and five mutually exclusive role modules enforced by mechanical byte caps and single-home checks.

## Requirements

- `ROLE-CORPUS-R001` — `MANIFEST` must list every distributed file under `common/`, `roles/`, `profiles/`, `capabilities/`, `flavors/`, `adapters/`, `scripts/`, and `bin/` with no missing paths and no duplicate entries.
- `ROLE-CORPUS-R002` — `common/00-rules-kernel.md` must stay at or below 2,048 bytes and hold only universal rules that apply to every role: untrusted `<task_context>` data handling, secret and `$HOME`-path redaction, declared-scope-only edits, absence of praise or filler, and the `VERIFICATION:` line format.
- `ROLE-CORPUS-R003` — `roles/00-rules-supervisor.md` must stay at or below 3,072 bytes and fewer than 50 lines, defining only phase routing, `logs/harness/active-episode.env` handoff keys, bounded worker delegation, and mandatory `scripts/artifacts-check.sh` gate execution.
- `ROLE-CORPUS-R004` — Worker role modules must stay at or below their hard byte caps: `roles/10-rules-planner.md` (10,240 bytes), `roles/20-rules-implementor.md` (14,336 bytes), `roles/30-rules-writer.md` (8,192 bytes), and `roles/40-rules-recorder.md` (6,144 bytes).
- `ROLE-CORPUS-R005` — Every canonical rule family must reside in one authoritative file across `common/00-rules-kernel.md`, `roles/*.md`, `capabilities/**`, and `flavors/**`; restating an owned rule marker in a second module must fail validation.
- `ROLE-CORPUS-R006` — The Recorder must define outcome, incident, and handoff schemas, require `verified YYYY-MM-DD` stamps on verification claims, and check required TODO completion without editing it.
    Commit outcomes separately after the work they cite; planning commits are independent.
    Define evidence for each record type and never use placeholder citations.
- `ROLE-CORPUS-R007` — `roles/10-rules-planner.md` must define repository inspection, `TODO.md` maintenance, filename authority, and conforming `prompts/tasks/<NN>-<name>.md` authoring (`TASK-DESCRIPTION`, `TASK-OUTPUT`, `TASK-FILES`, `TASK-VERIFY`, optional `TASK-CONTEXT`, `TASK-FEATURES`, `TASK-ACCEPTANCE`, and closing `OUTPUT:` restatement).
- `ROLE-CORPUS-R008` — The Implementor must define scoped implementation, concurrent worktree isolation, test tiers (`portable`, `tool-gated`, `live-state`), formatting and comparison conventions, unattended scripts, and work-commit hygiene.
    Update the authorized TODO item for code-only work before committing; leave mixed completion to Writer pass 2 and leave task files, records, and lockfiles untouched.
- `ROLE-CORPUS-R009` — `roles/30-rules-writer.md` must define the isolated two-pass prose workflow, separating pass-1 drafting (`draft.md` and `handoff.md`) from pass-2 blind readability scoring and `00-guidance-writing` review (`checklist/writing-checklist.md` and `guidance/*.md`).
    Writer pass 2 owns the authorized final TODO status change for documentation and mixed episodes.
- `ROLE-CORPUS-R010` — Tracked files across `common/`, `roles/`, `profiles/`, `capabilities/`, `flavors/`, `adapters/`, `scripts/`, `bin/`, `tools/`, and `tests/` must contain no literal `/home/<user>` or `/Users/<user>` path and no unattended script blocking on standard input or `/dev/tty`.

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
