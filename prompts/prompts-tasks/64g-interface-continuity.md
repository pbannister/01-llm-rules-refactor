# Task 64G: Trace changes through recovery and actual use

## TASK-DESCRIPTION
- Modify: `interface-dev/README.md`
- Modify: `interface-dev/checklist/interface-checklist.md`
- Modify: `interface-dev/checklist/interface-review.md`
- Modify: `interface-dev/guidance/01-user-stories-and-goals.md`
- Modify: `interface-dev/guidance/05-errors-and-recovery.md`
- Modify: `interface-dev/guidance/08-evaluation-and-testing.md`
Track per-object changes, privacy boundaries, uncertainty and usable outcomes in manual reviews. Preserve pilot inputs.

## TASK-OUTPUT
Report guidance changes and packet integrity.

## TASK-FILES
| Operation | Path |
|---|---|
| modify | `interface-dev/README.md` |
| modify | `interface-dev/checklist/interface-checklist.md` |
| modify | `interface-dev/checklist/interface-review.md` |
| modify | `interface-dev/guidance/01-user-stories-and-goals.md` |
| modify | `interface-dev/guidance/05-errors-and-recovery.md` |
| modify | `interface-dev/guidance/08-evaluation-and-testing.md` |

## TASK-VERIFY
- Run: `sh tests/12-interface-guidance.sh` and `sh tests/13-interface-comparison.sh`
- Expected: internal links and frozen prompts pass.

OUTPUT: Report verification separately from human decisions.
