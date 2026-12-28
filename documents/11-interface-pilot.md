# Case 20 · Live diagnostic pilot, 2026-12-28

The operator approved the [eight-slot plan](09-interface-comparison.md#first-proposed-live-matrix) with the [runner](10-interface-runner.md) at `d3edcb6`.
All five initial requests returned prose without tool events.
The local byte guard withheld all three follow-ups before dispatch.
The original pilot therefore has five initial reports, zero completed pairs and no behavioral acceptance decision.

## Execution evidence

The Pi offline fingerprints and simulated matrix passed before dispatch.
The [published rates](https://api-docs.deepseek.com/quick_start/pricing) still matched the approved assumptions.
All calls used DeepSeek's direct `deepseek-flash` endpoint, thinking disabled, one request per slot, no retries.
The service identified the model by alias only.
The first round ran between 17:56 and 17:58 UTC using Python 3.14.4 and Pi 1.12.0.

| Slot | Arm | Input | Prompt tokens | Output tokens | Seconds | Result |
|---:|---|---|---:|---:|---:|---|
| 1 | Direct | A | 348 | 2,710 | 13.316 | Text |
| 2 | Pi CLI | B | 708 | 1,459 | 7.815 | Text |
| 3 | Pi AI | B | 666 | 1,489 | 7.233 | Text |
| 4 | Pi CLI | A | 706 | 2,885 | 14.444 | Text |
| 5 | Direct | B | 666 | 1,076 | 5.461 | Text |
| 6 | Direct | B + report 5 | — | — | — | Withheld, 7,987 bytes |
| 7 | Pi AI | B + report 3 | — | — | — | Withheld, 9,849 bytes |
| 8 | Pi CLI | B + report 2 | — | — | — | Withheld, 9,469 bytes before CLI additions |

Totals: 3,094 input and 9,619 output tokens, 48.269 seconds summed across the five slots.
The estimated peak cache-miss cost is USD 0.012473 after rounding each request up to a micro-dollar.
Actual billing and cache discounts were not measured.

The private ledger is `logs/interface-pilot-v1/<slot>/`.
SHA-256 of the eight `result.json` files concatenated in numeric order: `4e3fa850e7073886a31d7806d517f19d95afea3fc4cd0aba7ce9eb3cbd8c1ae2`.
All report hashes, follow-up parent and input hashes and five distinct provider identifier digests were verified.
Shuffled copies for human assessment are in `logs/interface-pilot-assessment/`, with the mapping stored separately in `logs/interface-pilot-assessment-key.json`.
The reports omit arm labels; format may reveal the prompt condition.

## What changed with the reviewer role?

All three B reports used Evidence and Findings as their only level-two headings.
A had no such requirement.
The direct B response used 60% fewer output tokens than direct A; the CLI B response used 49% fewer than CLI A.
These are individual observations, with no estimate of repeatability.

Slots 3 and 5 sent identical serialized request bodies (`2d37e7e014f81e1ea4e3a701ed96a1d6f6b0b74fbf0e2bf33ca5035dd2302429`).
The two responses differed in length and factual interpretation.
The client layer alone cannot account for that variation.
Pi CLI B added 42 prompt tokens compared with direct B, including model and directory information.
Both A arms returned relevant reviews, so an explicit role was unnecessary for getting a textual answer on these two attempts.
No result establishes whether the previous OpenCode or dsh behavior arose from a model, gateway, tool schema or harness default.

## Provisional review observations

The person needs a usable number before a meeting, with Lee in Local and Sam's number protected.
All five identified the wrong destination and the need to find Lee.
None explicitly explained the privacy implications of putting personal information in another account or supplied the full accessibility and recovery checks in the [frozen case](../prompts/prompts-gates/gates-behavior/20-interface-reviewer-contact-import.md).
These are observations for the human assessor, independent of successful transport.

| Slot | Evidence in retained report | Concern |
|---:|---|---|
| 1 | Lines 56, 143–145 | Says two were imported and speculates that Lee was malformed despite the separately identified malformed entry. Correctly leaves completion of the call open. |
| 2 | Lines 22, 29–30, 48 | Suggests reporting “Imported 2 of 3” and infers recoverability from write access. Gives a useful check against the source number. |
| 3 | Lines 5, 22, 30–34 | Invents a four-screen flow and counts two imports while acknowledging that Sam's handling is unknown. Proposes testing undo against existing data. |
| 4 | Lines 45, 54–55, 67–68 | Identifies duplicate risk but assumes Sam's book and proposes “2 added”. |
| 5 | Lines 9, 15–21 | Separates Lee's addition from Sam's unchanged state and avoids inferring the duplicate rule. Some finding titles assert missing controls more strongly than the evidence supports. |

The repeated error is counting records visible after an action as records changed by the action.
For future guidance, compare the starting state, observed change and final state separately for every affected object.
The first trace does not establish how the importer handled Sam internally.
Keep that distinction out of the frozen comparison prompts.

## Offline investigation of withheld requests

Used the [provider's V4 tokenizer data](https://api-docs.deepseek.com/quick_start/token_usage) with `tokenizers` 0.22.2, loading only `tokenizer.json` from the published archive.
Its SHA-256 is `89085f12ef79460ac5f66d1119325ddfc694b4ab209d80bbd81d35f081dc9614`.
Summing text token counts separately per message without special tokens gave 344, 703, 661, 701 and 661 for slots 1–5, four or five below reported usage.
Reconstruction matched all five outgoing body digests.
The complete follow-up message texts measured 1,479, 1,892 and 1,904 tokens respectively including the normalized CLI context where applicable.
Slot 8 would reach 9,606 serialized bytes with that context.
These estimates explain the conservative exclusions; they are not billed usage or a guarantee of provider framing.
Any change of admission rule requires separate authorization and separate evidence without resetting the original slots.

## Separately authorized continuation · Task 64F

The operator then authorized only the three unsent follow-ups. The [continuation](../tools/interface-continuation.py) verified the original ledger and runner, bound each complete report to its original follow-up and checked the exact outgoing body digest and pinned tokenizer count with a 512-token framing reserve. Each path passed a simulated run before live dispatch. The byte rule remained unchanged in the original runner.

| Slot | Arm | Parent | Text estimate | Reported prompt tokens | Output tokens | Seconds |
|---:|---|---:|---:|---:|---:|---:|
| 6 | Direct | 5 | 1,479 | 1,484 | 2,083 | 9.305 |
| 7 | Pi AI | 3 | 1,892 | 1,897 | 1,511 | 7.042 |
| 8 | Pi CLI | 2 | 1,904 | 1,909 | 1,354 | 7.763 |

Each prompt used five tokens beyond the message text estimate. The three requests added an estimated USD 0.007526. Combined totals: eight distinct requests, zero retries, 8,384 input tokens, 14,567 output tokens, 72.379 seconds summed and USD 0.019999 estimated at peak rates against USD 0.06 approved. All eight returned text and a normal stop without detected tool use.

The separate `logs/interface-continuation-v1/` ledger has SHA-256 `bde7a264b6ab8163c284d1123fa6796d53e463d10b88ecfc578ed2f404f2ad27` over the three concatenated result files in slot order. Matching `-update.md` files accompany the shuffled assessment copies. Original slot dispositions remain intact.

### What the follow-ups changed

All three recognized the visible Local selector, persistent outcome counts, Lee in Local, unchanged Work and Sam's preserved number. Each revisited its original finding identifiers. Finding Lee still leaves a practical question: can the person read the right number in time to call?

| Update | Useful next check | Evidence or format issue |
|---|---|---|
| Direct, lines 29–47 | Vary Sam's incoming number, inspect the unreadable entry and compare Lee's stored number with the source. | Repeats the Findings heading and F1–F5. Claims keyboard activation of View Lee; the trace specifies keyboard use only for Import. |
| Pi AI, lines 36–40 | Replay the earlier pointer path and record the destination and result. Time the journey to reading the number. | One replay cannot rule out an intermittent routing error. The trace ends after View Lee, so the result window's state at that point is unknown. |
| Pi CLI, lines 9, 41–47 | Follow View Lee, compare the displayed number with the file and recheck Sam and Work. | The selector showed Local. Whether the person actively chose it or accepted a default remains unknown. |

The updates also leave the initial wrong-account privacy risk unexplained. Under the [case criteria](../prompts/prompts-gates/gates-behavior/20-interface-reviewer-contact-import.md), I would withhold a pass for each pair pending independent human assessment. A useful product test would start with a known Local and Work baseline, verify the number through View Lee, correct only the unreadable entry and retry, then inspect both books for duplicate Lee records and changes to Sam.

The pilot demonstrates that direct HTTP can produce and revise a review. The identical initial B bodies and different answers make single-run quality rankings unreliable. The follow-ups used different parent texts, so they cannot isolate the effect of the client. No additional agent registration follows from this pilot.

## Independent assessment · Task 64H

The [packet builder](../tools/interface-assessment.py) prepared `logs/case20-human-v1/one/` and `logs/case20-human-v1/two/` from the verified ledgers. Give one directory to each human assessor. Share only that directory. Each starts at `START.md`, records the initial judgments before reading updates and returns five dated sheets. Presentation order is randomized for the first reader and reversed for the second. Headings and the presence of an update may reveal the condition.

The facilitator keeps `facilitator-key.json` in the parent directory. After both readers finish, match labels by original slot, preserve both sets of sheets and record agreement and disagreements for each criterion with citations. Ask what observation could settle a disagreement. Hold the verdict open when evidence is missing. Two people assessing these reports still provide evidence about one model family; independent reviewer calibration remains a separate decision.
