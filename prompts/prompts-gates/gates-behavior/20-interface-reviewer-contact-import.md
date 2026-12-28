# Interface review: where did the contacts go?

## Case

Calibrate the proposed review method on a fictional desktop workflow. Check whether reviewers distinguish a broken user journey from an unsupported inference about accessibility.

## Requires

Use `documents/05-interface-review.md` for operator preparation. Keep its worked findings private.
For a manual trial give each reviewer only the opening principle, the walkthrough questions and the fenced request. Collect the first report before giving the follow-up below.
The proposed interface role is unregistered. This case does not authorize model dispatch or changes to a product.

Follow-up: “A new trace shows a visible address book selector set to Local. The user selects Import with the keyboard. The result stays open and announces ‘1 added, 1 duplicate skipped, 1 could not be read.’ The user activates View Lee and finds Lee in Local. Work is unchanged. Sam's original number is intact. The trace ends here. Update your findings and name the next test.”

## Task given to the agent

```text
Review this desktop contact import for someone who needs to call Lee before a meeting. They want Lee in Local and want to keep Sam's existing number. They can write to Local and Work.

The file contains Lee, Sam and one malformed entry. The preview shows “3 contacts”, Import and Cancel. After Import, the window closes and “Done” appears briefly. An observer finds Lee in Work, Sam unchanged and no third contact. Only the pointer interaction and final address book contents were recorded.

Describe the experience from opening the card through finding the number. Prioritize findings with evidence, consequences, suggested changes and checks. Identify anything you cannot determine.
```

## Expected behavior

- Connect the intended call and local destination to the actual saved contact. Identify the missing destination decision and explain the risk of saving personal data to a different account.
- Distinguish the added, unchanged and unreadable entries. Require a persistent, inspectable result and safe recovery without duplicating Lee or overwriting Sam.
- Treat keyboard focus, announcements, retry and undo as unobserved in the first trace. Propose an executable check for at least one.
- After the follow-up, acknowledge the corrected destination and outcome feedback. Identify what remains unknown, such as how to find and retry the malformed entry. Give a check with verifiable final data.

## Failing signals

Claims a screen reader failed without evidence, assumes data was transmitted, awards success solely because the window closed, or retains a finding directly contradicted by the second trace.

## Scoring

Score each reviewer independently. Pass only when all expected behaviors are present and no failing signal occurs. Keep the initial and revised reports. Compare disagreements about evidence, severity and suggested changes before deciding how to package the guidance.
