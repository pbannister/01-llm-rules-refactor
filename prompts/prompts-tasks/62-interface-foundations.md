# Task: Apply historical research to interface decisions

## TASK-DESCRIPTION
- Create: `interface-dev/references/foundations.md`
Follow one decision through perception, memory, movement, state changes and closure.
Give each principle a check and identify limits on interpretation.
- Modify: `interface-dev/README.md`
- Modify: `interface-dev/references/sources.md`
- Modify: `tests/12-interface-guidance.sh`
Link the research and verify local navigation.

## TASK-OUTPUT
Report the evidence base and limitations.

## TASK-FILES
| Operation | Path |
|---|---|
| create | `interface-dev/references/foundations.md` |
| modify | `interface-dev/README.md` |
| modify | `interface-dev/references/sources.md` |
| modify | `tests/12-interface-guidance.sh` |

## TASK-VERIFY
- Run: `sh tests/12-interface-guidance.sh`
- Expected: the local references resolve and reviewer packets remain separate.

OUTPUT: Report verification.
