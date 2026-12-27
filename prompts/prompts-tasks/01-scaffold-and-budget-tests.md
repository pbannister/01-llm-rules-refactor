# Task: Build bootstrap scaffold, manifest validator, and role budget suite

## TASK-DESCRIPTION

- Create: `Makefile`
Define `all` (alias for `test`), `test` (runs `sh tools/rules-test.sh` and writes a timestamped log under `logs/YYYY-MM-DD-HH-MM-SS-test-run.log`), and `clean` (removes `tests.out/*` and `bundles.out/` while preserving `tests.out/.gitkeep` and `logs/.gitkeep`).
Provide `test-portable` for the offline suite and `check` for repository integrity checks; both may use the same two bootstrap tests initially.
Keep `test` independent of network access, credentials, model services and installed harnesses.
- Create: `MANIFEST`
Initialize the authoritative list of distributed shared files (empty until Task 02 adds the first distributed files; blank lines and `#` comment lines are ignored or omitted consistently with `tests/00-manifest.sh`).
- Create: `tools/rules-test.sh`
Implement the POSIX test runner that executes every `tests/[0-9][0-9]-*.sh` script in lexical order, handles `PASS`, `FAIL`, and `SKIP: <reason>`, prints `rules-test: <pass> passed, <fail> failed, <skip> skipped`, and exits nonzero if any test failed.
- Create: `tests/lib/test_helpers.sh`
Provide shared POSIX test helpers (`skip_test`, `skip_unless_tool`, `fail_test`, `pass_test`, `setup_scratch_dir`, and `cleanup_scratch_dir`) exporting `PROJECT_ROOT` and confining scratch directories strictly to `tests.out/<test-name>/`.
- Create: `tests/00-manifest.sh`
Validate `MANIFEST` against an optional target root (`${1:-$PROJECT_ROOT}`): fail on missing files named in `MANIFEST`, duplicate entries, or any regular non-`.gitkeep` file present under existing distributed directories (`prompts/prompts-common`, `prompts/prompts-roles`, `profiles`, `prompts/prompts-capabilities`, `prompts/prompts-flavors`, `adapters`, `scripts`, `bin`) that is omitted from `MANIFEST`, and exercise negative fixtures under `tests.out/00-manifest/`.
- Create: `tests/01-role-budgets.sh`
Validate role budgets and corpus hygiene against an optional target root (`${1:-$PROJECT_ROOT}`): enforce byte caps (`prompts/prompts-common/00-rules-kernel.md` <= 2048, `prompts/prompts-roles/00-rules-supervisor.md` <= 3072 and < 50 lines, `prompts/prompts-roles/10-rules-planner.md` <= 10240, `prompts/prompts-roles/20-rules-implementor.md` <= 14336, `prompts/prompts-roles/30-rules-writer.md` <= 8192, `prompts/prompts-roles/40-rules-recorder.md` <= 6144) on present files, reject literal `/home/<user>` or `/Users/<user>` paths across tracked files, reject unattended scripts reading stdin or `/dev/tty`, enforce curated single-home rule markers across present modules, and run negative self-test fixtures under `tests.out/01-role-budgets/` proving each check fails when violated.

Apply hygiene checks to the directories in `ROLE-CORPUS-R010`, including non-ignored new files and fixture trees without Git metadata.
Exercise the boundary cases in `ROLE-CORPUS-R011` and prove the runner propagates a failed test through Make even when logging succeeds.
Passing these fixtures establishes validator coverage only; later extraction tasks verify actual role contents.

## TASK-OUTPUT

- Report each created file path and summarize the `make test` output.
- Commentary is limited to a brief summary of what each test checks.
- End the response with the `VERIFICATION:` line.

## TASK-CONTEXT

<constraint>
Follow `prompts/10-project.md` for POSIX shell portability (`#!/bin/sh`, `set -eu`), 4-space indentation, semantic-sort UPPERCASE constant names (`DIRECTORY_SCRIPT`, `PROJECT_ROOT`), unattended execution, and scratch isolation under `tests.out/<test-name>/` (never `/tmp`).
</constraint>

<note>
Inspect `../00-project-rules/tools/rules-test.sh`, `../00-project-rules/tools/tests/00-manifest.sh`, and `../00-project-rules/tests/lib/test_helpers.sh` as reference implementations before writing the files for this repository.
</note>

## TASK-FILES

| Operation | Path |
|---|---|
| create | `Makefile` |
| create | `MANIFEST` |
| create | `tools/rules-test.sh` |
| create | `tests/lib/test_helpers.sh` |
| create | `tests/00-manifest.sh` |
| create | `tests/01-role-budgets.sh` |

## TASK-VERIFY

- Run: `make test` from the repository root.
- Expected: exit status 0, with `PASS 00-manifest.sh`, `PASS 01-role-budgets.sh`, `rules-test: 2 passed, 0 failed, 0 skipped`, and a timestamped log written under `logs/`.

## TASK-FEATURES

- `prompts/prompts-features/01-role-rule-corpus.md`

## TASK-ACCEPTANCE

- `ROLE-CORPUS-R001`
- `ROLE-CORPUS-R011`

OUTPUT: Report the created file paths and `make test` summary, ending with the `VERIFICATION:` line.
