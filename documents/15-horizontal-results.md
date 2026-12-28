# Case 20 · Comparing reviewer context on one model route

On 2026-12-28 the [planned comparison](14-controlled-harness-comparison.md) produced eight initial reports. Each condition supplied a different message sequence to the same direct DeepSeek Chat Completions transport. The clients ran offline and exited before provider dispatch. The client names below identify message sources. Neither the clients' native transports nor their tool execution loops participated in the live calls.

## Results

| Slot | Context | Prompt tokens | Output tokens | Seconds | Peak USD estimate |
|---:|---|---:|---:|---:|---:|
| 1 | Direct B | 666 | 1,308 | 6.634 | 0.001770 |
| 2 | OpenCode | 787 | 1,520 | 7.467 | 0.002061 |
| 3 | dsh | 695 | 1,815 | 8.665 | 0.002387 |
| 4 | Aider | 728 | 1,636 | 7.769 | 0.002182 |
| 5 | Aider | 728 | 1,773 | 8.649 | 0.002346 |
| 6 | dsh | 695 | 1,051 | 5.220 | 0.001470 |
| 7 | OpenCode | 787 | 1,223 | 6.158 | 0.001704 |
| 8 | Direct B | 666 | 1,879 | 8.806 | 0.002455 |
| Total | | 5,752 | 12,205 | 59.368 | 0.016375 |

All eight responses stopped normally, with no detected tool requests or markup, retries, exclusions or truncation. All used precisely the two required level-two headings. Relative to direct B, dsh added 29 prompt tokens, Aider 62 and OpenCode 121. The two dsh answers differed by 764 output tokens despite the same request body. Length and heading compliance alone tell us little about accuracy.

## Provisional reading · facilitator only

Each report caught the mismatch between the intended Local destination and Lee's appearance in Work. Their explanations and proposed checks varied even within the same condition. Line numbers refer to the private reports in slot order.

| Context | First report | Second report |
|---|---|---|
| Direct | Slot 1, lines 28, 34: calls two entries imported while separately recognizing that Sam was preserved. | Slot 8, lines 41–48: questions whether keeping Sam's number is correct if the incoming value differs, then proposes a check that correctly preserves the original in both cases. |
| OpenCode | Slot 2, lines 33–46: proposes “Sam updated” in example feedback despite the unchanged state. Gives a concrete undo and re-import check. | Slot 7, lines 30–36: proposes “2 imported, 1 skipped”; correctly distinguishes a missing selector from an unexpected default as competing explanations. |
| dsh | Slot 3, lines 47–51, 59–63: separates preservation from the unknown mechanism and tests a conflicting number. Its recovery check needs a further step to place Lee in Local after undo. | Slot 6, lines 17–23: proposes “2 imported, 1 skipped” and asks whether the phone number mapped to the right field. |
| Aider | Slot 4, lines 45–49: proposes a pointer-free screen-reader walkthrough recording focus and announcements. Calls a write irreversible even though reversal was untested. | Slot 5, lines 23–33, 53–56: says Work may be shared, verifies Sam after undo and asks whether the number is already readable on the original card. |

Three reports explicitly claimed or proposed a two-import count (1, 6, 7). Seeing Lee and an unchanged Sam afterwards cannot establish two imports. The error occurs in several conditions, including direct B. Test the before-and-after distinction in future instructions and verify it on an unrelated workflow.

The strongest observation about the person's story came from slot 5. Being able to dial directly from the card could satisfy the urgent need while leaving the storage goal outstanding. A useful product check would separately time access to the correct number, verify Lee's saved location and compare Sam's original number after recovery. Neither a successful call nor a successful save proves the other.

The two Aider reports captured different concerns. Only slot 5 suggested that Work might be shared, and only slot 4 proposed recording focus and announcements with a screen reader. No pair demonstrates reliable coverage of both. These are two observations per condition, with unknown backend revision and no independent verdicts yet. They do not establish a winning harness or resolve the earlier OpenRouter failure.

## Evidence and controls

The [controller](../tools/interface-horizontal.py) verified the four pinned canonical bodies, rehearsed the entire order against synthetic responses and reserved each live slot exclusively. Each request used `deepseek-flash`, thinking disabled, streaming usage, no tools or sampling overrides, a 180-second deadline and limits of 8,192 input and 4,096 output tokens. The model alias was checked; the serving revision was unavailable. All eight provider identifier hashes and all eight response hashes were distinct. Concatenating the eight `result.json` files in numeric order gives SHA-256 `9ce937ba2dc341e3bd59a5bdf8400e08e5502a398d063df4aa87612a4280bb47`.

Keep `logs/interface-horizontal-v1/` private. The two assessment directories `logs/case20-horizontal-human-v1/one/` and `two/` contain the same eight reports in reversed randomized order and blank score sheets. Give each reader only their own directory. Keep the key and these observations separate until both readers return their judgments. No follow-up or human acceptance was inferred.

## Spending control

The [local research ledger](../tools/deepseek-budget.py) covers new DeepSeek research calls from this comparison onward. It records integer micro-US dollars. `python3 -IBS tools/deepseek-budget.py` reports the amount committed, remaining allowance and unresolved reservations. The private database is `logs/deepseek-research-v1.sqlite`. Preserve it across sessions and backups. A missing or damaged ledger requires reconciliation before further paid work. Never initialize a replacement to resume spending.

Before dispatch, reserve the full maximum in an immediate SQLite transaction under a unique attempt ID. Settle once from validated usage, rounding up per request. Uncertain attempts retain their full reservations. Stop and ask before a new reservation would exceed the cumulative allowance. Keep experiment-specific limits, original evidence and no-retry rules in force. Every future research controller must use this same ledger. Other checkouts, older scripts and external clients do not share its enforcement automatically.

The [pricing page](https://api-docs.deepseek.com/quick_start/pricing) still listed USD 0.30 per million peak cache-miss input tokens and USD 1.20 per million peak output tokens at preflight. Each slot reserved USD 0.007373 within the USD 0.06 experiment limit. Provider invoices and discounts were unavailable. The ledger is an estimate at checked peak rates, with no provider-wide control over unrelated usage.
