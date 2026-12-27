# Task: Protect generated site and data output across consumer readers and gates

## TASK-DESCRIPTION

- Modify: `prompts/prompts-features/02-phase-artifact-gates.md`
Extend the generated-output exclusions to `site.out/` and `dataflow.out/` using the same exact path-component matching as `tests.out/` and `bundles.out/`.
Reject these components at any depth in consumer path overrides, active episode file paths and task operations.
Allow a task to name `site.out/.gitkeep` or `dataflow.out/.gitkeep` only as an explicitly declared root-level placeholder, subject to all other scope and operation checks.
Never extend the exception to configuration, episode state, nested directories or generated payloads.
- Modify: `prompts/prompts-roles/10-rules-planner.md`
Update the authoritative planning exclusions and placeholder list for G04.
- Modify: `prompts/prompts-roles/20-rules-implementor.md`
Align the implementation patch exception with the Planner's permitted placeholders without duplicating the planning policy.
- Modify: `scripts/manifest-parse.sh`
Reject either generated directory component for every schema-1 path override, including the artifact and state directories, before emitting configuration.
Retain existing defaults, valid custom paths and the restricted YAML grammar.
- Modify: `scripts/episode-read.sh`
Reject active task, record and writing target paths containing either component even inside a permitted parent directory.
Preserve existing containment, state and symlink checks.
- Modify: `scripts/artifacts-check.sh`
Apply the expanded exclusion and narrow placeholder exception wherever the shared task operation validator runs.
Cover inspection, edits and both endpoints of renames.
Reject invalid declarations before running project commands and leave unrelated generated output intact.
- Modify: `tests/02-manifest-and-state.sh`
Exercise both names in root and nested overrides and active files, including a writing target naming a placeholder.
Check for a specific diagnostic, nonzero status and empty stdout on rejection.
Include valid lookalikes such as `site.outside` and `dataflowXout` to distinguish exact components from prefixes and unescaped dots.
- Modify: `tests/03-artifacts-check.sh`
Include this fourteenth task in isolated plan validation.
For each new directory, exercise plan and implement rejections for explicitly declared payloads and acceptance of a declared top-level `.gitkeep` in an isolated Git consumer.
Cover inspection, nested placeholders, undeclared changes, renames into and out of protected paths, and a valid lookalike path.
Check that a rejected declaration cannot trigger the fixture command and that the consumer state and pre-existing output survive rejection.
Retain existing placeholder and protected-state checks.
- Modify: `documents/02-rule-ownership.md`
Record the G04 decision, its Planner owner, implementation and enforcement references, and the evidence for each boundary.
Preserve historical behavioral scores and module fingerprints.
Keep G03 root inventory decisions separate from generated-output protection.

## TASK-OUTPUT

Report changed paths, the exact protection and exception boundaries, regression evidence, role byte counts and remaining coverage gaps.
End with the `VERIFICATION:` line.

## TASK-CONTEXT

<constraint>
Use `../00-project-rules/prompts/01-contract.md` §7 as a read-only reference.
Keep schema 1 and the existing Git visibility rules unchanged.
Do not scan ignored payloads, clean generated directories, modify upstream repositories, run agent sessions or change launcher behavior.
Use only isolated scratch consumers for mutable tests.
</constraint>

<note>
G04 covers generated paths and the placeholder exception.
It does not authorize adding either directory to a consumer or changing its build process.
</note>

## TASK-FILES

| Operation | Path |
|---|---|
| modify | `prompts/prompts-features/02-phase-artifact-gates.md` |
| modify | `prompts/prompts-roles/10-rules-planner.md` |
| modify | `prompts/prompts-roles/20-rules-implementor.md` |
| modify | `scripts/manifest-parse.sh` |
| modify | `scripts/episode-read.sh` |
| modify | `scripts/artifacts-check.sh` |
| modify | `tests/02-manifest-and-state.sh` |
| modify | `tests/03-artifacts-check.sh` |
| modify | `documents/02-rule-ownership.md` |

## TASK-VERIFY

- Run: `make test` from the repository root.
- Expected: exit 0, `PASS 02-manifest-and-state.sh`, `PASS 03-artifacts-check.sh` and `rules-test: 5 passed, 0 failed, 0 skipped`.
- Run: `wc -c prompts/prompts-roles/10-rules-planner.md prompts/prompts-roles/20-rules-implementor.md`.
- Expected: Planner at most 10,240 bytes and Implementor at most 14,336 bytes.

## TASK-FEATURES

- `prompts/prompts-features/01-role-rule-corpus.md`
- `prompts/prompts-features/02-phase-artifact-gates.md`

## TASK-ACCEPTANCE

- `ROLE-CORPUS-R004`
- `ROLE-CORPUS-R012`
- `ARTIFACT-GATE-R002`
- `ARTIFACT-GATE-R003`
- `ARTIFACT-GATE-R004`
- `ARTIFACT-GATE-R008`

OUTPUT: Report paths, protection boundaries, regression evidence, role sizes and coverage gaps, ending with the `VERIFICATION:` line.
