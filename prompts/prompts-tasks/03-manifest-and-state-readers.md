# Task: Parse consumer configuration and read episode state

## TASK-DESCRIPTION

- Modify: `MANIFEST`
Register both readers in sorted order.
- Create: `scripts/manifest-parse.sh`
Read the selected consumer root using schema 1 restricted YAML, fallback rules, path precedence, defaults and named Make targets.
Return normalized configuration without executing commands, resolving bundles or loading profiles.
- Create: `scripts/episode-read.sh`
Read the configured state file as literal data, validate keys, phase, route, pass, status and required paths, and reject missing or inconsistent state.
Document both readers' invocation and output formats in their script headers for reuse by Task 04 and Phase 5.
- Create: `tests/02-manifest-and-state.sh`
Exercise both manifest names, invalid primary with valid fallback, all profiles, exact file limits and first excess, unsupported YAML constructs, duplicates, invalid types, `test_cmd`, custom paths, `artifact_dir`, and protected paths.
Cover valid state for each route and record type, malformed lines, missing or duplicate keys, mismatched phases and stale pass selection.
Assert no consumer files change and no configured commands execute.

## TASK-OUTPUT

Report changed paths, reader interfaces and test summary.
End with the `VERIFICATION:` line.

## TASK-CONTEXT

<constraint>
Follow Task 02 in sequence and use unattended POSIX shell and standard utilities.
Build miniature consumer fixtures under `tests.out/02-manifest-and-state/`.
Limit state handling to reading and validation; Phase 5 owns state writes and transitions.
</constraint>

## TASK-FILES

| Operation | Path |
|---|---|
| modify | `MANIFEST` |
| create | `scripts/manifest-parse.sh` |
| create | `scripts/episode-read.sh` |
| create | `tests/02-manifest-and-state.sh` |

## TASK-VERIFY

- Run: `make test` from the repository root.
- Expected: exit status 0, `PASS 02-manifest-and-state.sh` and `rules-test: 3 passed, 0 failed, 0 skipped`.

## TASK-FEATURES

- `prompts/prompts-features/01-role-rule-corpus.md`
- `prompts/prompts-features/02-phase-artifact-gates.md`

## TASK-ACCEPTANCE

- `ROLE-CORPUS-R001`
- `ARTIFACT-GATE-R002`
- `ARTIFACT-GATE-R008`

OUTPUT: Report changed paths, reader interfaces and test summary, ending with the `VERIFICATION:` line.
