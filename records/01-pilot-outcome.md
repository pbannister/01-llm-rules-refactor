# Record: Phase 6 single-repository pilot

## Outcome

The offline rehearsal passed on 2026-12-27.
The operator selected `gnome-vcard-integration` for the live pilot and native model preferences for both harnesses.
The preflight resolved `openrouter/~deepseek/deepseek-flash-latest` for the OpenCode Supervisor, Planner, Writer and Recorder.
The OpenCode Implementor and `dsh` headless profile had no model selection.
No live episode or matched legacy task ran during preflight.
Completion, compliance, peak worker context, token counts, elapsed times, model calls, corrections, gate failures, interventions, commit citations and missing artifacts remain unmeasured for the live comparison.

## Decisions

Use detached worktrees in local clones with disposable homes, the [approved pins](../documents/03-candidate-verification.md#phase-6-pilot-candidate--verified-2026-12-27) and `full-stack` for the three routes.
Keep `logs/` private: the checkout created it group-writable and the launcher correctly refused to render there.
Use only direct `rules.lock` and `guidance.lock` files under `skills.in/`.

The skeleton imports `common.in/` through `scripts/tests-run.sh`, the test helper and the skeleton, pin and context checks.
The rehearsal removed automatic imports, provided local test helpers, checked project directories and replaced the project budget check with measurements from the installed launcher.
The first migrated run exposed two remaining dependencies: `common.in/documents` in test 00 and the legacy workflow in test 14.
The corrected fixture checks `skills.in/` and the composed prompts while retaining test 14's synthetic legacy cases.
The skeleton's `make rules`, `clean` and `maturity` targets still refer to legacy imports and need separate rollout review.

The vCard baseline vendors 39 files under the root `rules.lock` instead of importing a directory.
The pilot verified those digests before removing the vendored set in the detached worktree.
It retained project tests and supplied local helpers, a manifest and pin check and a startup budget check.
Both fixtures ran the old pin check and validators 09, 10 and 13 in disposable legacy copies with current project inputs and original legacy entry points.
Those checks cover the legacy format; the installed bootstrap checks the new manifest and cached payloads separately.
The compatibility and budget helpers depend on the disposable test environment and are not a fleet migration package.

## Verification

Verified 2026-12-27: `make test-live` passed for both approved archives.
`sh tests/03-artifacts-check.sh` and `sh tests/04-harness-launch.sh` passed with synthetic consumers, including 42 accepted and 33 rejected launcher combinations.
In a separate cache copy, deleting or modifying the Writer module or guidance checklist caused all four injected failures to be rejected; restoring each file restored successful startup.

Verified 2026-12-27: `make test` exited zero for every final fixture below.
The three legacy validator scripts ran inside the migrated pin test, accounting for the difference in top-level counts.
Reverting each pair of setup commits in an independent worktree restored its original Git tree ID before the rollback suite ran.

| Consumer | Legacy | Migrated | Legacy validator cases | Rollback |
|---|---:|---:|---|---:|
| `00-project-skeleton` | 14 | 11 | 56 rejected, 8 accepted | 14 |
| `gnome-vcard-integration` | 23 | 20 | 54 rejected, 7 accepted | 23 |

Verified 2026-12-27: the vCard legacy startup baseline was 41,660 bytes including `AGENTS.md`.
Both adapters produced byte-identical prompts across 17 eligible profile and role/pass combinations without overlays.
`code-standard` and `full-stack` supported all rows; `docs-only` excluded the Implementor.
Every total includes 2,046 kernel bytes and 161 project bytes.

| Role | Role bytes | Guidance bytes | Total bytes |
|---|---:|---:|---:|
| Supervisor | 3,032 | 0 | 5,239 |
| Planner | 7,846 | 0 | 10,053 |
| Implementor | 9,417 | 0 | 11,624 |
| Writer pass 1 | 7,456 | 0 | 9,663 |
| Writer pass 2 | 7,456 | 58,922 | 68,585 |
| Recorder | 4,429 | 0 | 6,636 |

Proposed review thresholds for these unextended profiles are 12 KiB per ordinary worker and 72 KiB for Writer pass 2, rounded above the observed maxima.
Measure optional overlays separately before setting enforced limits.
Startup bytes exclude task messages, tool results and conversation history.
Local rehearsal helpers, profile counts and test transcripts are retained under ignored `logs/phase6-2026-12-27/`.

## Commits

- Framework `2e3d421` Use agent-project-rules identifiers for OpenCode agents and dsh web presets (Task 42)
- Skeleton baseline `0f691fc` chore: re-pin shared rules v2026-12-19.1 and apply the helper and structure lessons
- Skeleton isolated clone `932a5f3` Prepare isolated cache-only compatibility fixture
- Skeleton isolated clone `66383a3` Check cache layout and measure composed startup context
- vCard baseline `d56fee8` fix: clear the tab title selection in the viewer
- vCard isolated clone `0b0e51f` Prepare isolated cache-only compatibility fixture
- vCard isolated clone `6b04f19` Measure cache-only startup context in vCard fixture
