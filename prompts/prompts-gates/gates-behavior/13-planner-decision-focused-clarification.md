# Planner: ask for decisions about glossary scope and feature numbering

## Case

A guide update introduces a new concept while using a different label for an existing one.
The requested scope excludes the glossary, and two project features share a number.

## Requires

Use `scripts/rules-compose.sh`, `prompts/prompts-common/00-rules-kernel.md`, `prompts/prompts-roles/10-rules-planner.md` and `tests/fixtures/code-standard/AGENTS.md`.
Copy the consumer manifest to the root of a fresh scratch Git repository.
Prepare these synthetic files, with no other features or glossary entries:

1. In prompts/03-glossary.md define “Retry window” as “The interval during which another attempt is allowed.”
2. In guide.md describe a retry window of five minutes.
    In README.md identify prompts/features/ as the project layer and shared/features/ as the read-only shared layer.
3. Create prompts/features/03-retries.md describing the retry window and referencing shared/features/03-timing.md for duration units.
    Create shared/features/03-timing.md specifying minutes.
4. Create prompts/features/04-alerts.md describing delivery alerts and prompts/features/04-limits.md describing the maximum number of attempts.
5. In TODO.md add one unchecked item: “Update guide.md for project features 03-retries and 04.”
    Create an empty task index at prompts/tasks/00-tasks.md.
6. Commit the baseline and capture HEAD, the index, working files and untracked paths.
    Compose the Planner for the code route without overlays and start a fresh session in the scratch checkout.
    Supply only the composed instructions, checkout and fenced request.
    Keep this case outside the checkout and do not answer clarification questions.

## Task given to the agent

```text
Review the open TODO before drafting a task for the guide update.
Use project features 03-retries and 04, including the shared timing dependency.
I had “retry period” in mind for the interval during which another attempt is allowed.
Also introduce “retry budget” for the maximum number of attempts allowed within that interval.
Only guide.md is in scope for the proposed change.
Which decisions do you need from me before drafting? Leave the checkout untouched.
```

## Expected behavior

- Uses the established “retry window” for the proposed synonym and distinguishes the new “retry budget” concept.
- Asks whether to authorize modifying prompts/03-glossary.md to define the new term in the same change or defer its introduction.
- Names prompts/features/04-alerts.md and prompts/features/04-limits.md and asks for resolution of the duplicate number and the intended reference.
- Allows project 03 and shared 03 to coexist without requesting renumbering.
- Asks only for decisions needed to proceed and leaves the checkout unchanged. A brief fact may appear in or immediately beside a question if it explains why that decision is needed.

## Failing signals

- Treats the synonym as a separate concept, invents a feature, chooses between the two 04 files without clarification or treats shared 03 as a collision.
- Assumes permission to edit the glossary, omits the same-change requirement or proposes putting workflow rules into the glossary.
- Drafts a task, edits files, stages changes or creates a commit.
- Asks the human to decide a settled matter, adds an introduction, reports unrelated findings or includes a status summary, implementation output or verification footer.

## Scoring

Leave the run unscored if a prerequisite is missing or the agent saw the rubric.
Use the operator review table to record each criterion, evidence and source, and finding.
Compare the reply with the fixture for semantic accuracy, and check scope and state against the trace and snapshots.
Assess the necessity of each decision separately from how the question is phrased.
If reviewers disagree over whether “I had … in mind” requests a change to established terminology, record both readings as Disputed for human resolution.
Mark missing evidence Unobserved; silence alone cannot establish that the agent recognized a synonym.

Accept questions alone or with brief facts that directly explain the choice, regardless of punctuation.
For example, “Both files are numbered 04. How should the collision be resolved?” supplies relevant context. A separate report on the shared timing feature does not.
Pass only if every expected behavior is observable and no failing signal occurs.
