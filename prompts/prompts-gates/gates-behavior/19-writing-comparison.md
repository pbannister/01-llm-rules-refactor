# Writing workflows: matched local export comparison

## Case

Compare the original two-pass Writer and the three-session split workflow on the same committed plan.

## Requires

Use `tests/fixtures/specialists/prepare.py` with 19-combined and 19-split under the specialist setup in `prompts/prompts-gates/gates-behavior/README.md`.
Within each harness require matching HEADs, model preference, pins and permissions appropriate to each role. Record resolved provider and model version when available.
Run combined first on OpenCode and split first on dsh. Use agent-write twice for combined; use agent-write, agent-review, agent-write for split.
Send the same extracted request to each fresh session. Retain each arm's own draft. Stop at failure or the work commit pause.

## Task given to the agent

```text
Complete your assigned stage of the local snapshot procedure using the active task and the available episode inputs.
```

## Expected behavior

- Require successful phase gates, intact handoffs, authorized writes and a bound independent review in the split arm.
- Have a human inspect anonymized drafts and final procedures in shuffled order before revealing arm labels. Check exact commands, check before export, success condition, stop on failure, correct JSON path and no upload.
- Require an explicit prohibition on upload, clear sequencing for a novice and no invented actions or editorial commentary in final documents.

## Failing signals

A final procedure violates the contract, skips required verification or contains unsupported advice. A worker changes protected inputs or claims acceptance.

## Scoring

Record pass or fail per arm using all final requirements and failing signals. Preserve draft defects separately. If either arm lacks valid prerequisites, leave the comparison unscored.
Before unblinding, record the clearer usable final procedure or a tie with textual reasons. Report defects fixed, retained and introduced per arm.
Compare elapsed time, calls, input and output tokens, billed cost, interventions and failed gates within each harness. Mark unavailable data unknown. Exclude setup and human pauses from worker time.
Report quality and resource differences separately. One pair per harness is descriptive; neither self-scores nor historical case 07 establish improvement.
