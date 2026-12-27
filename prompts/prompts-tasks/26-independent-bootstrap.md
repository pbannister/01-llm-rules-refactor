# Task: Install an independent bootstrap and delegate only to a verified compatible launcher

## TASK-DESCRIPTION

- Modify: `prompts/prompts-features/03-harness-startup-injection.md`
Specify the independently versioned bootstrap installation, invocation, protocol declaration, compatibility check and delegation contract for `HARNESS-INJECT-R013`.
Keep the bootstrap release version, launcher protocol, consumer manifest schema and bundle release versions independent.
Define protocol 1 as a verified payload file `scripts/launcher-protocol.txt` containing exactly `1` followed by LF, paired with a nonempty executable `bin/harness-launch.sh`.
Require both paths in the verified payload inventory before delegation.
Reserve these two paths for the future production launcher task and use them only in isolated fixture bundles here.
Require an actionable upgrade or compatible-release diagnostic for absent, malformed or unsupported protocols and a distinct diagnostic when no launcher exists.

- Create: `tools/harness-bootstrap.py`
Provide the trusted bootstrap entry logic and a separately maintained initial bootstrap version `1.0.0`.
Support `harness-launch --version` as a local version query with no consumer, cache, network or model access.
Print `harness-launch 1.0.0` followed by LF for the initial release.
For delegation, accept one `--project DIR` before any argument separator, defaulting to the current directory when absent, including `harness-launch status`.
Reject missing or empty values, duplicates and ambiguous alternative project selectors, including selectors after `--`.
Resolve the physical project directory once, replace the supplied selector in place with the canonical path or insert it before the separator when omitted, and preserve all other arguments as separate literal values in their original order.
Keep the launcher responsible for its own subcommands and option validation.

Read only the fixed `skills.in/rules.lock` from that project using verification code carried in the installed bootstrap.
Apply the existing named bundle checks to the default rules cache or an explicitly selected absolute `LLM_RULES_DIR` under the same project pin.
Never auto-discover imports, search for an alternate launcher or fall back from an invalid selection.
Verify the full retained archive, version, manifests and installed payloads on every dispatch before interpreting the protocol file or executing any bundle code.
Require the launcher protocol and executable in the verified installation, compare the rules pin again immediately before delegation and reject changes.
Do not invoke the packaged verifier or import from the consumer, checkout, cache or environment to establish initial trust.
On success replace the bootstrap process with the verified launcher's absolute path, using the physical consumer root as the working directory and the canonical project argument above.
Preserve the caller's standard streams, including interactive input for a delegated launcher, and propagate the launcher's output and exit status without a bootstrap banner.
The bootstrap itself must never read stdin or write project, cache or episode state.
Fail before delegation with nonzero status, empty stdout and an actionable stderr diagnostic without disclosing home paths or pin contents.

- Create: `tools/bootstrap-install.sh`
Provide separate explicit `sh tools/bootstrap-install.sh --install` and `sh tools/bootstrap-install.sh --upgrade` operations, rejecting missing, conflicting or extra options.
Use a reviewed source distribution containing this installer, `tools/harness-bootstrap.py` and `scripts/bundle_verify.py` as the independent trust input.
Package the reviewed entry logic and verifier snapshot into a single self-contained executable at `$HOME/.local/bin/harness-launch` without duplicating the maintained verification implementation.
Use an isolated standard-library Python runtime without site packages, bytecode writes, consumer module lookup or dependency on a previously installed rules bundle.
Bind the executable to a trusted interpreter at installation and avoid consuming stdin for its program text.
Do not require Git, a source checkout at runtime, an installed harness, an existing consumer, a network connection or a project pin for installation.
Validate trusted inputs, an existing absolute HOME, safe owner-controlled installation directories and a regular unlinked destination where one exists.
Create missing directories privately, preserve existing permissions and unrelated files, and reject linked components or group- or other-writable installation directories below HOME.
Create a private executable under the destination parent, validate it before publication and serialize the final checks and atomic rename across cooperating installations.
First installation must never replace an occupied path; an identical repeat may succeed without rewriting the executable.
Require an existing recognized bootstrap for upgrade and reject unrelated destinations, downgrades and changed bytes at the same release version.
Check the installed version as data without running an existing destination to identify it.
Only an explicit upgrade may replace a recognized older bootstrap; clean up invocation-owned staging and preserve the prior executable on failure.
On success report the operation and bootstrap version without printing the absolute home path.
Do not add automatic updates or publish a release.

- Modify: `README.md`
Document both installation operations, the independent review requirement, bootstrap version query, canonical project selection and the protocol-1 delegation contract.
Distinguish verified launcher delegation from later launcher behavior, status reporting and full manifest, protocol and bundle compatibility checks.
Explain that current development bundles lack the production launcher and must fail closed even if their contents verify.
- Modify: `tests/03-artifacts-check.sh`
Include Task 26 in isolated plan validation.
- Create: `tests/10-independent-bootstrap.sh`
Use the existing test helpers, a disposable reviewed-source copy, private HOME directories, cleared overrides, a minimal environment, bounded subprocesses and paths containing spaces.
Exercise first install, identical retry, explicit upgrade from a simulated earlier release, attempted downgrade, same-version conflict, missing inputs, unsafe destinations, interrupted or failed upgrade and preservation of unrelated files.
Verify the installed command works without the source tree and that a later checkout edit cannot change its behavior without an explicit upgrade.
Use scratch pins and locally built test archives with the real Task 25 installer to exercise the installed bootstrap against protocol-1 synthetic launchers.
Keep all fixture launcher and protocol files inside test scratch storage.
Check exact arguments, physical working directory, default project selection, explicit project selection, literal values, standard streams, repeated warm-cache verification and propagation of a nonzero launcher exit status.
Use `status` only to test forwarding to a fixture; do not implement or simulate production episode reporting in the bootstrap.

Demonstrate that a valid fixture delegates with unavailable checkout sources and without executing any packaged verifier or consumer lookalike during bootstrap verification.
Exercise missing and invalid pins, absent caches, modified retained archives, changed metadata and payloads, unsafe paths, invalid overrides and a changed project pin before delegation.
Use independently pinned fixture variants for missing, malformed and unsupported protocol declarations, missing or nonexecutable launchers and a valid compatible override.
Check that a fully verified current development bundle without the production launcher fails before dispatch.
Require an independent launch witness for positive cases and its absence on rejected requests, alongside empty stdout, diagnostic checks and unchanged consumer, cache and installed bootstrap snapshots.
Use deterministic bounded synchronization for any interleaving tests without production test switches or sleeps.

## TASK-OUTPUT

Report changed paths, installation and upgrade semantics, versioning, trust inputs, verified delegation and rejection evidence, regression results and remaining production startup work.
End with the `VERIFICATION:` line.

## TASK-CONTEXT

<constraint>
Keep all mutable installations, upgrades, bundles, pins, project fixtures and launch witnesses under the numbered test scratch directory.
Never install into the operator's HOME, alter a real pin or cache, fetch or publish releases, edit upstream sources, run a model, commit or push.
Keep the bootstrap and installer outside `MANIFEST` and preserve the current 27 distributed files and their bytes.
Do not create the production launcher, protocol payload, adapters, status command implementation, episode transitions or provider defaults.
Do not modify the existing verifier, installer, resolver or builder; reuse their interfaces and the reviewed verification source.
Reserve test 04 for launcher integration.
</constraint>

<note>
The verified runtime bootstrap starts from an independently reviewed installation and an authorized consumer rules pin.
The bootstrap's embedded verifier is a release snapshot of the same maintained source used by the offline bundle tools.
Its trust does not come from a rules bundle selected by the consumer.
The existing cache contract assumes stable installations and cooperating local writers.
Protocol 1 covers bootstrap-to-launcher delegation only; the full compatibility matrix and live harness evidence remain separate work.
</note>

## TASK-FILES

| Operation | Path |
|---|---|
| modify | `prompts/prompts-features/03-harness-startup-injection.md` |
| create | `tools/harness-bootstrap.py` |
| create | `tools/bootstrap-install.sh` |
| modify | `README.md` |
| modify | `tests/03-artifacts-check.sh` |
| create | `tests/10-independent-bootstrap.sh` |

## TASK-VERIFY

- Run: `sh tests/10-independent-bootstrap.sh` from the repository root.
- Expected: exit 0 and `PASS 10-independent-bootstrap`, covering isolated installation, upgrade, independent verification and compatible delegation.
- Run: `make test` from the repository root.
- Expected: exit 0, `PASS 09-atomic-bundle-installation.sh`, `PASS 10-independent-bootstrap.sh` and `rules-test: 10 passed, 0 failed, 0 skipped`.
- Run: `git diff --check` and compare tracked and non-ignored untracked files against the pre-task inventory and declared operations.
- Expected: exit 0, clean whitespace, unchanged distribution and only the six declared paths plus the workflow status update changed.

## TASK-FEATURES

- `prompts/prompts-features/01-role-rule-corpus.md`
- `prompts/prompts-features/02-phase-artifact-gates.md`
- `prompts/prompts-features/03-harness-startup-injection.md`

## TASK-ACCEPTANCE

- `ROLE-CORPUS-R010`
- `ARTIFACT-GATE-R003`
- `HARNESS-INJECT-R003`
- `HARNESS-INJECT-R013`

OUTPUT: Report bootstrap installation, versioning, trust inputs, verified delegation, failure and regression evidence and remaining production startup work, ending with the `VERIFICATION:` line.
