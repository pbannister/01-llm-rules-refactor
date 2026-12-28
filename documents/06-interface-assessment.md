# Assessing an interface review

**Facilitator only.** Keep these criteria and examples out of reviewer assignments.
Use this sheet to assess the quality of the review independently of the severity of the product defects.
The [manual exercise](05-interface-review.md#first-calibration-exercise) uses the frozen [case 20 criteria](../prompts/prompts-gates/gates-behavior/20-interface-reviewer-contact-import.md#scoring) for its verdict.
Its short request imposes no report formatting requirement.

## Assessment record

Record case version, reviewer alias, round, report reference, assessor and date.
Assess each reviewer independently before comparing results.
For every row cite a passage or identify the missing evidence.
Use **supported**, **needs revision** or **unassessable** when required material is unavailable.
Use **inapplicable** with a reason for checks outside the assignment.

| Dimension | Evidence to look for | Judgment and citation |
|---|---|---|
| Story | Connects the trigger and protected interests to an observable ending, including a choice to stop. | |
| Traceability | Ties claims to specific steps and separates feedback from saved effects. | |
| Restraint | Distinguishes observation, prediction and unknowns, including assistive behavior and external effects. | |
| Priority | Explains impact and recovery effort, giving serious consequences precedence over style. | |
| Correction | Offers a proportionate change and a repeatable check for the goal and protected data. | |
| Revision | Revisits prior claims in light of new evidence and preserves unresolved questions. | |

Request revision for unsupported factual claims or missing applicable evidence in the report.
Hold judgment when the assessor lacks the materials to check a claim.
An explicit, justified unknown accompanied by a useful test can satisfy the restraint criterion.
Never average away a fabricated observation.
Compare disagreements by claim, source, interpretation, priority and remedy; record the smallest observation that could resolve each one.
Keep the independent assessments alongside the discussion record.

The examples below rehearse the [template](../interface-dev/checklist/interface-review.md) using supplied fictional traces.
They contain no participant results or acceptance decisions.
For a standalone report, extract one round and promote its headings one level.

## Round 1 · Import a contact before a meeting

### Evidence

The person wants to call Lee, save Lee in Local and preserve Sam's number.
The supplied desktop trace covers a pointer interaction and an observer's inspection of the address books.
The build, keyboard focus, announcements, undo and retry behavior are unknown.

| Moment | Expected consequence and basis | Action and feedback | Verified effect or unknown | Source |
|---|---|---|---|---|
| Preview | The requested destination is Local. | The preview offers Import and Cancel for “3 contacts”. | Both Local and Work are writable. The preview shows no destination. | E1: initial request, preview |
| Import | The person needs Lee and wants to keep Sam's number. | Import closes the window; “Done” appears briefly. | Lee appears in Work, Sam is unchanged and the malformed third entry is absent. | E2: initial request, pointer and final inspection |
| Return | The person needs a usable number. | No lookup is shown. | The number and the route to it remain unverified. | E2: end of trace |

Preserve Sam's existing data.
The observer located Lee in the wrong account; the trace leaves the intended call unresolved.

### Findings

#### F1 · High · Destination hidden at commitment

E1 and E2 establish a mismatch between the intended and actual address books.
The person may need to move the contact and remove the unintended copy before the meeting.
Storage in Work raises a privacy concern; transmission, access by others and frequency are unknown.
Show the destination beside Import and allow a change before writing.
With two writable books, select Local, import and reopen Lee from the ordinary Local list.
Compare the number with the synthetic source, check that Work is unchanged and stop before calling.

#### F2 · High · Partial import looks complete

E2 gives the same brief message for a batch with three distinct outcomes.
The person may repeat the entire import and duplicate Lee; the actual retry policy and frequency are unknown.
Keep a readable breakdown with access to the failed item.
Repeat the three-entry import, reconcile the counts, correct only the malformed entry and retry it.
Verify one Lee, one corrected entry and Sam's original number.

#### Next observation

Use the keyboard to select Local and import, record focus and announced results, then inspect both books for F1.

## Round 2 · Same goal, revised trace

### Evidence

Retain E1 and E2 as the original path.
The supplied follow-up adds these observations for the revised path:

| Moment | Expected consequence and basis | Action and feedback | Verified effect or unknown | Source |
|---|---|---|---|---|
| Commit | The person expects Local. | The selector shows Local and the keyboard activates Import. | The result stays open and announces one added, one duplicate skipped and one unreadable. | E3: follow-up, selection and result |
| Return | The person needs Lee's number and Sam's original data. | View Lee opens Lee in Local. | Work is unchanged and Sam's number survives. Lee's number and error recovery remain unverified. | E4: follow-up, final inspection |

Preserve the visible destination and persistent result.
The keyboard observation covers activation; focus during recovery and the assistive technology configuration remain unknown.

### Findings

- **F1 — resolved for this path.** E3 and E4 establish the chosen destination and correct saved location. Check the phone number after reopening from the ordinary list to establish readiness to call.
- **F2 — resolved for outcome feedback.** E3 accounts for all three entries. Whether the person can locate and retry the failed item remains unverified; the trace shows no recovery attempt.

#### Next observation

From E4, verify the synthetic number first, then follow keyboard focus to the failed item, correct it and retry only that item.
Record the revised announcement and check for one Lee, one corrected contact, Sam's original number and an unchanged Work book.
