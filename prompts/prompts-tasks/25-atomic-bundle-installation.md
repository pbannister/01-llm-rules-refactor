# Task: Install a pinned local bundle atomically and reuse verified cache entries

## TASK-DESCRIPTION

- Modify: `prompts/prompts-features/03-harness-startup-injection.md`
Specify the separate offline installation command, source and destination rules, verification order, concurrency guarantees and failure behavior under Named skill bundles.
Connect the development builder to cold installation and verified reuse for `HARNESS-INJECT-R011`.
Preserve the read-only resolver and independent bootstrap trust boundaries.
- Create: `scripts/bundle_verify.py`
Move the existing reusable name, pin, path, digest, archive, metadata and installed-tree checks from the resolver into a shared standard-library module.
Keep one implementation of the Task 23 verification rules for arbitrary valid bundle names, both supported pin formats and the publishers' archive layouts.
Provide a validated archive reader that exposes normalized regular members for controlled copying from the same verified archive snapshot.
Keep the module read-only and free of installation, CLI dispatch and import-time side effects.
- Modify: `scripts/bundle-resolve.sh`
Use the trusted sibling module in isolated Python without bytecode writes or dependence on the caller's directory, Python search path, project files or selected installation for module lookup.
Fail closed on a missing or linked helper and retain the existing CLI, source selection, verification behavior, output and diagnostics.
Keep ordinary verification and resolution free of cache creation, repairs, imports and installation options.
- Modify: `MANIFEST`
List `scripts/bundle_verify.py` once in sorted order so a packaged resolver has its runtime dependency.
Keep the installer outside the runtime payload.
- Create: `tools/bundle-install.sh`
Provide an executable unattended command `sh tools/bundle-install.sh --root DIR --name NAME --archive FILE` from a trusted development checkout.
Require exactly one of each option in any order, with nonempty values, and reject unknown options and positional arguments.
Resolve the physical consumer root, require its existing direct `skills.in/<name>.lock` and validate the bundle name and pin with the trusted source module before creating any cache directories.
Interpret a relative archive path from the caller's working directory and require an explicitly supplied nonempty regular local file without links or symlinked path components.
Use pin data for name, version and integrity; never infer identity or trust from the filename or adjacent sidecars.
Require the supplied archive to match the pin on every installation request, including retries.
Use the source checkout's shared verification code in isolated Python without loading any module or executing any file from the consumer, archive or cache.

Target only `$HOME/.cache/project-skills/skill-<name>-v<version>/` under an existing absolute physical HOME.
Reject an applicable development directory override, unsafe cache components, destinations overlapping the consumer tree and non-directory or linked destinations.
Never accept an alternate destination or populate `skills.in/`.
Create missing cache parents privately and preserve existing permissions and unrelated entries.
For a cold installation, allocate a unique private staging directory on the destination filesystem below the cache root, outside the valid bundle-name layout.
Retain the exact input bytes as `bundle.tar.gz` and verify their pinned digest before inspecting the staged archive.
Validate the complete archive member inventory and payload checksums against the pin and metadata before publication.
Copy only validated ordinary members into the private stage using normalized relative paths and fresh files, creating required directories without following links.
Do not use bulk extraction or restore archive ownership, special permissions, links or device entries.
Use private directories and owner-readable files; preserve owner execution only for executable payloads and keep metadata and the retained archive nonexecutable.
Run the full installed-tree verification against the staged directory before making it visible at the final name.

Serialize the final destination check and publication across cooperating installers sharing the cache, including different consumer projects pinning the same name and version.
Recheck the project pin before accepting the result and fail if it changed during installation.
Publish a complete new directory with one same-filesystem rename only when the final path is absent.
If occupied, fully verify the existing installation against the requesting pin before reuse, including the retained archive and every installed payload.
Accept a matching installation without rewriting its files or directory; reject incomplete, altered or conflicting installations without deletion, replacement, merging or repair.
Avoid unpacking a second copy on an ordinary verified warm hit.
Handle a concurrent winner by applying the same existing-entry checks under the publication lock.
Preserve other versions, preexisting staging directories and any completed entry on failure.
Clean up only this invocation's unpublished staging on handled failures and interruptions.
An uncatchable interruption may leave private staging; the next run must ignore it without treating it as an installation or deleting it.
Document the distinction between atomic visibility and recovery from power loss.
On success print only the physical installed directory and LF for both new and reused entries.
On failure return nonzero, leave stdout empty and report the failed check on stderr without exposing pin contents, secrets or absolute home paths.
- Modify: `README.md`
Show the explicit installation command with a local release archive and an existing authorized pin, subsequent read-only verification and warm reuse without the source archive via the resolver.
Describe the shared module, supported filesystem assumptions, immutable conflicts and interrupted installation behavior.
Distinguish trusted development tools, disposable test pins and the later independently installed bootstrap.
- Modify: `tests/03-artifacts-check.sh`
Include Task 25 in isolated plan validation and copy the production verification module alongside the scratch shell helpers for Writer pass 2.
Preserve missing-verifier, synthetic diagnostic and real pinned guidance checks.
- Modify: `tests/07-named-bundle-verification.sh`
Retain the full read-only verification matrix and add isolation checks for the shared helper, including missing or linked trusted helpers and ignored consumer lookalikes.
Verify an absent cache remains absent after both resolver modes with a valid pin.
- Create: `tests/09-atomic-bundle-installation.sh`
Use standard test helpers, a private HOME, bounded subprocesses, cleared overrides and scratch paths containing spaces.
Build an actual development archive from the current working corpus in a scratch source tree using `tools/rules-bundle.sh` and derive a disposable consumer pin from independently checked output bytes.
Exercise the real installer from a different directory, then use the trusted source resolver in both modes before invoking packaged helpers.
Verify exact payload and metadata bytes, retained archive digest, safe permissions and successful packaged profile resolution and composition.
Keep Task 24's independent manual round-trip test intact.
Use the existing fixture builder for a separate guidance archive and a hyphenated bundle name, covering both pin formats and optional `./` member prefixes.
Check exact output and unchanged source, consumer, pin, unrelated cache entries and imports.
Demonstrate verified reuse from a second consumer, stable installed file identities and timestamps, and successful read-only resolution after removing the original source archive.

Cover missing, malformed or changing pins, bad CLI values, absent or invalid archives, unsafe paths, linked or special entries, malformed re-pinned archives and failed staged verification.
Check that a mismatched supplied archive fails even with a valid occupied cache entry.
Exercise a damaged cache hit, a different valid archive pinned at the same name and version and successful coexistence of different versions.
Exercise concurrent identical installations and concurrent conflicting installations with distinct authorized scratch pins.
Require one complete installation, consistent successful paths for identical inputs and a clean failure for the incompatible contender.
Coordinate deterministic interruption before publication, check that the final directory remains absent and demonstrate successful retry with unrelated staging intact.
Use bounded synchronization in test fixtures without timing-dependent sleeps or production test switches.
Assert that failures emit no path and that no payload code executes during installation.

## TASK-OUTPUT

Report changed paths, shared verification behavior, installation and reuse evidence, concurrency and interruption outcomes, regression results and remaining bootstrap and real-pin work.
End with the `VERIFICATION:` line.

## TASK-CONTEXT

<constraint>
Run offline with all mutable build, cache, archive and consumer fixtures confined to numbered test scratch directories.
Do not install into the operator's HOME, modify real pins or imports, fetch releases, publish artifacts, commit, push or edit upstream repositories.
Do not implement the independent bootstrap, launcher, migration, eviction, automatic cleanup of foreign staging or provider integration.
Preserve distributed Markdown instructions, behavioral cases and profile contents.
Do not run a model, claim real-release verification or score Writer case 07.
</constraint>

<note>
The current development builder packages every regular file under `scripts/` registered in `MANIFEST` and excludes `tools/`.
The shared module adds one runtime payload to the current 26-file inventory and changes development artifact digests.
Prior measured development digests remain historical evidence only.
The installer's trust starts with a reviewed source checkout and authorized consumer pin.
Independent verification before production dispatch remains a separate bootstrap requirement.
</note>

## TASK-FILES

| Operation | Path |
|---|---|
| modify | `prompts/prompts-features/03-harness-startup-injection.md` |
| create | `scripts/bundle_verify.py` |
| modify | `scripts/bundle-resolve.sh` |
| modify | `MANIFEST` |
| create | `tools/bundle-install.sh` |
| modify | `README.md` |
| modify | `tests/03-artifacts-check.sh` |
| modify | `tests/07-named-bundle-verification.sh` |
| create | `tests/09-atomic-bundle-installation.sh` |

## TASK-VERIFY

- Run: `sh tests/09-atomic-bundle-installation.sh` from the repository root.
- Expected: exit 0 and `PASS 09-atomic-bundle-installation`, with cold installation, verified reuse, interruption, conflicting and concurrent requests checked in private scratch storage.
- Run: `make test` from the repository root.
- Expected: exit 0, `PASS 03-artifacts-check.sh`, `PASS 07-named-bundle-verification.sh`, `PASS 08-development-rules-bundle.sh`, `PASS 09-atomic-bundle-installation.sh` and `rules-test: 9 passed, 0 failed, 0 skipped`.
- Run: `git diff --check` and compare the tracked and untracked working inventory with the pre-task snapshot and declared operations.
- Expected: exit 0, clean whitespace and changes limited to the nine declared paths and workflow status update.

## TASK-FEATURES

- `prompts/prompts-features/01-role-rule-corpus.md`
- `prompts/prompts-features/02-phase-artifact-gates.md`
- `prompts/prompts-features/03-harness-startup-injection.md`

## TASK-ACCEPTANCE

- `ROLE-CORPUS-R001`
- `ROLE-CORPUS-R010`
- `ARTIFACT-GATE-R003`
- `HARNESS-INJECT-R003`
- `HARNESS-INJECT-R011`

OUTPUT: Report the offline installation contract, verified reuse, concurrency and interruption evidence, checks and remaining trust boundaries, ending with the `VERIFICATION:` line.
