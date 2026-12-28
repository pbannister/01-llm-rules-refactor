# Task: Dispatch independent project and prose reviews

## TASK-DESCRIPTION

- Create: `prompts/prompts-roles/50-rules-project-reviewer.md`
- Modify: `prompts/prompts-roles/00-rules-supervisor.md`
Define optional project review before outcome recording and independent split writing.
- Create: `guidance-dev/agents/prose-writer.md`
- Create: `guidance-dev/agents/prose-reviewer.md`
- Create: `guidance-dev/agents/prose-editor.md`
- Modify: `tools/prepare-candidates.sh`
Stage specialist instructions separately from rules in a reproducible local guidance candidate.
- Modify: `MANIFEST`
- Modify: `scripts/profile-resolve.sh`
- Modify: `scripts/rules-compose.sh`
- Modify: `bin/harness-launch.sh`
- Modify: `adapters/opencode/render.sh`
Choose one eligible verified module and restrict reviewers to their assigned reports.
- Create: `scripts/review_evidence.py`
- Modify: `scripts/artifacts-check.sh`
- Modify: `scripts/episode-read.sh`
- Modify: `scripts/episode-state.sh`
- Modify: `scripts/episode_workflow.py`
Bind evidence to the active episode and require independent review before split editing, including revalidation at commit time.
- Modify: `tests/01-role-budgets.sh`
- Modify: `tests/03-artifacts-check.sh`
- Modify: `tests/04-harness-launch.sh`
- Modify: `tests/dsh-integration.sh`
- Modify: `tests/opencode-integration.sh`
Check plans, role budgets, prompt isolation, report permissions, failures, retries and preserved two-pass behavior.
- Modify: `README.md`
- Modify: `prompts/10-project.md`
- Modify: `prompts/prompts-features/02-phase-artifact-gates.md`
- Modify: `prompts/prompts-features/03-harness-startup-injection.md`
Document the optional workflow, ownership, budgets and adoption prerequisites.

## TASK-OUTPUT

Report implementation and verification separately from release and behavioral acceptance.

## TASK-CONTEXT

<constraint>
Preserve existing pins and upstream repositories.
Keep the pilot paused and use isolated scripted providers only.
</constraint>

## TASK-FILES

| Operation | Path |
|---|---|
| create | `prompts/prompts-roles/50-rules-project-reviewer.md` |
| modify | `prompts/prompts-roles/00-rules-supervisor.md` |
| create | `guidance-dev/agents/prose-writer.md` |
| create | `guidance-dev/agents/prose-reviewer.md` |
| create | `guidance-dev/agents/prose-editor.md` |
| modify | `tools/prepare-candidates.sh` |
| modify | `MANIFEST` |
| modify | `scripts/profile-resolve.sh` |
| modify | `scripts/rules-compose.sh` |
| modify | `bin/harness-launch.sh` |
| modify | `adapters/opencode/render.sh` |
| create | `scripts/review_evidence.py` |
| modify | `scripts/artifacts-check.sh` |
| modify | `scripts/episode-read.sh` |
| modify | `scripts/episode-state.sh` |
| modify | `scripts/episode_workflow.py` |
| modify | `tests/01-role-budgets.sh` |
| modify | `tests/03-artifacts-check.sh` |
| modify | `tests/04-harness-launch.sh` |
| modify | `tests/dsh-integration.sh` |
| modify | `tests/opencode-integration.sh` |
| modify | `README.md` |
| modify | `prompts/10-project.md` |
| modify | `prompts/prompts-features/02-phase-artifact-gates.md` |
| modify | `prompts/prompts-features/03-harness-startup-injection.md` |

## TASK-VERIFY

- Run: `make test` and `make test-integration`.
- Expected: both exit 0, including 72 combinations covering both Writer configurations and all other agents.
- Run: `sh tools/prepare-candidates.sh 2026-12-27.5 2026-12-23.3 --prose-dev 2026-12-27.1` from the committed source.
- Expected: duplicate builds match and the separate guidance candidate contains three specialist modules.

## TASK-FEATURES

- `prompts/prompts-features/02-phase-artifact-gates.md`
- `prompts/prompts-features/03-harness-startup-injection.md`

## TASK-ACCEPTANCE

- `ARTIFACT-GATE-R005`
- `ARTIFACT-GATE-R007`
- `HARNESS-INJECT-R005`
- `HARNESS-INJECT-R006`
- `HARNESS-INJECT-R007`

OUTPUT: Report implementation, verification and pending acceptance, ending with the `VERIFICATION:` line.
