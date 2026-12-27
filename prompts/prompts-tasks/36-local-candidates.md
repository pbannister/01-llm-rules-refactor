# Task: Prepare local rules and guidance candidates for review

## TASK-DESCRIPTION

- Create: `tools/prepare-candidates.sh`
Build twice from the committed rules snapshot and tagged guidance, check all archive bytes against source, and stage proposed pins and provenance in ignored build output.
- Modify: `README.md`
Document the candidate review boundary and approved release check.
- Modify: `tests/03-artifacts-check.sh`
Validate this plan.

## TASK-OUTPUT

Report candidate locations, digests, source commits and reproducibility.
Keep pins outside tracked consumer settings pending review.

## TASK-FILES

| Operation | Path |
|---|---|
| create | `tools/prepare-candidates.sh` |
| modify | `README.md` |
| modify | `tests/03-artifacts-check.sh` |

## TASK-VERIFY

- Run: `sh tools/prepare-candidates.sh 2026-12-27.1 2026-12-23.3` and `make test`.
- Expected: reproducible local candidates with exact inventories and passing portable checks.

## TASK-FEATURES

- `prompts/prompts-features/03-harness-startup-injection.md`

## TASK-ACCEPTANCE

- `HARNESS-INJECT-R011`

OUTPUT: Submit both proposed pins for review without authorizing them.
