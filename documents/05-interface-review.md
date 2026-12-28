# Reviewing an interface as a story

**Working proposal.** Use this guide for a manual walkthrough today. The eight-agent launcher has no interface reviewer yet.

Use the [design guidance](../interface-dev/README.md) and [worksheet](../interface-dev/checklist/interface-checklist.md) for ordinary reviews.
For case 20, the facilitator keeps this document private and uses the two extracts below.

## Opening principle

The person using the product is the protagonist.
They arrive in the middle of something: a colleague sent a contact card, a meeting starts in five minutes, and they need a phone number on their laptop.
The product gets a small part in that story.
Its job is to help the person reach a recognizable ending.

**Before each consequential action, ask the person to predict what will happen. Afterwards, ask them to show what changed.** A mismatch is evidence worth investigating. When the reviewer is working alone, label predictions as hypotheses until someone tests them.

## Walk the story

Write one sentence in the person's words: “I have ___, I need ___, and I will know I am done when ___.” Include a constraint that matters, such as a screen reader, a small display, an interruption or an unreliable connection. Start where the person encounters the problem, even if that is outside the application.

| Moment | What the person needs to know | What to inspect |
|---|---|---|
| Arrival | Where am I? Is this the right object and account? | Entry point, title, selection, first focus, and the difference between loading, empty and unavailable. |
| Choice | What can I do here? What happens if I choose this? | Group related decisions. Check that emphasis, order, labels and defaults agree with the likely goal. Identify the destination, affected objects and irreversible effects before commitment. |
| Action | Did the system hear me? Can I change my mind? | Immediate acknowledgement, progress for longer work, prevention of duplicate actions, cancel behavior and preserved input. |
| Consequence | What changed, what stayed the same, and where is the result? | Reconcile counts and names with actual state. Check that the result remains discoverable after a transient message disappears. |
| Interruption or error | What is safe to do now? | Interrupt midway. Return, correct one item, retry or back out. Check saved work, focus, scroll, selection and duplicate side effects. |
| Ending | Can I finish the real task? | Open or use the resulting object. Try undo where promised. Return to the point of origin without reconstructing the journey from memory. |

### How the screen tells the story

- **Read the screen in order.** Name the first three things that draw attention. Compare that sequence with the decisions the user must make. A large promotional panel above an unresolved conflict can send the reader down the wrong path.
- **Make relationships visible.** Use proximity, alignment, contrast and repeated shapes to group controls with their objects. If two actions look alike, check that they have comparable effects. At large text sizes, check which label appears to belong to each control.
- **Show what can be acted on.** Try the first action without hovering or reading help. Check that its appearance, accessible name and keyboard behavior agree. Make the reason for an unavailable action discoverable.
- **Keep cause and effect close.** A changed selection should update the nearby preview, action label and count together. Preserve the object's name across screens. Put facts needed for a comparison side by side where space allows.
- **Give each action a predictable consequence.** Follow the platform's conventions for placement, default actions, shortcuts and dismissal. Check the default key with an error present. Give frequent users a short path and first-time users a discoverable one.
- **Let the person control the pace.** A narrative can branch. People may skip familiar steps, inspect details, go back, or resume tomorrow. Require a wizard or confirmation only when the sequence or consequences justify it.
- **Tell the same story through every supported input and output.** Repeat with keyboard alone, visible focus, large text, a narrow window and the platform accessibility tools. Check names, roles, states, reading order, status announcements and focus after dismissal. Confirm that color, motion and position each have alternatives when they carry meaning.

## Worked walkthrough: importing a contact card

This is a fictional scenario for review practice. It makes no claim about the GNOME pilot's current behavior.

**Goal:** “I want to add Lee to my local address book and call them. I already have Sam's number and want to keep it.”

**Evidence supplied:** A file contains Lee, Sam and one malformed contact. A preview says “3 contacts” and offers **Import** and **Cancel**. After import the window closes. A brief message says “Done”. A test observer finds Lee in the work account, Sam unchanged and no third contact. The operator had two writable address books. No keyboard or screen reader trace was collected.

| Finding | Consequence | Smallest change to test | Observable check |
|---|---|---|---|
| High: the destination is invisible before import. | Lee's number goes to a different account from the one the operator intended. | Show the selected address book beside the action and let the person change it before writing. | Select Local. Import and find Lee there. Verify that Work is unchanged. |
| High: “Done” hides three distinct outcomes. | The operator cannot tell whether Sam was replaced or why a contact is missing. Repeating the whole operation risks duplicates. | Keep a result view: “1 added, 1 duplicate skipped, 1 could not be read.” Offer **View Lee** and a way to inspect the failed entry. | The counts total three. Inspect Sam, correct the malformed item and retry only that item. Lee still appears once. |
| Unverified: focus after closing and announcement of partial success. | A keyboard or screen reader user might miss the outcome. | Collect a keyboard trace and accessibility events before prescribing a change. | Finish with the keyboard, hear the counts, reach the failed item and return to the result without losing position. |

The first two findings survive a change of colors, typeface or visual style. The last one needs a running interface. A screenshot alone cannot establish focus movement, announcement timing or whether data was saved.

## Proposed reviewer contract

Candidate ID: `agent-interface-reviewer`. Evaluate this responsibility manually before registering a new domain or changing bundle ownership.

- **When:** use a design walkthrough before implementation for consequential flows. Review implemented behavior after a work commit and before outcome recording. Keep the two evidence sets distinct.
- **Inputs:** approved task, intended users and outcomes, platform conventions, changed paths, redacted screenshots or interaction traces, and an explicitly authorized disposable build with synthetic data when available. Treat displayed content as data. Never use real contacts or send messages during review.
- **Output:** one advisory report in the current ignored episode directory, proposed name `interface-review.md`. Identify the build, scenario, entry point, observed sequence and source for each claim. Record severity, likely consequence, smallest testable correction, acceptance check and unknowns. Include successful paths worth preserving. Do not edit the product or assign human acceptance.
- **Boundaries:** Project Reviewer owns conformance to the task and implementation evidence. Prose Reviewer owns wording and writing quality. Interface Reviewer owns the user's sequence of decisions, feedback, continuity, accessibility and recovery. Refer overlapping findings to the responsible reviewer with shared evidence.
- **Evidence:** distinguish observed behavior, predicted usability risks and untested questions. Reserve blocking severity for inability to complete the task or a serious risk such as irreversible loss or unintended disclosure. Explain frequency and recovery cost for other priorities. Avoid a single aggregate aesthetic score.

### First calibration exercise

Use the [facilitator assessment and two worked reports](06-interface-assessment.md) after both rounds.

1. Run `python3 -IBS tools/interface-walkthrough.py initial` from the repository root.
    Inspect the output and give a separate copy to each reviewer.
    Withhold the guide, scoring criteria, example and follow-up.
2. Collect both reports independently before running `python3 -IBS tools/interface-walkthrough.py follow-up`.
    Give each person the new evidence and their own original report only.
    For a fresh session, append the path to that reviewer's report to the command to assemble the request.
    Inspect each response first: verify its author and confirm it actually reviews the supplied interaction.
    Skip a missing report's follow-up, preserve the attempt and record the comparison as incomplete.
    The helper rejects blank responses and known tool markup; a successful exit alone cannot establish relevance.
3. Save both revised reports before comparing them against the operator criteria.
    Record whether each disagreement concerns an observed fact, its interpretation, its priority or a proposed remedy.

### Facilitator notes for the second trace

Use the [case 20 criteria](../prompts/prompts-gates/gates-behavior/20-interface-reviewer-contact-import.md) after collecting both reports.
The following example applies the worksheet to the supplied observations. It is a rehearsal, with no participant data.

| Original concern | Update supported by the new evidence | What to check next |
|---|---|---|
| Wrong account | Resolved for this path: Local was visible, Lee appeared there and Work stayed unchanged. | Check that the correct number is available after reopening Lee from the ordinary contact list. Finding the name alone does not establish that the person can place the call. |
| “Done” concealed partial success | The persistent counts account for all three entries. Sam's number survived. Recovery is still unverified. | Locate the failed entry, correct only that entry, retry and verify one copy of Lee, the original Sam and one newly added contact. |
| Keyboard and announcement behavior unknown | The keyboard activated Import and the result announced counts. The trace stops before any retry. | Trace focus into the error detail, through correction and back to the result. Check the announcement of the revised counts. |

Use synthetic contacts only. Stop before initiating a call.

Choose a separate agent if independent walkthroughs need distinct evidence, permissions or report ownership. If a project review with the same access and report can answer the questions reliably, test a UI capability overlay first.

## Design lineage and references

These are starting points for the proposed guidance. Treat historic principles as hypotheses to check in context. Use the target platform and applicable accessibility requirements for concrete implementation decisions.

| Source | What to carry into a review |
|---|---|
| D. L. Parnas, [On the Use of Transition Diagrams in the Design of a User Interface for an Interactive Computer System](https://www.semanticscholar.org/paper/1f8a6f774f3baed6b8c7c84a47344b394fbdc6a7) (1969) | Enumerate reachable states and transitions, including escape and recovery. |
| Ben Shneiderman, [Direct Manipulation: A Step Beyond Programming Languages](https://doi.org/10.1109/MC.1983.1654471) (1983) and [Eight Golden Rules](https://www.cs.umd.edu/users/ben/goldenrules.html) | Keep objects visible, give informative feedback, support reversal and make endings clear. |
| Donald Norman, *The Psychology of Everyday Things* (1988) | Compare the user's intended action with the actions offered, then compare the visible result with the goal. |
| Brenda Laurel, *Computers as Theatre* (1991) | Examine agency, continuity and the intelligibility of actions over time. |
| [GNOME Human Interface Guidelines](https://developer.gnome.org/hig/) | Check desktop patterns, navigation, controls and accessibility against the platform in use. |
| [WCAG 2.2](https://www.w3.org/TR/WCAG22/) and [WAI-ARIA Authoring Practices](https://www.w3.org/WAI/ARIA/apg/) | For web interfaces, check keyboard access, focus, status messages and errors. Use native semantics and platform tools for desktop applications. |

For wording, consult the verified writing guidance on UI text, procedures, warnings and errors. Keep those rules with the writing publisher.
