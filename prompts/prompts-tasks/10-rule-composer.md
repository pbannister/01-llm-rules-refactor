# Task: Compose a deterministic prompt for one role and report its byte cost

## TASK-DESCRIPTION

- Create: `scripts/rules-compose.sh`
Implement an executable unattended shell entry point with `set -eu`.
Accept `--root <consumer>`, `--role <role>` and `--route <code|documentation|mixed|incident|handoff>`.
Require `--pass 1` or `--pass 2` for Writer only.
Accept repeatable `--capability <id>` and `--flavor <id>` selections from the authorized caller for this invocation.
Reject missing, duplicate scalar, malformed or unknown arguments and repeated selections.
Resolve the physical consumer root and consume the sibling `manifest-parse.sh` output as data without shell evaluation.
Resolve the rules root relative to the composer and limit shared inputs to regular files listed in its `MANIFEST`.
Check the established profile and route matrix before composition, including docs-only restrictions and independent records.
Accept only Supervisor and Recorder for independent incident and handoff routes.

Validate every declared overlay ID even if unused, including its category, path, unique ownership marker and ordered role declaration.
An explicit selection must be declared by the project and eligible for the selected role.
Include no overlays by default and never infer relevance by executing or interpreting task prose.
Reject conflicting selections, unknown dependencies and missing prerequisites without implicitly loading additional overlays.
Require `--release-kind program` or `--release-kind assets` exactly when selecting `capabilities-artifacts/04-release-and-publishing`.
For program publication require the project to declare `capabilities-artifacts/02-version-information` and the Implementor to select it explicitly; keep that module out of Planner prompts.
Allow both naming flavors to compose together under their documented precedence.

Assemble the kernel once, exactly one role, selected capabilities then flavors in bytewise identifier order, applicable writing guidance, optional consumer `prompts/10-project.md` and applicable validated deviations from `prompts/20-deviations.md`.
For Writer pass 2 only, obtain the verified guidance root through the sibling `bundle-resolve.sh --root <physical-root> --resolve guidance` interface.
Require a successful result naming one absolute verified directory and use its manifest to load the checklist, guidance reading order and numbered modules in that order.
Block on an unavailable resolver, failed resolution or missing required input.
Keep profile-wide bundle checks at startup separate from the decision to inject guidance into a role.
Never fall back to an unverified import or expose other roles' text through dependencies.

Validate deviations using an explicit source path, an exact unique quoted source line, a replacement and a justification.
Allow replacement only where the shared source explicitly marks that line overridable.
Reject stale, ambiguous, duplicate or protected anchors, including all kernel and role permission boundaries.
Validate anchors against original source bytes and apply each accepted replacement only to its active component.
Exclude unrelated deviation text and avoid presenting two competing versions of a rule.
Keep the current shared rules closed to replacement unless an explicit marker already exists.
Use synthetic marked sources for positive deviation fixtures.

Reject traversal, symlink escapes, missing or empty required files, unreadable inputs and malformed text with a specific diagnostic and nonzero exit.
Emit only the complete prompt on stdout after validation, with deterministic boundaries and LF endings.
On success report ordered component identifiers and byte counts plus a total on stderr.
Count emitted bytes after replacements, including separators and any deviation contribution exactly once, so the total equals `wc -c` on stdout.
Leave stdout empty on input failure and keep the consumer, episode state, pins and bundles unchanged.
- Modify: `MANIFEST`
Register the composer once in sorted order.
- Create: `tests/05-rules-compose.sh`
Use the shared test helpers, scratch copies of the real rule corpus and consumer fixtures for all three profiles, including a root with spaces.
Use a fixture-only sibling resolver with a synthetic guidance bundle and exercise missing, failing and incomplete resolver results.
Check every supported profile and role combination, both Writer passes, disabled roles, independent records and invalid routes.
Check content and order against independently constructed expectations, including every overlay, project extensions, approved fixture deviations and absence of unrelated modules.
Exercise malformed arguments, unknown and undeclared IDs, invalid role metadata, conflicting overlays, missing dependencies, unsafe paths and invalid anchors.
Verify repeated output and byte reports are identical across invocation directories and equivalent selection orders.
Include UTF-8, missing terminal newline and no-overlay cases, compare component sums with actual output size and check for unintended writes and partial output on rejection.
- Modify: `tests/03-artifacts-check.sh`
Include this tenth specification in isolated plan validation and preserve the existing gate tests.
- Modify: `prompts/prompts-features/03-harness-startup-injection.md`
Document the implemented invocation, route and selection contract, conditional prerequisites, conflict and deviation syntax, guidance resolver result and exact byte accounting with examples.
Describe the enforcement boundary between structural validation, reviewed local prose and launcher-controlled permissions.
- Modify: `README.md`
Add a minimal offline composition example for a schema-1 consumer and explain the separate output streams and pending Phase 5 dependencies.

## TASK-OUTPUT

Report changed paths, the interface and authority decisions, measured component and total bytes for representative fixtures across all profiles, test results and outstanding integration work.
Identify synthetic guidance measurements explicitly.
End with the `VERIFICATION:` line.

## TASK-CONTEXT

<constraint>
Use the overlay assignments and prerequisites in `documents/02-rule-ownership.md` and the feature profile matrix.
Keep consumer YAML schema 1 unchanged and preserve the existing `--verify guidance` final gate contract.
Do not implement production bundle resolution, profile files, launcher transitions, adapters, live evaluations or network operations.
Use only scratch consumers for mutable tests and leave upstream repositories unchanged.
</constraint>

<note>
The Phase 5 launcher will supply explicit task selections and persist successful output under the configured state directory.
`tests/04-harness-launch.sh` is reserved for launcher integration.
</note>

## TASK-FILES

| Operation | Path |
|---|---|
| create | `scripts/rules-compose.sh` |
| modify | `MANIFEST` |
| create | `tests/05-rules-compose.sh` |
| modify | `tests/03-artifacts-check.sh` |
| modify | `prompts/prompts-features/03-harness-startup-injection.md` |
| modify | `README.md` |

## TASK-VERIFY

- Run: `make test` from the repository root.
- Expected: exit status 0, `PASS 03-artifacts-check.sh`, `PASS 05-rules-compose.sh` and `rules-test: 5 passed, 0 failed, 0 skipped`.
- Run: `LC_ALL=C sort -cu MANIFEST` from the repository root.
- Expected: exit status 0 with no diagnostics.
- Run: `sh scripts/rules-compose.sh --root tests/fixtures/code-standard --role implementor --route code` from the repository root.
- Expected: exit status 0, one kernel and only the Implementor on stdout, with two component counts and a matching total on stderr.

## TASK-FEATURES

- `prompts/prompts-features/01-role-rule-corpus.md`
- `prompts/prompts-features/02-phase-artifact-gates.md`
- `prompts/prompts-features/03-harness-startup-injection.md`

## TASK-ACCEPTANCE

- `ROLE-CORPUS-R001`
- `HARNESS-INJECT-R004`
- `HARNESS-INJECT-R008`
- `HARNESS-INJECT-R010`
- `HARNESS-INJECT-R015`

OUTPUT: Report changed paths, composition and authority decisions, fixture byte measurements, tests and pending integration work, ending with the `VERIFICATION:` line.
