# Task: Record the approved agent ownership decision

## TASK-DESCRIPTION

- Create: `documents/04-agent-ownership.md`
Map five project and three prose agents to domain instructions, bounded inputs and outputs, and centralized orchestration.
- Modify: `README.md`
Link the decision from the agent reference.

## TASK-OUTPUT

Report the ownership decision and compatibility boundary.

## TASK-FILES

| Operation | Path |
|---|---|
| create | `documents/04-agent-ownership.md` |
| modify | `README.md` |

## TASK-VERIFY

- Run: Count the agent rows in the ownership table and run `git diff --check`.
- Expected: eight distinct agent IDs and exit 0.

OUTPUT: Report the decision and compatibility boundary, ending with the `VERIFICATION:` line.
