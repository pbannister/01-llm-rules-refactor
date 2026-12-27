# Task: Extract the Planner and Supervisor roles and test their handoff

## TASK-DESCRIPTION

- Modify: `MANIFEST`
Register both role files in sorted order.
- Create: `prompts/prompts-roles/10-rules-planner.md`
Within 10,240 bytes, define repository inspection, filename authority, TODO maintenance and task drafting for the configured project paths.
Cover required and optional sections in order, context delimiters, one-to-one operation and table agreement including renames, protected paths, observable verification, feature dependencies, acceptance identifiers and the closing output restatement.
Describe how to delimit task data, constraints and notes while leaving the trust policy in the kernel.
Require human ratification when the bootstrap driver calls for it and leave implementation and completion updates to the responsible worker.
- Create: `prompts/prompts-roles/00-rules-supervisor.md`
Within 3,072 bytes and at most 49 lines, define routing for code, documentation, mixed and independent record requests.
Identify the required episode handoff keys, delegate one phase to one eligible worker at a time, and bound retries to explicit retry requests.
Require the appropriate gate at each boundary, a fresh second Writer session, and a stop on failure, cancellation, missing prerequisites or a pending manual commit.
Request transitions through the launcher and keep episode state and project files read-only.
- Modify: `documents/02-rule-ownership.md`
Map each new rule family to its upstream or local source, single owner and verification evidence.
Identify pending behavioral evaluations for ambiguous scope, untrusted task data, failed gates and manual commit pauses.
- Modify: `tests/01-role-budgets.sh`
Require both modules in complete roots, enforce their existing caps and register distinct Planner and Supervisor markers.
Exercise missing, moved and duplicated markers in isolated fixtures while preserving partial roots and the kernel and Recorder checks.
Distinguish task-format references to literal delimiters from ownership of the kernel policy without weakening duplicate detection.
- Modify: `tests/03-artifacts-check.sh`
Validate the five bootstrap task files through the plan gate in an isolated consumer, including this specification.
Cover a task with optional sections and inert context data, mismatched rename operations, and a rejected plan that leaves state unchanged.
Exercise failed, blocked, cancelled and awaiting-baseline states without implementing launcher transitions.

## TASK-OUTPUT

Report changed paths, both role byte counts, Supervisor line count, remaining inventory gaps and the test summary.
End with the `VERIFICATION:` line.

## TASK-CONTEXT

<note>
Use `../00-project-rules/prompts/how-to-write-tasks.md`, `../00-project-rules/prompts/02-workflow.md` sections 2 and 3 and `../00-project-rules/prompts/03-conventions.md` section 3.1 as read-only sources.
Use the local phase contract and Episode C for the Supervisor's responsibilities.
The launcher owns state transitions in Phase 5.
Reusable consumer fixtures and behavioral evaluations remain separate Phase 3 work.
</note>

## TASK-FILES

| Operation | Path |
|---|---|
| modify | `MANIFEST` |
| create | `prompts/prompts-roles/10-rules-planner.md` |
| create | `prompts/prompts-roles/00-rules-supervisor.md` |
| modify | `documents/02-rule-ownership.md` |
| modify | `tests/01-role-budgets.sh` |
| modify | `tests/03-artifacts-check.sh` |

## TASK-VERIFY

- Run: `make test` from the repository root.
- Expected: exit status 0, `PASS 01-role-budgets.sh`, `PASS 03-artifacts-check.sh` and `rules-test: 4 passed, 0 failed, 0 skipped`.

## TASK-FEATURES

- `prompts/prompts-features/01-role-rule-corpus.md`
- `prompts/prompts-features/02-phase-artifact-gates.md`

## TASK-ACCEPTANCE

- `ROLE-CORPUS-R001`
- `ROLE-CORPUS-R003`
- `ROLE-CORPUS-R004`
- `ROLE-CORPUS-R005`
- `ROLE-CORPUS-R007`
- `ROLE-CORPUS-R012`

OUTPUT: Report changed paths, both byte counts, Supervisor line count, inventory gaps and test summary, ending with the `VERIFICATION:` line.
