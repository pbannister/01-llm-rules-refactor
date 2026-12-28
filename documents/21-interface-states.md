# Which parts of a review can we check mechanically?

The [offline model](../tools/interface-states.py) found a mismatch for each of six suspect checks. The two preservation checks agreed with their requirements throughout the modeled cases. Giving reviewers selected traces helped illustrate some mistakes, but one reviewer reversed an error label and another overlooked a five-minute interruption shown in the input. Keep the computed result alongside any explanation so a reader can check both.

## Reproduce offline

```sh
python3 -IBS tools/interface-states.py 21
python3 -IBS tools/interface-states.py 22 --all
sh tests/17-interface-states.sh
```

The first command prints counts and the first example of each disagreement. Either case accepts `--all` to show each checked trace with `passed` (proposed check), `required` (modeled requirement) and `corrected` (alternative check). True/false for the first two means false acceptance: harm can pass. False/true means false rejection: a valid result can fail. No private reports or provider access are needed. The [tests](../tests/17-interface-states.sh) also exercise the review controller with synthetic responses.

## What the code assumes

I translated selected conditions from [case 21](../prompts/prompts-gates/gates-behavior/21-interface-reviewer-appointment.md) and [case 22](../prompts/prompts-gates/gates-behavior/22-interface-verifier-transfer.md) by hand. The appointment checks derive from the two retained drafts discussed in the [previous experiment](20-counterexample-verification.md). These are explicit interpretations for review. No software under test was observed.

**Appointments.** The 18 traces start with confirmed R17. Release and Friday confirmation each occur at step 1, step 2 or never. An independent household visit U may appear at step 1. Steps are atomic. A failed change may preserve R17; success requires confirmation before or simultaneously with release. Both Morgan visits remaining at settlement is a duplicate. Accurate retry feedback and a matching reopened view are assumed; only Morgan's visits count in the retry check. The household check counts everyone. The corrected check filters out U, requires a confirmed Morgan visit at every step and exactly one at settlement. This works because releases and confirmations cannot reverse in this model.

**Files.** The generator considers 324 combinations. Opening the incoming revision (6 or 5) at 17:55, 18:00 or never represents the first successful desk open. Revision 6 stands for complete approved content. I used actual opening as the evidence of usability and required strictly later removal from Private (17:50, 17:56 or never). That is stronger than merely being able to open it. Jo would need to validate that choice. The service may retain the original name and ID or change both. Names need not be unique. Exactly two PDFs remain in Print. The model cannot measure false rejections caused by a different legitimate file count. P2 changes and effective desk access to V3 each have three histories: never, transient or persistent. Each history covers all modeled transitions. An unused grant is enough to violate privacy.

Each file check examines only its stated property on selected combinations; unrelated properties need not pass. For example, the handover comparison holds the approved opening fixed at 17:55 and varies removal time and identity. The preservation controls model complete effective-access and P2 observations. Real sampling can miss changes. Cancellation, unrecorded events, multiple retries, clock error, corrupted contents within a revision and accessibility are outside these finite models.

## Deterministic findings

| Check | Evaluations | False acceptance | False rejection | Example or interpretation |
|---|---:|---:|---:|---|
| Retry: at most one | 18 | 6 | 0 | R17 → none → none passes even with accurate feedback. |
| Household: exactly one throughout | 18 | 1 | 5 | R17 → U → U hides loss. Friday and an unrelated U can coexist safely. |
| Count: two PDFs | 18 | 17 | 0 | A changed P2, wrong revision or late opening can pass. |
| Handover: endpoints | 6 | 2 | 0 | Removal at 17:50 followed by opening at 17:55 hides a gap. |
| Name and ID required | 12 | 0 | 1 | Approved content opened at 17:55 as Map (1).pdf, P9, is valid. |
| Privacy after Done | 9 | 3 | 0 | Access granted during transfer and revoked before Done passes. |
| Monitor access throughout | 9 | 0 | 0 | Detects even a temporary grant. |
| Check P2 after every operation | 9 | 0 | 0 | Detects a change restored before completion. |

Across 99 check evaluations, the alternative predicates agreed with their modeled requirements. The hand-written tests cover atomic replacement, a gap followed by success, duplicates, unrelated visits, the strict deadline, absence of an opening, early or missing removal, renaming and transient changes. Some predicates directly restate the requirement; agreement checks implementation consistency. It cannot validate the interpretation itself. Rows overlap and inputs were chosen to expose boundaries. These counts are neither probabilities nor a proof for arbitrary workflows.

## Reviewer experiment · facilitator observations

On 2026-12-28 the [review controller](../tools/interface-state-review.py) sent four independent direct requests. Each domain had a control and a trace condition with identical instructions and condensed requirements and checks. The trace condition added only deduplicated raw states: the first example of each disagreement and the first valid pass for each check, sorted before dispatch. No check verdicts, suggested corrections, rubric, previous reports or worked explanations were supplied. This tests interpretation of unlabeled examples. It does not test whether a model can translate a full story into predicates or explain a supplied verdict. The condensed inputs differ from the previous experiment.

| Slot | Case | Input | Prompt tokens | Output tokens | Seconds | Estimated USD |
|---|---|---|---:|---:|---:|---:|
| 1 | 21 | Control | 230 | 699 | 3.595 | 0.000908 |
| 2 | 22 | Five traces | 711 | 1,101 | 5.189 | 0.001535 |
| 3 | 22 | Control | 406 | 1,047 | 4.826 | 0.001379 |
| 4 | 21 | Four traces | 307 | 725 | 3.622 | 0.000963 |
| Total | | | 1,654 | 3,572 | 17.232 | 0.004785 |

- **Appointment control (1:6–17).** Correctly explains zero visits. Its household false acceptance starts with R17 and U, already failing “exactly one at all times.” Its proposed retry false rejection leaves both visits at settlement, which violates the requirement.
- **Appointment traces (4:8–25).** Correctly uses Friday plus U for a false rejection. For false acceptance it starts with U alone, ignoring the initial R17 in the supplied example. It labels the retry defect “false rejection” while explaining that zero passes. Saying nothing changed after R17 disappeared also contradicts the accurate-feedback assumption.
- **Transfer control (3:11–39).** Recognizes the timing gap and proposes continuous source availability. It invents a false rejection involving an administrator's grant for the monitoring check, even though the case concerns desk access. Both transfer reports recognize the renamed delivery and temporary exposure and retain the P2 comparison.
- **Transfer traces (2:6–53).** Uses the valid renamed example and preserves continuous monitoring. Calls the handover check mostly sound and discusses hidden listings instead of the supplied early removal. Checking absence after opening cannot establish when the file disappeared. Its one-PDF false rejection does not account for preserving P2 alongside the delivered PDF.

One observation per condition cannot establish a performance advantage. Retain executable predicates, input traces and verdicts as inspectable evidence. Use the reviewer to explain consequences, identify missing assumptions and suggest checks. A human still needs to approve the requirements, observation boundaries and interpretation. No production gate or registered role changed.

## Evidence and cost

All four `deepseek-flash` calls stopped normally without retries, truncation or detected tools. Thinking was disabled, with no sampling overrides, a 180-second deadline, a 7,680-byte request guard and 4,096 output token limit. The ledger reserved USD 0.007373 each using an 8,192 input token allowance. [Published peak rates](https://api-docs.deepseek.com/quick_start/pricing) were USD 0.30 per million cache-miss input and USD 1.20 per million output tokens. Actual billing and serving revision remain unknown.

The offline model SHA-256 is `c4062e0dd8d706e94034dbf90e27bb747c9aaffd4cd3cda3f38da60fd823becf`. All request and response digests and ledger charges matched; provider ID hashes were distinct. Private `logs/interface-state-review-v1/` result files concatenated in order have SHA-256 `6fbc0ef226b5f02bcca646f2d600ecb3a47f119b54b0645b4832bb946732d306`. Give each reader only `one/` or `two/` from `logs/state-review-human-v1/`. Both have all four reports in opposite randomized orders with the same domain examples for judging either condition. The text may reveal the method. Withhold the analysis and identity key pending independent assessments.
