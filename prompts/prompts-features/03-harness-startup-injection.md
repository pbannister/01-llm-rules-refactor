# Feature: Harness Startup Injection

## Purpose

Unpacking dozens of shared rule and guidance files into every repository clutters project trees and causes coding harnesses to auto-load monolithic instructions whenever `AGENTS.md` is discovered.
Harness Startup Injection pairs a minimal declarative `AGENTS.md` in each consuming repository with startup composition and adapter generation for OpenCode V2 and DeepSeek Harness (`dsh`) backed by verified `$HOME/.cache/` bundles.

## Requirements

- `HARNESS-INJECT-R001` — Consume the shared parser output specified by `ARTIFACT-GATE-R008` and resolve the selected profile before dispatch.
    Version the manifest schema independently of both bundle versions.
- `HARNESS-INJECT-R002` — `profiles/code-standard.yaml`, `profiles/docs-only.yaml`, and `profiles/full-stack.yaml` must declare the enabled role modules and default model-tier routes for each profile without duplicating rule text.
- `HARNESS-INJECT-R003` — `scripts/bundle-resolve.sh` must verify every required named skill bundle against its project pin under `skills.in/` using the layout below.
    Apply identical checks to explicit local imports and development directory overrides (`$LLM_RULES_DIR` and `$GUIDANCE_WRITING_DIR` for the first two bundles).
    Verify cached version, bundle and manifest digests, and the presence and digest of each listed file before use, including on cache hits.
    Fail before launch on missing or invalid required dependencies.
    Use the same verification for the final writing gate and test missing and changed cache entries without populating consumer import directories.
- `HARNESS-INJECT-R004` — `scripts/rules-compose.sh` must deterministically concatenate `prompts/prompts-common/00-rules-kernel.md`, the single selected `prompts/prompts-roles/<NN>-rules-<role>.md` module, role-applicable `prompts/prompts-capabilities/` and `prompts/prompts-flavors/` overlays, and optional project-local `prompts/10-project.md` and `prompts/20-deviations.md` into one self-contained prompt file.
- `HARNESS-INJECT-R005` — `bin/harness-launch.sh` and `adapters/opencode/` must render OpenCode V2 agent configurations with `{file:...}` system prompt substitution and role-scoped file/shell permissions, supporting interactive session launch and headless `opencode run --agent <harness-id>` execution gated by `scripts/artifacts-check.sh`.
    Give the Supervisor and each worker that requires direct episode-state access read permission for the exact validated `<state_dir>/active-episode.env` path without an interactive prompt, preserving existing restrictions on other `.env` files.
    Reject paths that would broaden the permission through wildcard matching and keep state writes exclusive to the launcher.
    Test actual file reads for each such role, including the Implementor and Recorder, in headless sessions with default and custom paths, a denied state edit and a neighboring protected `.env` file.
    Supply only the path during the read test so a copied handoff cannot mask a permission failure.
- `HARNESS-INJECT-R006` — `bin/harness-launch.sh` and `adapters/dsh/` must render DeepSeek Harness (`dsh`) Cordis `.patch.yml` overlays configuring `@deepseek-ai/dsh-persona` (`complete: true`), `@deepseek-ai/dsh-agent-instructions`, and `agent-default-model` for both headless phase runs and interactive web presets while preserving local `beast` llama.cpp provider constraints (`compat` settings and disabled reasoning effort).

- `HARNESS-INJECT-R007` — The launcher must own the episode lifecycle in `ARTIFACT-GATE-R007`, including manual commit pauses, resumption, and isolated state per worktree.
    The Supervisor requests transitions and reads results without editing state.
- `HARNESS-INJECT-R008` — Composition must report bytes per component and total assembled bytes, including project rules, deviations, overlays, and injected guidance.
    Compare representative profiles with the legacy baseline during the pilot.
- `HARNESS-INJECT-R009` — Keep `bin/harness-launch.sh` as the entry point to shared parsing, resolution, composition, `scripts/episode-state.sh`, and gates.
    Each adapter's `render.sh` and `launch.sh` consume the resolved configuration and prompt without reimplementing the workflow.
    Interactive routing may use the Supervisor; direct authorized headless execution requires no Supervisor model and applies identical transitions and gates.
- `HARNESS-INJECT-R010` — Apply the authority order below, rejecting unknown declarations, conflicting overlays, missing deviation anchors and exceptions to non-overridable rules.
- `HARNESS-INJECT-R011` — Phase 5 must build deterministic development bundles with `tools/rules-bundle.sh` in the intended release format and verify a cold-cache installation and subsequent cache reuse before the pilot.
    Phase 7 promotes the tested format to production packaging and publication.
- `HARNESS-INJECT-R012` — In Phase 5 add optional `--json` to the phase verifier, preserving default text output and exit codes.
    Emit one JSON object on stdout with `phase`, `status` (`ok` or `fail`), stable `code`, `path` and `reason` fields; use `null` for inapplicable fields.
    Keep subprocess logs separate and test codes independently of message wording.
    Use `ok` for success, `artifact` with a relative path for file checks and `usage`, `root`, `manifest`, `state`, `git`, `timeout`, `test`, `leak`, `guidance`, `WRITE_BASE` or `WORK_COMMIT` for the corresponding failure stage.
    Use null for missing paths, unknown phases and the success reason.
- `HARNESS-INJECT-R013` — Install a separately versioned bootstrap at `$HOME/.local/bin/harness-launch` from a reviewed release through an explicit user installation or upgrade.
    Before running any bundle code, the bootstrap must independently read the fixed rules pin, verify its bundle and files, and check its declared launcher protocol compatibility.
    Delegate to the verified `bin/harness-launch.sh` only on success; reject incompatible protocols with an upgrade diagnostic.
    Test missing, altered and incompatible bundles before dispatch, including offline operation with a warm cache.
- `HARNESS-INJECT-R014` — `harness-launch status` must report episode ID, route, phase, status, active task where applicable, verification result and next action without starting a model or modifying state.
    Distinguish passed, failed, disabled and pending checks from commit and episode completion.
- `HARNESS-INJECT-R015` — For each supported profile and role, test exactly one kernel and selected role, every required overlay, resolved guidance and deviation references, no unrelated role or undeclared dependency, and byte-identical repeated composition.

## Named skill bundles

A bundle groups related skills and their required files under a stable lowercase name matching `[a-z][a-z0-9]*(-[a-z0-9]+)*`.
Use `rules` for the kernel, roles, profiles, overlays and harness tooling, and `guidance` for writing guidance.
Keep the upstream repositories as independent publishers.
Each profile or enabled capability selects its required bundles explicitly; a lockfile alone never enables a skill.

| Artifact | Location |
|---|---|
| Tracked consumer pin | `skills.in/<name>.lock` |
| Default verified bundle | `$HOME/.cache/project-skills/skill-<name>-v<version>/` |
| Optional ignored import | `skills.in/skill-<name>-v<version>/` |

The lock filename supplies the name; retain the existing `version`, `sha256` and `manifest_sha256` fields, with an unprefixed release version.
Require one value per field and reject unsafe path components and mismatched versions.
Keep the original archive available for digest verification alongside its extracted files in the versioned cache entry.
Install verified cache entries atomically and reject a different digest for an occupied name and version.
Use the cache by default; an explicitly selected local source replaces it for that invocation and must fail closed on verification failure.
Never auto-discover or execute arbitrary imports.
Consumers track only direct `.lock` files under `skills.in/` using the repository's anchored `.gitignore` rules.
Only an authorized pin or migration operation may change those files.
For legacy migration, preserve each pin's digests when moving an unchanged release and explicitly repin changed releases.
Dry-run the migration, verify new dependencies and consumer checks, and retain rollback information before removing obsolete imports or root pins.

### Independent bootstrap

For `HARNESS-INJECT-R013`, explicitly install from an independently reviewed release using `sh tools/bootstrap-install.sh --install`.
Use `--upgrade` only for an existing recognized bootstrap.
The installer, `tools/harness-bootstrap.py` and `scripts/bundle_verify.py` form the reviewed source input.
The installed `$HOME/.local/bin/harness-launch` carries the entry logic and verifier snapshot in one executable Python archive bound to an absolute interpreter path with isolated imports, no site packages and no bytecode writes.
Never load the initial verifier from a checkout, consumer, selected rules bundle or ambient Python search path at runtime.

Require an existing absolute HOME, private new directories and owner-controlled `.local` and `.local/bin` without links or group or other write permissions.
Stage a private executable under the destination parent and check its local version output before publication.
Serialize the final check and atomic rename with a directory lock across cooperating installers.
Recognize the existing owner-only, regular, unlinked executable by its versioned format and content checksum without executing it.
The checksum identifies installation contents; review of the source release establishes trust.
Allow identical repeated operations without rewriting, reject downgrades and same-version changes, and replace only a recognized older version by explicit upgrade.
Leave existing files untouched on validation failure and remove invocation-owned staging.
Do not self-update.

`harness-launch --version` alone reports `harness-launch 1.0.0` and LF for the initial bootstrap without project or bundle lookup.
The bootstrap version, launcher protocol, consumer schema and rules release are independent.
For all other invocations:

1. Accept one `--project DIR` before any `--`, defaulting to the current directory.
    Reject missing or empty values, duplicate or misplaced selectors and alternative project selectors.
    Resolve a physical project directory and replace the selector's value in place, or insert `--project` and that directory immediately before `--` or at the end if omitted.
    Preserve every other argument as a separate literal value in its original order.
2. Read the fixed `skills.in/rules.lock` using the embedded verifier and perform full installed bundle verification on every dispatch.
    Use the default cache or the explicit absolute `LLM_RULES_DIR` under the same pin, without fallback or discovery of imports.
    Never run a bundle helper to establish initial trust.
3. Require a nonempty executable `bin/harness-launch.sh` and `scripts/launcher-protocol.txt` in the verified payload inventory.
    Only after verification, require the protocol declaration to contain exactly the ASCII digit `1` and LF.
    Diagnose a missing launcher separately and direct users of absent, malformed or unsupported protocols to upgrade or select a compatible release.
4. Set the working directory and `PWD` to the physical project, recheck the original pin bytes and replace the process with the absolute verified launcher path.
    Preserve stdin, stdout, stderr and the delegated exit status without adding output.
    The bootstrap never reads stdin or modifies consumer, cache or episode state.
    Before delegation, fail nonzero with empty stdout and an actionable stderr diagnostic omitting home paths and pin contents.

These checks assume a trusted interpreter, operator-authorized pin and stable installation during verification and execution.
Protocol 1 defines delegation only; the packaged launcher owns `status`, consumer schema and dependency compatibility, episode state and dispatch.

### Startup compatibility check

For `HARNESS-INJECT-R009`, enter through the independently installed bootstrap using `harness-launch check --route ROUTE --role ROLE [--project DIR]`.
The packaged `bin/harness-launch.sh` requires `check` and each of the three delegated options once in any order, with nonempty values.
Reject extra arguments and combinations of subcommands.
The physical working directory must match the canonical project selector supplied by the bootstrap.
Running a checkout script directly cannot establish initial trust.

| Interface | Required compatibility | Authority |
|---|---|---|
| Delegation | Verified executable and protocol `1` followed by LF | Independent bootstrap, confirmed by launcher |
| Consumer | Restricted YAML schema 1 | `manifest-parse.sh` via the profile resolver |
| Profile | Schema 1, enabled route, eligible role, module, tier and ordered dependencies | `profile-resolve.sh` |
| Rules | Exact pin, executing installation and required runtime files | `bundle-resolve.sh` and launcher |
| Guidance when required | Exact independent pin, required writing files and readable modules | `bundle-resolve.sh` and launcher |

Resolve helpers relative to the physical launcher installation.
Confirm the pinned rules directory through the sibling resolver and require the verified inventory to include the launcher, protocol, kernel, parser, profile and bundle resolvers, verifier, composer, guidance inventory, selected profile and role module.
Read the profile resolver's records as literal data, validating request identity and rejecting missing, duplicate, malformed or unsupported results.
Require `rules` first, optionally followed by `guidance` exactly once.
Verify each required installation against its own version, archive, manifest and payload digests without inferring compatibility from release order or matching dates.
Honor explicit overrides without fallback and ignore unused pins.

Use `scripts/guidance-inventory.txt` in the rules manifest for both startup and Writer pass 2.
Its eight LF-terminated paths list the checklist, guidance README and modules 00 through 05 in order.
When required, verify these files and all additional `guidance/NN-<slug>.md` modules as nonempty UTF-8 text suitable for the composer, for every eligible role.
Writer pass 2, Prose Reviewer and Prose Editor inject the checklist, README and filename-sorted numbered modules.
Never execute guidance files or activate overlays during checking.

Recheck the physical project, consumer configuration and required pin bytes before success.
Emit only LF-terminated `KEY=value` lines in order: `SCHEMA`, `LAUNCHER_PROTOCOL`, `PROFILE`, `ROUTE`, `ROLE`, `ROLE_MODULE`, `MODEL_TIER`, `RULES_VERSION`, then `GUIDANCE_VERSION` only when required.
Use a bundle-relative role path and unprefixed versions from verified `VERSION` files.
Fail nonzero with empty stdout and a stage-specific stderr diagnostic excluding home paths, prompt text, raw consumer values and pin contents.
The check never installs, composes, runs tests, changes episodes or authorizes dispatch.
Keep compatibility checks independent of rendering and execution.

### Adapter evidence

`--dry-run` accepts one harness, role and approved model selection, using the same eligibility and bundle checks as `check`.
Resolve a missing route from the selected worktree's episode.
Use `scripts/model_resolve.py` after eligibility checks for both previews and operational launches.
Prefer explicit `--model`, then native user configuration, then `HARNESS_<TIER>_MODEL` for the resolved role tier.
Keep `check` and `status` independent of model preferences.
Read only literal user preferences without executing a harness, expanding templates or importing native prompt, credential or permission settings into the rendered role.
Derive the harness ID once from the validated logical role for both previews and operational launches.
Use `agent-prose-writer` for the original Writer and `agent-project-<role>` for Supervisor, Planner, Implementor and Recorder.
Use `agent-<role>` for `project-reviewer`, `prose-writer`, `prose-reviewer` and `prose-editor`.
Project review is eligible on code, documentation and mixed routes with the reasoning tier.
Split prose roles inherit Writer route eligibility and tier and require all three specialist modules in the verified guidance inventory.
Compose exactly one specialist module with the kernel and project rules; inject the checklist and guidance for prose review and editing.
Preserve the original two-pass route for older guidance pins.
Keep logical roles in profiles, prompt selection, permissions, episode state and `--role` arguments.
Use the full harness ID for the sole OpenCode `agents` key, `default_agent` and headless `--agent`.
Read `agents.<harness-id>.model` from global `opencode.json` and `opencode.jsonc` before switching to the private configuration home.
Only if neither file specifies the agent model, check `agents.agent-defaults.model` across both files before the tier variable.
Reject invalid or conflicting values at the selected level. Never dispatch `agent-defaults` or inherit its other fields.
Ignore bare and superseded agent IDs even when the current ID is absent.
For `dsh`, use the full harness ID for the web preset and `preset-<harness-id>` for its Cordis row.
Keep the headless persona independent of web preset selection.
Read complete top-level `agent-default-model` provider and model pairs from the headless or web profile patch, followed by the home patch.
Support literal JSON arrays and simple block YAML rows with two-space indentation.
Accept a leading `~` in the model portion of a provider/model ID and preserve nested model paths.
Fail before rendering on missing or invalid selections and omit configuration contents from errors.
Pass explicit overlay choices and the writing pass to the shared composer.
Use fresh private directories below ignored state, reject unsafe permission paths and keep role configurations separate.
The renderer receives the resolved job as literal JSON and emits configuration; the launch script consumes literal command arguments.

| Layer | OpenCode V2 | DeepSeek Harness |
|---|---|---|
| Offline composition | Exact selected prompt via `{file:...}` | Exact persona prefix, `complete: true`, no runtime context or ambient instruction budget |
| Adapter configuration | Primary agent, ordered read/edit/shell rules, exact state read exception, denied neighboring environment files | Cordis flow YAML, default provider/model, one selected web preset or headless persona |
| Local model | Operator-selected provider/model | Preserve catalog capacities, set `beast` developer-role compatibility false and `max_tokens`, disable model reasoning efforts |
| Session request | Standalone invocation with fresh configuration home | Headless profile or web preset selection before turn one |
| Evidence | V2.6.7 standalone headless and terminal file tools checked with a loopback provider under default and custom paths | 0.4.0-rc.1 headless and web session API checked under both paths with a loopback provider |

`make test-integration` supplies just the episode path as the user message and checks a fresh random identifier in the tool result.
All eight agents, including both Writer configurations, read `active-episode.env` and received a denial for the neighboring `private.env` under both `logs/harness` and `custom state`.
Workers received state edit denials and the Supervisor had no edit tools available.
The standalone terminal runs use `--prompt` in a pseudo-terminal and rely on the rendered default agent.
Broader session isolation and model behavior remain separate checks.

`tests/dsh-integration.sh` exercises all eight agents through the headless CLI and web session API using the selected preset.
Both modes read the exact state file, denied the neighboring environment read and state edit, allowed worker output and denied Supervisor output.
Load the Cordis `tools/pre-execute` policy for the entire profile and mount file tools inside the web preset.
Require absolute project paths and reject symbolic links, multiply linked files and unrecognized tools.
For a declared `beast` route set provider `reasoning: off`; catalog-only model overrides are invalid for this route.
This checks tool dispatch in isolated profiles and does not establish operating-system isolation or behavior under arbitrary user plugins.

Append the authoritative state path and applicable task, record and target references to active episode requests, including custom messages.
Use an absolute state path for headless `dsh`. Workers must read the state to obtain commit IDs.
During Writer pass 2, grant read-only access to the selected episode's `prose/draft.md`, `prose/handoff.md` and `write-1.log` under the configured state directory.
Both native suites read these three inputs, reject an edit to the draft and deny the same draft path under another episode.
The pass-2 gate remains responsible for verifying the receipt and input hashes.

The tests compare rendered files with the direct composer and check selected role, mode and state path.
Configuration inspection cannot establish native enforcement or replace post-execution scope gates.
Do not treat a web server exit as proof that a particular worker completed.

### Read-only episode status

For `HARNESS-INJECT-R014`, use `harness-launch status [--project DIR]` through the independent bootstrap.
Require the single canonical project selector before or after `status` and reject all other arguments.
Apply the same pinned rules, executing directory, protocol and project stability checks as `check`.
Require the manifest-listed `scripts/episode-read.sh` and use its `status --root DIR` mode.
The reader resolves the configured state directory through the manifest parser and discovers phase and writing pass while validating the saved fields against `ARTIFACT-GATE-R007`.
Read only that worktree's configured `active-episode.env`, without searching neighboring files, other worktrees or a fallback directory.
Do not require a task artifact, guidance, profile resolution or dispatch readiness.
Never run Git, phase gates, project tests, prompt composition, adapters or models during a query.

Return zero for any valid inspection, including blocked, failed and cancelled episodes.
If the configured directory or file is absent, the reader returns `STATUS=NONE` alone and the launcher adds `NEXT_ACTION=NONE`.
Reject inaccessible or linked components, hard-linked, empty or nonregular state files, malformed or inconsistent state and invalid helper output.
On failure return nonzero with empty stdout and a concise stage diagnostic on stderr without echoing helper output or private paths.
Never create, update, repair or advance state.

For populated state emit LF-terminated literal `KEY=value` records, split at the first equals sign, in this order:

1. `EPISODE_ID`, `EPISODE_TYPE` (saved route), `PHASE`, then `WRITE_PASS` only for writing.
2. `STATUS`, then `ACTIVE_TASK_FILE` where applicable, omitting it for standalone incident and handoff records.
3. `RECORD_TYPE` and `ACTIVE_RECORD_FILE` only for recording.
4. `VERIFICATION`, `TEST_POLICY`, the optional evidence group below and `NEXT_ACTION`.

The reader appends a derived `TEST_POLICY` from the current manifest to populated status results only.
The launcher reports `DISABLED` for implementation with `test_cmd: false`, `ENABLED` for other implementation settings and `NOT_APPLICABLE` in other phases.
Never persist the derived field or interpret policy as historical test evidence.

| Saved status and phase | `VERIFICATION` | Advisory `NEXT_ACTION` |
|---|---|---|
| `ACTIVE` | `PENDING` | `CHECK_CURRENT_PHASE` |
| Verified plan or `AWAITING_BASELINE` | `PASSED` | `ESTABLISH_BASELINE` |
| Verified implementation or final writing pass, or `AWAITING_WORK_COMMIT` | `PASSED` | `CHECK_WORK_COMMIT` |
| Verified writing pass 1 | `PASSED` | `PREPARE_FRESH_PASS_2` |
| Verified record or `AWAITING_RECORD_COMMIT` | `PASSED` | `CHECK_RECORD_COMMIT` |
| `BLOCKED` | `UNKNOWN` | `RESOLVE_PREREQUISITES` |
| `FAILED` | `FAILED_OR_WORKER_ERROR` | `REVIEW_FAILURE` |
| `COMPLETE` | `PASSED` | `NONE` |
| `CANCELLED` | `UNKNOWN` | `NONE` |

`PASSED` reflects the saved phase's position in the transition contract.
It establishes neither current artifact validity nor human acceptance.
The saved `FAILED` value covers both worker and gate failures.
For files carrying [current-attempt evidence](02-phase-artifact-gates.md#internal-atomic-episode-updates), replace the table's inferred verification with the saved `GATE_RESULT` and report `REVISION`, `WORKER_RESULT`, `GATE_RESULT`, `TEST_RESULT` in that order after `TEST_POLICY`.
For example a failed worker leaves the gate pending; a failed gate can follow successful project tests.
Legacy reports keep their original fields and inferred verification.
Only trusted orchestration may supply observed results to the internal writer.
The recommended action grants no permission to retry, commit or change phases.

### Authorized launcher workflow

Require `ARTIFACTS_APPROVED_ROOT` equal to the physical project root before operational requests, plus matching `HARNESS_APPROVED_ROOT` for harness invocation.
Use separate explicit approvals for each project and trusted settings, binaries and workers.
Never derive approvals from consumer files.
Serialize requests on the worktree directory and validate the episode ID and revision before execution and publication.
Run the selected eligible role with fresh render output only in the matching active phase and recheck its gate immediately after successful process exit.
Treat worker results as process outcomes; they cannot establish session isolation, human acceptance or actual model participation on their own.
For interactive web mode the operator must select the matching preset and supervise the session through exit.
The same phase gate remains mandatory for interactive and headless workers.
Keep the Supervisor read-only and require explicit operator requests for transitions.
Recheck a clean committed plan before establishing the baseline and revalidate work and record commits under their paused gates before advancement.
Reject stale baselines, unclean retries and mismatched scope without resetting the worktree.
Archive terminal state explicitly and preserve all saved evidence.

### Installed bundle verification

Invoke `sh scripts/bundle-resolve.sh --root DIR [--local] (--verify NAME | --resolve NAME)` with one mode and no repeated options.
Resolve the physical project root and read only its `skills.in/<name>.lock` for this name.
Require a nonempty UTF-8 file with LF after every line, literal `key = value` fields in any order, optional empty lines and whole-line comments starting with `#`.
Reject duplicate, unknown, empty or incomplete fields and never evaluate the contents.

- `version` is a valid calendar date and positive decimal counter in `YYYY-MM-DD.N` form, with no leading counter zeros.
- `sha256` is the digest of the original gzip-compressed tar archive; `manifest_sha256` covers the exact packaged `MANIFEST.sha256` bytes.
    Each digest has 64 lowercase hexadecimal digits.
- Optional `repository` and `asset` must occur together as inert publisher metadata.
    Use an `owner/repository` slug and an archive basename ending in `-v<version>.tar.gz`.
    Each component starts with an ASCII letter or digit and uses only ASCII letters, digits, dots, underscores and hyphens.

Use the default cache under an absolute `$HOME` unless `--local` selects the pinned version's import or an applicable environment variable selects an absolute installation directory.
`LLM_RULES_DIR` applies to `rules` and `GUIDANCE_WRITING_DIR` to `guidance`.
Reject empty or relative applicable overrides and conflicts with `--local`; ignore unrelated overrides.
Reject symlink components below the physical project root or HOME, throughout override paths and inside installations.
Require regular files without additional hard links and nonempty metadata and archive files.

Verify the following on every call, including cache hits:

1. Read the retained `bundle.tar.gz` at the installation root and verify its pinned digest before inspecting members without extraction.
    Accept a root `.` directory and one optional `./` prefix per member.
    Permit ordinary files and directories only; reject duplicate or conflicting paths and any archive member occupying the retained archive path.
    Require printable relative paths without empty, `.` or `..` components, backslashes or drive prefixes.
2. Require the archive's root `VERSION`, `MANIFEST` and `MANIFEST.sha256` and byte-identical installed copies.
    Match the single LF-terminated version to the pin and verify the pinned checksum manifest digest.
3. Require LF-terminated UTF-8 manifests listing the same nonempty set of unique normalized payload paths, one per line in `MANIFEST` and one `<sha256><two spaces><path>` record per line in `MANIFEST.sha256`.
    Exclude the three metadata files and retained archive from the payload.
4. Require exact file coverage in both representations and verify every archived and installed payload digest independently.
    Do not execute any payload, populate a missing directory, repair changes or fall back to another source.

On success `--verify` emits nothing and `--resolve` emits only the absolute physical directory followed by LF, without control characters in the path.
On failure return nonzero with empty stdout and a diagnostic on stderr identifying the failed check without exposing home paths or pin contents.
This read-only interface assumes a trusted pin and verifier and a stable installation during verification and use.
The separate installer owns atomic cold-cache population; the independent bootstrap verifies rules before executing bundled helpers.

### Atomic cache installation

For `HARNESS-INJECT-R003` and `HARNESS-INJECT-R011`, run `sh tools/bundle-install.sh --root DIR --name NAME --archive FILE` from a trusted development checkout.
Require each option exactly once, in any order, with nonempty values and no other arguments.
Use isolated Python and the reviewed `scripts/bundle_verify.py` for both entry points, independent of the caller's module search path.
Keep the installer outside the runtime manifest and retain the resolver's read-only interface.

1. Validate the existing direct pin beneath the physical consumer root before creating cache directories.
    Require an explicit, nonempty, unlinked regular archive with no symlink components, resolving relative paths from the caller's working directory.
    Verify its digest against the pin on every invocation, without relying on the source basename or sidecars.
2. Use only the pinned version's default cache under an existing absolute HOME.
    Reject an applicable development override, overlap with the consumer tree, symlinked cache components, unsafe directories and linked or non-directory destinations.
    Create missing cache parents privately; require user ownership and no group or other write permission on `.cache` and `project-skills`.
3. Check for an occupied version under an exclusive advisory lock on the shared cache directory.
    Reuse a matching installation only after full installed-tree verification and a fresh comparison of the pin bytes.
    Reject conflicts, damage or incomplete entries without rewriting, merging, deleting or repairing them.
4. On a miss, prepare a unique private staging directory directly under the cache root outside the valid entry namespace.
    Retain the original `bundle.tar.gz` and verify its compressed bytes before reading members.
    Copy only normalized regular members from the validated stream into fresh files, creating required private directories.
    Use owner-only access, preserving owner execution for executable payloads and discarding archive ownership and special permissions.
    Never execute payloads or use bulk extraction.
    Verify the entire staged installation using the same checks as the resolver.
5. Reacquire the directory lock and repeat the existing-entry and pin checks before publication.
    If a cooperating installer won the race, reuse only a fully verified match.
    Otherwise publish the complete directory by one same-filesystem rename while the destination is absent.

On success output the physical installed path and LF for both new and reused entries.
On failure exit nonzero with empty stdout and a diagnostic identifying the failed check without disclosing home paths or pin contents.
Remove only invocation-owned unpublished staging on handled failure or interruption.
Ignore abandoned stages on retry and preserve completed entries and other versions.
The guarantees assume stable trusted inputs, user-controlled cache directories and cooperating writers on a filesystem supporting directory locks and atomic rename.
Atomic visibility does not imply durability across power failure.

### Development rules bundles

For the build portion of `HARNESS-INJECT-R011`, invoke `sh tools/rules-bundle.sh --version YYYY-MM-DD.N` or `make bundle BUNDLE_VERSION=YYYY-MM-DD.N`.
Require exactly one explicit version following the pin grammar and read the working source tree relative to the builder, independent of Git history and current working directory.
Include uncommitted payload bytes without executing the payload.

Read the UTF-8 LF `MANIFEST`, omitting blank lines and whole-line comments.
Require a nonempty set of unique normalized relative paths matching all files under the distribution roots in `ROLE-CORPUS-R001` except `.gitkeep` placeholders.
Reject missing and unlisted inputs, links, nonregular files, ambiguous components, generated output, and paths outside those roots.
Keep local prompts, gates, plans, tests, publisher tools and consumer imports outside the distribution.

Generate `bundles.out/v<version>/project-rules-v<version>.tar.gz` with the payload paths rooted directly in the archive and exactly three additional regular files:

- `VERSION` contains the unprefixed version and LF.
- `MANIFEST` contains one payload path per line in UTF-8 byte order.
- `MANIFEST.sha256` records the SHA-256 of each archived payload in that order using the installed bundle checksum syntax.

Terminate every record with LF.
Include byte-identical `VERSION` and `MANIFEST.sha256` beside the archive and a single `SHA256SUMS` record for the compressed archive basename.
Retain the original archive as `bundle.tar.gz` only during installation.

Sort archive members by UTF-8 path bytes and use PAX tar, zero timestamps and numeric owner IDs, and empty owner and group names.
Use 0755 for directories, `scripts/` shell entry points and `bin/` commands, and 0644 for other regular files.
Use gzip level 9 with timestamp zero and no original filename.
With the same Python and zlib toolchain, identical version, paths and bytes must reproduce all four artifacts independently of source modes, timestamps, traversal order, checkout location, locale, timezone and umask.

Stage under the real `bundles.out/` and serialize the final comparison and directory rename across builders.
Reject symlinked output roots and destinations.
Accept an occupied version only if all four files are regular, unlinked and identical and no other entries exist; preserve the existing output on both success and failure.
Print only the relative version directory with trailing slash and LF on success.
Fail nonzero with empty stdout and a diagnostic on stderr, cleaning up invocation-owned staging on handled failures.

Test independent builds and validate a disposable installed copy of the actual archive with the trusted source resolver before invoking packaged helpers.
Compare packaged and source profile resolution and composition, then demonstrate rejection of changed installed content and retained archive bytes.
Exercise the installer separately with actual development archives and disposable pins, including cold installation, verified reuse, interrupted staging and concurrent identical and conflicting requests.
Repeat cold installation and reuse with authorized real release pins before the pilot.

## Profiles and authority

All profiles require the rules bundle and enable Supervisor, Planner and Recorder.

| Profile | Implementor | Writer | Guidance |
|---|---|---|---|
| `code-standard` | enabled | on requested writing routes | required for writing routes only |
| `docs-only` | disabled | enabled | required |
| `full-stack` | enabled | enabled | required |

Reject a route requiring a disabled role before starting the episode.
Kernel invariants are universal and role boundaries limit every subsequent layer.
Capabilities add scoped requirements, flavors add Implementor language conventions, and project rules extend those layers.
Resolve capability and flavor names relative to `prompts/prompts-capabilities/` and `prompts/prompts-flavors/` respectively, appending `.md` once.
Capability names begin with `capabilities-artifacts/` or `capabilities-execution/`.
Reject the former `artifacts/` and `execution/` prefixes in declarations and selections and identify the replacement in the diagnostic.
Use the same relative IDs for dependency and conflict metadata and the full bundle-relative path for deviation sources.
Include only explicitly declared, task-relevant overlays whose `<!-- roles: ... -->` declaration lists the selected role.
Reject an unmet prerequisite instead of silently selecting a dependency.
Project deviations may replace only explicitly overridable rules with a validated source anchor.
No overlay or deviation may widen permissions or weaken kernel rules.

## Profile resolution

Run `sh scripts/profile-resolve.sh --root DIR --route ROUTE --role ROLE` with each option exactly once, in any order.
Resolve the physical consumer root and invoke the sibling `scripts/manifest-parse.sh --root <physical-root>` once.
Treat its normalized output as literal records, splitting at the first `=`.
The `PROFILE` value selects `profiles/<profile>.yaml` exclusively in the resolver's own rules bundle.
Require a regular, nonempty `MANIFEST` with unique entries and listed, regular, nonempty files for both helpers, the selected profile and every enabled role module.
Reject symlinks anywhere along these paths below the bundle root.

### Profile schema 1

Each profile is a complete UTF-8 file with LF after every line, including the last.
Use exactly these four top-level fields, once each, in any order:

- `schema: 1` — the profile schema version, independent of consumer and bundle versions.
- `roles:` — one or more distinct `  role: tier` entries with exactly two leading spaces and one space after the colon.
    The canonical roles `supervisor`, `planner`, `implementor`, `writer` and `recorder` select the corresponding `00`, `10`, `20`, `30` and `40` modules from R004.
    The only tiers are `fast`, `reasoning` and `prose`.
- `routes:` — one or more distinct `  - route` entries with two leading spaces and one space after the dash, using names from the matrix below.
- `guidance: writing` or `guidance: always` — require guidance on documentation and mixed routes or on every enabled route, respectively.

Use literal lowercase identifiers and the exact field syntax above.
Reject blank lines, extra whitespace, comments, document separators, quoting, aliases, inline collections, nested structures and any other syntax or fields.
Validate the entire profile before returning a result: every declared route needs all its eligible roles, including workers for routes outside the current request.
Reject requests for a disabled route even when the requested role participates in other routes.

The shipped defaults use `fast` for Supervisor, routine Planner and Recorder, `reasoning` for Implementor and `prose` for Writer.
Later launcher selection may use `reasoning` for explicitly identified ambiguous Planner assignments.
The resolver neither infers ambiguity nor selects provider models.

### Resolver output

On success, emit the parser's unchanged records followed by `ROUTE`, `ROLE`, `ROLE_MODULE` (bundle-relative path), `MODEL_TIER` and repeated `REQUIRED_BUNDLE` fields as LF-terminated `KEY=value` lines.
Emit `rules` first and then `guidance` when required for the route, regardless of role.
On any invalid input, missing prerequisite or disabled selection, exit nonzero with a diagnostic on stderr and empty stdout.
Do not fall back to consumer profiles, default roles or provider settings.
Resolution reports dependencies only; the trusted bootstrap verifies rules before running any bundled helper and startup verifies all required bundles before dispatch.

### Route eligibility

| Route | Eligible roles |
|---|---|
| `code` | supervisor, planner, implementor, project-reviewer, recorder |
| `documentation` | supervisor, planner, writer or split prose roles, project-reviewer, recorder |
| `mixed` | supervisor, planner, implementor, writer or split prose roles, project-reviewer, recorder |
| `incident`, `handoff` | supervisor, recorder |

The `docs-only` profile rejects the entire `code` and `mixed` routes, even for the Supervisor.

## Composer interface

Run `sh scripts/rules-compose.sh --root DIR --role ROLE --route ROUTE` with the authorized consumer directory.
The shell entry point runs embedded Python 3 in isolated mode and uses the sibling profile resolver for declarations, eligibility and module selection.
Only files listed in the verified bundles' manifests supply shared components; executable helpers come from rules.
Exclude profile metadata from prompt bytes and component reports.
Split prose roles resolve their own module from guidance; the original Writer resolves guidance on pass 2.
Only the original `writer` selector accepts and requires `--pass 1` or `--pass 2`.
The caller supplies a route for composition; the launcher validates the dispatch against live episode state.

### Selection and order

Use one `--capability ID` or `--flavor ID` per relevant component.
An empty selection loads no overlays, even if the project declares several.
The composer validates all declarations and rejects unknown, malformed or repeated selections.
The authorized caller decides task relevance.
Example for a consumer declaring both release capabilities:

```sh
sh scripts/rules-compose.sh --root "$PROJECT" --role implementor --route code \
    --capability capabilities-artifacts/04-release-and-publishing --release-kind program \
    --capability capabilities-artifacts/02-version-information
```

Supply `--release-kind program` or `--release-kind assets` exactly when selecting the release capability.
Program publication requires a declared version capability and explicit selection by the Implementor.
The Planner checks the prerequisite without loading the Implementor's module.
Asset-only work has no version prerequisite.

Each overlay has one `<!-- roles: planner implementor -->` style declaration in canonical role order and one `<!-- rule: execution-boundary -->` style marker matching its unnumbered filename stem.
Optional `<!-- requires: flavor:01-semantic-sort-naming -->` and `<!-- conflicts: capability:capabilities-execution/07-session-log -->` lines illustrate the syntax for dependency and exclusion lists.
Use one line per field and unique space-separated `capability:ID` or `flavor:ID` references to listed files.
Selected prerequisites must also be explicitly selected and eligible; a cycle or exclusion in either direction blocks composition.
Both naming flavors can coexist; C++ type markers enclose the semantic name components.

Emit kernel, role, capabilities and flavors in that sequence, sorting each overlay category by ASCII identifier.
Follow with pass-2 guidance when applicable and then the optional consumer `prompts/10-project.md`.
Use only relative regular-file components under the corresponding physical root and reject symlink components.
Require nonempty UTF-8 text with LF line endings; accept a missing final LF.

### Guidance resolver contract

Only the second Writer pass calls the sibling `scripts/bundle-resolve.sh --root <physical-root> --resolve guidance` during composition.
Require exit 0 and a single absolute physical directory on stdout.
The resolver owns pin, archive and file verification; path and manifest checks in the composer cannot establish authenticity.
Read `checklist/writing-checklist.md`, `guidance/README.md` and the numbered guidance modules in filename order from that root's `MANIFEST`.
Require the six published modules from `00-principles.md` through `05-accessibility-and-review.md`.
Never search the consumer for an alternative if resolution fails.
Startup still checks all profile-required bundles, and the final writing gate independently uses `--verify guidance`.

### Local deviations

Use blank-line-separated four-line records in `prompts/20-deviations.md`.
The following example uses a synthetic line in a fixture copy of a declared overlay:

```text
Source: prompts/prompts-capabilities/capabilities-execution/06-execution-boundary.md
> Prefer short labels.
Replace: Use full labels.
Reason: Accessibility.
```

Only a unique verbatim source line immediately after a standalone `<!-- overridable -->` marker can be replaced.
The current distributed overlays contain no such opt-ins.
The source must be a declared overlay; kernel, role, guidance and metadata lines are protected.
Validate each original anchor once, including anchors on inactive declarations, before making any substitutions.
Insert the replacement at the anchored line only for active overlays and omit the quotation and rationale from the prompt.
The original bundle and consumer files remain unchanged.
Structural checks cannot determine the meaning of arbitrary local prose.
Owners must review extensions and replacement wording for authority conflicts; launcher and harness permissions independently limit actions.

### Output and accounting

On success stdout contains only prompt bytes, with a final LF supplied where absent and one extra LF between components.
Stderr lists `bytes<TAB>identifier` in output order and ends with `bytes<TAB>TOTAL`.
Each separator belongs to the following component.
Replacement lines including their terminating LF are charged separately to `project/prompts/20-deviations.md:<source>` and excluded from the original component count.
The sum of component bytes equals `wc -c` on stdout.
On validation failure the composer emits a diagnostic on stderr, exits nonzero and leaves stdout empty.
Only the launcher should persist a successful result in its configured state directory.

## Behavior

- Running `bin/harness-launch.sh --dry-run --harness <opencode|dsh> --role <role> --project <dir>` resolves the project's `AGENTS.md` and lockfiles, writes composed prompts and harness adapter configs under the configured untracked state directory, and prints the exact launch command without modifying tracked project files or advancing episode state.
- Headless phase invocations (`agent-plan`, `agent-implement`, `agent-write`, `agent-record`) execute the target harness with only that role's composed prompt and immediately run `scripts/artifacts-check.sh <phase>`, propagating any gate failure exit code.

## Dependencies

- `prompts/prompts-features/01-role-rule-corpus.md`
- `prompts/prompts-features/02-phase-artifact-gates.md`
