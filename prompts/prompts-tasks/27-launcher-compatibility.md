# Task: Check startup compatibility through the verified production launcher

## TASK-DESCRIPTION

- Modify: `prompts/prompts-features/03-harness-startup-injection.md`
Define the first read-only production launcher command, its compatibility matrix, output records and failure behavior under `HARNESS-INJECT-R009`.
Retain the independent bootstrap as the initial trust decision and the sole supported production entry point.
Define compatibility for consumer schema 1, profile schema 1, launcher protocol 1 and independently pinned rules and guidance releases.
Require the exact pinned versions and digests plus the required interfaces described below.
Do not infer compatibility from matching release dates, numeric ordering or a shared release counter.
An intact but structurally incompatible bundle must fail before any success output.
Document which checks belong to the bootstrap, profile resolver, named bundle resolver and launcher.
Keep full dispatch, adapter generation, live episode validation, `status` and `--dry-run` as later increments.
- Create: `scripts/launcher-protocol.txt`
Declare protocol 1 as exactly the ASCII digit `1` followed by LF.
- Create: `scripts/guidance-inventory.txt`
Move the eight required guidance paths currently declared by the composer into one ordered UTF-8 LF inventory in the rules bundle.
List the writing checklist first, then the guidance README and the six required numbered modules in filename order, one normalized relative path per line.
Keep the current allowance for additional numbered guidance modules and their deterministic placement.
- Modify: `scripts/rules-compose.sh`
Use the manifest-listed shared inventory for required guidance paths during Writer pass 2.
Validate its structure and preserve the existing required-file checks, diagnostics, ordering, extension behavior, composition bytes and byte accounting.
Preserve all CLI, role, overlay, deviation and Writer pass rules.
Do not introduce guidance resolution during composition for any other role or pass.
- Create: `bin/harness-launch.sh`
Provide an executable unattended shell entry point with isolated Python 3 standard library support following existing script conventions.
Accept `harness-launch check --route ROUTE --role ROLE [--project DIR]` through the installed bootstrap.
The delegated launcher requires exactly one `check` subcommand and one each of `--project`, `--route` and `--role` in any order, including a project selector preceding the subcommand.
Reject duplicates, unknown or missing arguments, empty values and unsupported commands without falling back to another operation.
The bootstrap supplies the canonical project selector and changes to the physical consumer directory.
Resolve helpers relative to the physical launcher installation, regardless of the consumer's files or working directory.
Reject mismatches between the requested project and physical working directory, or between the executing bundle and the resolved pinned rules directory.
A direct source-tree invocation cannot establish initial trust or authorize dispatch.

Confirm the executing rules installation through its sibling `scripts/bundle-resolve.sh --root <physical-root> --resolve rules` and require exact protocol-1 bytes.
Require the launcher, protocol, kernel, parser, profile resolver, bundle resolver, shared verifier, composer, guidance inventory, selected profile and selected role module to be present as verified manifest-listed files.
Use `scripts/profile-resolve.sh` as the sole route, profile, model-tier and role authority, retaining its single call to `scripts/manifest-parse.sh` for consumer configuration.
Treat helper output strictly as literal records or a single physical directory as appropriate, with no shell evaluation or execution of consumer commands.
Validate the required result fields, request identity and dependency order and reject missing, malformed, duplicate or unsupported records without guessing defaults.
Require `rules` first and permit only one additional `guidance` dependency in this increment.
Use the already verified matching rules result for that dependency.
Resolve every additional required bundle through the sibling resolver before returning a result, regardless of the selected role.
Preserve existing explicit directory overrides and fail closed without fallback.
Ignore unrequested pins and never activate an overlay because a pin, declaration or file exists.

For required guidance, check the verified guidance manifest and payload against the shared inventory, including nonempty readable UTF-8 text and existing numbered-module naming conventions.
Keep guidance content out of the result and never execute anything from the guidance installation.
Use the verified installations' `VERSION` records for reporting; reject unsupported schemas, protocol mismatches, pin/version discrepancies, missing interface components and incompatible guidance inventories.
Require a stable project selection and unchanged required pin bytes across the checks before returning success.
Use the shared verification code for pin handling and preserve the independent bootstrap's initial checks.

On success emit only LF-terminated `KEY=value` records in this order: `SCHEMA`, `LAUNCHER_PROTOCOL`, `PROFILE`, `ROUTE`, `ROLE`, `ROLE_MODULE`, `MODEL_TIER`, `RULES_VERSION` and, only when required, `GUIDANCE_VERSION`.
Use the bundle-relative module path and unprefixed release versions.
On failure return nonzero with empty stdout and an actionable deterministic stderr diagnostic identifying the failed stage, without exposing absolute home paths, raw consumer data, prompt text or pin contents.
Keep all checks read-only and unattended without creating state, composing prompts, installing bundles, invoking provider tools or running project tests.
This command reports compatibility for an explicit role and route; it grants no permission to advance an episode or dispatch a worker.
- Modify: `MANIFEST`
Register the launcher, protocol declaration and guidance inventory exactly once in sorted order.
Keep the independently installed bootstrap, publishing and installation tools, operator gates and tests outside the distribution.
- Modify: `README.md`
Replace the missing-launcher limitation with the supported check command, examples for consumers with and without guidance, result interpretation and the remaining command limitations.
Explain independent release pins, interface compatibility, explicit overrides, and the need for a newly built and authorized rules release before using the production command.
- Modify: `tests/03-artifacts-check.sh`
Include Task 27 in isolated plan validation.
- Modify: `tests/05-rules-compose.sh`
Keep independent expected filenames and exact output checks for required and additional guidance modules.
Cover a missing, unlisted or malformed shared inventory, verifying that only Writer pass 2 uses it during composition.
- Modify: `tests/09-atomic-bundle-installation.sh`
Extend the installed permission expectations for the executable under `bin/` while retaining private data modes for the protocol and inventory files.
Preserve existing atomic installation, competition and interruption coverage.
- Modify: `tests/10-independent-bootstrap.sh`
Update the actual development-bundle test to expect successful `check` delegation for an isolated code-standard consumer through the installed bootstrap.
Retain separate synthetic missing-launcher and unsupported-protocol failures and the independent bootstrap lifecycle tests.
- Create: `tests/04-harness-launch.sh`
Use the reserved launcher suite number and standard test helpers with private HOME directories, bounded subprocesses and no ambient development overrides.
Build the current rules corpus with `tools/rules-bundle.sh` in scratch, derive disposable checked pins, install with `tools/bundle-install.sh` and install the independent bootstrap using its real installer in scratch.
Use the installed `harness-launch` for end-to-end command checks.
Create independent guidance fixtures using `tests/lib/bundle_fixture.py`, including release versions that differ from the rules version.
Test every profile, route and role against independent eligibility and dependency expectations, including disabled routes for Supervisor and Recorder.
Check exact successful records, repeated results, literal paths with spaces, explicit and default project selection and verified directory overrides.
Demonstrate success without guidance on a code-standard code route, failure when required guidance is unavailable for a non-Writer, and acceptance of compatible independently versioned guidance.

Cover invalid options, unsupported consumer and profile schemas, protocol mismatches, inconsistent helper records, missing or changed required files, wrong pinned versions, verified but incompatible guidance, mismatched rules roots and stale or changing authorization.
Use separately pinned scratch variants where integrity checks would otherwise mask the compatibility decision.
Retain failure coverage for unsupported `status`, `--dry-run` and dispatch forms in this increment.
Assert unchanged consumer, cache and bootstrap snapshots, including absence of newly created state, no execution of consumer or guidance scripts and no partial success output on rejection.
Use deterministic bounded synchronization for any interleaving fixture without sleeps or production test switches.

## TASK-OUTPUT

Report changed files, the command and compatibility matrix, representative success and failure results, independent installation and delegation evidence, distribution counts, regression results and remaining launcher work.
End with the `VERIFICATION:` line.

## TASK-CONTEXT

<constraint>
Run offline with all installations, archive builds, pin changes and consumer fixtures confined to numbered test scratch directories.
Preserve the installed bootstrap interface, builder, installer, named verifier and resolver, profile resolver, consumer parser, artifact gates, profile definitions, distributed Markdown instructions and behavioral history.
Do not change real pins, install into the operator's HOME, access upstream services, execute models, render adapters, mutate episodes, implement status or publish, commit or push.
Keep future launch modes unavailable until separately authorized and verified.
</constraint>

<note>
Task 26 verified the absence of the production launcher in its then-current 27-file distribution.
The three new entries bring the planned payload to 30 files and require new development digests.
The historical missing-launcher behavior remains independently exercised with a fixture.
Interface checks establish the supported startup contract for the selected pins, without claiming editorial suitability, real release certification or successful harness execution.
</note>

## TASK-FILES

| Operation | Path |
|---|---|
| modify | `prompts/prompts-features/03-harness-startup-injection.md` |
| create | `scripts/launcher-protocol.txt` |
| create | `scripts/guidance-inventory.txt` |
| modify | `scripts/rules-compose.sh` |
| create | `bin/harness-launch.sh` |
| modify | `MANIFEST` |
| modify | `README.md` |
| modify | `tests/03-artifacts-check.sh` |
| modify | `tests/05-rules-compose.sh` |
| modify | `tests/09-atomic-bundle-installation.sh` |
| modify | `tests/10-independent-bootstrap.sh` |
| create | `tests/04-harness-launch.sh` |

## TASK-VERIFY

- Run: `sh tests/04-harness-launch.sh` from the repository root.
- Expected: exit 0 and `PASS 04-harness-launch` with all 75 profile, route and role combinations checked through the installed bootstrap.
- Run: `make test` from the repository root.
- Expected: exit 0, `PASS 04-harness-launch.sh`, `PASS 05-rules-compose.sh`, `PASS 09-atomic-bundle-installation.sh`, `PASS 10-independent-bootstrap.sh` and `rules-test: 11 passed, 0 failed, 0 skipped`.
- Run: `git diff --check` and compare tracked and non-ignored untracked paths and contents against the pre-task inventory and operation table.
- Expected: exit 0, clean whitespace and only the twelve declared files and workflow status update changed.

## TASK-FEATURES

- `prompts/prompts-features/01-role-rule-corpus.md`
- `prompts/prompts-features/02-phase-artifact-gates.md`
- `prompts/prompts-features/03-harness-startup-injection.md`

## TASK-ACCEPTANCE

- `ROLE-CORPUS-R001`
- `ROLE-CORPUS-R010`
- `ARTIFACT-GATE-R003`
- `ARTIFACT-GATE-R008`
- `HARNESS-INJECT-R001`
- `HARNESS-INJECT-R003`
- `HARNESS-INJECT-R009`
- `HARNESS-INJECT-R013`

OUTPUT: Report launcher compatibility, verified delegation, distribution changes, regression evidence and remaining work, ending with the `VERIFICATION:` line.
