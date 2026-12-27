# Task: Verify pinned named bundles before returning a local directory

## TASK-DESCRIPTION

- Modify: `prompts/prompts-features/03-harness-startup-injection.md`
Specify the offline verification interface and the on-disk contract for `HARNESS-INJECT-R003` under Named skill bundles.
Keep the existing bundle-name grammar, direct project pins, versioned cache and optional import paths.
Define UTF-8 LF pins with blank lines, whole-line `#` comments and one literal `key = value` line per field in any order.
Require `version`, `sha256` and `manifest_sha256` exactly once.
Accept the existing publishers' optional `repository` and `asset` together, once each, as inert metadata only.
Require an owner/repository slug and a plain archive basename ending in `-v<version>.tar.gz` when present.
Use the current publishers' unprefixed `YYYY-MM-DD.N` versions with a valid date and positive decimal counter without leading zeros, and 64 lowercase hexadecimal characters per SHA-256 digest.
Reject unknown, duplicate, missing, empty, malformed or ambiguous fields without interpreting shell syntax.
Define each installed directory as the extracted release root plus its original compressed archive retained as `bundle.tar.gz`.
The pin's `sha256` covers the original archive bytes and `manifest_sha256` covers the exact `MANIFEST.sha256` bytes.
Distinguish read-only verification from a later atomic cold-cache installer and the independent bootstrap's verification of the rules bundle.

- Create: `scripts/bundle-resolve.sh`
Provide an executable unattended shell entry point using isolated Python 3 standard library, consistent with the profile resolver.
Require `--root DIR` and exactly one of `--verify NAME` or `--resolve NAME`, with optional `--local` and no other or repeated arguments.
Resolve the physical consumer root and read only its direct `skills.in/<name>.lock` for the requested bundle.
Default to `$HOME/.cache/project-skills/skill-<name>-v<version>/` with an absolute HOME; never consult a legacy pin or discover imports.
Use `--local` only for the matching versioned `skills.in/` import.
For rules or guidance, treat a set `LLM_RULES_DIR` or `GUIDANCE_WRITING_DIR` respectively as an explicit absolute installed-directory selection, including for existing callers without `--local`.
Ignore overrides for unrelated names; reject an empty or relative applicable override or its combination with `--local`.
Apply identical checks to every source without fallback, writes, extraction, fetching, repairs or execution of bundle contents.
Reject symlink components below the physical consumer root for pins and imports, below HOME for cache entries, and throughout override paths and installed trees.
Reject control characters in returned paths and nonregular, linked or empty pin and metadata files.

Verify the archive digest before inspecting its gzip-compressed tar contents without extracting them.
Accept the publishers' root `.` directory and one optional leading `./` per member; require unique normalized relative names and ordinary files or directories only.
Reject absolute, escaping, empty, backslash, control, duplicate and conflicting path components, links, special files and reserved archive-name collisions.
Require `VERSION`, `MANIFEST` and `MANIFEST.sha256` at the archive root and byte-identical installed copies.
Match `VERSION` to the pin and verify the checksum manifest digest.
Require a nonempty unique set of normalized payload paths in `MANIFEST` and the same set in `MANIFEST.sha256` using `<sha256><two spaces><path>` lines.
Treat those three metadata files and the retained archive separately from payload entries.
Check exact file coverage and every payload digest in both archive and installed tree, including on repeated calls.
Reject missing, altered, extra or unlisted files, unsafe filesystem entries and mismatched versions even when other checks pass.
On success `--verify` emits nothing and `--resolve` emits only the absolute physical installed directory followed by LF.
On failure exit nonzero with empty stdout and an actionable stderr diagnostic identifying the bundle and failed check without disclosing pin contents, secrets or absolute home paths.

- Modify: `MANIFEST`
Register the resolver once in sorted order.
- Modify: `README.md`
Document pin syntax, retained archive and installed-tree layout, source selection, both commands and the missing-cache behavior.
Explain how to verify each `REQUIRED_BUNDLE` name and why a bundled helper cannot establish trust in its own invocation.
- Modify: `tests/03-artifacts-check.sh`
Include Task 23 in isolated plan validation.
Remove the copied resolver only within the scratch helper directory for the existing missing-verifier test and preserve the independent argument and failure checks.
Exercise final Writer verification with the real helper against an isolated pinned guidance installation, then reject changed guidance after a successful check.
- Modify: `tests/05-rules-compose.sh`
Use the already listed resolver without appending a duplicate manifest entry.
Retain synthetic resolver diagnostics in scratch and the independent composition matrix.
Exercise real pinned guidance resolution for Writer pass 2, compare exact prompt bytes and counts, then reject a changed installation before output.
Keep all other roles and Writer pass 1 independent of guidance resolution during composition.
- Create: `tests/lib/bundle_fixture.py`
Provide a test-only fixture builder shared by the three suites for isolated tar archives, extracted trees and direct pins under each suite's scratch directory.
Use independent expected data and standard-library operations; never use the resolver to prepare its own inputs or extract untrusted members.
- Create: `tests/07-named-bundle-verification.sh`
Use the standard test helpers, a private HOME and cleared development overrides for deterministic tests.
Exercise both modes for rules, guidance and a distinct hyphenated name, three- and five-field pins, spaces in roots, default cache, explicit imports and each override.
Verify dependencies from real profile resolver output using scratch pins and no harness, network or user cache.
Check exact output, repeatability, actionable failures, no writes and no automatic import selection.
Test missing cache with a valid unselected import, invalid selected sources with a valid cache, conflicting selections, invalid options, unsafe names and malformed pins.
Test wrong versions, changed archives, metadata, payloads and pin digests, duplicate and unsafe archive members, malformed manifests, links, special files, extra and absent files and occupied same-version entries with different digests.
Use independently re-pinned malformed archives to reach checks beyond the archive digest.
Verify that failures never return a path, run an included script, alter an installation or populate a consumer directory.

## TASK-OUTPUT

Report the implemented pin and installation formats, source selection, verified commands, negative checks, Writer integration results and remaining startup work.
End with the `VERIFICATION:` line.

## TASK-CONTEXT

<constraint>
Run offline with mutable fixtures confined to each suite's isolated test scratch directory.
Do not modify real pins, imports, caches, upstream publishers, role instructions, consumer parsing, profile resolution, composer or phase-gate production code.
Do not install or build production releases, implement bootstrap or launcher dispatch, migrate consumers, start models or score Writer case 07.
Preserve the reserved launcher suite number 04.
</constraint>

<note>
Both existing publishers generate five-field lockfiles and tar archives rooted at `.` with three metadata files and per-payload checksums.
The retained archive's installed filename is independent of the publisher's asset name.
An existing checkout or extracted import without the archive cannot satisfy this proposal.
Successful verification establishes consistency with the selected project pin; the pin and initial verifier still need a trusted source.
Cold installation, reproducible development packaging, compatibility checks and verification with real pins remain separate Phase 5 work.
</note>

## TASK-FILES

| Operation | Path |
|---|---|
| modify | `prompts/prompts-features/03-harness-startup-injection.md` |
| create | `scripts/bundle-resolve.sh` |
| modify | `MANIFEST` |
| modify | `README.md` |
| modify | `tests/03-artifacts-check.sh` |
| modify | `tests/05-rules-compose.sh` |
| create | `tests/lib/bundle_fixture.py` |
| create | `tests/07-named-bundle-verification.sh` |

## TASK-VERIFY

- Run: `make test` from the repository root.
- Expected: exit 0, `PASS 03-artifacts-check.sh`, `PASS 05-rules-compose.sh`, `PASS 07-named-bundle-verification.sh` and `rules-test: 7 passed, 0 failed, 0 skipped`.
- Run: `sh scripts/bundle-resolve.sh --root tests/fixtures/code-standard --verify rules`.
- Expected: nonzero exit, empty stdout and a missing `skills.in/rules.lock` diagnostic on stderr before any cache lookup.
- Run: `sh scripts/bundle-resolve.sh --root tests/fixtures/docs-only --resolve guidance`.
- Expected: nonzero exit, empty stdout and a missing `skills.in/guidance.lock` diagnostic on stderr without creating an import.
- Run: `git diff --check` and inspect the operation table against changed and newly created files.
- Expected: exit 0 and no changes outside the authorized paths and workflow status update.

## TASK-FEATURES

- `prompts/prompts-features/01-role-rule-corpus.md`
- `prompts/prompts-features/02-phase-artifact-gates.md`
- `prompts/prompts-features/03-harness-startup-injection.md`

## TASK-ACCEPTANCE

- `ROLE-CORPUS-R001`
- `ROLE-CORPUS-R010`
- `ARTIFACT-GATE-R003`
- `ARTIFACT-GATE-R005`
- `HARNESS-INJECT-R003`
- `HARNESS-INJECT-R015`

OUTPUT: Report the verification contract, commands, test evidence, Writer integration and remaining startup work, ending with the `VERIFICATION:` line.
