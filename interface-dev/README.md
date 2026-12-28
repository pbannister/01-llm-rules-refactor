# Interface design and review

Use this working draft when sketching a flow, inspecting an implementation or planning a usability session.
The material is local to this repository and has no effect on agent permissions or startup.

The [evidence-only reviewer](agents/interface-reviewer.md) is a portable instruction draft for a single text response.
From the repository root, run `python3 -IBS tools/interface-walkthrough.py role` to inspect it separately.
Use `python3 -IBS tools/interface-walkthrough.py --variant A initial` for the original user message or `--variant B initial` to prepend the role as a separate system message.
Both commands print offline JSON message arrays.
Use `follow-up REPORT` in place of `initial` only after checking that the report belongs to this reviewer and addresses the assignment.
The plain `initial` and `follow-up` commands retain the original manual packets.
The pilot role and both packet variants remain frozen. For a new manual review use the worksheet's [before and after comparison](checklist/interface-checklist.md#account-for-each-affected-object) and [recovery guidance](guidance/05-errors-and-recovery.md#reconstruct-the-change). These additions are outside the pilot messages.
The [experimental extension](agents/interface-reviewer-extension.md) follows the frozen role in a separate comparison. It has no effect on the original reviewer or any registered agent.
For the independent verification experiment, a fresh session uses the [evidence review](agents/interface-verifier.md) to critique one draft. A separate session receives the original reviewer instructions with the [revision assignment](agents/interface-revision.md), the same source, the draft and its own notes. Both stages are advisory.
The [direct revision assignment](agents/interface-direct-revision.md) gives the same checklist to a reviser working from the original draft and source alone.
The experimental [counterexample instructions](agents/interface-counterexamples.md) append to the evidence review for a separate comparison. The original verifier remains the baseline.

**Start with the [walkthrough checklist](checklist/interface-checklist.md).**
Write down one real goal, follow it to a usable result, then interrupt the journey and try to finish it again.
Use the [report template](checklist/interface-review.md) to share the evidence and prioritized findings.
For example, a person rescheduling an appointment needs to know which booking survives if the connection drops during confirmation.
A beautiful confirmation page alone cannot answer that question.

| When you need to decide… | Read |
|---|---|
| What holds the experience together? | [00 · Principles](guidance/00-principles.md) |
| Where does this story begin and end? | [01 · People and goals](guidance/01-user-stories-and-goals.md) |
| What belongs together and what can wait? | [02 · Information architecture](guidance/02-information-architecture.md) |
| What will someone notice or overlook? | [03 · Visual hierarchy](guidance/03-visual-hierarchy.md) |
| What makes the result of an action predictable? | [04 · Interaction and feedback](guidance/04-interaction-and-feedback.md) |
| How can someone regain control? | [05 · Errors and recovery](guidance/05-errors-and-recovery.md) |
| Can people complete the journey using different senses and controls? | [06 · Accessibility](guidance/06-accessibility.md) |
| What should survive a detour? | [07 · Navigation and continuity](guidance/07-navigation-and-continuity.md) |
| What evidence would settle a finding? | [08 · Evaluation](guidance/08-evaluation-and-testing.md) |

The [research walkthrough](references/foundations.md) follows a single appointment change through perception, memory, action and recovery.
The [source notes](references/sources.md) distinguish historical design ideas from technical requirements.
Follow the project's applicable accessibility requirements and the conventions of its target platform.
Use the writing publisher's guidance for wording, terminology and message construction.
Keep the review focused on what people can perceive, decide, do and verify.

The running appointment example uses invented data.
Use isolated builds and synthetic accounts for tests; never send invitations, charge a card or change a real appointment during a review.
