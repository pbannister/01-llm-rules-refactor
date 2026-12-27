# Task: Resolve startup profiles before composing a role prompt

## TASK-DESCRIPTION

- Modify: `prompts/prompts-features/03-harness-startup-injection.md`
Specify the profile schema, resolver interface, output order and failure behavior for `HARNESS-INJECT-R001` and `HARNESS-INJECT-R002`.
Use a separate restricted YAML grammar for bundle-owned profiles: UTF-8 with LF and required top-level `schema: 1`, `roles:`, `routes:` and `guidance:` fields.
Use two-space direct children for a role-to-tier mapping and a block list of distinct route names.
Allow only plain identifiers, the schema integer and the specified block structures.
Reject duplicates, unknown or missing fields, empty collections, invalid types, unsupported schemas and additional YAML constructs.
The filename identifies the profile. Role names select canonical modules without accepting arbitrary paths.
Use `guidance: writing` for documentation and mixed routes only, or `guidance: always` for every enabled route.
Every profile requires the rules bundle.
Default Supervisor, routine Planner and Recorder to `fast`, Implementor to `reasoning` and Writer to `prose`.
Reserve `reasoning` for explicitly identified ambiguous Planner assignments as a later launcher selection.
Do not infer ambiguity from task text or choose provider identifiers here.
- Create: `profiles/code-standard.yaml`
Enable all five roles and all five routes with guidance required on writing routes only.
- Create: `profiles/docs-only.yaml`
Enable Supervisor, Planner, Writer and Recorder for documentation, incident and handoff as allowed by the route matrix.
Require guidance on every enabled route.
- Create: `profiles/full-stack.yaml`
Enable all five roles and all five routes with guidance required on every route.
- Create: `scripts/profile-resolve.sh`
Provide an executable unattended entry point `sh scripts/profile-resolve.sh --root DIR --route ROUTE --role ROLE` using repository shell conventions and isolated Python 3 standard library where needed.
Invoke the sibling `scripts/manifest-parse.sh --root <physical-root>` once as the sole consumer configuration reader.
Treat normalized output as literal data.
Load the selected profile only from the script's own rules bundle.
Require manifest-listed helpers, profile and enabled role modules, regular nonempty files and no symlink components under the bundle root.
Validate the entire selected profile, including required workers for every declared route.
Apply the existing five-route role matrix and profile restrictions before returning any result.
Reject unknown, malformed or disabled combinations, including Supervisor and Recorder requests on disabled routes.
On success emit the unchanged normalized consumer records followed by `ROUTE`, `ROLE`, `ROLE_MODULE`, `MODEL_TIER` and one `REQUIRED_BUNDLE` per dependency, in that order as LF-terminated `KEY=value` lines.
Use a bundle-relative module path and list `rules` first, then `guidance` when required by the profile and route, regardless of the selected role.
On failure emit a diagnostic to stderr, return nonzero and leave stdout empty.
Never fall back to consumer profile files, default roles or provider settings.
- Modify: `scripts/rules-compose.sh`
Use the shared resolver for normalized declarations, eligibility and module selection.
Remove duplicated profile and route decisions from the composer.
Keep the existing CLI, Writer pass checks, explicit overlay selection, deviation validation, component order and exact byte reporting.
Exclude profile metadata from the prompt. Keep guidance injection and the existing bundle resolver call exclusive to Writer pass 2 during composition.
- Modify: `MANIFEST`
Register the three profiles and resolver exactly once in sorted order.
- Modify: `README.md`
Show minimal consumer frontmatter and a resolver invocation, link the profile contract and distinguish declared dependencies from later startup verification.
Keep this repository's orientation file outside the consumer contract.
- Create: `tests/06-profile-resolution.sh`
Use the standard test helpers and isolated scratch bundles and consumers.
Assert exact records and repeatability for every profile, route and role against independent expectations.
Cover Writer eligibility, role tiers, route-wide guidance requirements, disabled routes, invalid options, paths with spaces and unchanged consumer overrides.
Reject malformed profiles, missing worker prerequisites, invalid tiers and guidance, missing or unlisted files and symlinks.
Prove a valid scratch tier change affects resolver output and consumer shadow files cannot override or replace bundle files.
Check diagnostics, empty stdout on failure, no writes and operation without pins, caches or installed harnesses.
- Modify: `tests/05-rules-compose.sh`
Preserve the existing independent matrix, isolation and byte checks.
Demonstrate that a broken selected profile fails composition before prompt output and that tier metadata cannot change prompt bytes.
Keep synthetic guidance confined to scratch fixtures.
- Modify: `tests/03-artifacts-check.sh`
Include this twenty-second specification in isolated plan validation.

## TASK-OUTPUT

Report changed paths, schema and CLI, resolved role and bundle examples, test results and remaining startup work.
End with the `VERIFICATION:` line.

## TASK-CONTEXT

<constraint>
Keep the consumer parser, phase gates, episode state, distributed instructions, overlays and existing behavioral cases unchanged.
Do not implement bundle verification, provider mappings, automatic tier escalation, bootstrap installation, launcher dispatch or harness adapters in this task.
The resolver reports required names only.
Production startup must still verify the pinned rules bundle before running any bundled helper and verify all required bundles before dispatch.
Run offline only, with mutable fixtures under the test scratch directory.
Do not start a model, access external services or modify upstream repositories.
</constraint>

<note>
This draft uses the paths that Task 21 will establish. Ratify it only after the migration passes verification.
The architectural plan specifies worker model preferences and leaves the Supervisor default open.
The proposed fast Supervisor tier applies only when a Supervisor is requested.
Direct headless work still requires no Supervisor model.
Profile selection must never implicitly enable an overlay.
The existing numbered test runner discovers the new suite automatically.
Reserve test 04 for launcher integration.
</note>

## TASK-FILES

| Operation | Path |
|---|---|
| modify | `prompts/prompts-features/03-harness-startup-injection.md` |
| create | `profiles/code-standard.yaml` |
| create | `profiles/docs-only.yaml` |
| create | `profiles/full-stack.yaml` |
| create | `scripts/profile-resolve.sh` |
| modify | `scripts/rules-compose.sh` |
| modify | `MANIFEST` |
| modify | `README.md` |
| create | `tests/06-profile-resolution.sh` |
| modify | `tests/05-rules-compose.sh` |
| modify | `tests/03-artifacts-check.sh` |

## TASK-VERIFY

- Run: `make test` from the repository root.
- Expected: exit 0, `PASS 05-rules-compose.sh`, `PASS 06-profile-resolution.sh` and `rules-test: 6 passed, 0 failed, 0 skipped`.
- Run: `sh scripts/profile-resolve.sh --root tests/fixtures/code-standard --route code --role implementor`.
- Expected: exit 0, `ROLE_MODULE=prompts/prompts-roles/20-rules-implementor.md`, `MODEL_TIER=reasoning` and only `REQUIRED_BUNDLE=rules`.
- Run: `sh scripts/profile-resolve.sh --root tests/fixtures/code-standard --route documentation --role planner`.
- Expected: exit 0, `MODEL_TIER=fast` and both `REQUIRED_BUNDLE=rules` and `REQUIRED_BUNDLE=guidance` in that order.
- Run: `sh scripts/profile-resolve.sh --root tests/fixtures/docs-only --route mixed --role supervisor`.
- Expected: nonzero exit, empty stdout and a disabled-route diagnostic on stderr.

## TASK-FEATURES

- `prompts/prompts-features/01-role-rule-corpus.md`
- `prompts/prompts-features/02-phase-artifact-gates.md`
- `prompts/prompts-features/03-harness-startup-injection.md`

## TASK-ACCEPTANCE

- `ROLE-CORPUS-R001`
- `ROLE-CORPUS-R010`
- `ARTIFACT-GATE-R008`
- `HARNESS-INJECT-R001`
- `HARNESS-INJECT-R002`
- `HARNESS-INJECT-R004`
- `HARNESS-INJECT-R008`
- `HARNESS-INJECT-R015`

OUTPUT: Report paths, schema, interface, sample resolutions, checks and remaining startup work, ending with the `VERIFICATION:` line.
