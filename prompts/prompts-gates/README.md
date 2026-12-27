# Gates

A gate is a decision point where a reviewer or an automated check evaluates evidence or authorization before work can proceed or be accepted.
Use this index to find the criteria, who evaluates them and where the result belongs.

## Existing gates

| Purpose | Decision and evaluator | Criteria and evidence |
|---|---|---|
| [Behavior](gates-behavior/README.md) | A human reviewer scores how an agent applied its instructions in a fresh session. | Each numbered case defines its rubric. The [ownership inventory](../../documents/02-rule-ownership.md) records decisions and regression history. |
| [Phase artifacts](../prompts-features/02-phase-artifact-gates.md) | The launcher requires a successful check before advancing from plan, implement, write or record. | [artifacts-check.sh](../../scripts/artifacts-check.sh) checks the phase inputs and reports the result. The launcher owns episode state. |
| [Task ratification](../prompts-roles/10-rules-planner.md#review-and-ratification) | The human reviewer approves a newly drafted bootstrap task before execution. | The Planner presents the task, scope and verification steps. A successful plan check alone cannot authorize implementation. |
| [Task acceptance](acceptance-task.md) | The human reviewer decides whether to accept the delivered result. | Review the agreed requirements, delivered revision and completion evidence. Retain the decision in the existing review channel. |

## Organize gate documents

Keep a small group of related definitions in this directory and put the shared category first in each filename.
Use `category-purpose.md` for independent definitions and `category-NN-purpose.md` when order matters within the category.
For example, `artifacts-10-plan.md` and `artifacts-20-implement.md` would sort together in phase order.
These examples illustrate naming only; the phase criteria currently live in the linked feature specification.

Create a subdirectory when a collection needs its own index, authoring conventions, supporting files or distinct loading policy.
Avoid a directory for a single definition.
The [behavior collection](gates-behavior/README.md) has its own scoring procedure and stable case numbers so historical results remain traceable.

## Define and maintain a gate

Identify the decision, when it applies, required inputs, evaluator, success criteria and evidence.
Document what happens on failure or missing prerequisites, how to retry and who may authorize any permitted exception.
Keep each criterion in one authoritative source and link to it from the index and related specifications.
If a definition moves here, update its ownership and references together.

Keep executable checks in [scripts/](../../scripts/) and deterministic regression fixtures in [tests/](../../tests/).
Store results separately from definitions so reruns can use the same criteria.
The composer loads only the instructions needed for the assigned role.
This directory is outside the distributed [MANIFEST](../../MANIFEST); keep case files, scoring criteria and prior decisions out of evaluated sessions.
