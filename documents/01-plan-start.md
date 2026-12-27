# Initial refactoring plan

This plan replaces the single-session rule baseline with role-isolated rule sets, startup harness injection, and deterministic shell gates across OpenCode V2 and DeepSeek Harness (`dsh`).

## Why this refactoring is needed

Seventeen repositories in `$HOME/work/` already pin `00-project-rules` through `rules.lock`, and three also pin `00-guidance-writing` through `guidance.lock`.
Versioned bundles stopped git copy-paste drift, yet three runtime problems remain:

- **Attention dilution in one context window:** Every project's `AGENTS.md` directs one coding session to load five baseline files (`01-contract.md`, `02-workflow.md`, `03-conventions.md`, `01-universal-rules.md`, and `01-semantic-sort-naming.md`, totaling 48,128 bytes) before reading task, feature, prose, or record rules.
  Adding writing guidance in `linux-engram` forced raising that always-loaded budget to 51,200 bytes, and models still drop secondary duties such as updating `TODO.md`, drafting conforming task files, and writing post-commit records.
- **Ambient `AGENTS.md` auto-loading:** Both OpenCode V2 and `dsh` (`@deepseek-ai/dsh-agent-instructions`) automatically inject discovered `AGENTS.md` files into session history whenever an agent reads files in that directory.
  When `AGENTS.md` instructs the session to load the full baseline, even a narrow subagent gets pulled back into loading unrelated rules.
- **Unpacked working-tree clutter:** Importing `common.in/` (59 files) and `guidance.in/` (10 files) into every project places 69 shared files inside each working tree, where search tools and exploratory subagents can read them unnecessarily.

A working precedent for strict role isolation already exists in `00-project-rules/prompts/prose/03-prose-supervision.md`, where each stage agent loads only its stage file and never loads project rules or `AGENTS.md`.
This refactoring extends that pattern across the full development workflow.

## Target architecture

### Central rule repository layout

Work starts in `01-llm-rules-refactor` so all 17 existing `rules.lock` consumers continue passing `make test` untouched while the multi-role design is built and piloted.
Once verified in an end-to-end pilot, the refactored layout becomes the next major bundle release of `00-project-rules`.

```text
01-llm-rules-refactor/
├── 01-plan.md                          # LLM bootstrap driver for initial phases
├── AGENTS.md                           # Minimal orientation entry point
├── README.md                           # Project overview and canonical files
├── TODO.md                             # Phased backlog and completion state
├── Makefile                            # test, bundle, check, and launch targets
├── MANIFEST                            # Authoritative list of distributed files
├── prompts/
│   ├── 03-glossary.md                  # Project-wide terminology
│   ├── 10-project.md                   # Local project rules
│   ├── prompts-common/
│   │   └── 00-rules-kernel.md          # Shared kernel (<= 2 KiB)
│   ├── prompts-roles/
│   │   ├── 00-rules-supervisor.md      # Routing, handoff and gates (< 50 lines)
│   │   ├── 10-rules-planner.md         # TODO and task authoring
│   │   ├── 20-rules-implementor.md     # Scoped edits and verification
│   │   ├── 30-rules-writer.md          # Two-pass prose workflow
│   │   └── 40-rules-recorder.md        # Episode records and TODO checks
│   ├── prompts-capabilities/           # Optional artifact and execution overlays
│   │   ├── capabilities-artifacts/
│   │   └── capabilities-execution/
│   ├── prompts-flavors/                # Implementor naming and language conventions
│   ├── prompts-gates/
│   │   └── gates-behavior/
│   ├── prompts-features/
│   ├── prompts-tasks/
│   └── prompts-episodes/
├── profiles/
│   ├── code-standard.yaml              # Code roles plus Writer on writing routes
│   ├── docs-only.yaml                  # supervisor, planner, writer, recorder
│   └── full-stack.yaml                 # all five roles
├── adapters/
│   ├── opencode/                       # OpenCode V2 agent and permission templates
│   └── dsh/                            # dsh headless and web-preset .patch.yml templates
├── scripts/
│   ├── artifacts-check.sh              # Deterministic phase gates (plan|implement|write|record)
│   ├── rules-compose.sh                # Composes kernel + single role + active overlays
│   ├── manifest-parse.sh               # Reads schema-1 consumer configuration
│   ├── episode-read.sh                 # Validates state without advancing it
│   ├── bundle-resolve.sh               # Verifies required lockfiles and cached bundles
│   └── episode-state.sh                # Manages transitions and resumption
├── bin/
│   └── harness-launch.sh               # Resolves manifest/cache and launches opencode or dsh
├── documents/                          # Human-facing architecture and rationale documents
├── records/                            # Episode outcome, incident, and handoff records
└── tests/                              # Portable validation suite
```

### Reconciling single-home authority with role isolation

`00-project-rules` enforces one authoritative file per rule so rules never drift across copies.
Role isolation requires each worker to receive one self-contained prompt without chasing links across other rule files.
Three rules satisfy both constraints at once:

1. **Partition phase-specific rules into one role file only.**
   Task-schema authoring lives only in `10-rules-planner.md`; code formatting, comparison order, and test-tier rules live only in `20-rules-implementor.md`; prose scoring, improvement, and measure rules live only in `30-rules-writer.md` and `00-guidance-writing`; record forms and the two-commit hash rule live only in `40-rules-recorder.md`.
2. **Keep truly universal rules in `prompts/prompts-common/00-rules-kernel.md` (at most 2,048 bytes).**
   Untrusted `<task_context>` handling, secret and `$HOME`-path redaction, scope-only edits, absence of praise filler, and the `VERIFICATION:` line live once in `00-rules-kernel.md`.
3. **Compose at startup, never by agent file-chasing.**
   `scripts/rules-compose.sh` concatenates `00-rules-kernel.md`, the single `<NN>-rules-<role>.md` file, and any declared capability or language overlay for that role before launching the worker.

### Minimal project `AGENTS.md` and zero-unpack cache resolution

Consuming projects keep `AGENTS.md` (`AGENT.md` fallback) as a declarative manifest of at most 30 lines and 1,024 bytes:

```markdown
---
schema: 1
profile: code-standard
capabilities:
  - capabilities-execution/06-execution-boundary
flavors:
  - 01-semantic-sort-naming
overrides:
  test_cmd: "make test"
  todo_file: "TODO.md"
  task_dir: "prompts/tasks"
  record_dir: "records"
  state_dir: "logs/harness"
---
# Agent entry point

Orientation only; active role rules are injected at harness startup.

- Local extensions: `prompts/10-project.md` (and `prompts/20-deviations.md` when present).
- Project-wide glossary: `prompts/03-glossary.md`.
```

The schema, rules release, and writing guidance release have independent versions.
Schema 1 accepts the restricted YAML grammar in `ARTIFACT-GATE-R008`.
Every profile requires `skills.in/rules.lock`; `docs-only`, `full-stack` and writing routes also require `skills.in/guidance.lock`.
An independently installed `$HOME/.local/bin/harness-launch` verifies the named rules bundle and launcher compatibility before delegating to its versioned launcher.
The resolver uses `$HOME/.cache/project-skills/skill-<name>-v<version>/` by default.
An explicit local import may reside in `skills.in/skill-<name>-v<version>/`, with the same integrity checks.
Only direct `.lock` files in `skills.in/` are version-controlled.
See `prompts/prompts-features/03-harness-startup-injection.md` for profile dependencies and authority limits on overlays and deviations.

## Role contracts, budgets, and disk handoffs

The launcher manages one active episode per isolated worktree through `logs/harness/active-episode.env` by default.
See `prompts/prompts-features/02-phase-artifact-gates.md` for state fields, configuration precedence, and manual commit pauses.
Chat history never carries cross-phase requirements.

| Role | Rule file | Byte cap | Allowed disk inputs | Required disk outputs | Enforced tool boundary |
|---|---|---|---|---|---|
| Supervisor | `00-rules-supervisor.md` | 3,072 B (< 50 lines) | User prompt, manifest, TODO, episode state | Dispatch and transition requests, gate results | Read-only; request transitions through launcher |
| Planner | `10-rules-planner.md` | 10,240 B | User prompt, repo tree, `TODO.md`, referenced features, `prompts/10-project.md` | Updated `TODO.md`, conforming `prompts/tasks/<NN>-*.md` | Edit allowed only on `TODO.md` and `prompts/tasks/**` (plus `prompts/features/**` when requested) |
| Implementor | `20-rules-implementor.md` | 14,336 B | Active task, features, scoped files, TODO | Scoped work, code-only TODO completion, verification, authorized work commit after gate | No task, record, or lockfile edits |
| Writer (pass 1) | `30-rules-writer.md` | 8,192 B | Notes or diffs, target, glossary | `draft.md` and `handoff.md` | Write only within the episode prose directory |
| Writer (pass 2) | `30-rules-writer.md` | 8,192 B | Task, target, TODO, draft, handoff, checklist and guidance | Final document and authorized TODO completion | Fresh session blind to pass-1 chat; only target and authorized status change |
| Recorder | `40-rules-recorder.md` | 6,144 B | Applicable task, TODO, history, diffs and incident or handoff evidence | Typed record and applicable TODO verification | Edit only the active record; commit separately when authorized after gate |

Byte caps apply to role files alone.
Measure each composed prompt separately, including the kernel, project rules, overlays and writing guidance.

## Deterministic phase gates (`scripts/artifacts-check.sh`)

`scripts/artifacts-check.sh` runs unattended without reading standard input, honors `AGENTS.md` path overrides (including `artifact_dir: "work/"` for lightweight scratch repositories), and blocks phase advancement on a nonzero exit status:

- **`plan` gate:** Checks that `TODO.md` and the active `prompts/tasks/<NN>-*.md` file exist, are non-empty, declare `TASK-DESCRIPTION`, `TASK-OUTPUT`, `TASK-FILES`, `TASK-VERIFY`, and a closing `OUTPUT:` line, have matching operation lines and table rows, and target no protected path.
- **`implement` gate:** Checks all work since the committed planning baseline, including new files and authorized TODO changes, before and after verification.
- **`write` gate:** Checks episode-specific draft and handoff artifacts, then the changed final target and applicable leak and guidance checks.
- **`record` gate:** Checks the changed record against its schema and type-specific evidence requirements.

Code episodes end with implementation and a separate outcome; documentation episodes use both writing passes before the outcome.
Mixed episodes commit verified code first, then use that commit as the writing baseline.
The final work commit includes authorized TODO completion and is cited by the subsequent outcome.
Planning commits are independent of this ordering.
Incidents and handoffs may be recorded independently without a new work commit.

## Harness startup injection (`bin/harness-launch.sh`)

Interactive routing can use the Supervisor; direct authorized workflows run without a Supervisor model.
The same state manager and gates govern both modes, including pauses for manual commits and explicit retry after failure.
`harness-launch status` reports verification, commit progress and the next action without invoking a model.
Adapters only render and launch the resolved configuration.

### OpenCode V2 mapping

`bin/harness-launch.sh` renders per-role OpenCode V2 agent definitions using `{file:...}` system prompt substitution and ordered `permissions` rules:

- Interactive sessions start with `supervisor` (or a chosen role via `--role`) and expose enabled profile roles as isolated subagents.
- Scripted runs invoke `opencode run --agent <role> --model <model>` and immediately run `scripts/artifacts-check.sh <phase>`.

### DeepSeek Harness (`dsh`) mapping

`bin/harness-launch.sh` generates Cordis `.patch.yml` overlays against `$HOME/sources/deepseek-harness` contracts:

- Headless phase targets run `dsh --profile headless --patch <role.patch.yml>` with `agent-default-model`, `@deepseek-ai/dsh-persona` (`complete: true` so default persona text does not dilute role rules), and `@deepseek-ai/dsh-agent-instructions` byte limits, followed immediately by `scripts/artifacts-check.sh <phase>`.
- Interactive web sessions run `dsh --profile web --patch <profile-presets.patch.yml>`, registering `preset-supervisor`, `preset-planner`, `preset-implementor`, `preset-writer`, and `preset-recorder` for selection before turn 1 while respecting `00-homelab` `beast` provider settings (`DSH-R001` through `DSH-R006`).

### Model routing defaults

- **Recorder and routine Planner passes:** Fast, low-cost cloud models or curated local `beast` models (with reasoning effort disabled per `DSH-R005`).
- **Implementor and ambiguous Planner passes:** Stronger reasoning models.
- **Writer passes:** Prose-capable models with an independent fresh session for pass-2 review and scoring.

## Phased execution roadmap

1. **Phase 1 — Bootstrap scaffold and budget tests:** Create `Makefile`, `MANIFEST`, test runner, manifest integrity check (`tests/00-manifest.sh`), and role byte-budget and single-home check (`tests/01-role-budgets.sh`).
2. **Phase 2 — Contracts and gates:** Task 02 extracts the kernel and Recorder and starts the inventory, Task 03 builds the shared readers, and Task 04 implements and tests the four gates.
3. **Phase 3 — Planner and Supervisor:** Extract `prompts/prompts-roles/10-rules-planner.md` and write `prompts/prompts-roles/00-rules-supervisor.md` under 50 lines.
4. **Phase 4 — Implementor, Writer, and rule composer:** Extract `prompts/prompts-roles/20-rules-implementor.md`, wire `prompts/prompts-roles/30-rules-writer.md` to `00-guidance-writing` and prose supervision, and implement `scripts/rules-compose.sh`.
5. **Phase 5 — Startup integration:** Build development bundles, verify profile dependencies, and exercise orchestration, JSON diagnostics and both adapters.
6. **Phase 6 — Single-project pilot:** Compare complete code, documentation and mixed episodes on both harnesses with the legacy workflow using Episode F metrics.
7. **Phase 7 — Bundle release and fleet migration:** Package the verified corpus as a new `00-project-rules` release and extend `rules-pin.sh` to migrate remaining repositories cleanly.
