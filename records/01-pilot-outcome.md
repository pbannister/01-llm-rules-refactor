# Record: Phase 6 single-repository pilot

## Outcome

**Episode F failed acceptance on 2026-12-28.** All six multi-role attempts stopped before a valid record commit. Four of six legacy attempts reached a scoped work commit. The legacy path ended at that earlier milestone. See the [live comparison](#live-comparison--2026-12-28) for the different checks and failure causes.

The offline rehearsal passed on 2026-12-27.
The operator selected `gnome-vcard-integration` for the live pilot and native model preferences for both harnesses.
The preflight resolved `openrouter/~deepseek/deepseek-flash-latest` for the OpenCode Supervisor, Planner, Writer and Recorder.
The OpenCode Implementor and `dsh` headless profile had no model selection.
No live episode or matched legacy task ran during preflight.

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

## Live comparison — 2026-12-28

### Design

Task 66 used twelve detached worktrees derived from `d56fee8` in separate local clones. The pinned worktrees also included `0b0e51f` and `6b04f19`, the minimal `full-stack` manifest, rules `2026-12-27.8` and guidance `2026-12-27.1`. Each disposable home had its own cache. Only the two lock files occupied `skills.in/`. The consumer leak checker normally requires paths; the pilot supplied defaults for the status script, its test, TODO, task, guide and outcome when the launcher called it without arguments. This adaptation covers this task family only.

Each task was precommitted, with byte-identical task text across its four worktrees. The launcher verified each pinned plan. The legacy control used one worker with the six mandatory startup files, scoped file tools, external tests and an operator-controlled commit. The pinned workflow used the installed launcher with native role permissions, fresh processes, and separate verification and commit steps. An external driver checked paths, TODO edits and task-specific assertions at commit pauses. No human acceptance was automated.

| Task | Required change | Legacy plan | Pinned plan |
|---|---|---|---|
| Code | `status.sh --help`, even without logs, and regression coverage | `44ac35b` | `44f7711` |
| Documentation | Explain `--quiet`, project directory and missing versus failing log | `00d90d6` | `aea3bb2` |
| Mixed | Add `--no-git` as a tested alias for `--quiet` and document both | `448ff10` | `9a010a4` |

Workers used [the same clients, models and relay limits as case 19](../documents/22-writing-comparison.md#method). Model processes ran in network namespaces with a local bridge; provider credentials stayed outside. No corrective prompts, human interventions or replacement sessions in any row. Runs overlapped. The comparisons include different orchestration, permissions, verification and provider behavior, with one observation per cell. They cannot isolate instruction quality or predict success rates.

### Results

Peak is the largest reported input in tokens. Total input and output sum provider usage across worker calls. Exact internal context occupancy is unknown. Seconds sum timed launches, including relay and launcher gates. External suites, setup, commits and pauses are excluded. Whole-episode elapsed time is unknown. USD is the conservative ledger allocation on settled requests; billed totals are unknown. A failed check counts once at the stopping stage.

| Harness | Task | Workflow | Prompt bytes | Peak | Input | Output | Calls | Seconds | USD | Failed checks | Last result |
|---|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---|
| OpenCode | Code | Legacy | 41665 | 29368 | 87966 | 1916 | 4 | 32.48 | 0.047816 | 0 | Work `3fda9c6` |
| OpenCode | Code | Pinned | 11624 | 19708 | 86435 | 3307 | 7 | 81.85 | 0.049834 | 1 | Viewer |
| dsh | Code | Legacy | 41665 | 57166 | 853773 | 3152 | 21 | 33.45 | 0.259923 | 1 | Viewer |
| dsh | Code | Pinned | 11624 | 25778 | 275787 | 2621 | 15 | 83.51 | 0.085888 | 1 | Viewer |
| OpenCode | Documentation | Legacy | 41665 | 21789 | 102173 | 1625 | 6 | 44.54 | 0.054338 | 0 | Work `32d48e9` |
| OpenCode | Documentation | Pinned | 9663 | ≥32576 | ≥215768 | ≥11612 | 14 | 79.32 | 0.131112 | 0 | HTTP 429 |
| dsh | Documentation | Legacy | 41665 | 25822 | 238687 | 2106 | 11 | 20.39 | 0.074138 | 0 | Work `35787ab` |
| dsh | Documentation | Pinned | 84884 | 38002 | 950385 | 10817 | 49 | 91.13 | 0.298116 | 1 | Record citation |
| OpenCode | Mixed | Legacy | 41665 | 21781 | 86801 | 2621 | 5 | 55.08 | 0.048644 | 0 | Work `5b22734` |
| OpenCode | Mixed | Pinned | 11624 | 16075 | 82021 | 1838 | 7 | 66.54 | 0.044687 | 1 | Viewer |
| dsh | Mixed | Legacy | 41665 | 34800 | 399444 | 2532 | 15 | 26.58 | 0.122877 | 1 | TODO check |
| dsh | Mixed | Pinned | 11624 | 24798 | 341297 | 3543 | 18 | 90.30 | 0.106649 | 1 | Viewer |

The 14th OpenCode documentation call returned HTTP 429 with no usable usage. Its USD 0.535 reservation remains open. Across Tasks 65 and 66, 264 settled requests account for USD 1.916046. Including the reservation and USD 0.085132 previously committed gives USD 2.536178 against the USD 10 allowance. Private `logs/episode-f-SHPeaFDI/` holds call summaries, snapshots, task texts, test logs, driver copies and Git bundles based on `d56fee8`. No missing call was imputed as zero usage.

### Compliance and stopping points

- All four code outputs printed usage with `--quiet` and `PROJECT_DIR` and exited 0 on an empty project. All four mixed outputs produced identical status output for both flags. All eight included regression edits. Test 12 passed in all eleven suites that ran. Both legacy documentation guides distinguish no log from a failing suite. Structural checks alone cannot establish editorial quality.
- All four pinned implementations failed test 95 waiting for the Ada Lovelace window. Legacy dsh code failed the absent-file window check. Separate unchanged legacy and migrated fixtures passed test 95 serially. The test chooses among eight X displays and checks window timing; contention is plausible but unproven. Serialize future GUI checks and retain display diagnostics. None of these stopped runs produced a work commit or outcome.
- In mixed dsh, the Implementor also created the guide assigned to the Writer. It was task-declared, so the initial scope check allowed it. The phase assignment was breached. OpenCode left the guide untouched. Neither mixed run reached writing, checked off the task, or produced a draft and handoff. Snapshot comparisons found no other project changes outside assigned paths. Generated trees were excluded.
- Legacy dsh mixed passed its suite but moved the checked item into Recently Completed and added detail. The external check required an in-place checkbox change. Preserve the failed check separately from interpretation of the task wording. The other four successful legacy worktrees ended clean. Legacy had no independent record stage.
- Pinned OpenCode documentation left a draft only. The provider interruption preceded handoff, verification, final guide, TODO update and record. Pinned dsh completed two fresh Writer passes, passed guidance, leak and consumer checks, and committed `65d7c19daa5c917ad0ab878ebd0093312597b489`. Its Recorder cited that exact hash and the plan, but wrapped each description onto another line. The validator parses every nonblank line in Commits as a citation. It rejected the continuation and left the record uncommitted. Clarify the one-line constraint or test continuation handling before another trial.
- The dsh guide correctly distinguishes exit codes but claims every output line starts with `==`. The script emits blank and indented lines. Its suggested `grep -q '0 failure(s)'` also matches `10 failure(s)`. These are content defects missed by the passing writing checks.

### Startup budgets and controls

The six legacy components in load order were 2,320, 12,195, 11,101, 9,183, 3,247 and 3,614 bytes plus five newline separators. Each pinned prompt included 2,046 kernel and 161 project bytes. The per-role table above still applies except Supervisor now uses 2,994 role bytes (5,201 total). Additional role/total bytes were project reviewer 1,023/3,230, prose writer 734/2,941, prose reviewer 1,370/62,499 and prose editor 978/62,107. The last two include the same 58,922 guidance bytes as Writer pass 2. The dsh documentation total combines 9,663 + 68,585 + 6,636. Startup savings in one role therefore do not establish a lower episode cost.

Both adapters produced identical prompt bytes across 29 eligible combinations. For `code-standard`, `docs-only` and `full-stack`, propose review at 12 KiB for ordinary prompts, 64 KiB for prose review/editing and 72 KiB for Writer pass 2. Exclude Implementor on `docs-only`. Keep these thresholds advisory pending measurement with overlays.

Verified 2026-12-28: legacy preflight passed 23 tests and each migrated task preflight passed 20. Each harness rejected missing and altered Writer and guidance files in an isolated cache (eight injected rejections). Restored pins verified. A separate detached rollback from the pinned code plan to `d56fee8` passed 23 tests with a clean tree. The portable and native fixture suites exercise additional negative paths independently; unreached live gates remain unverified. Keep Phase 7 on hold.

## Commits

- Framework `2e3d421` Use agent-project-rules identifiers for OpenCode agents and dsh web presets (Task 42)
- Skeleton baseline `0f691fc` chore: re-pin shared rules v2026-12-19.1 and apply the helper and structure lessons
- Skeleton isolated clone `932a5f3` Prepare isolated cache-only compatibility fixture
- Skeleton isolated clone `66383a3` Check cache layout and measure composed startup context
- vCard baseline `d56fee8` fix: clear the tab title selection in the viewer
- vCard isolated clone `0b0e51f` Prepare isolated cache-only compatibility fixture
- vCard isolated clone `6b04f19` Measure cache-only startup context in vCard fixture
