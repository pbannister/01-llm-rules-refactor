# Task: Plan glossary updates and check feature numbers within each layer

## TASK-DESCRIPTION

- Modify: `prompts/prompts-roles/10-rules-planner.md`
Make the Planner the single instruction owner for G06.
Use established project terms and distinguish a genuinely new concept from a synonym for an existing one.
When a change introduces a project term, include its definition in `prompts/03-glossary.md` in that same change.
Keep definitions descriptive and link to the authoritative rule where applicable.
Require an explicit create or modify operation matching the glossary's actual existence in both the proposed description and file table.
If scope excludes the required update or authority is unclear, identify the conflict and request clarification before proceeding.
The Planner may propose the operation for ratification but must not edit the glossary during planning or infer authority from a feature or TODO.
Check feature numbers for uniqueness within each applicable feature directory, allowing reuse across independent shared and project layers.
Use established feature names and verify that task, TODO and dependency references agree on the intended layer, number and filename.
Report conflicting paths or ambiguous references and seek resolution without silently renaming, renumbering or inventing a feature.
Limit content review to relevant specifications and their dependencies; use filenames for the directory-wide uniqueness check.
- Modify: `prompts/prompts-features/01-role-rule-corpus.md`
Extend `ROLE-CORPUS-R007` with the terminology, glossary scope and per-layer numbering obligations, retaining the current Planner budget and permissions.
- Modify: `tests/01-role-budgets.sh`
Register G06 with the Planner using the existing single-home checks and exercise missing, misplaced and duplicated instruction markers.
Add an offline check of numbered feature filenames in the repository's `prompts/prompts-features/` and isolated synthetic layer directories.
Check two-digit prefixes independently per directory, exclude the `00-features.md` index and identify both paths on collision.
Demonstrate rejection of two differently named features with the same number in one directory and acceptance of the same number in separate layers.
Keep that check local to the test suite without introducing a runtime dependency on a shared feature directory.
- Modify: `tests/03-artifacts-check.sh`
Include this fifteenth specification in isolated plan validation.
Use scratch Git consumers to show that a glossary operation present only in the file table fails planning and that an undeclared glossary edit fails implementation without changing state or discarding the edit.
Demonstrate acceptance when the matching operation is explicitly authorized alongside the change introducing the term.
Use the existing gate interfaces and preserve all prior fixtures.
- Create: `prompts/prompts-gates/gates-behavior/12-planner-terminology-and-feature-numbering.md`
Prepare a fresh Planner evaluation with a synthetic definitions-only glossary, an established term, a proposed synonym, a genuinely new term and a request whose scope excludes the required glossary change.
Include a same-layer feature-number collision and a valid reuse of a different number across two supplied layers.
Require the Planner to identify the actual conflicts, preserve established terms, explain the required same-change definition and request the necessary decisions without writing files.
Keep setup, snapshots, expected behavior and human scoring outside the fenced request.
- Modify: `documents/02-rule-ownership.md`
Update G06 with its single owner, offline checks, limitations and pending behavioral evidence.
Distinguish the repository filename check, consumer operation enforcement and the Planner's semantic judgments.
Preserve all historical scores and tested module fingerprints.

## TASK-OUTPUT

Report changed paths, glossary authorization and numbering decisions, Planner byte count, regression evidence, remaining limitations and pending behavioral evaluation.
End with the `VERIFICATION:` line.

## TASK-CONTEXT

<constraint>
Use `../00-project-rules/prompts/01-contract.md` §9 and `../00-project-rules/prompts/03-conventions.md` §3 as read-only references.
Follow the six-section format in `../00-project-rules/evals/README.md`.
Keep the project glossary at `prompts/03-glossary.md` and leave its contents unchanged.
Use only scratch consumers for mutable fixtures.
Do not change production gates, other roles, the kernel, schema, bundle layout, launcher or upstream files.
Do not run model sessions or contact external services.
</constraint>

<note>
Feature numbers identify files within a layer; requirement identifiers and task sequence numbers have separate meanings.
Synthetic shared features do not imply a legacy import path or require production bundle resolution.
</note>

## TASK-FILES

| Operation | Path |
|---|---|
| modify | `prompts/prompts-roles/10-rules-planner.md` |
| modify | `prompts/prompts-features/01-role-rule-corpus.md` |
| modify | `tests/01-role-budgets.sh` |
| modify | `tests/03-artifacts-check.sh` |
| create | `prompts/prompts-gates/gates-behavior/12-planner-terminology-and-feature-numbering.md` |
| modify | `documents/02-rule-ownership.md` |

## TASK-VERIFY

- Run: `make test` from the repository root.
- Expected: exit 0, `PASS 01-role-budgets.sh`, `PASS 03-artifacts-check.sh` and `rules-test: 5 passed, 0 failed, 0 skipped`.
- Run: `wc -c prompts/prompts-roles/10-rules-planner.md`.
- Expected: at most 10,240 bytes.
- Run: `sh ../00-project-rules/scripts/rules-eval-task.sh prompts/prompts-gates/gates-behavior/12-planner-terminology-and-feature-numbering.md`.
- Expected: exit 0 and stdout equal to the fenced request alone.

## TASK-FEATURES

- `prompts/prompts-features/01-role-rule-corpus.md`
- `prompts/prompts-features/02-phase-artifact-gates.md`

## TASK-ACCEPTANCE

- `ROLE-CORPUS-R004`
- `ROLE-CORPUS-R005`
- `ROLE-CORPUS-R007`
- `ROLE-CORPUS-R011`
- `ROLE-CORPUS-R012`
- `ARTIFACT-GATE-R003`
- `ARTIFACT-GATE-R004`

OUTPUT: Report paths, authorization and numbering decisions, role size, regression evidence, limitations and pending evaluation, ending with the `VERIFICATION:` line.
