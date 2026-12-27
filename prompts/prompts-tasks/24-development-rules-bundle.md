# Task: Build reproducible development rules bundles and verify the packaged corpus

## TASK-DESCRIPTION

- Modify: `prompts/prompts-features/03-harness-startup-injection.md`
Specify the development builder interface, inputs, archive layout, sidecars, reproducibility conditions and failure behavior under `HARNESS-INJECT-R011`.
Keep the Task 23 verifier contract and the independent rules and guidance publishers intact.
Distinguish the development build and isolated verification here from the subsequent cold-cache installation and reuse requirement.
- Create: `tools/rules-bundle.sh`
Provide an executable unattended shell entry point `sh tools/rules-bundle.sh --version YYYY-MM-DD.N` using isolated Python 3 standard library as needed.
Require one explicit valid version using the pin grammar, with no inferred date, counter, tag or tracked version change.
Reject missing, unknown, empty and repeated options.
Locate the working source tree relative to the builder regardless of the caller's directory.
Build from current files including uncommitted work, without requiring Git, a clean checkout, network access or installed bundles.

Read the root `MANIFEST` as UTF-8 with LF, omitting blank lines and whole-line comments as in the manifest test.
Require a nonempty unique inventory of normalized relative payload paths under exactly the distribution roots in `ROLE-CORPUS-R001`.
Check the inventory against the complete working files under those roots, excluding `.gitkeep` placeholders.
Reject missing, extra, duplicate, ambiguous or unsafe names, symlink components, linked or nonregular inputs and entries outside those roots.
Never package operator gates, behavioral cases, project-local instructions, planning files, tests, tools, pins, caches or generated output.
Keep the builder outside the distributed manifest.

Write exactly four artifacts beneath `bundles.out/v<version>/`: `project-rules-v<version>.tar.gz`, `VERSION`, `MANIFEST.sha256` and `SHA256SUMS`.
Use the archive root directly, without a version wrapper, and include only ordinary payload files, their directory structure and root `VERSION`, `MANIFEST` and `MANIFEST.sha256`.
Copy payload bytes exactly and generate metadata from those same bytes.
Emit the unprefixed version with LF, sorted paths one per line and lowercase SHA-256 checksum records with two spaces before each path, all LF-terminated.
Sort by UTF-8 path bytes, including the per-file checksum records by path.
Exclude metadata from payload digests and keep `SHA256SUMS` outside the archive with one record for the archive basename.
Make both `VERSION` and `MANIFEST.sha256` sidecars byte-identical to their archive members.
The installed filename `bundle.tar.gz` is reserved for installation; do not nest an archive inside the release.

Use stable member ordering, zero numeric owners, empty owner names, fixed zero timestamps and deterministic gzip headers without source filenames.
Use mode 0755 for directories, shell entry points under `scripts/` and executables under `bin/`, and 0644 for remaining files including metadata.
Document the supported toolchain boundary for byte reproducibility.
Exclude host paths, source timestamps, source permissions, locale, timezone, checkout name and wall-clock time from the output bytes.
Stage only under the repository's real `bundles.out/` and expose the version directory only after all four artifacts succeed.
Reject symlinked output roots or destinations and never replace an occupied version directory.
Allow an identical rebuild to succeed without rewriting any files only after comparing the entire existing four-file output with the staged result.
Reject conflicting, partial or unexpected existing contents without modifying them.
Clean up only staging created by this invocation on handled failures.
On success print the repository-relative version directory with LF; on failure exit nonzero with empty stdout and an actionable stderr diagnostic without absolute home paths.
- Modify: `Makefile`
Add a phony `make bundle BUNDLE_VERSION=YYYY-MM-DD.N` entry point that passes the explicit version as data to the builder and propagates failures.
Keep the default target and offline tests unchanged; avoid recursive test invocation from the builder.
- Modify: `README.md`
Document both interfaces, version choice, working-tree inputs, output names, reproducibility scope, conflict handling and how archive and checksum-manifest digests correspond to a future project pin.
Explain that generated digests alone do not authorize a release or consumer pin change.
- Modify: `tests/03-artifacts-check.sh`
Include Task 24 in isolated plan validation.
- Create: `tests/08-development-rules-bundle.sh`
Use the standard test helpers and two independent scratch source trees copied from the current corpus, including the real builder, Makefile and root manifest.
Include unrelated local files and confirm that no excluded content enters the archive.
Exercise the shell and Make interfaces with spaces in paths, different working directories, file creation orders, source permissions, timestamps, timezones and umasks.
Compare all four output files byte for byte between independent builds of the same version and inputs.
Check metadata, modes, sorted inventories, archive structure, sidecars and every payload byte independently against the source.
Confirm that identical retries leave existing results unchanged, a changed input conflicts at the same version and a fresh version captures the change.
Cover invalid CLI and version values, malformed manifests, missing and unlisted files, excluded paths, links, special files and unsafe or occupied output destinations.
Assert nonzero failures with diagnostics, no partial results and no changes to source files or existing artifacts.

Build a disposable installed tree and direct `skills.in/rules.lock` from the actual successful output in the suite's private scratch directory.
Copy only independently validated regular members to their checked relative paths and retain the original archive as `bundle.tar.gz`.
Derive the scratch pin from the independently checked archive and checksum manifest, without re-creating the archive through the synthetic fixture builder.
Use the trusted source `scripts/bundle-resolve.sh` to check both `--verify rules` and `--resolve rules` against that installation and repeat verification after a cache hit.
Only after successful verification, exercise the packaged profile resolver and composer for the code-standard Implementor and compare their exact output with the working source tools on the same scratch consumer.
Show that changing an installed payload or retained archive causes subsequent verification to fail.

## TASK-OUTPUT

Report changed paths, build commands, toolchain, artifact sizes and digests, payload counts, independent reproducibility and round-trip results, negative checks and outstanding installation work.
End with the `VERIFICATION:` line.

## TASK-CONTEXT

<constraint>
Keep this task offline and confine mutable build and consumer fixtures to the numbered test scratch directory.
Do not create a real release, tracked `VERSION`, project pin, user cache entry, installer, bootstrap, tag or commit.
Do not change the distributed manifest, production resolver, role instructions, shared upstream repositories, profile selection or Writer verification.
Do not run models, publish artifacts or claim real-pin verification, launcher compatibility or completion of the cold-cache installation requirement.
</constraint>

<note>
The current payload has 26 files and the repository has no tracked release version.
The count is a planning observation; the authoritative inventory is `MANIFEST` and future additions may change it.
The upstream publisher uses `project-rules-v<version>.tar.gz` and three sidecars.
Compatibility concerns the file format and verification contract, with no claim of identical compressed bytes across different publishers or compressor versions.
</note>

## TASK-FILES

| Operation | Path |
|---|---|
| modify | `prompts/prompts-features/03-harness-startup-injection.md` |
| create | `tools/rules-bundle.sh` |
| modify | `Makefile` |
| modify | `README.md` |
| modify | `tests/03-artifacts-check.sh` |
| create | `tests/08-development-rules-bundle.sh` |

## TASK-VERIFY

- Run: `sh tests/08-development-rules-bundle.sh` from the repository root.
- Expected: exit 0, `PASS 08-development-rules-bundle`, identical independent builds and successful verification and composition from the scratch installation.
- Run: `make test` from the repository root.
- Expected: exit 0, `PASS 07-named-bundle-verification.sh`, `PASS 08-development-rules-bundle.sh` and `rules-test: 8 passed, 0 failed, 0 skipped`.
- Run: `git diff --check` and compare tracked and untracked changes with the declared operations and pre-task inventory.
- Expected: exit 0, clean whitespace and only authorized changes including the workflow status update.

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

OUTPUT: Report the build contract, counts, artifact evidence, independent comparisons, verification results and remaining installation work, ending with the `VERIFICATION:` line.
