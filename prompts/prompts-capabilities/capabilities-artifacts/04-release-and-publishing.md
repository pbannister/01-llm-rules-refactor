# Release and publishing
<!-- roles: planner implementor -->
<!-- rule: release-and-publishing -->

Identify the release commit, expected artifacts, destination and separately authorized publication steps.
For program releases require the declared `capabilities-artifacts/02-version-information` contract.
Build from the named commit inside the publish procedure.
Have `scripts/release-gate.sh` reject a dirty build (`-changes`) or a version missing the current short commit hash.

Use `scripts/release-package.sh` to pack the same build reproducibly: sort entries, normalize ownership, use the commit timestamp and suppress gzip timestamps.
Check that repeated packing yields the same digest.
Before publication run `scripts/leak-gate.sh` on generated output using the single pattern source `scripts/sensitive-patterns.sh`.
For served assets derive one content token for each interdependent set, stamp every URL including transitive imports and fail the build on missing stamps.

For branch-based program releases reuse the commit's tag on retry and refuse a tag bound to another commit.
Honor an explicit tag; otherwise generate `v<YYYY-MM-DD>-<branch>` for an untagged commit and require an explicit tag on detached HEAD.
Default the title to `<YYYY-MM-DD> — <project name> (<branch>-<commit>)` unless supplied.
Skip redundant pushes and allow assets to be uploaded again.
Use stable asset names for `releases/latest/download/<asset>` and tagged download paths for pinned installs.
Keep named skill archives and their independent release scheme under the bundle contract.

Publish `SHA256SUMS`, `VERSION` and generated notes with installation and verification commands.
The POSIX `scripts/install.sh` must verify the download and refuse if verification is unavailable, except for an explicitly authorized project override where policy permits one.
Never waive required bundle verification.
Replace running executables by renaming a temporary file into place.
Print optional system-default changes for the owner to perform separately.
