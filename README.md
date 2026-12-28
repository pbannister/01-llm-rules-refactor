# 01-llm-rules-refactor

Multi-role refactoring of the shared LLM rules corpus (`00-project-rules`), bridging shared writing guidance (`00-guidance-writing`), deterministic shell phase gates, and startup rule injection for OpenCode V2 and DeepSeek Harness (`dsh`).

## Start here

- **For harness evaluation:** [Comparing role execution](documents/08-harness-comparison.md) surveys open-source role patterns and proposes controls for tool, prompt and version changes.
- **For interface design reviews:** Use the [walkthrough worksheet](interface-dev/checklist/interface-checklist.md) and [design guidance](interface-dev/README.md) to trace a person's goal through decisions, feedback, recovery and a verifiable outcome.
    The [reviewer proposal](documents/05-interface-review.md) includes a worked example for the facilitator.
- **For humans:** Read [`documents/01-plan-start.md`](documents/01-plan-start.md) for the problem statement, role-isolated architecture, phase gates, harness adapters, and seven-phase roadmap.
- **For LLM coding sessions:** Read [`AGENTS.md`](AGENTS.md) and [`01-plan.md`](01-plan.md), then execute the authorized task under `prompts/prompts-tasks/` tracked in [`TODO.md`](TODO.md).

## Top-level map

- `01-plan.md` — operational bootstrap instructions driving initial LLM refactoring sessions.
- `AGENTS.md` — coding-agent orientation entry point; defines no rule of its own.
- `README.md` — this project overview.
- `TODO.md` — ordered backlog and completed work log.
- `LICENSE` — MIT license.
- `documents/` — human-consumption design and architecture documents (`01-plan-start.md`).
- `prompts/` — project-wide glossary (`03-glossary.md`), local project rules (`10-project.md`), features (`prompts-features/`), tasks (`prompts-tasks/`), and episode plans (`prompts-episodes/`).
- `records/` — episode outcome, incident, and handoff records.
- `logs/` — gitignored test and harness execution logs.
- `tests.out/` — gitignored per-test working directories.

Directories added as Phases 1 through 5 land (declared in `prompts/10-project.md`):

- `prompts/prompts-common/` — shared safety/scope/output kernel (`00-rules-kernel.md`).
- `prompts/prompts-roles/` — mutually exclusive role modules (`00-rules-supervisor.md`, `10-rules-planner.md`, `20-rules-implementor.md`, `30-rules-writer.md`, `40-rules-recorder.md`).
- `profiles/` — named role bundles (`code-standard.yaml`, `docs-only.yaml`, `full-stack.yaml`).
- `prompts/prompts-capabilities/` and `prompts/prompts-flavors/` — conditional project overlays.
- [prompts/prompts-gates/](prompts/prompts-gates/README.md) — gate index, naming conventions and [human-scored behavioral cases](prompts/prompts-gates/gates-behavior/README.md).
- `adapters/` — OpenCode V2 and `dsh` configuration templates.
- `scripts/` — `artifacts-check.sh`, `manifest-parse.sh`, `episode-read.sh`, `profile-resolve.sh`, `rules-compose.sh`, `bundle-resolve.sh`, and `episode-state.sh`.
- `bin/` — `harness-launch.sh` startup injector.
- `tools/` and `tests/` — repository test runner, bundle tooling, and portable test suite.

## Verification targets

- `make test` runs the portable offline suites, including packaged launcher tests with fixture workers.
- `make test-integration` requires OpenCode V2 and `dsh` on `PATH` and permission to bind loopback ports.
    It runs headless, OpenCode terminal and `dsh` web sessions against scripted responses in disposable Git worktrees and HOME directories.
    The terminal test requires a POSIX pseudo-terminal and runs unattended.
    It exercises the actual file tools without using operator credentials or a paid model.
- `make test-live` checks two operator-supplied release archives against approved `skills.in/rules.lock` and `skills.in/guidance.lock` files in `RELEASE_PROJECT`.
    It verifies cold installs and unchanged warm caches in a temporary HOME.
    It does not invoke a model.
- `make test-all` runs the portable and integration checks followed by the same opt-in release check.
    Missing approval or release inputs cause failure.

After reviewing both pins and archives, scope approval to one command:

```sh
APPROVE_RELEASE_TEST=yes RELEASE_PROJECT="$consumer" \
  RULES_ARCHIVE="$rules_archive" GUIDANCE_ARCHIVE="$guidance_archive" make test-live
```

Writer case 07 needs separate authorization and human scoring after real release verification.

## Named skill bundles

Consumer projects pin each required bundle in `skills.in/<name>.lock`.
All profiles use `skills.in/rules.lock`; writing routes and profiles with mandatory writing support also use `skills.in/guidance.lock`.
The independent bootstrap at `$HOME/.local/bin/harness-launch` verifies the pinned rules bundle before running a compatible launcher.
The default cache is `$HOME/.cache/project-skills/skill-<name>-v<version>/`.
Only explicit local imports use `skills.in/skill-<name>-v<version>/`.
The root `.gitignore` keeps imported payloads out of Git while allowing direct lockfiles.
See [the bundle contract](prompts/prompts-features/03-harness-startup-injection.md#named-skill-bundles) and [restricted YAML grammar](prompts/prompts-features/02-phase-artifact-gates.md#schema-1-restricted-yaml).

### Install or upgrade the independent bootstrap

Review `tools/bootstrap-install.sh`, `tools/harness-bootstrap.py` and `scripts/bundle_verify.py` together from a trusted release source.
The installer takes its verification code from those reviewed files, independently of any consumer pin or cached bundle.
Use a trusted `python3` (3.9 or newer) on a Unix host supporting executable Python archives, advisory directory locks and atomic same-filesystem rename.
Run from the reviewed source root:

```sh
sh tools/bootstrap-install.sh --install
"$HOME/.local/bin/harness-launch" --version
```

The initial version query prints `harness-launch 1.0.0` without requiring a project or cache.
Installation creates one private executable containing the entry point and a snapshot of the verifier.
It binds to the resolved Python interpreter path at installation, so keep that interpreter available.
The source checkout is unnecessary at runtime.
The `.local` and `.local/bin` directories must be owned by the installing user, free of symlinks and closed to group and other writes.

After reviewing a newer bootstrap release, explicitly run:

```sh
sh tools/bootstrap-install.sh --upgrade
```

Identical retries preserve the installed executable.
The installer rejects unrelated destinations, downgrades and differing bytes at the same version.
A bootstrap upgrade is independent of changes to project pins and never happens automatically.

### Check startup compatibility

Use the installed bootstrap with a newly built, reviewed, pinned and installed rules release containing the protocol-1 launcher.
Older development bundles without the launcher cannot run this command.
For a `code-standard` project the first example requires only rules; the second also requires an independently pinned and installed guidance release, even for the Planner.

```sh
harness-launch check --route code --role implementor
harness-launch check --project "$consumer" --route documentation --role planner
```

The first command uses the current directory.
Use a single `--project DIR` before `--`; prefix relative directory names beginning with a dash with `./`.
The bootstrap verifies the entire installation against that project's `skills.in/rules.lock`, checks protocol 1 and delegates with the physical project directory.
Absolute `LLM_RULES_DIR` and `GUIDANCE_WRITING_DIR` overrides select installations subject to the same pins and checks, without fallback.
The two releases can have different dates and counters.

On success, read the LF-terminated `KEY=value` lines as data.
`SCHEMA` and `LAUNCHER_PROTOCOL` identify the supported interfaces; `PROFILE`, `ROUTE`, `ROLE`, `ROLE_MODULE` and `MODEL_TIER` describe the eligible assignment.
`RULES_VERSION` and, when required, `GUIDANCE_VERSION` identify the verified releases.
On failure the command exits nonzero, writes a diagnostic to stderr and leaves stdout empty.
The check leaves the project and cache unchanged and grants no dispatch or episode authorization.
Use the separately authorized workflow below for episode changes and harness execution.
See the [startup compatibility contract](prompts/prompts-features/03-harness-startup-injection.md#startup-compatibility-check).

### Harness agent identifiers

See [agent ownership and composition](documents/04-agent-ownership.md) for the approved eight responsibilities, their rule sources and their handoffs.

Use the short role with `harness-launch --role` and in profiles.
OpenCode agents and `dsh` web presets use the full identifier:

| Role | Harness identifier | Model selection guidance |
|---|---|---|
| `supervisor` | `agent-project-supervisor` | Fast, reliable instruction following for routing and stop decisions. |
| `planner` | `agent-project-planner` | Start fast; use stronger reasoning for ambiguous requirements and dependencies. |
| `implementor` | `agent-project-implementor` | Prioritize code reasoning, accurate edits and tool use across files. |
| `project-reviewer` | `agent-project-reviewer` | Check scope, evidence and regression risk independently. |
| `writer` (two-pass) or `prose-writer` (split) | `agent-prose-writer` | Prioritize factual drafting and exact command preservation. |
| `prose-reviewer` | `agent-prose-reviewer` | Compare sources and apply a weighted rubric with detailed guidance. |
| `prose-editor` | `agent-prose-editor` | Allow space for guidance, source documents, draft and independent findings. |
| `recorder` | `agent-project-recorder` | Prefer a fast model that extracts evidence accurately and preserves commit IDs. |

### Select a model

For previews and worker launches the first applicable preference wins:

1. `--model provider/model` skips native preference lookup.
2. For OpenCode, the launcher checks `agents.<harness-id>.model`, then `agents.agent-defaults.model`. For `dsh` it uses the selected profile's explicit default, including home overrides.
3. The provider-neutral role tier selects `HARNESS_FAST_MODEL`, `HARNESS_REASONING_MODEL` or `HARNESS_PROSE_MODEL`.

If no preference exists, the launcher stops before rendering.
An invalid preference stops resolution so a configuration error cannot silently select another model.

To migrate an OpenCode preference, copy the `model` value from the old framework entry to the full identifier in `~/.config/opencode/opencode.jsonc`.
Keep unrelated agents and entries used by older pinned launchers intact.
For example, the previous Writer preference was:

```jsonc
{ "agents": { "agent-project-rules-writer": { "model": "openrouter/~deepseek/deepseek-flash-latest" } } }
```

To use one model for all eight agents, merge this entry into the global configuration:

```jsonc
{
    "$schema": "https://opencode.ai/config.json",
    "agents": {
        "agent-defaults": { "model": "openrouter/~deepseek/deepseek-flash-latest" }
    }
}
```

The launcher also reads `opencode.json` and honors an absolute `XDG_CONFIG_HOME`.
An explicit agent model in either file overrides the shared preference. Omit the agent's `model` field to inherit future changes.
Conflicting values for the selected key across files stop the launch.
`agent-defaults` is a launcher convention. OpenCode itself treats it as a named agent and uses top-level `model` for its global default.
The launcher copies only the resolved model into the private configuration for the requested agent.
The updated launcher ignores bare and superseded names, even when the current identifier is missing.
Project settings, the top-level default model, Markdown agents and provider credentials are outside this lookup.

For `dsh`, inspect the `agent-default-model` row in `dsh --profile headless --dump-config` locally.
Keep the full dump private.
The launcher reads explicit patches only, so a built-in default alone will not select a model.
For example, if you use the official DeepSeek provider, add or update this row in `~/.dsh/profiles/headless/cordis.patch.yml` for headless runs or `~/.dsh/profiles/web/cordis.patch.yml` for web sessions:

```yaml
- id: agent-default-model
  config:
    provider: deepseek-official
    model: deepseek-flash
```

Use a provider and model from your authenticated catalog.
`dsh` shares this default across roles in that profile.
For a different model on one worker, pass `--model provider/model` to that launcher invocation.
An explicit row in `~/.dsh/cordis.patch.yml` takes precedence over the profile row.
An absolute `DSH_HOME` replaces `~/.dsh`.
Use the block layout above or a JSON patch array with literal strings.
For more complex patches, supply `--model` directly.

### Preview a harness invocation

Use an ignored, untracked state directory in a Git worktree.

```sh
harness-launch --dry-run --harness opencode --role writer --route documentation --pass 2
harness-launch --dry-run --harness opencode --role planner --route code --model "$model"
harness-launch --dry-run --harness dsh --mode interactive --role writer --route documentation --pass 2 --model "$model"
```

For the first preview, confirm that the command contains `--agent agent-prose-writer` and `--model` with the intended value before dispatch.
The default mode is `headless`.
The saved episode can supply the route and writing pass.
Repeat `--capability` or `--flavor` to select declared overlays explicitly and supply `--release-kind` for publishing.
The launcher writes a private prompt and configuration below the selected state directory, prints a shell-quoted command on stdout and reports component byte counts on stderr.
Treat the output as a preview; invoking an adapter directly skips the lifecycle checks.
Keep the render directory private and remove it after inspection.
The OpenCode command selects an isolated configuration home and standalone server; configure credentials separately.
For dsh select the rendered role preset before the first web turn and retain the approved provider catalog and context limits in the user settings.
Use the selected project as the workspace and absolute project file paths in `dsh`.
The Cordis policy permits only `read`, `edit` and `write` for authorized paths.
Run project commands through the launcher gates.
See the [adapter evidence matrix](prompts/prompts-features/03-harness-startup-injection.md#adapter-evidence).

### Read phase gate diagnostics

Use `sh scripts/artifacts-check.sh plan --root "$consumer" --json` for a single JSON object on stdout.
Check the exit status (0 for success, 1 for rejection) and use `code` for automation, `path` and `reason` for context.
The default text form and project command approval requirements are unchanged.
Subprocess output stays in the episode logs.

### Inspect a saved episode

Use the installed bootstrap with a pinned rules release that supports `status`.
Run the first command in the worktree you want to inspect, or select it explicitly with the second:

```sh
harness-launch status
harness-launch status --project "$worktree"
```

The launcher reads the selected worktree's configured `active-episode.env` (default `logs/harness/active-episode.env`).
It needs no guidance installation, active task artifact or clean Git history.
An implementation paused for a work commit might report:

```text
EPISODE_ID=example-01
EPISODE_TYPE=code
PHASE=implement
STATUS=AWAITING_WORK_COMMIT
ACTIVE_TASK_FILE=prompts/tasks/01-example.md
VERIFICATION=PASSED
TEST_POLICY=ENABLED
NEXT_ACTION=CHECK_WORK_COMMIT
```

`VERIFICATION` describes the saved phase; the command does not rerun gates or inspect commits.
`TEST_POLICY` describes the current implementation test setting and cannot tell you which tests previously ran.
`NEXT_ACTION` is advisory and never authorizes a transition or commit.
For legacy `STATUS=FAILED`, `VERIFICATION=FAILED_OR_WORKER_ERROR` means the state cannot distinguish a worker failure from a gate failure.
Inspect the original diagnostics before retrying.

Valid reports exit zero, including saved failures and cancellations.
If no episode file exists, the report is:

```text
STATUS=NONE
NEXT_ACTION=NONE
```

Unsafe or malformed state fails with empty stdout and a diagnostic on stderr.
Split each output line at the first `=` and treat the value as literal data.
See the [episode status contract](prompts/prompts-features/03-harness-startup-injection.md#read-only-episode-status) for all actions and report fields.

### Episode revisions and evidence

New state can carry `REVISION`, `WORKER_RESULT`, `GATE_RESULT` and `TEST_RESULT` together between `TEST_POLICY` and `NEXT_ACTION` in the report.
For these files `VERIFICATION` shows the saved gate result.
A failed worker can leave verification pending, and a failed gate can follow a passed or disabled test.
The saved test result can differ from the current policy.
Older files remain readable without added results.

The internal launcher helper `scripts/episode-state.sh` validates each transition and publishes the entire attempt atomically.
Each update requires the expected episode, revision, phase and applicable writing pass.
After interruption or a revision conflict, inspect `harness-launch status` again before deciding how to proceed.
Do not promote an abandoned staging file or delete terminal state to restart work.
Manual baseline, work and record pauses retain the previous evidence; a new phase, writing pass or retry starts fresh results.
The [transition contract](prompts/prompts-features/02-phase-artifact-gates.md#internal-atomic-episode-updates) describes the allowed routes.
The helper trusts internal inputs and cannot establish actual execution or Git prerequisites on its own.

### Operate an episode

Use an isolated Git worktree with ignored state, reviewed project commands and an approved provider model.
Set `ARTIFACTS_APPROVED_ROOT` to that physical worktree path only after approving its tests and gates.
Launching a worker additionally requires `HARNESS_APPROVED_ROOT` set to the same path after approval of the harness and model costs.
Scope these environment variables to the authorized invocation.
Inspect status after each action and use the current revision for the next request.

```sh
harness-launch begin --id example --route code --task prompts/tasks/01-example.md
harness-launch verify-plan --id example --revision 1
harness-launch resume --id example --revision 3
harness-launch agent-implement --id example --revision 4 --harness opencode --model "$model"
```

Use `agent-plan` instead of `verify-plan` for Planner work, `agent-write` for each writing pass and `agent-record` for the record.
Select `--harness opencode` or `--harness dsh` and [select a model](#select-a-model) as for dry runs.
Use `interactive` with the matching `--role` for supervised execution or omit the role for a read-only Supervisor session.
The launcher runs the phase gate after successful worker exit and pauses for authorized commits, except between writing passes.
After committing, use `resume --id ID --revision N` with `--target PATH` when entering writing or `--record PATH` when entering outcome recording.
Start standalone recording with `begin --id ID --route code --kind incident --record PATH` or `--kind handoff`.
Use `retry`, `cancel` and `archive` with the same identity and revision syntax.
Retry requires a clean worktree; preserve and inspect failed work before retrying.
Archive moves terminal state to `closed-ID.env` and prevents ID reuse.
No launcher command automatically commits or discards changes.
Fixture processes exercise the workflow; native enforcement and provider behavior still require authorized live validation.

### Independent reviews in development bundles

The pilot pin `2026-12-27.4` predates these commands.
The default `writer` path keeps its two passes with the original guidance inventory.
Split writing requires newer rules and three `agents/prose-*.md` files in verified guidance.
Starting with the Task 52 rules, split `handoff.md` must begin with the exact `WRITE_BASE=` line from the active state, followed by the handoff content.
Finish existing episodes with their original pins. When starting a `dsh` web session manually, include the state path and this format in the first request; the web preset opens without a launcher-supplied user turn.
`guidance-dev/agents/` stages proposed publisher inputs outside the rules distribution.
Prepare local candidates from committed sources with `sh tools/prepare-candidates.sh RULES_VERSION GUIDANCE_TAG_VERSION --prose-dev NEW_GUIDANCE_VERSION` using unused development versions.
Review both proposed pins before use.

1. Check compatibility with `harness-launch check --route documentation --role prose-writer` before choosing split writing.
2. Enter writing with `resume --target PATH --writing split` after the plan commit or mixed implementation commit.
3. Run `agent-write` to draft and produce the handoff, then `agent-review` to assess the original draft in a fresh session.
4. Inspect `prose/review.md` under the episode directory and run `agent-write` again to dispatch the Editor.
5. After committing and resuming into outcome recording, optionally run `agent-review` for a separate `project-review.md` before `agent-record`.

Supply `--id` and the current `--revision` for each operation, and `--harness` for each worker.
Each successful review advances the revision while leaving the Editor or Recorder pending.
Inspect `status` again before dispatch.
For interactive review select `--role prose-reviewer` or `--role project-reviewer` at the matching step.
Reports need exactly two level-two headings, `## Evidence` then `## Findings`, with content in both sections. Use `###` for subdivisions. Project evidence must cite the full work commit.
The launcher checks structure and freshness, leaving substantive decisions to the operator.
It refuses existing reports on a new review attempt; preserve failed output outside the episode before retrying.

### Install a pinned local archive

Start with a reviewed development checkout, an approved `skills.in/rules.lock` in the consumer and a locally available release archive.
Set `consumer` to the consumer directory and `archive` to the supplied archive path, then run from the trusted checkout:

```sh
sh tools/bundle-install.sh --root "$consumer" --name rules --archive "$archive"
sh scripts/bundle-resolve.sh --root "$consumer" --verify rules
sh scripts/bundle-resolve.sh --root "$consumer" --resolve rules
```

Use `--name guidance` with its own archive and `skills.in/guidance.lock` for writing guidance.
Relative archive paths start at the caller's working directory.
Unset the applicable `LLM_RULES_DIR` or `GUIDANCE_WRITING_DIR` override before installing.
The installer checks the supplied archive on every invocation, even if another consumer already installed that release.
It prints the physical directory after a verified installation or reuse.
For subsequent use, `--verify` and `--resolve` need only the pin and the installed copy, including its retained `bundle.tar.gz`.

The installer and resolver share `scripts/bundle_verify.py` from their trusted source tree.
The installer never creates a pin, fetches a release, executes a payload or populates a consumer import.
The offline tests create disposable pins in isolated fixtures; production still requires independent bootstrap verification before invoking packaged helpers.

Use Python 3.9 or newer and a Unix filesystem supporting directory locks and atomic same-filesystem directory rename.
The cache directories beneath HOME must belong to the installing user and deny group and other writes.
Cooperating installers prepare private stages and publish only fully verified entries.
An occupied version with different or damaged contents fails verification and remains untouched for investigation.
After interruption, retry the same command with the authorized archive.
Abrupt termination can leave an ignored private staging directory; retries leave unrelated stages alone.
Atomic publication prevents readers seeing partial installs and does not guarantee persistence after power loss.

### Verify an installed bundle offline

Each pin uses literal `key = value` lines, for example `skills.in/guidance.lock` (replace both digest placeholders with the publisher's 64 lowercase hexadecimal digits):

```ini
version = 2026-12-08.1
repository = pbannister/00-guidance-writing
asset = guidance-writing-v2026-12-08.1.tar.gz
sha256 = <archive digest>
manifest_sha256 = <MANIFEST.sha256 digest>
```

Omit `repository` and `asset` together for a minimal pin.
Each installed directory contains the publisher's unchanged archive bytes as `bundle.tar.gz`, its extracted `VERSION`, `MANIFEST`, `MANIFEST.sha256` and exactly the listed payload files.
An extracted checkout without the archive cannot pass verification.

From a trusted copy of the tools, run `--verify` for each `REQUIRED_BUNDLE` name returned by profile resolution, stopping on any failure.
For a documentation route with `consumer` set to the project directory:

```sh
sh scripts/bundle-resolve.sh --root "$consumer" --verify rules
sh scripts/bundle-resolve.sh --root "$consumer" --verify guidance
```

`--verify` succeeds silently; `--resolve` performs the same checks and prints the verified physical directory.
Select one source per invocation:

```sh
# Default cache
sh scripts/bundle-resolve.sh --root "$consumer" --resolve guidance
# Explicit versioned import under skills.in/
sh scripts/bundle-resolve.sh --root "$consumer" --local --resolve guidance
```

Alternatively set `LLM_RULES_DIR` for rules or `GUIDANCE_WRITING_DIR` for guidance to an absolute installed directory, without `--local`.
Unset the applicable override to use the cache or an import.
Missing pins, absent cache entries and invalid installations fail without downloading, repairing or switching sources.
Verification relies on a trusted project pin and verifier: the independent bootstrap must check the rules archive and installed files before executing any bundled helper, including this resolver.

## Prepare local candidates for review

Run `sh tools/prepare-candidates.sh 2026-12-27.1 2026-12-23.3` with the chosen rules and guidance versions.
The tool uses the committed rules snapshot at `HEAD` and the named tag in `../00-guidance-writing/`.
It builds each archive twice, compares every file with its source commit and checks the existing upstream guidance archive when present.
The guidance packaging subprocess uses umask `0002` to reproduce the directory modes in the tagged project's local build.
The parent staging directory remains private.

Review `SOURCES`, both archive directories and the proposed `skills.in/*.lock` files under `bundles.out/candidates-2026-12-27.1-2026-12-23.3/`.
The tool refuses to replace existing candidates.
No pin is approved by generation, and `make clean` removes this local output.
Preserve reviewed copies before cleanup.
After explicit approval, use the candidate directory as `RELEASE_PROJECT` and its `rules/` and `guidance/` archives for [release verification](#verification-targets).

## Build a development rules bundle

Choose an explicit, unprefixed `YYYY-MM-DD.N` version with a valid date and a positive counter without leading zeros.
Run either command from the repository root:

```sh
make bundle BUNDLE_VERSION=2026-12-27.1
sh tools/rules-bundle.sh --version 2026-12-27.1
```

The builder reads the current working files, including uncommitted changes, and checks the complete distributed inventory against `MANIFEST`.
Review those inputs before using the results.
The command prints `bundles.out/v2026-12-27.1/` on success.

| File in that directory | Contents |
|---|---|
| `project-rules-v2026-12-27.1.tar.gz` | Payload files and root `VERSION`, `MANIFEST` and `MANIFEST.sha256` |
| `VERSION` | The version recorded in the archive |
| `MANIFEST.sha256` | The archived list of payload checksums |
| `SHA256SUMS` | SHA-256 of the compressed archive and its basename |

For a future approved pin, `sha256` is the archive digest in `SHA256SUMS` and `manifest_sha256` is the SHA-256 of the entire `MANIFEST.sha256` file.
Generated checksums alone cannot authorize a release or pin change.
The builder leaves installations and consumer pins untouched.

Use Python 3.9 or newer on a Unix filesystem supporting directory locks and same-filesystem rename, and GNU Make for the Make interface.
For byte comparisons, keep the Python and zlib versions fixed along with the version, payload paths and bytes.
An identical retry leaves the four files untouched.
If the version already contains different, missing or extra files, inspect it and choose a fresh version for changed inputs.
See the [development packaging contract](prompts/prompts-features/03-harness-startup-injection.md#development-rules-bundles) for normalization and verification details.

## Resolve a consumer profile offline

A consuming project's minimal `AGENTS.md` contains this frontmatter:

```yaml
---
schema: 1
profile: code-standard
---
```

This repository's own `AGENTS.md` provides bootstrap orientation.
Use a consumer fixture to try the [profile resolver](prompts/prompts-features/03-harness-startup-injection.md#profile-resolution):

```sh
sh scripts/profile-resolve.sh --root tests/fixtures/code-standard --route documentation --role planner
```

The resolver returns normalized consumer settings, the selected route, role, module, model tier and required bundle names.
This example selects the Planner at `fast` and requires `rules` and `guidance` for the documentation route.
Offline resolution needs no pins or cache.
Production startup must verify the pinned rules bundle before invoking its helpers and every required bundle before dispatch.

## Compose a role offline

From this repository, run the following command with Python 3.9 or newer and the schema-1 parser prerequisites (`sh`, `awk`, `iconv` and standard shell utilities):

```sh
sh scripts/rules-compose.sh --root tests/fixtures/code-standard --role implementor --route code
```

The command writes the kernel and Implementor prompt to stdout and tab-separated byte counts to stderr.
It leaves the consumer untouched and exits nonzero on invalid input.
Select task-relevant overlays explicitly from the consumer's declarations, for example:

```sh
sh scripts/rules-compose.sh --root tests/fixtures/full-stack --role implementor --route mixed \
    --capability capabilities-execution/06-execution-boundary --flavor 01-semantic-sort-naming
```

Capability IDs follow the directories under `prompts/prompts-capabilities/`.
When upgrading a development checkout, replace the old `execution/` and `artifacts/` prefixes with `capabilities-execution/` and `capabilities-artifacts/` in declarations and invocations.
Update deviation sources to the full new bundle paths. Flavor IDs are unchanged.
The repository stores bootstrap tasks in `prompts/prompts-tasks/`; the consumer default remains `prompts/tasks/`.

See the [composer contract](prompts/prompts-features/03-harness-startup-injection.md#composer-interface) for routes, prerequisites and deviations.
These examples use the local development corpus.
The composer checks profile eligibility locally.
Writer pass 2 resolves pinned guidance before composition and the final writing gate verifies it again.
The offline suites exercise both callers with isolated installations and retain separate diagnostic fixtures.
Verification with real release pins, episode management and harness enforcement remain Phase 5 work.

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
