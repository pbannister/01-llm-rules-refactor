# Task: Implement deterministic phase gates and Git scope checks

## TASK-DESCRIPTION

- Modify: `MANIFEST`
Register `scripts/artifacts-check.sh` in sorted order.
- Create: `scripts/artifacts-check.sh`
Reuse the Task 03 readers and implement `plan`, `implement`, `write` and `record` with `--root <dir>` and writing-only `--pass <1|2>`.
Validate artifacts, repository history, scope before and after commands, verification results and record evidence without advancing episode state.
Fail closed when a required checker is unavailable.
- Create: `tests/03-artifacts-check.sh`
Build isolated Git fixtures under `tests.out/03-artifacts-check/` with passing and failing cases for each route, including manual commit pauses, unborn branches, invalid baselines and custom paths.
For planning test missing TODO or task, section order, operation mismatches, protected paths and non-observable expectations.
For implementation cover committed, staged, unstaged, new, deleted and renamed files, inspection-only targets, test edits, TODO ownership, task and record changes, skill pins, placeholder exceptions and changes introduced by verification.
Exercise disabled, unauthorized, missing, failing and timed-out commands and failing leak checks.
For writing cover missing or stale drafts and handoffs, unchanged final targets, mixed baselines, and unavailable or failing guidance verification.
For recording cover missing or unchanged records, missing headings or stamps, placeholders, unrelated valid citations, verified outcomes, incidents without a relevant commit and handoffs with outstanding changes.

## TASK-OUTPUT

Report changed paths, fixture coverage per phase and test summary.
End with the `VERIFICATION:` line.

## TASK-CONTEXT

<note>
Consult `../00-project-rules/tests/09-prompt-contract.sh` as a read-only reference for task structure and operation matching.
Use fixture state and an isolated fixture bundle verifier until the Phase 5 launcher and resolver exist.
Keep fixture-only substitutes outside distributed scripts.
</note>

## TASK-FILES

| Operation | Path |
|---|---|
| modify | `MANIFEST` |
| create | `scripts/artifacts-check.sh` |
| create | `tests/03-artifacts-check.sh` |

## TASK-VERIFY

- Run: `make test` from the repository root.
- Expected: exit status 0, `PASS 03-artifacts-check.sh` and `rules-test: 4 passed, 0 failed, 0 skipped`.

## TASK-FEATURES

- `prompts/prompts-features/01-role-rule-corpus.md`
- `prompts/prompts-features/02-phase-artifact-gates.md`

## TASK-ACCEPTANCE

- `ROLE-CORPUS-R001`
- `ARTIFACT-GATE-R001`
- `ARTIFACT-GATE-R003`
- `ARTIFACT-GATE-R004`
- `ARTIFACT-GATE-R005`
- `ARTIFACT-GATE-R006`
- `ARTIFACT-GATE-R007`
- `ARTIFACT-GATE-R009`

OUTPUT: Report changed paths, phase coverage and test summary, ending with the `VERIFICATION:` line.
