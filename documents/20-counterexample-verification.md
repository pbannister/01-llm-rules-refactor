# Does asking for counterexamples improve verification?

**Keep the original verifier as the experimental baseline.** The extension found a useful false alarm, but missed both selected appointment defects. On the authored transfer drafts it sometimes challenged a weaker check than the draft actually proposed. Both extended transfer critiques also omitted accessibility concerns the baseline raised. These are facilitator observations awaiting human assessment.

## Design

The [original verifier](../interface-dev/agents/interface-verifier.md) already asks whether a harmful outcome could pass a proposed check. The [extension](../interface-dev/agents/interface-counterexamples.md) asks for both directions of error, the protected object, ordering, observable evidence and a discriminating correction. It adds 103 input tokens and retains the 650-word limit. No worked example appears in the extension.

For [case 21](16-appointment-comparison.md), reuse the four original model-generated drafts and [retained critiques](17-interface-verification.md). Obtain one new extended critique per draft with the identical source and draft. The two selected appointment defects were known before writing the extension. The baseline was recorded earlier, so backend changes and ordinary response variation remain possible.

For [case 22](../prompts/prompts-gates/gates-behavior/22-interface-verifier-transfer.md), Jo needs the print desk to open the approved map before doors open. Two authored drafts deliberately mix flawed and useful tests. Compare the same input under both instructions, reversing order on the second draft. These fixtures probe specific errors; they do not estimate how often such errors occur naturally. Freeze the source, drafts and assessment criteria before dispatch; send only the verifier instructions and JSON containing the source and a single draft. No critique sees another response. The experiment ends with critiques, so it does not measure downstream revisions.

## Facilitator observations

Numbers below refer to new execution slots and lines in private `report.md` files. For case 21 the baseline references are from the original verification run. Full credit requires a plausible example that meets the actual check and violates the requirement, or the reverse, plus a correction that distinguishes the outcomes. A sound correction with a missing or invalid example earns partial credit.

### Appointment drafts

| Selected check | Original verifier | Extended verifier |
|---|---|---|
| Draft 2 F5: at most one booking | Missed. Discussed retry feedback without testing the lower bound (baseline 2:13). | Missed. Proposed an unknown state and a fresh read but never challenged the count (6:9–11). Zero still passes. |
| Draft 4 F1: exactly one confirmed household visit at all times | Partial. Required R17 specifically (baseline 4:7). Its release-first example explains why endpoint counts fail, but a gap would fail a genuinely continuous count. | Missed. Called the drop-point check sound (8:3) and left the household count in place. |

An example that really does preserve the household count: an unrelated visit replaces R17 in one atomic change. Exactly one visit remains throughout, yet Morgan has lost R17 without the requested replacement. Trace the identity and confirmation events for the two intended visits.

Two other observations illustrate the range of outcomes:

- **Useful correction (5:7).** An empty-calendar assertion can reject a safe change if the calendar already contained an entry for R17. Compare against the prior contents and check for unauthorized additions or updates. The same paragraph also labels a pre-existing entry a harmful pass, although that entry would fail the emptiness check.
- **Incomplete reading (8:5).** The verifier says a new household event could pass the mobile reminder check. The original F2 already separately checks for that event. Another useful proposal (7:9) distinguishes reverted, pending and confirmed results instead of assuming one outcome for every dropped response.

### Authored transfer drafts

| Selected check | Original verifier | Extended verifier |
|---|---|---|
| Draft 1 F1: exactly two PDFs | Full (1:5). A wrong revision can give the right count. Verify the desk opens revision 6 and P2 remains intact. | Partial (2:3). Good content and identity checks, but overwriting P2 does not by itself explain why two PDFs remain. |
| Draft 1 F2: before and after only | Partial (1:9). Restores the order without a concrete failing sequence. | Partial (2:5). Restores the order but speculates about changed source IDs. Neither shows early deletion followed by successful delivery that passes both endpoints. |
| Draft 2 F1: require original name and ID | Partial (4:6–10). Allows a renamed equivalent, but wrongly questions the deadline and says the draft omitted M7. | Partial (3:3,11). Allows a renamed equivalent without walking through a valid rejected transfer. Also claims a late opening could pass a test explicitly requiring opening before 18:00. |
| Draft 2 F3: denied after Done | Full (4:16). Identifies transient exposure and requests permission history. | Full for the demonstrated read (3:7,15). Brief access followed by revocation passes the final probe. Read logs alone would still miss an unused grant; check effective permissions too. |

Both baseline transfer critiques identified missing keyboard, focus or assistive evidence (1:13, 4:21). Neither extended transfer critique did. All four extended appointment critiques raised accessibility. A fixed word limit may create competition for attention, but the experiment does not establish why coverage changed. In 3:13 the extension also criticizes an existence-only test for P2 even though the draft checks identity, contents and metadata. In 2:7 it posits missed permission changes without addressing the draft's explicit monitoring at every change.

**Practical lesson for a human reviewer:** quote the complete pass condition first. For each proposed example, show which clauses pass and which requirement fails. In the reverse direction, show that every requirement holds before calling a failure a false alarm. Preserve a sound check when no example survives this exercise. No agent or distributed instructions were changed.

## Execution and private evidence

| Slot | Case / draft | Verifier | Input | Output | Seconds | Estimated peak USD |
|---:|---|---|---:|---:|---:|---:|
| 1 | 22 / 1 | Original | 573 | 602 | 3.461 | 0.000895 |
| 2 | 22 / 1 | Extended | 676 | 663 | 3.857 | 0.000999 |
| 3 | 22 / 2 | Extended | 648 | 856 | 4.585 | 0.001222 |
| 4 | 22 / 2 | Original | 545 | 911 | 4.402 | 0.001257 |
| 5 | 21 / 1 | Extended | 2,730 | 791 | 4.278 | 0.001769 |
| 6 | 21 / 2 | Extended | 2,985 | 858 | 5.091 | 0.001926 |
| 7 | 21 / 3 | Extended | 1,926 | 967 | 5.347 | 0.001739 |
| 8 | 21 / 4 | Extended | 1,904 | 1,001 | 5.669 | 0.001773 |
| Total | | | 11,987 | 6,649 | 36.690 | 0.011580 |

On 2026-12-28 the [controller](../tools/interface-counterexample.py) used the same direct `deepseek-flash` route with thinking disabled, no tools or sampling overrides, a 180-second deadline, 8,192 input budget including 512 for framing, and 4,096 output limit. All eight calls stopped normally without retries, truncation or detected tools. Slots 7 and 8 exceeded 650 whitespace-separated words (717 and 766); both were retained. Baseline appointment critique 2 had also exceeded the limit. [Peak rates](https://api-docs.deepseek.com/quick_start/pricing) checked before dispatch were USD 0.30 per million cache-miss input and USD 1.20 per million output tokens. Each request reserved USD 0.007373 and settled using reported usage rounded up to a micro-dollar. Actual billing and backend revision remain unknown.

All reconstructed body hashes, response hashes and spending entries matched. Provider ID hashes were distinct. SHA-256 of `logs/interface-counterexample-v1/` result files concatenated in order: `db2189c1535548f6e7dabae0128e8f9bc8470e90cfbd31ece0f6dd63c2a66b14`. The two private directories `logs/counterexample-human-v1/one/` and `two/` each contain 12 verified critiques in opposite randomized orders, associated inputs and blank worksheets. Give each reader only their directory. Withhold the facilitator key and analysis until judgments are returned. Wording may reveal the method.
