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
- `HARNESS-INJECT-R004` — `scripts/rules-compose.sh` must deterministically concatenate `common/00-rules-kernel.md`, the single selected `roles/<NN>-rules-<role>.md` module, role-applicable `capabilities/` and `flavors/` overlays, and optional project-local `prompts/10-project.md` and `prompts/20-deviations.md` into one self-contained prompt file.
- `HARNESS-INJECT-R005` — `bin/harness-launch.sh` and `adapters/opencode/` must render OpenCode V2 agent configurations with `{file:...}` system prompt substitution and role-scoped file/shell permissions, supporting interactive session launch and headless `opencode run --agent <role>` execution gated by `scripts/artifacts-check.sh`.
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
Project deviations may replace only explicitly overridable rules with a validated source anchor.
No overlay or deviation may widen permissions or weaken kernel rules.

## Behavior

- Running `bin/harness-launch.sh --dry-run --harness <opencode|dsh> --role <role> --project <dir>` resolves the project's `AGENTS.md` and lockfiles, writes composed prompts and harness adapter configs under the configured untracked state directory, and prints the exact launch command without modifying tracked project files or advancing episode state.
- Headless phase invocations (`agent-plan`, `agent-implement`, `agent-write`, `agent-record`) execute the target harness with only that role's composed prompt and immediately run `scripts/artifacts-check.sh <phase>`, propagating any gate failure exit code.

## Dependencies

- `prompts/features/01-role-rule-corpus.md`
- `prompts/features/02-phase-artifact-gates.md`
