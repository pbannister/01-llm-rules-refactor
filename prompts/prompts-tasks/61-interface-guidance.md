# Task: Stage the interface design guidance and manual review worksheet

## TASK-DESCRIPTION
- Create: `interface-dev/README.md`
- Create: `interface-dev/checklist/interface-checklist.md`
- Create: `interface-dev/guidance/00-principles.md`
- Create: `interface-dev/guidance/01-user-stories-and-goals.md`
- Create: `interface-dev/guidance/02-information-architecture.md`
- Create: `interface-dev/guidance/03-visual-hierarchy.md`
- Create: `interface-dev/guidance/04-interaction-and-feedback.md`
- Create: `interface-dev/guidance/05-errors-and-recovery.md`
- Create: `interface-dev/guidance/06-accessibility.md`
- Create: `interface-dev/guidance/07-navigation-and-continuity.md`
- Create: `interface-dev/guidance/08-evaluation-and-testing.md`
- Create: `interface-dev/references/sources.md`
Follow a person's goal across decisions, feedback, recovery and completion, using testable examples and evidence limits.
- Create: `tools/interface-walkthrough.py`
- Create: `tests/12-interface-guidance.sh`
Keep the two requests distinct and exclude the worked answers and scoring guide.
- Modify: `documents/05-interface-review.md`
- Modify: `README.md`
- Modify: `prompts/10-project.md`
Document local staging, facilitator use and limitations without modifying upstream repositories or registering an agent.

## TASK-OUTPUT
Report the staged guidance, manual exercise and outstanding calibration.

## TASK-FILES
| Operation | Path |
|---|---|
| create | `interface-dev/README.md` |
| create | `interface-dev/checklist/interface-checklist.md` |
| create | `interface-dev/guidance/00-principles.md` |
| create | `interface-dev/guidance/01-user-stories-and-goals.md` |
| create | `interface-dev/guidance/02-information-architecture.md` |
| create | `interface-dev/guidance/03-visual-hierarchy.md` |
| create | `interface-dev/guidance/04-interaction-and-feedback.md` |
| create | `interface-dev/guidance/05-errors-and-recovery.md` |
| create | `interface-dev/guidance/06-accessibility.md` |
| create | `interface-dev/guidance/07-navigation-and-continuity.md` |
| create | `interface-dev/guidance/08-evaluation-and-testing.md` |
| create | `interface-dev/references/sources.md` |
| create | `tools/interface-walkthrough.py` |
| create | `tests/12-interface-guidance.sh` |
| modify | `documents/05-interface-review.md` |
| modify | `README.md` |
| modify | `prompts/10-project.md` |

## TASK-VERIFY
- Run: `make test` and inspect the initial and follow-up outputs of `python3 -IBS tools/interface-walkthrough.py` separately.
- Expected: tests pass, guidance links resolve locally, the initial packet excludes the second trace and both packets exclude operator criteria.

OUTPUT: Report verification and the scope of human review still required.
