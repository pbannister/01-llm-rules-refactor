# Task: Report stable phase gate diagnostics

## TASK-DESCRIPTION

- Modify: `scripts/artifacts-check.sh`
Accept optional `--json`, preserve text output and exit codes, and return a single machine-readable object with stable failure categories without parsing message wording.
- Modify: `tests/03-artifacts-check.sh`
Exercise successful and failed JSON checks including invalid usage, path escaping and separation from command logs.
Validate the task plan.
- Modify: `prompts/prompts-features/03-harness-startup-injection.md`
Document codes and nullable fields.
- Modify: `README.md`
Explain diagnostic use and exit status.

## TASK-OUTPUT

Report test results and diagnostic compatibility.

## TASK-CONTEXT

<constraint>
Use offline fixtures only and preserve all authorization, scope and transition checks.
</constraint>

## TASK-FILES

| Operation | Path |
|---|---|
| modify | `scripts/artifacts-check.sh` |
| modify | `tests/03-artifacts-check.sh` |
| modify | `prompts/prompts-features/03-harness-startup-injection.md` |
| modify | `README.md` |

## TASK-VERIFY

- Run: `sh tests/03-artifacts-check.sh` and `make test`.
- Expected: exit 0 with successful text and JSON gate checks.

## TASK-FEATURES

- `prompts/prompts-features/03-harness-startup-injection.md`

## TASK-ACCEPTANCE

- `HARNESS-INJECT-R012`

OUTPUT: Report stable diagnostic and regression evidence.
