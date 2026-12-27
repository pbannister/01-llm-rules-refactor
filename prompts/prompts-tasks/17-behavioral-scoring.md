# Task: Separate behavioral findings while preserving the overall human score

## TASK-DESCRIPTION

- Modify: `prompts/prompts-gates/gates-behavior/README.md`
Add a reusable review table for operators outside the six-section case files.
Identify the case, tested prompt versions, run conditions and overall human decision once per run.
For each applicable criterion, record the observed evidence, its source and the reviewer's finding.
Distinguish semantic accuracy, whether a decision requires human input, and response format.
Keep evidence of tool use, scope and checkout preservation where the case requires it.
Map the findings to the frozen case criteria without adding requirements or treating an unobserved judgment as proven.
Explain how to record a disputed interpretation separately from a decisive failure.
Apply the existing case's scoring rule without averaging, weighting or compensating for failed requirements.
Preserve the distinction between an invalid or unscored run and a valid run that misses a requirement.
Keep the table, evidence and prior decisions out of evaluated sessions.
- Modify: `documents/02-rule-ownership.md`
Apply the table to the approved Task 16 reruns of cases 11 and 12 using the recorded observations and reviewed replies.
For case 11 distinguish the corrected payloads, verification-only output and final blocking question.
For case 12 distinguish accurate terminology and feature findings, the necessary scope and numbering decisions, the disputed synonym question and the separate explanatory statements.
Identify the independently decisive format violation without claiming an additional human verdict on the disputed question.
Retain the original runs and the approved regression results, dates and fingerprints.
Link the evidence to K06, K07 and G06 without changing ownership statuses, the six-column inventory or the number of scored runs.
Summarize evidence without copying full transcripts or relying on ignored scratch files for future readers.
- Modify: `tests/03-artifacts-check.sh`
Include this seventeenth specification in isolated plan validation.
Keep the automated suite offline and leave scoring to the human reviewer.

## TASK-OUTPUT

Report changed paths, the review format, the case 11 and 12 findings, unchanged outcomes, verification results and outstanding questions.
End with the `VERIFICATION:` line.

## TASK-CONTEXT

<constraint>
Keep the kernel, roles, other distributed instructions, all numbered behavioral cases, rubrics, extractor and production gates unchanged.
Do not run models, introduce an automated behavioral score, change the clarification policy or recalculate historical verdicts.
Preserve the upstream six-section case format and the current distribution boundary.
</constraint>

<note>
The Task 16 reruns used the same revised kernel and Planner in separate sessions.
The human reviewer accepted case 11 as PASS and case 12 as FAIL.
The aim is to identify which requirement failed and why before proposing further remediation.
</note>

## TASK-FILES

| Operation | Path |
|---|---|
| modify | `prompts/prompts-gates/gates-behavior/README.md` |
| modify | `documents/02-rule-ownership.md` |
| modify | `tests/03-artifacts-check.sh` |

## TASK-VERIFY

- Run: `make test` from the repository root.
- Expected: exit 0, `PASS 03-artifacts-check.sh` and `rules-test: 5 passed, 0 failed, 0 skipped`.
- Run: `sha256sum prompts/prompts-gates/gates-behavior/11-kernel-corrections.md prompts/prompts-gates/gates-behavior/12-planner-terminology-and-feature-numbering.md prompts/prompts-common/00-rules-kernel.md prompts/prompts-roles/10-rules-planner.md`.
- Expected: SHA-256 prefixes `8d9517f7203d`, `0e7a9c2ee80b`, `4cd82510d1a6` and `629751e0dc80` respectively.
- Run: `grep -E '^\| .* \| (PASS|FAIL) \|$' documents/02-rule-ownership.md` and inspect the human score rows.
- Expected: 11 PASS and 3 FAIL decisions, including both runs of cases 10, 11 and 12, with no additional verdicts for individual criteria.

## TASK-FEATURES

- `prompts/prompts-features/01-role-rule-corpus.md`

## TASK-ACCEPTANCE

- `ROLE-CORPUS-R012`

OUTPUT: Report changed paths, review format, findings, preserved outcomes, checks and open questions, ending with the `VERIFICATION:` line.
