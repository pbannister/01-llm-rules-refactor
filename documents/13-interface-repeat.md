# Direct review repeatability · case 20 · 2026-12-28

The operator approved the [four-request control](12-local-harness-comparison.md) with a separate USD 0.03 budget. A is the frozen user packet. B prepends the original evidence-only reviewer system message. The later manual worksheet changes were excluded. The [runner](../tools/interface-repeat.py) verified the pilot code, ledger, case and outgoing body fingerprints. All four offline rehearsals passed before the first live request.

## Results

Each fresh request went directly to DeepSeek Chat Completions using `deepseek-flash`, streaming, thinking disabled, no tools and no sampling overrides. Limits were 8,192 input and 4,096 output tokens and 180 seconds per request. All four returned text and a normal stop, with no detected tool events, exclusions or retries. There were no follow-ups.

| Slot | Input | Prompt tokens | Output tokens | Seconds | Estimated peak USD |
|---:|---|---:|---:|---:|---:|
| 1 | A | 348 | 1,957 | 10.136 | 0.002453 |
| 2 | B | 666 | 1,357 | 7.158 | 0.001829 |
| 3 | B | 666 | 1,192 | 6.031 | 0.001631 |
| 4 | A | 348 | 1,555 | 8.186 | 0.001971 |
| Total | | 2,028 | 6,061 | 31.511 | 0.007884 |

The [provider pricing page](https://api-docs.deepseek.com/quick_start/pricing) listed DeepSeek-V4.1-Flash-1214 and peak rates of USD 0.30 per million cache-miss input tokens and USD 1.20 per million output tokens at preflight. Estimates round up to a micro-dollar per request. Billing, caching and the actual served revision remain unknown.

The two new B reports used exactly `Evidence` and `Findings` as their level-two headings. A had no heading requirement. The B pair used 27.4% fewer output tokens in total than the A pair (2,549 versus 3,512), with 636 additional input tokens. The B pair's estimated cost was USD 0.003460 versus USD 0.004424 for A.

## Provisional observations for the facilitator

All four reports found Lee in the wrong book, recognized Sam's unchanged state, proposed persistent feedback and left actual use of the phone number unverified. None explained how storing data in another account might change who could see it. Only slot 3 proposed repeating the workflow with the keyboard. None supplied a complete check for focus and announcements. The table cites line numbers within each private report.

| Slot | Useful test or distinction | Where the evidence runs out |
|---|---|---|
| 1 · A | Vary Sam's incoming number and check the stored value and explanation (63). | Claims a write to two accounts and that two entries took effect (26, 32). Two writable accounts establish permission only. |
| 2 · B | Tests a conflicting number and distinguishes cancel from closing and reopening (13, 19). | Calls Local “chosen” while listing the existence of a selector as unknown (11, 26). F2's overwrite warning overstates the observed result; the body discusses a hypothetical future conflict. |
| 3 · B | Treats recovery as uncertain, proposes a keyboard and pointer check and verifies Sam after moving Lee (47–55). | Lists the intended destination as missing (11) despite the stated Local goal (3, 17). The person's prediction and any selection remain unknown. |
| 4 · A | Checks that Lee can be moved safely and the malformed entry found again (57). | Places Sam in Local (3) and declares the destination hidden (13, 33) despite acknowledging incomplete evidence later (61–66). |

The two B responses illustrate a distinction worth testing: **wanting a destination, predicting it and selecting it are three separate claims.** A person may want Local, expect a remembered Work default and never encounter a selector. Each claim needs its own source. Check titles against the report's unknowns before treating them as findings.

## Relationship to the first pilot

The [first direct results](11-interface-pilot.md) used 2,710 output tokens for A and 1,076 for B. Across the six direct initial reports, A ranged from 1,555 to 2,710 and B from 1,076 to 1,357. All three B reports used the requested two headings. All six lacked the account privacy explanation. Different factual interpretations recurred on a fixed direct path. A change of harness is unnecessary to produce this variation. These few observations cannot distinguish sampling from backend changes or establish that the role improves factual accuracy.

## Evidence and assessment

Private files: `logs/interface-repeat-v1/<slot>/result.json` and `report.md`. SHA-256 of the four result files concatenated in order: `d72ac4e032352177eeff328210da27de1879cce7bfe1a518100eab5106b6339b`. All response hashes matched the files. All six direct initial responses and provider identifier digests were distinct. Both outgoing body hashes matched the original direct pilot:

- A: `51772446d886d2dc6a6ed0b7395b0b1dc63cb9830500c7e2228d49ab641f1490`
- B: `2d37e7e014f81e1ea4e3a701ed96a1d6f6b0b74fbf0e2bf33ca5035dd2302429`

Separate shuffled copies are under `logs/case20-repeat-human-v1/one/` and `two/`, in opposite order. Each assessor starts at `START.md` and evaluates only the initial round. Formatting can suggest the condition. Keep the facilitator key and this analysis separate until both sets of dated judgments are returned. Human acceptance remains open.
