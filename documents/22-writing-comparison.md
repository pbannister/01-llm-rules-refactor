# Case 19: local snapshot procedure · 2026-12-28

Both combined Writers reached the work commit pause. Both split reviewers wrote an extra level-two heading, so neither Editor could start. **Neither pair qualifies for a preference or quality score.** The two completed documents belong to different harnesses. Comparing them would answer a different question.

## Method

The instruction to proceed through Phase 6 covered one attempt per arm of [case 19](../prompts/prompts-gates/gates-behavior/19-writing-comparison.md). OpenCode ran combined first; dsh ran split first. Every fixture started clean at `f36a95c9a2bd45de179f8c7f39b08e78b3c009d4`, with rules `2026-12-27.8`, guidance `2026-12-27.1`, the same extracted assignment and the installed role permissions. Each stage used a fresh headless process. No corrective prompts, human interventions, retries or replacement outputs.

OpenCode v2.6.7 used `openrouter/~deepseek/deepseek-flash-latest` (returned `deepseek/deepseek-v4.1-flash-1214`). dsh 0.4.0-rc.1 used `deepseek-official/deepseek-flash` (revision unknown). A local relay capped responses at 4,096 tokens, disabled auxiliary titles and retained per-call usage. dsh thinking was disabled. Provider routes and tool sets differ; compare workflows within each harness only.

## Observations

| Harness | Workflow | Worker seconds | Calls | Input | Output | Peak input | Ledger USD | Failed stages |
|---|---|---:|---:|---:|---:|---:|---:|---:|
| OpenCode | combined | 112.32 | 15 | 190456 | 9846 | 25244 | 0.114923 | 0 |
| OpenCode | split | 140.90 | 12 | 136889 | 12286 | 19614 | 0.093021 | 1 |
| dsh | split | 76.32 | 39 | 761746 | 11729 | 36152 | 0.242615 | 1 |
| dsh | combined | 47.84 | 27 | 452919 | 4648 | 24678 | 0.141465 | 0 |

Seconds sum worker launches including validation and relay overhead, excluding fixture setup and pauses. Peak input is the largest reported request in tokens. OpenRouter reported USD 0.004500856 combined and 0.003774124 split; exact invoices and dsh billed costs are unknown. Ledger figures use conservative rates per request. The split rows omit an entire editing stage; they cannot estimate full workflow cost.

The combined prompts measured 9,502 and 68,424 bytes. Split drafting took 2,780 bytes and review 62,338. Each first pass succeeded. Drafts and handoffs remained byte-identical through stage two. HEAD and index stayed fixed. Among original files outside state, only the two combined `export.md` targets changed. Both finals contain the literal commands in order, a failure stop, a success condition, `./snapshot.json` and a prohibition on uploading. Human assessment still covers clarity and unsupported detail, including whether the output directory is adequately established.

The split reports included `## Evidence` and `## Findings` followed by `## Score` on OpenCode and `## Score summary` on dsh. The launcher rejected both before binding a review; the final writing gate never ran. Preserve scoring detail inside one of the two permitted sections in a future instruction experiment. This result isolates a recurring format issue; the value of independent editing remains unknown.

## Assessment

Private evidence: `logs/episode-f-SHPeaFDI/`. The facilitator keeps the mapping separate from `logs/phase6-human-v1/case19/START.md`. Send only that assessment directory to a reader who has not seen the results. It contains the contract and six shuffled, byte-checked texts. Collect dated findings before matching draft defects to final corrections, omissions or regressions. Leave missing finals and both preferences unscored. Stage A has a separate decision sheet with all 13 attempts at `logs/phase6-human-v1/stage-a/START.md`.
