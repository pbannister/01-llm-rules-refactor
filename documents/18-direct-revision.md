# Case 21 · Can the reviser apply the checklist directly?

The direct pass cost 43% less than a separate critique and revision. It missed the clearest gain of the separate critique: **none of the four direct revisions proposed an executable accessibility check**. All four critique-assisted revisions did. Keep the separate critique available for consequential reviews while human assessment is pending. This exercise provides no basis for registering another agent.

## Matched comparison

On 2026-12-28 four fresh sessions each received the same case 21 source, original role (B, C, C, B), and corresponding [retained draft](16-appointment-comparison.md). The [direct assignment](../interface-dev/agents/interface-direct-revision.md) repeats the [verifier's](../interface-dev/agents/interface-verifier.md) checklist verbatim from “Check titles” through “usable ending.” It requests a replacement report. No critique, earlier revision, scoring criteria or facilitator commentary entered these calls. The [previous comparison](17-interface-verification.md) supplied draft-specific notes to a separate reviser. We reused those results unchanged.

| Approach across four drafts | Additional calls | Additional estimated USD | Including originals, USD | Reports proposing a keyboard or assistive check |
|---|---:|---:|---:|---:|
| Original | 0 | 0 | 0.009278 | 0/4 |
| Critique then revision | 8 | 0.019766 | 0.029044 | 4/4 |
| Direct revision | 4 | 0.011262 | 0.020540 | 0/4 |

Including the shared cost of drafting, direct revision saved 29%. The totals describe alternative workflows; the originals were paid for once. The reports propose product tests. No one ran the fictional application. References to silent video or speaking to the driver do not test accessible interaction.

## Paired observations for the facilitator

Line numbers refer to the direct reports. These are descriptive observations pending independent judgments.

1. **Lost response.** Direct 1:30 retained the original's useful distinction between a lost response after commit and a request that never committed. Both revision methods still assert what Morgan believed (direct 1:36). Only the assisted version tested where focus goes after the failure.
2. **An inadequate success condition.** Both revisions retained “at most one booking” in a retry check (direct 2:72). Zero passes that check even though another test requires exactly one (2:63). The direct title says the address was never delivered (2:29), despite the uncertainty acknowledged at 2:32. The assisted revision narrowed that title to the recording. Both versions overreach about the ability to verify reminder settings elsewhere in the product (direct 2:77); Details was never opened.
3. **Displayed state.** Both revisions improved the opening title by describing the Friday row without a status (direct 3:15). Direct 3:17 proposes inspecting the test calendar for unintended disclosure but equates “Send updates to” with reminder routing. Direct 3:21 places Try again on My visits; the evidence locates it only on the error screen. A refresh and a repeated write could have different effects.
4. **Protected identity.** Direct 4:18 correctly recommends keeping R17 until confirmation but retains the household-wide count as its test. A different household member's booking could satisfy the count. The assisted version checks R17 specifically, though observing only the endpoints still misses a temporary gap. Direct 4:20 asserts a change without a choice; the source establishes a displayed recipient and a tap on Continue.

The checklist explicitly named keyboard access, focus and assistive output in both workflows. The separate verifier turned that cue into draft-specific feedback in every case. This is a plausible explanation for the difference. One scenario, one response per draft per method, different execution times and a shared model alias limit the inference. These observations cannot separate the effects of extra generation, the wording of the notes and model variation. Neither method reliably eliminated unsupported claims.

## Execution and evidence

| Draft | Input tokens | Output tokens | Seconds | Estimated peak USD |
|---|---:|---:|---:|---:|
| 1 | 2,941 | 1,937 | 6.095 | 0.003207 |
| 2 | 3,389 | 2,277 | 6.470 | 0.003750 |
| 3 | 2,330 | 1,202 | 4.886 | 0.002142 |
| 4 | 2,115 | 1,273 | 4.583 | 0.002163 |
| Total | 10,775 | 6,689 | 22.034 | 0.011262 |

The [controller](../tools/interface-direct-revision.py) checked the frozen original records, used the pinned tokenizer with 512 tokens reserved for framing within 8,192 input tokens, and reserved USD 0.007373 per call. Each direct `deepseek-flash` session had thinking disabled, no tools or sampling overrides, a 4,096 output limit and a 180-second deadline. All four stopped normally with distinct provider ID hashes, no retries or detected tools, and exactly the Evidence and Findings level-two headings. Reconstructed requests, responses and ledger charges matched. [Published peak rates](https://api-docs.deepseek.com/quick_start/pricing) were USD 0.30 per million cache-miss input tokens and USD 1.20 per million output tokens, rounded up per call to a micro-dollar. Actual billing and served revision are unknown.

Private `logs/interface-direct-revision-v1/` result files concatenated in slot order have SHA-256 `cd94201fff486321c4fab323ed451f4b51bff56615d3f41bb0bdc029e078b3dc`. Each reader receives only `one/` or `two/` from `logs/case21-three-way-human-v1/`. Each contains the source, 12 verified reports in opposite randomized orders, blank sheets and `START.md`. Withhold the identity key, critiques and analysis until both readers return citations. Similar drafts may be recognizable. Compare each triplet for corrections, omissions and regressions before deciding on the workflow.
