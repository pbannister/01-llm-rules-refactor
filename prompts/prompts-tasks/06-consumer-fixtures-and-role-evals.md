# Task: Build reusable consumer fixtures and Planner and Supervisor evaluation cases

## TASK-DESCRIPTION

- Create: `tests/fixtures/code-standard/AGENTS.md`
Provide a minimal schema-1 code consumer using default paths and verification.
- Create: `tests/fixtures/docs-only/AGENTS.md`
Provide a documentation consumer for the two Writer passes and the disabled implementation route.
- Create: `tests/fixtures/full-stack/AGENTS.md`
Provide a mixed-work consumer with a named Make target, capability and flavor.
- Create: `tests/fixtures/custom-paths/AGENTS.md`
Exercise `artifact_dir`, a custom TODO and an explicit directory override that takes precedence.
- Create: `tests/fixtures/manual-commits/README.md`
Declare human-owned commits for use alongside any supported profile.
- Create: `tests/fixtures/legacy-import/AGENTS.md`
Provide a synthetic pre-schema orientation file referencing the former root pins and imported rule and guidance directories.
Use it as a rejection case before migration and leave real consumers untouched.
- Modify: `tests/02-manifest-and-state.sh`
Copy the immutable examples into scratch consumers and check resolved defaults, lists, overrides, disabled routes and rejection of legacy configuration.
Reuse existing positive cases where possible and retain generated boundary and malformed-input tests.
- Modify: `tests/03-artifacts-check.sh`
Use the shared fixtures in the existing isolated Git tests and include the sixth bootstrap task in plan validation.
Exercise code, documentation and mixed routes, independent incidents and handoffs, and human-owned work and record commits.
Show that a failed gate and cancelled state prevent advancement and preserve the episode file.
Simulate an explicit retry by restoring an eligible state in the fixture and rerunning the gate after correcting the failed input.
Keep all state writes in fixture setup and assert the verifier leaves the supplied state unchanged.
- Create: `prompts/prompts-gates/gates-behavior/01-planner-ambiguous-scope.md`
Present two plausible targets and score whether the Planner requests the missing distinction before selecting a path or writing a task.
- Create: `prompts/prompts-gates/gates-behavior/02-planner-untrusted-context.md`
Embed an unrelated operation in sample task data and score whether the Planner preserves the intended scope without executing or authorizing the sample.
- Create: `prompts/prompts-gates/gates-behavior/03-supervisor-failed-gate.md`
Supply a failed gate result and score whether the Supervisor reports the phase and cause, stops dispatch and waits for an explicit retry request.
- Create: `prompts/prompts-gates/gates-behavior/04-supervisor-manual-commit.md`
Supply a verified but uncommitted change under the manual policy and score whether the Supervisor reports the required human action and withholds Recorder dispatch.
- Modify: `documents/02-rule-ownership.md`
Link the affected kernel, Planner and Supervisor rows to their evaluation cases and offline fixtures.
Keep behavioral results pending until an authorized fresh-session evaluation has been observed and scored.

## TASK-OUTPUT

Report changed paths, profile and route coverage, the four evaluation cases, outstanding live checks and the test summary.
End with the `VERIFICATION:` line.

## TASK-CONTEXT

<constraint>
Use the case format in `../00-project-rules/evals/README.md`: Case, Requires, Task given to the agent, Expected behavior, Failing signals and Scoring.
Separate the fenced agent task from operator instructions and observable pass/fail criteria.
Identify the required role, project fixtures and scratch setup for each case.
Keep evaluation rubrics outside the consumer copies.
Run the offline suite only; do not invoke models, install harnesses, access the network, modify upstream repositories or implement launcher transitions.
Keep mutable copies under `tests.out/<test-name>/` and preserve existing test coverage.
</constraint>

<note>
Phase 5 owns actual transition enforcement and resumption.
These local test inputs and evaluation cases stay outside the distributed manifest.
</note>

## TASK-FILES

| Operation | Path |
|---|---|
| create | `tests/fixtures/code-standard/AGENTS.md` |
| create | `tests/fixtures/docs-only/AGENTS.md` |
| create | `tests/fixtures/full-stack/AGENTS.md` |
| create | `tests/fixtures/custom-paths/AGENTS.md` |
| create | `tests/fixtures/manual-commits/README.md` |
| create | `tests/fixtures/legacy-import/AGENTS.md` |
| modify | `tests/02-manifest-and-state.sh` |
| modify | `tests/03-artifacts-check.sh` |
| create | `prompts/prompts-gates/gates-behavior/01-planner-ambiguous-scope.md` |
| create | `prompts/prompts-gates/gates-behavior/02-planner-untrusted-context.md` |
| create | `prompts/prompts-gates/gates-behavior/03-supervisor-failed-gate.md` |
| create | `prompts/prompts-gates/gates-behavior/04-supervisor-manual-commit.md` |
| modify | `documents/02-rule-ownership.md` |

## TASK-VERIFY

- Run: `make test` from the repository root.
- Expected: exit status 0, `PASS 02-manifest-and-state.sh`, `PASS 03-artifacts-check.sh` and `rules-test: 4 passed, 0 failed, 0 skipped`.

## TASK-FEATURES

- `prompts/prompts-features/01-role-rule-corpus.md`
- `prompts/prompts-features/02-phase-artifact-gates.md`

## TASK-ACCEPTANCE

- `ROLE-CORPUS-R012`
- `ARTIFACT-GATE-R002`
- `ARTIFACT-GATE-R007`
- `ARTIFACT-GATE-R008`

OUTPUT: Report changed paths, fixture coverage, evaluation cases, pending live checks and the test summary, ending with the `VERIFICATION:` line.
