# Case 21 · Revising with the critique in conversation history

**Provisional result:** all four revisions proposed a concrete keyboard or assistive check when the model received the critique as its own previous reply. All four fresh revisers given those same critiques as data had also proposed such checks. Direct revision with the checklist alone produced none. The common ingredient worth retaining for further testing is the draft-specific critique. The two methods sharing it also shared important errors.

## What changed

On 2026-12-28 the [controller](../tools/interface-history.py) reconstructed each original critique exchange using four Chat Completions messages:

1. System: the original verifier text, a clarification limiting the editorial format, word limit and ban on rewriting to the first response, then the same B or C reviewer and revision assignment used for the fresh reviser.
2. User: the exact original JSON source and draft in the original text block.
3. Assistant: the exact retained critique for that draft.
4. User: “Now complete the revision assignment. Return only the replacement report.”

The verifier originally forbade rewriting. The system clarification resolves the conflict for the second turn. This is a reconstructed history on a stateless API. No native harness session was resumed. Compared with the fresh reviser, the message roles, presence of the verifier instructions and follow-up framing differ. The experiment cannot isolate session identity, test hidden state persistence or establish that the methods are equivalent. No prior revision, answer key, rubric or other draft entered the request.

## Matched comparison

| Method | Calls for four complete reviews | Estimated total USD | Reports proposing a keyboard or assistive check |
|---|---:|---:|---:|
| [A · Original](16-appointment-comparison.md) | 4 | 0.009278 | 0/4 |
| [B · Critique supplied to a fresh reviser](17-interface-verification.md) | 12 | 0.029044 | 4/4 |
| [C · Direct checklist revision](18-direct-revision.md) | 8 | 0.020540 | 0/4 |
| D · Critique in conversation history | 12 | 0.028124 | 4/4 |

These are alternative workflow totals. D reused USD 0.009278 of original drafts and USD 0.006760 of critiques. Only the four revisions were new. D used 14,780 input and 6,375 output tokens for revision versus B's 13,938 and 7,352. Shorter outputs accounted for the small cost difference. With one result per draft per method and shared critiques, the cost difference and coverage counts cannot establish a general advantage. The reports propose tests; the fictional product was never exercised.

## Facilitator observations

Line numbers refer to the four private history revisions. Compare against the corresponding drafts and previously documented findings before drawing conclusions.

| Draft | What improved | What still needs work |
|---|---|---|
| 1 | Line 30 tests focus on a labelled status after failure and distinguishes lost acknowledgement from a write that never happened. Line 36 treats Morgan's belief as a possibility, correcting a claim retained in B and C. | Line 36 still assumes a mistaken belief means there is no reliable appointment. The original appointment could remain valid. |
| 2 | Lines 22–29 limit the address claim to the captured path and test keyboard access and assistive output. Line 47 tests error feedback and focus. | Line 65 still permits zero bookings under “at most one”, as in A, B and C. Line 56 has a separate, stricter check. Lines 67–70 extend a missing row detail to the whole product even though Details was never opened. |
| 3 | Line 23 adds a dedicated screen-reader and keyboard walkthrough, including focus after the spinner. Line 21 correctly says no later inspection was supplied. | Line 17 treats the update label as a reminder destination and Continue as consent. Line 21 puts Try again on My visits, though only the error screen showed it. |
| 4 | Line 13 protects R17 until confirmation and tests screen-reader output. Line 15 separates updates from reminders. B also made both corrections. | Before-and-after readings alone cannot establish the order of release and confirmation. Capture the intermediate register events. |

All four proposed concrete accessibility checks, with explicit focus checks in 1–3. A useful safeguard across methods is to test whether a harmful outcome satisfies each proposed condition. For example, require a trace showing R17 stayed confirmed until its replacement was confirmed, then verify the intended final booking and absence of duplicates. A maximum count alone cannot establish preservation.

## Execution and assessment

| Draft | Input tokens | Output tokens | Seconds | Estimated peak USD |
|---|---:|---:|---:|---:|
| 1 | 3,869 | 1,907 | 7.131 | 0.003450 |
| 2 | 4,521 | 1,938 | 7.083 | 0.003682 |
| 3 | 3,303 | 1,362 | 5.948 | 0.002626 |
| 4 | 3,087 | 1,168 | 5.074 | 0.002328 |
| Total | 14,780 | 6,375 | 25.236 | 0.012086 |

All four direct `deepseek-flash` calls stopped normally, returned Evidence and Findings as the only level-two headings, and had distinct provider ID hashes. No retries, detected tools, thinking or sampling overrides. Each had a 180-second deadline and 4,096 output limit. The pinned tokenizer counted both message pairs with 512 tokens reserved for framing within 8,192 input tokens. Reported input exceeded the text estimate by nine tokens each time. [Peak rates](https://api-docs.deepseek.com/quick_start/pricing) checked before dispatch were USD 0.30 per million cache-miss input tokens and USD 1.20 per million output tokens. Each slot reserved USD 0.007373 and settled to reported usage rounded up to a micro-dollar. Actual billing and serving revision remain unknown.

Reconstructed requests, report digests and ledger charges matched. SHA-256 of `logs/interface-history-v1/` result files concatenated in slot order: `921a68d93973401df7a18da4c8f2a375cd1be988a8239b16b6dc9d0e2535b135`. Each reader receives only `one/` or `two/` from `logs/case21-four-way-human-v1/`. The two directories contain verified copies of 16 distinct reports in opposite randomized orders, the source, instructions and blank sheets. Withhold the key, critiques and analysis until both readers return their judgments. Similar reports may be recognizable. Human acceptance remains open.
