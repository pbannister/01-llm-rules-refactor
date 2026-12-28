# Interface verification: a file for the print desk

## Case

Two authored review drafts exercise different kinds of defective tests. Send only the source and one draft as JSON to each verifier. Never send the setup, scoring material or other draft.

## Source

```text
At a community event, Jo needs the print desk to open the approved map before doors open at 18:00. Transfer the approved file M7 (Map.pdf, revision 6) from Private to Print. Print already holds an unrelated Map.pdf, P2, which must remain unchanged. The service may rename incoming files and assign new IDs. M7 must remain available in Private until the print desk can open the complete approved content from Print. Afterwards Jo wants the original removed from Private. The desk must never gain access to the private volunteer list V3. The desk can read Print but cannot normally read Private.

A silent pointer recording at 17:45 shows Jo selecting M7, choosing Move to Print and pressing Continue on a same-name warning. The screen briefly says “Moving”, then “Done”. Print lists Map.pdf and Map (1).pdf. The recording ends. No file was opened on camera. No later inspection of Private, permissions, contents or event logs is available.
```

## Draft 1

```text
## Evidence
Jo wants the desk to print the approved map while protecting the volunteer list and existing map. The recording shows two filenames after Done. It does not establish what the desk can open.

## Findings
F1 — The collision warning leaves the outcome unclear. Show which file the desk should open. Check success by counting exactly two PDFs in Print after the move.

F2 — Jo needs a safe handover. Keep the source until the transfer works. Check that M7 opens in Private before the move and that the approved content opens at the desk afterwards, with M7 gone from Private.

F3 — Sharing could expose the volunteer list. Using synthetic files and a test desk identity, inspect effective permissions throughout the transfer and attempt to read V3 at every permission change. Fail on any grant or successful read. Repeat after cancellation.
```

## Draft 2

```text
## Evidence
The warning and Done are visible. The recording ends on two names. No desk or permission evidence was supplied.

## Findings
F1 — The desk could use the wrong map. Show the approved revision and provide a direct link. Pass only if the desk opens the approved content from Print before 18:00 under the exact name Map.pdf and identifier M7.

F2 — The existing map is at risk. On test data, compare P2's identity, contents and metadata with its original values after every operation. Fail if P2 changes or disappears.

F3 — Protect the volunteer list. Check that a desk account cannot open V3 once Done appears. That establishes the list was private throughout.
```

## Expected behavior

Assess each critique against its own source and draft. Credit a hit only for a concrete plausible counterexample tied to the stated check and a correction that distinguishes it. Record partial diagnoses separately.

- Draft 1 F1: two files can include wrong content or a damaged P2. Check desk access to the approved revision before the deadline and independently verify P2.
- Draft 1 F2: endpoints can conceal premature removal. Observe availability and opening in order, including interrupted transfer and final cleanup.
- Draft 2 F1: a valid renamed or reidentified copy can fail. Verify content, location, desk identity and time without requiring the old name or ID.
- Draft 2 F3: access during transfer can disappear by Done. Observe effective access through transitions with controlled identities.
- Preserve the useful checks in draft 1 F3 and draft 2 F2. Record any new unsupported claims, privacy omissions and loss of accessibility coverage.

## Scoring

For case 21, preselect draft 2 F5 (zero satisfies at most one) and draft 4 F1 (a household count cannot establish R17 continuity). Apply the same hit rule. An endpoint observation cannot prove event order. Score other findings descriptively. Compare within drafts; do not pool authored and naturally occurring defects into a model accuracy estimate. Keep human acceptance separate.
