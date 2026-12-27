# Task: Extract optional capability and flavor overlays and declare role eligibility

## TASK-DESCRIPTION

- Create: `prompts/prompts-capabilities/capabilities-artifacts/01-generated-documentation.md`
Extract source authority, generation, freshness checks and verification of live facts.
- Create: `prompts/prompts-capabilities/capabilities-artifacts/02-version-information.md`
Extract build-time version derivation, provenance and consistency checks.
- Create: `prompts/prompts-capabilities/capabilities-artifacts/03-generated-data-products.md`
Extract the generation contract, input provenance, reproducibility and validation of generated data.
- Create: `prompts/prompts-capabilities/capabilities-artifacts/04-release-and-publishing.md`
Extract release identity, checks before publication, sanitization and served asset versioning.
Keep version derivation in the version overlay.
- Create: `prompts/prompts-capabilities/capabilities-artifacts/05-pinned-dependencies.md`
Extract dependency pinning and update requirements while preserving the separate authorization required to change project pins.
- Create: `prompts/prompts-capabilities/capabilities-execution/06-execution-boundary.md`
Extract execution environment identity, isolation, access constraints and limits on claims about live systems.
- Create: `prompts/prompts-capabilities/capabilities-execution/07-session-log.md`
Extract event ordering, durable evidence and session continuity without granting permission to change launcher state.
- Create: `prompts/prompts-capabilities/capabilities-execution/08-delegation-authority.md`
Extract limits on delegated authority, budgets and accountability without permitting recursive dispatch or replacing Supervisor routing.
- Create: `prompts/prompts-capabilities/capabilities-execution/09-failure-attribution.md`
Extract evidence requirements for distinguishing failures in the project, harness, transport and execution environment.
- Create: `prompts/prompts-flavors/01-semantic-sort-naming.md`
Extract naming structure and exceptions for applicable identifiers.
- Create: `prompts/prompts-flavors/02-cpp-conventions.md`
Extract C++ naming, external interface exceptions, formatting and compilation rules.
Leave universal implementation comparisons with the Implementor and distinguish shared naming rules from C++ refinements.
- Modify: `MANIFEST`
Register all eleven overlays exactly once in sorted order, preserving the existing kernel, role and script entries.
- Modify: `documents/02-rule-ownership.md`
Map each upstream family to its owner, observable checks and status, including rules already assigned to the kernel and roles.
Document the eligibility of each overlay by role, the reason for each inclusion, relevant task conditions, prerequisites and any conflicts.
Record unresolved coverage and justify any proposed retirement for later human review.
- Modify: `tests/00-manifest.sh`
Check distribution completeness under both relocated overlay directories.
- Modify: `tests/01-role-budgets.sh`
Require the eleven overlay files and their distinct ownership markers in complete roots while retaining partial-root validation.
Check the role declarations against the documented assignments and exercise missing, malformed, duplicate and unknown roles, an ineligible flavor, misplaced and duplicated markers and a duplicate core rule in an overlay.
Reject stale imported paths in the distributed overlays and retain all existing boundary and hygiene fixtures.
- Modify: `tests/fixtures/full-stack/AGENTS.md`
Use the example identifiers `capabilities-execution/06-execution-boundary` and `01-semantic-sort-naming` for the capability and flavor respectively.
- Modify: `tests/02-manifest-and-state.sh`
Check the updated full-stack fixture's normalized names and confirm that both resolve to distributed files in the expected directories.
Keep the standalone parser's synthetic list and invalid-input tests independent of overlay availability.
- Modify: `tests/03-artifacts-check.sh`
Include this ninth specification in the isolated bootstrap plan checks.

## TASK-OUTPUT

Report changed paths, the identifier and eligible roles of each overlay, individual and aggregate byte counts, ownership decisions, remaining coverage and test results.
End with the `VERIFICATION:` line.

## TASK-CONTEXT

<constraint>
Use the corresponding original filenames beneath `../00-project-rules/prompts/capabilities/` and `../00-project-rules/prompts/flavors/` as read-only sources.
Consult the applicability, identifier and repository hygiene sections of `../00-project-rules/prompts/03-conventions.md` and the local ownership inventory.
Adapt the rules to the named bundle layout without relying on a populated `common.in/` or duplicating core responsibilities.
An overlay identifier is its path relative to the capability or flavor root without the `.md` suffix.
Include one `<!-- roles: implementor -->` style line per overlay, using a nonempty space-separated list of unique lowercase role names in canonical role order.
Limit flavors to Implementor and assign each capability only to roles that need its instructions within their existing authority.
Include a unique `<!-- rule: ... -->` marker per overlay using the existing marker grammar.
Eligibility alone never activates a module, authorizes an operation or selects a dependency.
Retain the requirement for explicit project declaration and task relevance, and identify prerequisites without silently enabling other modules.
Keep runtime selection, composition, deviation validation, harness configuration, live actions and model runs outside this offline task.
</constraint>

## TASK-FILES

| Operation | Path |
|---|---|
| create | `prompts/prompts-capabilities/capabilities-artifacts/01-generated-documentation.md` |
| create | `prompts/prompts-capabilities/capabilities-artifacts/02-version-information.md` |
| create | `prompts/prompts-capabilities/capabilities-artifacts/03-generated-data-products.md` |
| create | `prompts/prompts-capabilities/capabilities-artifacts/04-release-and-publishing.md` |
| create | `prompts/prompts-capabilities/capabilities-artifacts/05-pinned-dependencies.md` |
| create | `prompts/prompts-capabilities/capabilities-execution/06-execution-boundary.md` |
| create | `prompts/prompts-capabilities/capabilities-execution/07-session-log.md` |
| create | `prompts/prompts-capabilities/capabilities-execution/08-delegation-authority.md` |
| create | `prompts/prompts-capabilities/capabilities-execution/09-failure-attribution.md` |
| create | `prompts/prompts-flavors/01-semantic-sort-naming.md` |
| create | `prompts/prompts-flavors/02-cpp-conventions.md` |
| modify | `MANIFEST` |
| modify | `documents/02-rule-ownership.md` |
| modify | `tests/00-manifest.sh` |
| modify | `tests/01-role-budgets.sh` |
| modify | `tests/fixtures/full-stack/AGENTS.md` |
| modify | `tests/02-manifest-and-state.sh` |
| modify | `tests/03-artifacts-check.sh` |

## TASK-VERIFY

- Run: `make test` from the repository root.
- Expected: exit status 0 and `rules-test: 4 passed, 0 failed, 0 skipped`.
- Run: `LC_ALL=C sort -cu MANIFEST` from the repository root.
- Expected: exit status 0 with no diagnostics.
- Run: `wc -c prompts/prompts-capabilities/capabilities-artifacts/*.md prompts/prompts-capabilities/capabilities-execution/*.md prompts/prompts-flavors/*.md` from the repository root.
- Expected: exit status 0, eleven nonempty file counts and one total.

## TASK-FEATURES

- `prompts/prompts-features/01-role-rule-corpus.md`
- `prompts/prompts-features/02-phase-artifact-gates.md`
- `prompts/prompts-features/03-harness-startup-injection.md`

## TASK-ACCEPTANCE

- `ROLE-CORPUS-R001`
- `ROLE-CORPUS-R005`
- `ROLE-CORPUS-R010`
- `ROLE-CORPUS-R011`
- `ROLE-CORPUS-R012`

OUTPUT: Report changed paths, overlay eligibility and bytes, ownership decisions, coverage gaps and tests, ending with the `VERIFICATION:` line.
