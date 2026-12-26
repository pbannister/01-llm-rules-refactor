# 01-llm-rules-refactor

Multi-role refactoring of the shared LLM rules corpus (`00-project-rules`), bridging shared writing guidance (`00-guidance-writing`), deterministic shell phase gates, and startup rule injection for OpenCode V2 and DeepSeek Harness (`dsh`).

## Start here

- **For humans:** Read [`documents/01-plan-start.md`](documents/01-plan-start.md) for the problem statement, role-isolated architecture, phase gates, harness adapters, and seven-phase roadmap.
- **For LLM coding sessions:** Read [`AGENTS.md`](AGENTS.md) and [`01-plan.md`](01-plan.md), then execute the authorized task under `prompts/tasks/` tracked in [`TODO.md`](TODO.md).

## Top-level map

- `01-plan.md` — operational bootstrap instructions driving initial LLM refactoring sessions.
- `AGENTS.md` — coding-agent orientation entry point; defines no rule of its own.
- `README.md` — this project overview.
- `TODO.md` — ordered backlog and completed work log.
- `LICENSE` — MIT license.
- `documents/` — human-consumption design and architecture documents (`01-plan-start.md`).
- `prompts/` — local project rules (`10-project.md`), glossary (`common/03-glossary.md`), features (`features/`), tasks (`tasks/`), and episode plans (`episodes/`).
- `records/` — episode outcome, incident, and handoff records.
- `logs/` — gitignored test and harness execution logs.
- `tests.out/` — gitignored per-test working directories.

Directories added as Phases 1 through 5 land (declared in `prompts/10-project.md`):

- `common/` — shared safety/scope/output kernel (`00-rules-kernel.md`).
- `roles/` — mutually exclusive role modules (`00-rules-supervisor.md`, `10-rules-planner.md`, `20-rules-implementor.md`, `30-rules-writer.md`, `40-rules-recorder.md`).
- `profiles/` — named role bundles (`code-standard.yaml`, `docs-only.yaml`, `full-stack.yaml`).
- `capabilities/` and `flavors/` — conditional project overlays.
- `adapters/` — OpenCode V2 and `dsh` configuration templates.
- `scripts/` — `artifacts-check.sh`, `manifest-parse.sh`, `episode-read.sh`, `rules-compose.sh`, `bundle-resolve.sh`, and `episode-state.sh`.
- `bin/` — `harness-launch.sh` startup injector.
- `tools/` and `tests/` — repository test runner, bundle tooling, and portable test suite.

## Named skill bundles

Consumer projects pin each required bundle in `skills.in/<name>.lock`.
All profiles use `skills.in/rules.lock`; writing routes and profiles with mandatory writing support also use `skills.in/guidance.lock`.
The planned bootstrap at `$HOME/.local/bin/harness-launch` verifies the pinned rules bundle before running its launcher.
The default cache is `$HOME/.cache/project-skills/skill-<name>-v<version>/`.
Only explicit local imports use `skills.in/skill-<name>-v<version>/`.
The root `.gitignore` keeps imported payloads out of Git while allowing direct lockfiles.
See [the bundle contract](prompts/features/03-harness-startup-injection.md#named-skill-bundles) and [restricted YAML grammar](prompts/features/02-phase-artifact-gates.md#schema-1-restricted-yaml).

## Project settings

- Phases 1–5 build and test the framework with consumer fixtures; the Phase 6 pilot applies operational gates to a consumer worktree.
- Automatic task commits are disabled during bootstrap unless requested by the task or human reviewer.
    Planning commits are independent; authorized TODO completion accompanies the final work commit and the outcome follows in a separate commit citing that work.

## Canonical root files

- `README.md`
- `AGENTS.md`
- `01-plan.md`
- `TODO.md`
- `LICENSE`
- `.gitignore`
- `Makefile` (created in Task 01)
- `MANIFEST` (created in Task 01)

## License

MIT.
See [LICENSE](LICENSE).
