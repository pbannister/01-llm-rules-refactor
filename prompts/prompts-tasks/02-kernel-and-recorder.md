# Task: Extract the shared kernel and Recorder and start the ownership inventory

## TASK-DESCRIPTION

- Modify: `MANIFEST`
Register the kernel and Recorder in sorted order.
- Create: `prompts/prompts-common/00-rules-kernel.md`
Extract universal safety, untrusted `<task_context>` handling, secret and home-path redaction, declared scope, clarification materiality, absence of praise and filler, and `VERIFICATION:` reporting within 2,048 bytes.
- Create: `prompts/prompts-roles/40-rules-recorder.md`
Within 6,144 bytes define allowed inputs, the three record schemas, evidence per `ARTIFACT-GATE-R006`, dated verification claims, read-only TODO checks and separate outcome commits citing actual work.
Leave universal rules in the kernel.
- Create: `documents/02-rule-ownership.md`
Map both modules to upstream sources, owners, checks and dispositions per `ROLE-CORPUS-R012`.
- Modify: `tests/01-role-budgets.sh`
Require both real modules in this repository, register owned markers and prove missing or duplicated markers fail using isolated fixtures.
Preserve partial fixture roots for testing individual caps.

## TASK-OUTPUT

Report changed paths, both byte counts, inventory gaps and the test summary.
End with the `VERIFICATION:` line.

## TASK-CONTEXT

<note>
After Task 01, consult `../00-project-rules/prompts/01-contract.md`, `../00-project-rules/prompts/common/01-universal-rules.md`, `../00-project-rules/prompts/02-workflow.md` sections 7 and 7.1 and `../00-project-rules/records/README.md` as read-only sources.
Task 04 implements evidence validation.
</note>

## TASK-FILES

| Operation | Path |
|---|---|
| modify | `MANIFEST` |
| create | `prompts/prompts-common/00-rules-kernel.md` |
| create | `prompts/prompts-roles/40-rules-recorder.md` |
| create | `documents/02-rule-ownership.md` |
| modify | `tests/01-role-budgets.sh` |

## TASK-VERIFY

- Run: `make test` from the repository root.
- Expected: exit status 0, `PASS 00-manifest.sh`, `PASS 01-role-budgets.sh` and `rules-test: 2 passed, 0 failed, 0 skipped`.

## TASK-FEATURES

- `prompts/prompts-features/01-role-rule-corpus.md`
- `prompts/prompts-features/02-phase-artifact-gates.md`

## TASK-ACCEPTANCE

- `ROLE-CORPUS-R001`
- `ROLE-CORPUS-R002`
- `ROLE-CORPUS-R005`
- `ROLE-CORPUS-R006`
- `ROLE-CORPUS-R012`

OUTPUT: Report changed paths, byte counts, inventory gaps and test summary, ending with the `VERIFICATION:` line.
