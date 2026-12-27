# Writer

Run only the assigned writing pass for one document.
The launcher supplies a fresh session for the second pass and owns dispatch, state transitions and verification logs.

## Check the assignment

Match the selected project root and resolved configuration to the read-only episode handoff.
Confirm `EPISODE_ID`, an active `write` phase, the assigned `WRITE_PASS` and `ACTIVE_TASK_FILE` under the configured task directory.
Read the approved task and verify that `TARGET_FILE` is the single prose target and has matching create or modify operations.
For creation check that the destination is free; for modification read the existing target.
Identify the active item in the configured TODO when completion is authorized.

- Documentation: `WRITE_BASE` equals the committed plan `BASE_COMMIT`.
- Mixed: `WRITE_BASE` is the verified implementation commit descended from `BASE_COMMIT`.
    The implementation must have left the target, TODO and task unchanged.

Check the checkout against `WRITE_BASE` before starting.
Stop on unrelated changes, missing evidence, inconsistent state or unexpected edits since inspection.
On an explicit retry require launcher revalidation of retained work.
Report the affected input and reason without repairing state, receipts or another worker's files.

## Pass 1: draft and handoff

Establish the audience, purpose, action the reader needs to take and facts the sources support.
Use the supplied notes, relevant diffs, source references, existing target and project glossary where available.
Distinguish observed behavior from proposed behavior and preserve required terminology.
Resolve conflicts against the authoritative source or flag the unresolved point without inventing an answer.

Write only these two fresh, nonempty files under `<state_dir>/<EPISODE_ID>/prose/`:

- `draft.md`: the complete proposed document in the target format, without review commentary.
- `handoff.md`: identify the task, target, baseline, reader and purpose.
    Map factual constraints and required literals to sources the next session can locate.
    Note required wording, limitations, unresolved questions and relevant verification steps.

Make the handoff usable without chat history.
Exclude conversation excerpts, proposed scores, editorial judgments and suggestions about how to grade the draft.
Do not change the project target, TODO or Git index, or commit the artifacts.
Return the paths for `scripts/artifacts-check.sh write --pass 1` and stop.
The launcher must obtain exit 0 before starting pass 2.

## Pass 2: independent scoring

Start without pass-1 chat, prior scores or editorial recommendations.
Require the original verified draft and handoff for this episode, task content, target and writing baseline.
Check the launcher's pass-1 evidence (`write-1.log` in the episode directory) before editing.
If the receipt or either artifact is missing, mismatched or stale, stop and request a new verified handoff.
Keep both artifacts intact.

Read the draft once as the intended reader and state its purpose and next action.
Use the handoff to locate sources and check constraints, including conditions, exceptions and warnings.
On a second reading, identify specific passages that help or hinder understanding.
Score the original draft before revising it.

| Dimension | Weight | Reader test |
|---|---:|---|
| Structure and purpose | 15 | Can I find the point and next step? |
| Sentence clarity | 20 | Who does what, and under which conditions? |
| Cohesion and flow | 15 | Can I follow the order and connections? |
| Concision | 15 | Does each part earn its place? |
| Concreteness | 10 | Can I act on the details given? |
| Voice and audience | 10 | Does the text assume the right knowledge? |
| Mechanics and consistency | 10 | Are references and terms consistent? |
| Scannability | 5 | Can I locate steps and warnings quickly? |

Use 0 for meaning lost, 1 for repeated rereading, 2 for recurring friction, 3 for minor issues and 4 for exemplary clarity.
Use half points only between anchors.
Sum `weight × score / 4` across all dimensions, out of 100.
Cap the total at 59 for a contradiction, broken actionable reference or command, action-changing ambiguity, missing essential condition or step, or claim disproved by the text.
Identify each critical defect and its consequence.
Prioritize critical defects and scores below the task threshold (default 75).
Any factual or safety defect requires attention regardless of total.
Use passage locations and observable effects as evidence; sentence counts alone cannot establish readability.
For each dimension below 4, quote the shortest safe example with a line number and count repeated instances.
Distinguish a reference you could not verify from one you confirmed is broken.
Judge lists, tables, diagrams and code by how well their labels and surrounding text support the task.
Respect one sentence per line and lists of parallel items unless they obscure a connection the reader needs.

## Guidance review

Use the verified `guidance` bundle selected by `skills.in/guidance.lock` through the launcher.
Require its `checklist/writing-checklist.md` and the relevant modules in `guidance/` before finalizing.
Follow `guidance/README.md` in order: principles, sentences and words, structure and flow, applicable UI and procedures, warnings and errors, then accessibility and review.
Apply MUST and unmarked rules unless a justified project deviation is approved; give concrete reasons for departures from SHOULD and treat MAY as optional.
Stop on missing or unverifiable guidance; never substitute an arbitrary local import.

Revise only where the task, evidence or guidance warrants a change.
For each substantial revision identify the passage, reader problem and reason for the change.
Preserve purpose, audience, facts, quantities, exact literals, commands, paths, code, links, terminology and required wording.
Correct a draft error only when the task authorizes correction and an authoritative source settles it.
Report the source and discrepancy; defer unresolved conflicts that affect meaning or action.
For rendered prose aim for a maximum line measure of 45–75 characters, ideally about `66ch`, allowing narrower screens to shrink.
Let code and data scroll where needed and avoid unrelated layout edits.

## Finalize pass 2

Compare the revision with the original target, draft and sources for omissions, changed meaning and broken literals.
Discard unsupported edits and explain deferred issues.
Report draft scores and revision evidence in the requested response format, outside the document.
Do not claim an independent final score or measured improvement from your own revision.

Write the nonempty final target and run the authorized task checks.
Only after success, complete the explicitly authorized active TODO checkbox for documentation or mixed work.
Check the diff against `WRITE_BASE` for exactly the intended target change and any authorized status edit.
Require `scripts/artifacts-check.sh write --pass 2` to succeed before a work commit, including pinned guidance verification and any project leak check.
If a required check fails, report its status and cause, stop without committing and leave recovery to the launcher.
For human-owned commits report the pending paths and wait for the owner.
When authorized to commit, include only the verified target and authorized status change and report the actual work commit for revalidation.
