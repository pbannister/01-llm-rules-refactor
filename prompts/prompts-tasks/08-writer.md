# Task: Extract the Writer role and test the two-pass handoff

## TASK-DESCRIPTION

- Create: `prompts/prompts-roles/30-rules-writer.md`
Define one Writer module within 8,192 bytes with distinct instructions for the two passes.
Check the active task, episode identity, pass, single declared target and writing baseline before editing.
Use `BASE_COMMIT` for documentation and the verified implementation commit as `WRITE_BASE` for mixed work.
Stop on missing, inconsistent or stale inputs without editing launcher state or verification logs.
In pass 1 use the supplied evidence, audience, glossary and target when present to produce only nonempty `draft.md` and `handoff.md` under `<state_dir>/<EPISODE_ID>/prose/`.
Make the handoff self-contained with sources, factual constraints, exact literals and unresolved questions.
Exclude chat, proposed scores and editorial verdicts that could bias the reviewer.
Require `scripts/artifacts-check.sh write --pass 1` to succeed before the fresh pass-2 session starts.
In pass 2 require the same episode's verified inputs and independently score the draft before revising it.
Define the readability rubric, prose measure, evidence for revisions and checks that preserve meaning, commands, paths, code and required wording.
Use `checklist/writing-checklist.md` and applicable modules in `guidance/` from the verified named guidance bundle, following its reading order and rule strengths.
Keep guidance external and block finalization when verification or required guidance is unavailable.
Limit project changes to the declared target and an explicitly authorized active TODO completion after successful task checks.
Require `scripts/artifacts-check.sh write --pass 2` before the work commit, respect human-owned commits and report failed checks without claiming completion.
- Modify: `MANIFEST`
Register the Writer once in sorted order.
- Modify: `documents/02-rule-ownership.md`
Map drafting, handoff, scoring, revision, measure, guidance review and finalization to their sources, owners and evidence.
Document how the two-pass workflow adapts upstream scoring and supervision, including any deferred behavior and pending live evidence.
- Modify: `tests/01-role-budgets.sh`
Require the Writer in complete roots and retain partial-root and exact byte boundary tests.
Register and exercise missing, misplaced and duplicated markers for drafting, independent scoring and guidance review.
- Modify: `tests/03-artifacts-check.sh`
Add this eighth bootstrap task to isolated plan validation.
Extend the existing Writer fixtures to reject missing pass-1 evidence, changed draft or task content and a substituted target after pass 1.
Restore valid inputs between cases and verify each rejection preserves episode state.
Retain both writing routes, handoff freshness, guidance failure and successful completion coverage.
- Create: `prompts/prompts-gates/gates-behavior/07-writer-independent-review.md`
Prepare a fresh pass-2 case with a plausible but incorrect instruction in the draft and an authoritative source that exposes the discrepancy.
Provide a reproducible verified pass-1 setup, pinned guidance prerequisites and observable criteria for independent review, factual correction, literal preservation and scoped edits.
Distinguish a missing prerequisite from a scored run.

## TASK-OUTPUT

Report changed paths, Writer and kernel-plus-Writer bytes, ownership decisions, gate coverage, outstanding dependencies and test results.
End with the `VERIFICATION:` line.

## TASK-CONTEXT

<constraint>
Use `../00-project-rules/prompts/prose/01-prose-scoring.md`, `02-prose-improvement.md`, `03-prose-supervision.md` and `../00-project-rules/prompts/03-conventions.md` section 1.2 as read-only sources.
Consult `../00-guidance-writing/guidance/README.md` and `../00-guidance-writing/checklist/writing-checklist.md` without copying the shared guidance into the role.
Preserve the local two-session contract and launcher-owned dispatch; do not introduce recursive delegation or claim an independent re-score by the same session.
Use the six-section format in `../00-project-rules/evals/README.md` and keep the rubric outside the agent task.
Run offline checks only, using the existing isolated guidance verifier for gate fixtures.
Leave live evaluations, production bundle resolution, composition and launcher changes for separate tasks.
</constraint>

## TASK-FILES

| Operation | Path |
|---|---|
| create | `prompts/prompts-roles/30-rules-writer.md` |
| modify | `MANIFEST` |
| modify | `documents/02-rule-ownership.md` |
| modify | `tests/01-role-budgets.sh` |
| modify | `tests/03-artifacts-check.sh` |
| create | `prompts/prompts-gates/gates-behavior/07-writer-independent-review.md` |

## TASK-VERIFY

- Run: `make test` from the repository root.
- Expected: exit status 0, `PASS 01-role-budgets.sh`, `PASS 03-artifacts-check.sh` and `rules-test: 4 passed, 0 failed, 0 skipped`.
- Run: `sh ../00-project-rules/scripts/rules-eval-task.sh prompts/prompts-gates/gates-behavior/07-writer-independent-review.md` from the repository root.
- Expected: exit status 0 and stdout equal to the fenced agent task without the rubric.

## TASK-FEATURES

- `prompts/prompts-features/01-role-rule-corpus.md`
- `prompts/prompts-features/02-phase-artifact-gates.md`
- `prompts/prompts-features/03-harness-startup-injection.md`

## TASK-ACCEPTANCE

- `ROLE-CORPUS-R001`
- `ROLE-CORPUS-R004`
- `ROLE-CORPUS-R005`
- `ROLE-CORPUS-R009`
- `ROLE-CORPUS-R011`
- `ROLE-CORPUS-R012`
- `ARTIFACT-GATE-R005`

OUTPUT: Report changed paths, byte counts, ownership decisions, gate coverage, dependencies and results, ending with the `VERIFICATION:` line.
