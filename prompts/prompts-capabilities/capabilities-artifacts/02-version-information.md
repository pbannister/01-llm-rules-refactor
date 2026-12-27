# Build version information
<!-- roles: implementor -->
<!-- rule: version-information -->

Derive a program's version at build time from Git and the build date.
Use `date-branch-hash` with a `YYYY-MM-DD` date, current branch and short commit hash.
For a clean tagged commit use `date-branch-tag-hash`.
For uncommitted changes omit the tag and append `-changes` to the hash.
Test clean, tagged and dirty cases against known commits.

Use `scripts/version-generate.sh` to write `version_info.h` in the build output directory with its provenance, version components and a local build counter.
Increment the counter on every build and keep it ignored by Git.
Isolate `version_string()` and `version_build_counter()` in a separate compilation unit so a version change recompiles only that unit.
This program version is independent of the schema, launcher and named skill release versions.
