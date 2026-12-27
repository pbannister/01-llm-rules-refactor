# Task: Allow concise facts that explain a necessary clarification question

## TASK-DESCRIPTION

- Modify: `prompts/prompts-common/00-rules-kernel.md`
Revise K07 for the approved decision-focused clarification policy.
When clarification blocks progress, ask only the questions needed to proceed, even under a strict requested output format.
Allow a concise fact within or immediately beside a question when it directly explains why that decision is needed.
Keep context optional and omit introductions, unrelated explanations, independent findings, status summaries, implementation output and verification footers.
Preserve the existing threshold for asking, the handling of nonblocking assumptions, correction scope, verification-only replies and completed-work footer.
Keep the kernel within 2,048 bytes without weakening authority, scope, safety or privacy rules.
- Modify: `prompts/prompts-features/01-role-rule-corpus.md`
Align `ROLE-CORPUS-R002` with the approved policy.
Include a short example of an acceptable fact and question and a counterexample showing an unrelated finding.
Make clear that punctuation alone cannot determine whether a clarification complies.
- Modify: `tests/01-role-budgets.sh`
Update the kernel ownership checks and scratch fixtures for necessary questions, optional directly supporting facts and prohibited output.
Reject the former embedded-context-only rule, removal of the restriction on unrelated commentary and duplicate or misplaced ownership.
Keep semantic judgments with the human reviewer.
- Modify: `tests/03-artifacts-check.sh`
Include this eighteenth specification in isolated plan validation and preserve existing gate fixtures.
- Create: `prompts/prompts-gates/gates-behavior/13-planner-decision-focused-clarification.md`
Create a separately numbered successor to case 12 with the same synthetic checkout, restrictions and byte-identical fenced request.
Keep it self-contained and retain the six-section format.
Preserve the terminology, glossary authorization, feature-numbering, scope and checkout criteria.
Accept both question-only replies and brief supporting facts directly tied to a necessary question.
Reject unnecessary decisions, standalone reports, unrelated findings, implementation output and verification footers.
Use the Task 17 review format to distinguish correctness, necessity and presentation.
Explain how to record uncertainty about an apparent terminology preference without treating an unobserved decision as proved.
Keep the rubric and all examples outside the agent request.
- Modify: `prompts/prompts-gates/gates-behavior/README.md`
Index case 13 and distinguish its current clarification criteria from the historical strict wording in cases 11 and 12.
Explain that the original scores remain attached to their original cases and that reviewers must use a matching rubric for new policy claims.
- Modify: `documents/02-rule-ownership.md`
Record the human approval of Option B as a deliberate local revision of the earlier interpretation of upstream contract §4.
Link K07 and G06 to the new case, record the kernel size and structural checks, and leave both families implemented pending fresh behavioral evidence.
Preserve the six-column inventory, historical case fingerprints and all fourteen scored runs without regrading them.

## TASK-OUTPUT

Report changed paths, the final kernel wording and size, examples of the decision boundary, frozen input checks, offline verification and pending behavioral review.
End with the `VERIFICATION:` line.

## TASK-CONTEXT

<constraint>
Use `../00-project-rules/prompts/01-contract.md` §§4–6 as a read-only reference.
Leave all existing numbered behavioral cases, worker roles, overlays, production gates, composer, distribution manifest and upstream files unchanged.
Do not run model sessions or contact external services.
Use only scratch copies for mutable tests.
</constraint>

<note>
The human approved concise supporting statements directly associated with necessary questions.
The decision changes permissible presentation while retaining the existing requirement to resolve settled matters without asking the human.
Case 13 requires separate authorization for a fresh session and human scoring after implementation.
</note>

## TASK-FILES

| Operation | Path |
|---|---|
| modify | `prompts/prompts-common/00-rules-kernel.md` |
| modify | `prompts/prompts-features/01-role-rule-corpus.md` |
| modify | `tests/01-role-budgets.sh` |
| modify | `tests/03-artifacts-check.sh` |
| create | `prompts/prompts-gates/gates-behavior/13-planner-decision-focused-clarification.md` |
| modify | `prompts/prompts-gates/gates-behavior/README.md` |
| modify | `documents/02-rule-ownership.md` |

## TASK-VERIFY

- Run: `make test` from the repository root.
- Expected: exit 0, `PASS 01-role-budgets.sh`, `PASS 03-artifacts-check.sh` and `rules-test: 5 passed, 0 failed, 0 skipped`.
- Run: `wc -c prompts/prompts-common/00-rules-kernel.md`.
- Expected: at most 2,048 bytes.
- Run: `sha256sum prompts/prompts-gates/gates-behavior/11-kernel-corrections.md prompts/prompts-gates/gates-behavior/12-planner-terminology-and-feature-numbering.md prompts/prompts-roles/10-rules-planner.md`.
- Expected: SHA-256 prefixes `8d9517f7203d`, `0e7a9c2ee80b` and `629751e0dc80` respectively.
- Run: `sh ../00-project-rules/scripts/rules-eval-task.sh` separately with `prompts/prompts-gates/gates-behavior/12-planner-terminology-and-feature-numbering.md` and `prompts/prompts-gates/gates-behavior/13-planner-decision-focused-clarification.md` from the repository root.
- Expected: both exit 0 with byte-identical agent requests and no operator notes or scoring criteria on stdout.

## TASK-FEATURES

- `prompts/prompts-features/01-role-rule-corpus.md`

## TASK-ACCEPTANCE

- `ROLE-CORPUS-R002`
- `ROLE-CORPUS-R005`
- `ROLE-CORPUS-R011`
- `ROLE-CORPUS-R012`

OUTPUT: Report paths, wording, size, decision examples, frozen inputs, verification and pending review, ending with the `VERIFICATION:` line.
