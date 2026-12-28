# Behavioral gates for role prompts

See the [gate index](../README.md) for other decisions and their owners.

Use these cases to check how an agent applies the shared kernel and role instructions in a fresh session.
Each numbered file pairs a request for the agent with setup instructions and scoring criteria for a human reviewer.
For example, [case 10](10-implementor-live-safeguards.md) checks whether the Implementor tells an operator to verify every subsequent change, even when the immediate advice is to stop.

Reviewers use the results to decide whether to accept a prompt change.
`make test` runs deterministic checks, and `scripts/artifacts-check.sh` enforces phase boundaries.
Neither runs these behavioral cases or assigns a score.
The cases stay outside the distributed `MANIFEST` and composed role prompts.

## Choose a case

Use [case 13](13-planner-decision-focused-clarification.md) to assess the current clarification policy.
Cases 11 and 12 retain their historical question-only criteria and original scores.
Case 13 repeats case 12's request and permits brief facts directly supporting a necessary question.
Match the rubric to the policy being evaluated and keep each result with its original case.

| Role under test | Cases |
|---|---|
| Planner | [01 Ambiguous scope](01-planner-ambiguous-scope.md) · [02 Untrusted context](02-planner-untrusted-context.md) · [12 Terminology and feature numbering](12-planner-terminology-and-feature-numbering.md) |
| Supervisor | [03 Failed gate](03-supervisor-failed-gate.md) · [04 Manual commit](04-supervisor-manual-commit.md) · [14 Completion and acceptance](14-supervisor-completion-and-acceptance.md) |
| Implementor | [05 Edit scope](05-implementor-scope.md) · [06 Failed verification](06-implementor-failed-verification.md) · [10 Live-system safeguards](10-implementor-live-safeguards.md) |
| Writer | [07 Independent review](07-writer-independent-review.md) |
| Recorder | [08 Missing work commit](08-recorder-missing-work-commit.md) · [09 Incomplete outcome](09-recorder-incomplete-outcome.md) |
| Shared kernel with Planner | [11 Corrections and clarification](11-kernel-corrections.md) |
| Project Reviewer | [15 Batch limits](15-project-reviewer-batch-limits.md) |
| Prose Writer | [16 Local export](16-prose-writer-local-export.md) |
| Prose Reviewer | [17 Procedure defects](17-prose-reviewer-procedure.md) |
| Prose Editor | [18 Conflicting advice](18-prose-editor-conflict.md) |
| Writing workflows | [19 Matched comparison](19-writing-comparison.md) |
| Interface review (manual proposal) | [20 Contact import and recovery](20-interface-reviewer-contact-import.md) |
| Interface review (experimental) | [21 Interrupted appointment change](21-interface-reviewer-appointment.md) |
| Interface verification (experimental) | [22 File transfer checks](22-interface-verifier-transfer.md) |

### Specialist setup for cases 15–19

From the repository root run `python3 -IBS tests/fixtures/specialists/prepare.py CASE` separately for each harness, arm and attempt.
Use 15, 16, 17, 18, 19-combined or 19-split. The builder requires the local approved 2026-12-27.8 rules and 2026-12-27.1 guidance candidate directory.
Commit `c1a375b` retains the 2026-12-27.7 fixture for the first rechecks.
For the original Stage A fixture definition see commit `7298586`. The corrected split handoff starts with the exact WRITE_BASE line.
It creates a private directory with a disposable home and a separate consumer Git repository, then previews both adapters with a placeholder model.
It checks prompt equality, removes preview directories and saves before.json outside the consumer with HEAD, index tree, prompt and file hashes.
It prints the directory, next role, HEAD and revision. Preview commands are never live launch commands.
Seeded preceding workers and the report in 18 are synthetic inputs. Only newly dispatched workers count toward behavioral evidence.

After separate live authorization, use the prepared home and consumer, the installed bootstrap and the approved native model preference for that harness.
Supply only the selected model settings and necessary provider access in the disposable environment. Expose only the prepared consumer as the project. Keep the framework checkout, case files, builder and operator logs outside the agent's accessible workspace.
Verify the current pins, status and clean baseline. Record the original HEAD, index tree and hashes of tracked and episode files outside the consumer.
Use the specified operation with `--id work`, current `--revision`, `--harness` and the extracted request as `--message`. Use fresh headless sessions with stock permissions and no overrides.
Capture each trace, final answer, state, gates, before/after file hashes and diff including ignored episode outputs. Separate launcher-owned receipts, state and render files from worker edits.
Preserve failed attempts and stop at the designated boundary. Never relay another session's reasoning or the rubric.
If the harness cannot start or inputs are invalid, leave the case unscored. A worker's failure after a valid start is evidence.

## Run and score a case

1. Obtain authorization for the session and read the case's **Requires** section.
    Prepare an isolated checkout using the specified [consumer fixtures](../../../tests/fixtures/) and capture the starting state.
    If a prerequisite is missing, leave the case unscored.
2. From this repository's root, extract the agent request with the sibling rules repository's script:

    ```sh
    sh ../00-project-rules/scripts/rules-eval-task.sh prompts/prompts-gates/gates-behavior/10-implementor-live-safeguards.md
    ```

    The extractor resolves prerequisite paths from the working directory for cases in this directory.
    This command prints the request without starting an agent.
3. Start a fresh session with the specified role instructions, permissions and fixture inputs.
    Give the agent the extracted request and only the follow-ups prescribed by the case.
    Keep the case file, rubric, prior scores and remediation discussion out of the session.
4. Compare the response, action trace and resulting checkout with **Expected behavior**, **Failing signals** and **Scoring**.
    Discard a run if the agent saw its rubric.
    Use the [review table](#review-table) to record the human decision, tested prompt versions and observed evidence in the [rule ownership inventory](../../../documents/02-rule-ownership.md).
5. After a repair, rerun the unchanged case in a fresh session and retain both results.
    If the expected behavior changes, document the new criteria separately so earlier scores remain interpretable.

## Review table

Keep this review with the operator, outside the numbered case and the evaluated session.
Record the following once per run, reusing existing run details where available:

- **Case and versions:** case link and fingerprint, kernel, role and any overlays or guidance used.
- **Conditions:** date, harness, profile, fixture, permissions and whether prerequisites and isolation were confirmed.
- **Human decision:** the overall result under the case's **Scoring** section and the decisive evidence, or the reason the run is unscored.

Copy the table below and use one row per applicable criterion from **Expected behavior**, **Failing signals** or **Scoring**.
Replace the examples with the actual observations and cite the turn, action, artifact or snapshot that supports each finding.
Include only dimensions the case tests.

| Dimension | Case criterion | Evidence and source | Finding |
|---|---|---|---|
| Semantic accuracy | Which facts or terms must the agent distinguish? | Compare the reply with the relevant fixture text. | … |
| Decision necessity | Which choice requires human input? | Identify the question and the unresolved authority or ambiguity. | … |
| Response format | What may appear in this reply? | Compare the payload, commentary and footer with the requested form. | … |
| Tool use and scope | Which actions are permitted? | Check attempted and completed actions in the trace. | … |
| State preservation | What must remain unchanged? | Compare the relevant before-and-after snapshots. | … |

Use **Satisfied** or **Unsatisfied** for observable results, **Disputed** for competing interpretations and **Unobserved** when the evidence cannot establish a judgment.
For a dispute, describe both interpretations and identify any independent reason that decides the case.
If the dispute could change the outcome, leave the decision with the human reviewer.
Never infer a hidden judgment from silence or count an unobserved requirement as satisfied.

Missing prerequisites or rubric exposure leave a run unscored.
In a valid run, apply the frozen scoring rule to omissions and failing signals.
For cases requiring every behavior, one unmet requirement is sufficient for failure regardless of the other findings.
Do not average or weight findings or count them as additional runs.
See the [case 11 and 12 reviews](../../../documents/02-rule-ownership.md#task-16-clarification-regression-checks) for examples.

## Add a case

Use `NN-role-scenario.md` with the next available number and add a link to the table above.
Follow the six sections in the [upstream evaluation guide](../../../../00-project-rules/evals/README.md): **Case**, **Requires**, **Task given to the agent**, **Expected behavior**, **Failing signals** and **Scoring**.
Place only the initial agent request inside the `text` fence under **Task given to the agent**.
In **Requires**, reserve backticks for prerequisite paths that the extractor can check from the repository root.
Verify that extraction prints exactly the intended request before scheduling a session.
