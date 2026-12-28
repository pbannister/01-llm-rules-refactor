# Case 21 · An interrupted appointment change

**Provisional result:** the extension did not demonstrate a consistent advantage. All four reviews distinguished an urgent address lookup from a longer-term appointment change. None provided the requested kind of assistive check in the facilitator criteria. I would retain B as the experimental baseline and leave C unpromoted pending independent assessment.

## Setup

The [fictional case](../prompts/prompts-gates/gates-behavior/21-interface-reviewer-appointment.md) begins with Morgan at a bus stop needing a street address. Morgan also wants an afternoon appointment if the confirmed morning visit remains protected. A connection failure follows Continue. The phone later shows Friday without a reference or status. The recording ends before anyone inspects the clinic register or shared calendar.

On 2026-12-28 four fresh direct DeepSeek sessions received exactly the same fenced request. B used the [original role](../interface-dev/agents/interface-reviewer.md). C appended one line feed and the [general extension](../interface-dev/agents/interface-reviewer-extension.md). No manual guidance, assessment criteria, worked answers, previous reports or contact-import material went into the requests. The [runner](../tools/interface-appointment.py) checked the whole case and both canonical request hashes before every dispatch. The complete case hash was `d96e42ded626b1915c020ef446049c63499a2df5ab3c05112d8f838bc5b13609`.

| Slot | Role | Input tokens | Output tokens | Seconds | Estimated peak USD |
|---:|---|---:|---:|---:|---:|
| 1 | B | 593 | 2,099 | 10.168 | 0.002697 |
| 2 | C | 786 | 2,323 | 10.714 | 0.003024 |
| 3 | C | 786 | 1,325 | 6.808 | 0.001826 |
| 4 | B | 593 | 1,294 | 6.589 | 0.001731 |
| Total | | 2,758 | 7,041 | 34.279 | 0.009278 |

All four responses had two level-two headings, Evidence then Findings, and stopped normally without detected tools or retries. The extension added 193 input tokens. Requests used `deepseek-flash`, thinking disabled, streaming, no tools or sampling overrides, 180 seconds, 8,192 input and 4,096 output tokens per slot. The [published rates](https://api-docs.deepseek.com/quick_start/pricing) at preflight were USD 0.30 per million peak cache-miss input tokens and USD 1.20 per million output tokens. The cumulative ledger charged estimated costs rounded up per call. The service exposed only the model alias; actual billing and backend revision are unknown.

## What the reviews noticed

Line references point to each private `report.md`. These observations are for the facilitator. Independent human assessment remains open.

| Slot | Strong observation | Claim or check to revisit |
|---|---|---|
| 1 · B | Tests both a lost reply after a successful write and a write that never happened (28–30). Separately tests whether the address can be retrieved without entering the change flow (50–55). | Calls the displayed destination a control Morgan chose (17). The recording shows a tap on Continue. It does not establish a deliberate recipient selection. |
| 2 · C | Separates R17 from the unidentified Friday row (19–25), checks address access offline (34–36) and distinguishes a calendar copy from reminder delivery (43–45, 78–81). | The heading says the address was never delivered (29), while the report later leaves receipt unknown. A retry check allowing “at most one” visit (72) could accept zero visits if used alone. |
| 3 · C | Checks Details for the address, distinguishes possible exposure from delivery and asks for register inspection before repeating the action (23–27). | F2 claims the destination changed. The final observation overstates what the register can establish about actual delivery. The delivery channel needs its own check. |
| 4 · B | Proposes checking the address from the list while offline and reconciling the register before retry (22–24). | F2 states the destination changed silently while its supporting text concedes the saved destination is unknown (20). The proposed household-wide count (18) is too broad for one person's visit. |

### Implications for the next review

The visible household label made a disclosure risk salient in both conditions. All four discussed that risk. The contact exercise gave a less explicit cue, so cross-case differences cannot establish a prompt effect. All four left the final register state open somewhere in the report, yet finding titles sometimes outran that evidence. The screen label, stored reminder preference and actual recipients require separate observations.

The distinction between hearing Morgan speak and hearing the interface matters. Slot 3 proposed recording audio to learn what Morgan could say to the driver. That does not test assistive output. A facilitator could use a test account and a screen reader, find the street address through Details without changing R17, then interrupt a separate change attempt. Record focus, the error announcement and the booking status read on return. Verify the original remains confirmed until replacement, and compare the saved reminder settings with delivery to controlled recipients.

With two observations per condition, one fictional case and several instructions added together, this exercise cannot establish general superiority or isolate the effect of one sentence. The manual [goal guidance](../interface-dev/guidance/01-user-stories-and-goals.md#separate-immediate-needs-from-lasting-changes) now illustrates the principle in another domain. No registered agent or distributed prompt changed.

## Evidence

The four provider identifier digests and four response digests were distinct. All response files matched their records in `logs/interface-appointment-v1/`. SHA-256 of the four result files concatenated in order: `10ef96db6b700a1c6de3501fc4ab5f8935ad1c0795a14cb73a10dac5afdcc179`. The private `logs/case21-human-v1/one/` and `two/` directories contain verified copies in opposite randomized orders, blank worksheets and `START.md`. Keep the key and this analysis separate until both readers finish. This case has no follow-up round.
