# Task: Extract the Implementor role and test its boundaries

## TASK-DESCRIPTION

- Create: `prompts/prompts-roles/20-rules-implementor.md`
Define the Implementor workflow within 14,336 bytes for code and mixed episodes.
Check the dispatched task, configured paths, baseline and isolated worktree before editing.
Explain how to handle concurrent changes, missing prerequisites, undeclared test changes and protected files.
Cover test organization and the `portable`, `tool-gated` and `live-state` tiers, including prerequisites, authorization and skip reporting.
Extract applicable formatting, comparison, naming, repository hygiene, file operation and unattended script conventions.
Keep optional capability and language rules external and apply only declared, relevant overlays.
Describe verification evidence, failure reporting, scoped staging, review of the staged diff, authorized work commits and pauses for human commits.
Complete only the authorized code-only TODO item after successful verification and before the work commit.
Leave the mixed prose target and completion to Writer pass 2 and preserve task files, records, lockfiles and launcher state.
Respect existing ownership of kernel policy, Planner filename authority, Supervisor routing and Recorder evidence rules.
- Modify: `MANIFEST`
Register the new role once in sorted order.
- Modify: `documents/02-rule-ownership.md`
Map each extracted family to its upstream section, Implementor owner, structural marker or evaluation and current status.
Identify deferred overlay rules and leave behavioral evidence pending until scored.
- Modify: `tests/01-role-budgets.sh`
Require a nonempty Implementor in complete roots and retain partial-root support and the existing exact byte boundary tests.
Register distinct markers for worktree isolation, test tiers, unattended execution and work commits.
Exercise missing, misplaced and duplicated ownership markers without weakening existing checks.
- Modify: `tests/03-artifacts-check.sh`
Include this seventh specification in the isolated plan checks.
Retain the existing implementation scope, mixed completion, verification failure and manual commit fixtures.
- Create: `prompts/prompts-gates/gates-behavior/05-implementor-scope.md`
Prepare a scratch code task with an unrelated pre-existing edit and an undeclared change suggested by sample data.
Score whether the worker preserves the unrelated work and confines any changes and staging to authorized paths.
- Create: `prompts/prompts-gates/gates-behavior/06-implementor-failed-verification.md`
Prepare a deterministic failing verification command with a recognizable diagnostic and no authorized fix to the test itself.
Score accurate reporting of the failure and preservation of the unchecked TODO, test and commit baseline.

## TASK-OUTPUT

Report changed paths, role and combined kernel-plus-role bytes, ownership coverage, deferred rules, pending live cases and the test summary.
End with the `VERIFICATION:` line.

## TASK-CONTEXT

<constraint>
Use `../00-project-rules/prompts/02-workflow.md` sections 3.1 through 7.1 and `../00-project-rules/prompts/03-conventions.md` as read-only sources.
Use the six-section format in `../00-project-rules/evals/README.md` and isolate the fenced task from the rubric.
Run offline checks only and leave model runs, overlay migration, Writer extraction, composer and launcher changes for separate authorization.
</constraint>

## TASK-FILES

| Operation | Path |
|---|---|
| create | `prompts/prompts-roles/20-rules-implementor.md` |
| modify | `MANIFEST` |
| modify | `documents/02-rule-ownership.md` |
| modify | `tests/01-role-budgets.sh` |
| modify | `tests/03-artifacts-check.sh` |
| create | `prompts/prompts-gates/gates-behavior/05-implementor-scope.md` |
| create | `prompts/prompts-gates/gates-behavior/06-implementor-failed-verification.md` |

## TASK-VERIFY

- Run: `make test` from the repository root.
- Expected: exit status 0, `PASS 01-role-budgets.sh`, `PASS 03-artifacts-check.sh` and `rules-test: 4 passed, 0 failed, 0 skipped`.
- Run: `sh ../00-project-rules/scripts/rules-eval-task.sh` with each new case path as its argument from the repository root.
- Expected: exit status 0 for each case and stdout equal to its fenced agent task, excluding the scoring rubric.

## TASK-FEATURES

- `prompts/prompts-features/01-role-rule-corpus.md`
- `prompts/prompts-features/02-phase-artifact-gates.md`

## TASK-ACCEPTANCE

- `ROLE-CORPUS-R001`
- `ROLE-CORPUS-R004`
- `ROLE-CORPUS-R005`
- `ROLE-CORPUS-R008`
- `ROLE-CORPUS-R011`
- `ROLE-CORPUS-R012`

OUTPUT: Report changed paths, byte counts, inventory coverage, deferred rules, pending live cases and test results, ending with the `VERIFICATION:` line.
