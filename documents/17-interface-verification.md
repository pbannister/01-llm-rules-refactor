# Case 21 · Does a separate critique improve a review?

**Provisional finding:** the clearest gain was a concrete accessibility check in all four revisions, up from none of the [original reports](16-appointment-comparison.md). Two revisions tested focus in their proposed checks, three included screen-reader checks and one covered both. Editorial review also introduced an unsupported product-wide claim. Keep the workflow experimental pending independent assessment.

## Method

On 2026-12-28 each retained draft went to a fresh session with the original source and the [verification instructions](../interface-dev/agents/interface-verifier.md). After all four critiques were frozen and inspected, four more fresh sessions each received the original B or C role, a [revision assignment](../interface-dev/agents/interface-revision.md), the source, one draft and only its own critique. No session received the rubric, facilitator analysis, other drafts or other critiques. The original sessions and case remained unchanged.

The [controller](../tools/interface-verification.py) verified the original ledger and report digests, bound each revision to a reviewed critique digest, and used the [pinned V4 tokenizer](11-interface-pilot.md#offline-investigation-of-withheld-requests) with 512 tokens reserved for framing. Provider input usage was five tokens above the text estimate each time. Each slot had an 8,192 input target, 4,096 output limit, 180-second deadline, no tools, no sampling override and thinking disabled. All eight direct `deepseek-flash` responses ended normally without detected tool use or retries. All four revisions used exactly the two required headings. Critique 2 exceeded the requested 650 words (706 whitespace-separated words); it was retained intact.

| Draft | Role | Critique slot | Input / output tokens | Revision slot | Input / output tokens | Combined peak USD |
|---|---|---:|---:|---:|---:|---:|
| 1 | B | 1 | 2,627 / 764 | 5 | 3,650 / 2,223 | 0.005468 |
| 2 | C | 2 | 2,882 / 968 | 6 | 4,317 / 2,296 | 0.006078 |
| 3 | C | 3 | 1,823 / 809 | 7 | 3,096 / 1,290 | 0.003995 |
| 4 | B | 4 | 1,801 / 808 | 8 | 2,875 / 1,543 | 0.004225 |

Total: 23,071 input tokens, 10,701 output tokens, 54.241 seconds summed, estimated USD 0.019766 for the additional passes. The four original reviews cost an estimated USD 0.009278. Together the three stages cost an estimated USD 0.029044. The [rates](https://api-docs.deepseek.com/quick_start/pricing) checked at preflight were USD 0.30 per million peak cache-miss input tokens and USD 1.20 per million output tokens. Estimates round up per call. The provider did not expose the served revision or actual charges.

## Paired observations · facilitator only

Line numbers refer to private reports. D identifies an original draft, N its notes and R a revised report by execution slot.

| Pair | Improvement | Residual problem or regression |
|---|---|---|
| D1 → N1 → R5 | N1:11 prompted a check that focus reaches a labelled status after a lost reply. R5:29–30 retains both failure timings. | R5:37 still asserts what Morgan believes. R5:30 attributes unknown focus to silence, although visual focus and audible announcements are distinct channels. The notes also question household read access even though the source grants it; the precise displayed fields remain unknown. |
| D2 → N2 → R6 | R6:29–36 narrows the address claim to the captured path and tests Details by keyboard and screen reader. R6:54 adds an error announcement and recovery focus check. | D2:74 scoped a finding to the visible row. R6:74 claims the product cannot show the reminder destination, even though R6:78 acknowledges that Details was never opened. R6:54,72 still allow zero bookings under “at most one” in individual checks. R6:63 separately requires exactly one. |
| D3 → N3 → R7 | R7:15,19 replace conclusions about a settled appointment and an unmet need with observations about the screens. Both add screen-reader checks. | R7:17 still claims that the reminder destination switched. Only an update label was observed. R7:21 says no inspection happened; the source establishes only that later evidence is unavailable. |
| D4 → N4 → R8 | N4:7,11 lead to a check protecting the identity of R17 through replacement and a clearer distinction between an update recipient and a reminder preference (R8:19–21). R8:27 adds keyboard and screen-reader checks. | Checking only before and after can miss a temporary gap. R8:19 still needs evidence at the release and confirmation boundaries. Its claim that repeated writes can be verified regardless of register access needs an independent way to count actual writes. |

### What to retain

Ask of every proposed check: **Could the person still suffer the harm if this check passed?** A count of at most one booking accepts zero. Even one confirmed visit at both endpoints cannot establish that R17 survived until replacement. In a synthetic test, observe the order in which the replacement becomes confirmed and the original is released. Interrupt before commit and after commit but before acknowledgement. Reconcile the register before retry, then check protected values and actual delivery separately.

All four critiques explicitly raised accessibility, a topic named in the verifier instructions. The revisions demonstrate responsiveness to that cue. This design cannot separate the effect of naming the topic from that of adding a critique or simply generating another draft. The sessions used the same model alias. A fresh context provides no independent human judgment. A future comparison could give the same checklist directly to a reviser without a critique and compare matched outcomes and cost.

## Evidence and assessment

`logs/interface-verification-v1/` retains four critiques followed by four revisions. All eight input bodies were reconstructed from their verified parents. All eight response digests and spending entries matched, and all provider ID hashes were distinct. SHA-256 of the result files concatenated in numeric order: `fd1cf48b2ac80eff98aaf3bb458f633bacdd7efdbaa6c938a1a5f25ea9f8aa88`.

`logs/case21-verification-human-v1/one/` and `two/` each contain four originals and four revisions in opposite randomized orders, with the common source, blank sheets and `START.md`. Give each human reader one directory. The notes and identity key are excluded. Related reports may still be recognizable. Collect both independent sets of citations before revealing pairs and reconciling corrected, unchanged, lost and newly introduced claims. No acceptance decision has been made.
