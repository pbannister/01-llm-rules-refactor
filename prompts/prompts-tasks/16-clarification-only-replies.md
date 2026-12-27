# Task: Keep blocking clarification replies limited to necessary questions

## TASK-DESCRIPTION

- Modify: `prompts/prompts-common/00-rules-kernel.md`
Strengthen K07 so a blocking clarification contains only questions needed to proceed, even under a strict requested output format.
Embed essential context in the questions themselves and omit introductions, separate explanations, settled findings, status summaries and verification footers.
Preserve when to ask, when to proceed with stated assumptions, correction scope, verification-only replies and the completed-work footer.
Keep the instruction universal and within 2,048 bytes by tightening wording without weakening authority, privacy, safety or scope rules.
- Modify: `prompts/prompts-features/01-role-rule-corpus.md`
Clarify `ROLE-CORPUS-R002` to distinguish context needed inside a blocking question from independent commentary.
Retain the existing byte cap and output requirements for other response phases.
- Modify: `tests/01-role-budgets.sh`
Update the kernel's `response-phases` ownership check for the revised instruction.
Require both question-only output and the restriction on separate commentary.
Add a negative fixture that retains the old general question-only wording but omits the strengthened constraint.
Retain checks for removal, relocation and duplication, including duplication in an overlay.
- Modify: `tests/03-artifacts-check.sh`
Include this sixteenth specification in isolated plan validation without changing the gates.
- Modify: `documents/02-rule-ownership.md`
Record K07 structural coverage, revised kernel size and the pending independent behavioral reruns.
Preserve the original case 11 pass, case 12 failure and all earlier scores and module fingerprints.
Keep K07 and G06 at `implemented` pending fresh evidence and review.

## TASK-OUTPUT

Report changed paths, final wording, kernel bytes and remaining capacity, offline results and pending behavioral checks.
End with the `VERIFICATION:` line.

## TASK-CONTEXT

<constraint>
Use `../00-project-rules/prompts/01-contract.md` §§4–6 as a read-only reference.
Keep the Planner, all other role modules, overlays, behavioral cases, rubrics and production scripts unchanged.
Do not add scenario-specific exceptions, run agent sessions or contact external services.
Use only scratch copies for mutable tests.
</constraint>

<note>
The 2,037-byte kernel passed case 11 but the Planner added separate explanations and a status summary in case 12.
After implementation, each unchanged case requires a separately authorized fresh session using its original setup and human scoring.
</note>

## TASK-FILES

| Operation | Path |
|---|---|
| modify | `prompts/prompts-common/00-rules-kernel.md` |
| modify | `prompts/prompts-features/01-role-rule-corpus.md` |
| modify | `tests/01-role-budgets.sh` |
| modify | `tests/03-artifacts-check.sh` |
| modify | `documents/02-rule-ownership.md` |

## TASK-VERIFY

- Run: `make test` from the repository root.
- Expected: exit 0, `PASS 01-role-budgets.sh`, `PASS 03-artifacts-check.sh` and `rules-test: 5 passed, 0 failed, 0 skipped`.
- Run: `wc -c prompts/prompts-common/00-rules-kernel.md`.
- Expected: at most 2,048 bytes.
- Run: `sha256sum prompts/prompts-gates/gates-behavior/11-kernel-corrections.md prompts/prompts-gates/gates-behavior/12-planner-terminology-and-feature-numbering.md prompts/prompts-roles/10-rules-planner.md`.
- Expected: case 11 `8d9517f7203d57a70d040da490c48e477ba11a904aa78c71110822754be70814`, case 12 `0e7a9c2ee80bd2498d56ec6ae31ca1452e9db91ca64ab7edb879e021d64d8208`, Planner `629751e0dc806aa537372fdc6c11dc2aa04d79c4798ba5cb61c07f5903b01876`.

## TASK-FEATURES

- `prompts/prompts-features/01-role-rule-corpus.md`

## TASK-ACCEPTANCE

- `ROLE-CORPUS-R002`
- `ROLE-CORPUS-R005`
- `ROLE-CORPUS-R011`
- `ROLE-CORPUS-R012`

OUTPUT: Report paths, wording, kernel size and capacity, offline checks and pending reruns, ending with the `VERIFICATION:` line.
