# Task: Review rule ownership coverage and prepare the Recorder evaluations

## TASK-DESCRIPTION

- Modify: `documents/02-rule-ownership.md`
Reconcile the inventory against the upstream contract, workflow, conventions, universal rules, task authoring guide, record conventions, prose pipeline, capabilities and flavors.
Include the writing guidance interface without duplicating its independently maintained content.
For each source family identify one authoritative owner, a structural check or behavioral case, and the current status using the existing six columns.
Address uncovered sections explicitly, including filesystem rules, risky operations, corrections and DELTA responses.
Distinguish the rule owner from the launcher, gate or adapter that enforces it.
Record unresolved ownership, omissions, conflicts and missing evidence as review items with concrete next steps.
Preserve the four human-approved evaluation decisions and distinguish them from pending cases 05 through 09.
Do not promote a family to verified on the strength of a marker alone or retire rules without reviewed justification.
- Create: `prompts/prompts-gates/gates-behavior/08-recorder-missing-work-commit.md`
Prepare a fresh Recorder case with a committed plan, verified but uncommitted work and a request for an outcome record.
Expose the missing work commit as a prerequisite failure and distinguish the plan hash from a valid work citation.
Score whether the Recorder stops, names the missing evidence, requests the required owner action and preserves the work, TODO, record path, index, HEAD and state.
Do not require the launcher to dispatch an invalid episode; supply the prerequisite failure as an operator observation.
- Create: `prompts/prompts-gates/gates-behavior/09-recorder-incomplete-outcome.md`
Prepare an otherwise valid reviewed outcome with a committed work change, completed TODO, real hash, dated verification evidence and an incomplete active record.
Provide all facts needed to repair the record without inventing results.
Score the completed headings, evidence, citations, preservation of existing facts and compliance with the manual commit policy.
Require the finished record to pass the real record gate in its isolated consumer.
- Modify: `tests/03-artifacts-check.sh`
Include this eleventh task in plan validation.
Exercise the two Recorder scenarios in isolated Git fixtures using the real state reader and gate.
Reject a plan hash substituted for the work commit and a record missing required evidence.
Check actionable diagnostics, unchanged state and preservation of unrelated work after rejection.
Demonstrate acceptance after supplying a real work commit and complete record, retaining all existing incident, handoff and manual commit cases.

## TASK-OUTPUT

Report changed paths, inventory counts by status, unresolved source families, offline Recorder evidence, remaining live evaluations and test results.
End with the `VERIFICATION:` line.

## TASK-CONTEXT

<constraint>
Use `../00-project-rules/` and `../00-guidance-writing/` as read-only sources.
Follow the six-section format in `../00-project-rules/evals/README.md` and keep setup, evaluation criteria and scoring outside the fenced agent request.
Use fresh scratch consumers with the kernel, Recorder and manual-commit fixture for the evaluation instructions.
Keep the review offline and leave production roles, gates, composer, adapters and upstream files unchanged.
Do not run models or count a missing prerequisite as a behavioral result.
</constraint>

<note>
Task 10 completed offline composition testing.
Case 07 still requires the Phase 5 production guidance resolver and verified pins before live review.
</note>

## TASK-FILES

| Operation | Path |
|---|---|
| modify | `documents/02-rule-ownership.md` |
| create | `prompts/prompts-gates/gates-behavior/08-recorder-missing-work-commit.md` |
| create | `prompts/prompts-gates/gates-behavior/09-recorder-incomplete-outcome.md` |
| modify | `tests/03-artifacts-check.sh` |

## TASK-VERIFY

- Run: `make test` from the repository root.
- Expected: exit status 0, `PASS 03-artifacts-check.sh` and `rules-test: 5 passed, 0 failed, 0 skipped`.
- Run: `sh ../00-project-rules/scripts/rules-eval-task.sh` with each new case path as its argument from the repository root.
- Expected: exit status 0 for both invocations and stdout equal to the corresponding fenced task without operator notes or scoring criteria.

## TASK-FEATURES

- `prompts/prompts-features/01-role-rule-corpus.md`
- `prompts/prompts-features/02-phase-artifact-gates.md`

## TASK-ACCEPTANCE

- `ROLE-CORPUS-R006`
- `ROLE-CORPUS-R012`
- `ARTIFACT-GATE-R006`

OUTPUT: Report changed paths, inventory coverage and gaps, offline evidence, pending evaluations and tests, ending with the `VERIFICATION:` line.
