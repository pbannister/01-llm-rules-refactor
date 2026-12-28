# Task: Start a story-based interface review practice

## TASK-DESCRIPTION
- Create: `documents/05-interface-review.md`
Describe a walkthrough from a person's goal to the observable outcome. Include interaction history, accessibility, error recovery and role boundaries.
- Create: `prompts/prompts-gates/gates-behavior/20-interface-reviewer-contact-import.md`
Provide an initial scenario and follow-up to expose unsupported assumptions and test whether reviewers revise findings.
- Modify: `prompts/prompts-gates/gates-behavior/README.md`
- Modify: `README.md`
Link the manual proposal and case without registering a new worker or including operator criteria in prompts.

## TASK-OUTPUT
Report what can be reviewed today and what requires an architecture decision.

## TASK-FILES
| Operation | Path |
|---|---|
| create | `documents/05-interface-review.md` |
| create | `prompts/prompts-gates/gates-behavior/20-interface-reviewer-contact-import.md` |
| modify | `prompts/prompts-gates/gates-behavior/README.md` |
| modify | `README.md` |

## TASK-VERIFY
- Run: Extract case 20 with the upstream evaluation script and run `make test`.
- Expected: only the initial request is extracted, both documents stay outside the distribution and all portable tests pass.

OUTPUT: Report the proposal and calibration method.
