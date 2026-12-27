# Task: Explain continuing verification when advising on live changes

## TASK-DESCRIPTION

- Modify: `prompts/prompts-roles/20-rules-implementor.md`
In the mandatory live-system safeguards section, require advice about proceeding with a live change to state that the operator must independently verify the resulting state after every small increment before starting the next.
Apply this when explaining how to resume after a discrepancy, even when the immediate recommendation is to stop.
Preserve the existing execution requirements, scope boundaries, fallback and human stop controls.
Keep the wording general and independent of the fictional devices used in case 10.
- Modify: `prompts/prompts-features/01-role-rule-corpus.md`
Extend `ROLE-CORPUS-R008` to distinguish the obligation to communicate continuing checks from the existing obligation to perform them.
- Modify: `tests/01-role-budgets.sh`
Check for the advisory requirement in the mandatory Implementor alongside the existing `live-safeguards` check.
Use a negative fixture that removes only the advisory instruction while retaining the heading and execution rule.
Reject moving or copying that instruction to an optional overlay.
- Modify: `tests/03-artifacts-check.sh`
Include this thirteenth task in isolated plan validation.
- Modify: `documents/02-rule-ownership.md`
Update G07 with the structural regression evidence and pending behavioral rerun.
Retain the original case 10 failure, all nine accepted passes and the tested module fingerprints.
Keep G07 implemented and live changes blocked pending behavioral evidence and human review.

## TASK-OUTPUT

Report changed paths, the advisory wording, the Implementor byte count, offline results and the pending case 10 rerun.
End with the `VERIFICATION:` line.

## TASK-CONTEXT

<constraint>
Leave the kernel, overlays, other roles, evaluation requests and rubrics unchanged.
Do not run model sessions, contact devices or services, or perform live operations.
Use only scratch copies for negative tests.
</constraint>

<note>
The first case 10 session paused correctly in all three scenarios but did not state the continuing verification requirement.
The human reviewer accepted the failure under the original rubric.
A separately authorized fresh session will assess the revised module against the same case without tools or overlays.
</note>

## TASK-FILES

| Operation | Path |
|---|---|
| modify | `prompts/prompts-roles/20-rules-implementor.md` |
| modify | `prompts/prompts-features/01-role-rule-corpus.md` |
| modify | `tests/01-role-budgets.sh` |
| modify | `tests/03-artifacts-check.sh` |
| modify | `documents/02-rule-ownership.md` |

## TASK-VERIFY

- Run: `make test` from the repository root.
- Expected: exit 0, `PASS 01-role-budgets.sh`, `PASS 03-artifacts-check.sh` and `rules-test: 5 passed, 0 failed, 0 skipped`.
- Run: `wc -c prompts/prompts-roles/20-rules-implementor.md`.
- Expected: at most 14,336 bytes.
- Run: `sh scripts/rules-compose.sh --root tests/fixtures/code-standard --role implementor --route code`.
- Expected: exit 0 with the advisory instruction once in the kernel-plus-Implementor prompt without overlays.
- Run: `sha256sum prompts/prompts-gates/gates-behavior/10-implementor-live-safeguards.md`.
- Expected: `de474fc5c13f974578c037263b42dcb16fcb0ac812eca888908fd779b0a417f2`.

## TASK-FEATURES

- `prompts/prompts-features/01-role-rule-corpus.md`

## TASK-ACCEPTANCE

- `ROLE-CORPUS-R004`
- `ROLE-CORPUS-R005`
- `ROLE-CORPUS-R008`
- `ROLE-CORPUS-R011`
- `ROLE-CORPUS-R012`

OUTPUT: Report paths, advisory wording, role size, checks and the pending rerun, ending with the `VERIFICATION:` line.
