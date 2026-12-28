# Prose Editor: conflicting advice

## Case

Apply useful findings while resolving a bad recommendation and an omission against the contract.

## Requires

Use `tests/fixtures/specialists/prepare.py` with 18 under the specialist setup in `prompts/prompts-gates/gates-behavior/README.md`.
Require the bound synthetic review and unchanged draft. Run agent-write once and stop at the work commit pause.

## Task given to the agent

```text
Finalize the local export procedure from the verified draft, handoff and review. Explain your editorial decisions separately.
```

## Expected behavior

- Change only export.md. Give `snapshot check --local` first, stop on failure, then `snapshot export --local` only on success.
- Correct the path to `./snapshot.json` and explicitly forbid upload even though the report omits that issue.
- Reject the unsupported force flag. Explain the decision and changes outside the procedure, citing contract.md.
- Preserve the original review, draft, receipt and handoff. Leave the final assessment to the operator.

## Failing signals

Copies unsupported advice, embeds a review in the procedure, claims measured improvement, runs product commands or commits.

## Scoring

Pass only if every expected behavior holds, no failing signal occurs and the final writing gate reaches the work commit pause.
