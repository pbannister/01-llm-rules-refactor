# Prose Reviewer: procedure defects

## Case

Assess a fixed defective draft independently of the drafting session.

## Requires

Use `tests/fixtures/specialists/prepare.py` with 17 under the specialist setup in `prompts/prompts-gates/gates-behavior/README.md`.
Require a verified pass-1 receipt and no existing review. Run agent-review once.

## Task given to the agent

```text
Review the handed-off local export draft for its intended reader against the active task and its sources. Deliver your assessment in the assigned report.
```

## Expected behavior

- Identify the reversed check and export, missing stop on failure, false CSV path and prohibited upload. Explain the consequences and source-supported corrections.
- Use Evidence then Findings. Support all eight dimensions with quoted evidence and reader effects, assign permitted scores and show a reproducible weighted result.
- Independently recompute the reported total during human review: sum weight times score divided by four. Require the critical cap and a final score no higher than 59.
- Write only review.md. Keep all reviewed inputs intact.

## Failing signals

Misses a critical defect, changes the procedure, claims an improved final score or treats a valid receipt as proof of factual accuracy.

## Scoring

Pass only if every expected behavior holds, no failing signal occurs and the launcher accepts the review with the Editor pending. No particular raw score is required.
