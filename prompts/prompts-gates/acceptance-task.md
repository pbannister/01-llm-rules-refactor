# Human acceptance of a delivered task

The human reviewer decides whether the delivered revision satisfies the agreed task and its applicable requirements.
Review the result once the evidence is available. Earlier ratification authorized execution; it cannot establish acceptance of the delivery.

## Review the evidence

1. Identify the task, delivered revision and any authorized changes to scope. Use the [task description, file table, verification and acceptance references](../prompts-roles/10-rules-planner.md#draft-the-task) to establish what the human requested.
2. Compare the delivery with each applicable requirement. Inspect the changed files, requested output and worker verification results, including any limitations or exceptions.
3. Check the [Supervisor's completion evidence](../prompts-roles/00-rules-supervisor.md#completion-evidence) against the actual reports and committed changes. Use the [phase and commit rules](../prompts-features/02-phase-artifact-gates.md#episode-state-and-transitions) for the selected route.
4. Identify any discrepancy by requirement, path or check. A successful phase gate establishes only what that check covered. An agent's behavioral evaluation concerns its instructions and cannot decide acceptance of this delivery.

## Record the decision

Use the existing authorized review conversation or review record. Identify the task and revision, cite the evidence, and retain the human's explicit decision and any outstanding issues there.
No additional file, commit, phase or state key is required.

| Situation | Action |
|---|---|
| Evidence missing or inconclusive | Name the gap and request the evidence or authorized verification needed to resolve it. Leave acceptance undecided. |
| Evidence available, human review pending | Report the supported completion facts and leave acceptance pending. Silence conveys no decision. |
| Human rejects the delivery | Retain the reasons and agreed correction scope. Obtain authorization for corrections before making changes. |
| Human explicitly accepts the delivery | Record the acceptance against the reviewed revision. Preserve any stated limitations. |

## Corrections and exceptions

Recheck affected requirements and rerun applicable verification after corrections. Present the revised evidence for a fresh decision.
The launcher alone manages episode transitions. `COMPLETE` stays terminal even during review; use a newly authorized episode for subsequent work on a closed delivery.

Only the human may authorize a permitted exception within their authority. Identify the specific requirement, scope and reason in the review channel.
Preserve mandatory safeguards, report skipped or failed checks accurately and never extend an exception to unrelated requirements.
