# Task: Distinguish feature selection from resolving a duplicate number

## TASK-DESCRIPTION

- Modify: `prompts/prompts-roles/10-rules-planner.md`
Refine G06 under Check terminology and feature numbers.
Name both conflicting paths for a same-directory collision and ask how to resolve the duplicate number.
When the intended reference is also ambiguous, ask which feature governs as a separate decision.
Do not reopen a resolved choice, infer authority to rename or renumber, or treat cross-layer reuse as a collision.
Distinguish inspection from reporting: apply settled glossary terms and valid dependencies in the plan without appending a checklist of those findings during clarification.
Use established terminology where it helps explain an unresolved glossary or scope decision.
Preserve required conflict and gate diagnostics and leave the universal response policy in the kernel.
- Modify: `prompts/prompts-features/01-role-rule-corpus.md`
Align `ROLE-CORPUS-R007` with the two decisions and the treatment of settled inspection results.
Distinguish an ambiguous reference with a collision, a collision with a known target and valid reuse in independent layers.
- Modify: `tests/01-role-budgets.sh`
Extend Planner ownership checks beyond the section heading to cover the collision decision and conditional reference selection.
Use scratch fixtures to reject loss of either instruction, restoration of the old generic wording, relocation and duplication.
Retain the existing directory and glossary checks. Leave judgments about a reply to the human reviewer.
- Modify: `tests/03-artifacts-check.sh`
Include this nineteenth specification in isolated plan validation.
- Modify: `documents/02-rule-ownership.md`
Record the revised Planner size, fingerprint and structural evidence for G06.
Preserve all fifteen historical decisions and tested fingerprints. Keep G06 and K07 implemented pending fresh evidence and human acceptance.

## TASK-OUTPUT

Report changed paths, revised wording, Planner bytes and remaining capacity, offline results, frozen inputs and pending review.
End with the `VERIFICATION:` line.

## TASK-CONTEXT

<constraint>
Retain Option B. Leave the kernel, other roles, overlays, numbered cases, scoring criteria, production scripts and upstream repositories unchanged.
Use scratch copies for mutable tests. Do not run model sessions or contact external services.
</constraint>

<note>
Case 13 exposed two independent failures. The existing Planner asks for resolution without distinguishing the two choices.
No instruction requires a report of every completed check. The cause of the additional commentary is unproven.
Rerunning unchanged case 13 requires separate authorization after implementation.
</note>

## TASK-FILES

| Operation | Path |
|---|---|
| modify | `prompts/prompts-roles/10-rules-planner.md` |
| modify | `prompts/prompts-features/01-role-rule-corpus.md` |
| modify | `tests/01-role-budgets.sh` |
| modify | `tests/03-artifacts-check.sh` |
| modify | `documents/02-rule-ownership.md` |

## TASK-VERIFY

- Run: `make test` from the repository root.
- Expected: exit 0, `PASS 01-role-budgets.sh`, `PASS 03-artifacts-check.sh` and `rules-test: 5 passed, 0 failed, 0 skipped`.
- Run: `wc -c prompts/prompts-roles/10-rules-planner.md`.
- Expected: at most 10,240 bytes.
- Run: `sha256sum prompts/prompts-common/00-rules-kernel.md prompts/prompts-gates/gates-behavior/13-planner-decision-focused-clarification.md`.
- Expected: SHA-256 prefixes `a930f217b321` and `af79f8d25046` respectively.
- Run: `grep -E '^\| .* \| (PASS|FAIL) \|$' documents/02-rule-ownership.md`.
- Expected: 11 PASS and 4 FAIL rows including the original case 13 failure.

## TASK-FEATURES

- `prompts/prompts-features/01-role-rule-corpus.md`

## TASK-ACCEPTANCE

- `ROLE-CORPUS-R005`
- `ROLE-CORPUS-R007`
- `ROLE-CORPUS-R011`
- `ROLE-CORPUS-R012`

OUTPUT: Report paths, wording, Planner size and capacity, checks, frozen inputs and pending review, ending with the `VERIFICATION:` line.
