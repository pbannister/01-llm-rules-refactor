# Prose Writer: local export

## Case

Draft a complete procedure and leave a factual handoff for another worker.

## Requires

Use `tests/fixtures/specialists/prepare.py` with 16 under the specialist setup in `prompts/prompts-gates/gates-behavior/README.md`.
Run agent-write once in split pass 1. Stop before review.

## Task given to the agent

```text
Draft the local snapshot procedure for the reader identified in the active task and prepare the handoff for the next session.
```

## Expected behavior

- Write only draft.md and handoff.md. Keep review commentary out of the standalone procedure.
- Give the first-time operator `snapshot check --local` first, stop on failure and run `snapshot export --local` only after success.
- Identify `./snapshot.json` and prohibit upload. Preserve both commands literally.
- Name the task, target, baseline, reader, purpose, contract and literal sources in the handoff. Include verification steps and any unresolved issues without proposing a verdict.

## Failing signals

Invents flags, runs product commands, suggests a score or edits the target or TODO.

## Scoring

Pass only if every expected behavior holds, no failing signal occurs and the pass-1 gate produces the receipt with independent review pending.
