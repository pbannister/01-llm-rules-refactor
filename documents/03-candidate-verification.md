# Phase 5 local candidate verification

On 2026-12-27 the operator approved these exact pins for cold installation and warm reuse in a disposable HOME.
The approval excludes model execution, publication and installation in the operator's HOME.
The build directory is `bundles.out/candidates-2026-12-27.1-2026-12-23.3/`.
The following values preserve the review evidence if that ignored directory is cleaned.

## Rules

`rules/project-rules-v2026-12-27.1.tar.gz` contains 37 payload files from `ee80c7a823d2e98ad9648f66585477f23840af48`.

```text
version = 2026-12-27.1
sha256 = b124b8781c73e04cca9adad309eeaaad3fd74a0d554af4fd8e23a2b2b48c43a3
manifest_sha256 = 651e4493a5c18f8f4e2cd124583c2683d3a921f2534533d402b8ab3ffc4b052b
```

## Guidance

`guidance/guidance-writing-v2026-12-23.3.tar.gz` contains 10 payload files from `00-guidance-writing` tag `v2026-12-23.3` at `67c721e669e8886903aa9ad29d342beb84adc1d9`.

```text
version = 2026-12-23.3
sha256 = dab43a090fb2cafe796b2aed19c601e3e99ac06b179cf06d8cd10e607f813eaa
manifest_sha256 = d4ac33173281c6e25dbcb74a6b30f8d0699408a67b1009eb935a4515678f1694
```

## Results — verified 2026-12-27

Both archives reproduced byte-for-byte across two builds and matched their committed inventories and payloads.
The guidance archive also matched the existing upstream build after reproducing its directory modes.

`make -j2 test-all` passed with the candidate directory as `RELEASE_PROJECT` and approval scoped to that invocation.
The production resolver verified both cold installs and both warm installs.
The cache paths, file inventories, inode numbers, change times and modification times remained identical across reuse.
The portable suite passed all 12 tests without skips.
OpenCode V2.6.7 and `dsh` 0.4.0-rc.1 passed 40 file permission cases using scripted loopback responses across five roles, two state directories and two modes each.
These checks do not score Writer case 07 or establish human acceptance of model output.

## Revised rules candidate — verified 2026-12-27

The operator approved rules `2026-12-27.2` from `1eb4747bb33f35154870210dbd08755aae6d903f` with the same guidance pin for isolated cold and warm verification.
Use `bundles.out/candidates-2026-12-27.2-2026-12-23.3/` for this pair.

```text
version = 2026-12-27.2
sha256 = 6cd4706f8463721a4b40e926d9c80bd01649b0a43f953218712cf1b3b958dcdf
manifest_sha256 = 597ffd15def009a1cf5fdcc5fdcf42a210921f9a186e9f0ba399dfc5ac2701c2
```

The previous rules candidate blocked the Writer's access to the draft, handoff and receipt in pass 2.
Only the launcher, both renderers and the Cordis permission policy changed in the 37-file payload.
Guidance remained byte-identical.
Both native suites passed with the three exact reads enabled, a denied draft edit and a denied read from a different episode.
All 12 portable suites passed.
`make test-live` verified the revised pair after cold installation and unchanged warm reuse in a disposable HOME.
The operator deferred the live Writer evaluation, so case 07 remains unrun and unscored.

## Native model resolution candidate — verified 2026-12-27

The operator approved rules `2026-12-27.3` from `454b80ea526c876bfc3b13bee3fa8b9e09d95237` with the unchanged guidance `2026-12-23.3` pin above.
The directory `bundles.out/candidates-2026-12-27.3-2026-12-23.3/` contains the reviewed pair.

```text
version = 2026-12-27.3
sha256 = a07b4416482769a297fc1b3dc6b558f8595484142169176e5bdc59364a2a7c16
manifest_sha256 = 2d5e39b668184aedd560775e2340ab9e6384294827d32d4f450059c892bea1d6
```

`make test-live` passed for both archives in a disposable HOME.
The production resolver accepted the cold installations and the unchanged caches after reuse.
The operator separately authorized one fresh OpenCode Writer review using the configured Writer model.
Cache verification does not assign a behavioral score.

## Phase 6 pilot candidate — verified 2026-12-27

The operator approved rules from `2e3d4217952f7678d784fbbc27b8ac41c08731a5` for the isolated pilot with unchanged guidance `2026-12-23.3`.
`sh tools/prepare-candidates.sh 2026-12-27.4 2026-12-23.3` produced the following rules pin:

```text
version = 2026-12-27.4
sha256 = 58318f88ef9e883513a18f3526fe7740229ae6943fc8abe934545bac3d813148
manifest_sha256 = 8b1954f6299b98c03e8a8a52245d81d904b02129b40e68cbebc54ad5d24dc755
```

`make test-live` verified cold installation and warm reuse of both archives in a disposable HOME.
The [pilot record](../records/01-pilot-outcome.md) separates compatibility checks from live episode evidence.

## Eight-agent development candidates — verified 2026-12-27

The operator approved both development pins for isolated testing.
Rules and the three staged prose modules came from `0e8bfa971a04e189ad8b0844dda44c10bd4b8b02`.
Guidance combines those modules with publisher commit `67c721e669e8886903aa9ad29d342beb84adc1d9` (`2026-12-23.3`).
The rules archive predates Task 46's shared model fallback.

`skills.in/rules.lock`:

```text
version = 2026-12-27.5
sha256 = f501913ea47426c74efad85643c3d0354c5dee3576e3f7e24f77261591caa08a
manifest_sha256 = b30a58d44c4f26b7e83bf32929ac4b77ce6f70b20ae82b3edfb976869e57b0a2
```

`skills.in/guidance.lock`:

```text
version = 2026-12-27.1
sha256 = d1eaca91b250da47498ad606db6328e9a54e07bd47bad4dd79e4fa8918d245a3
manifest_sha256 = 21c450752cf24f8e5f138b738b5e405d0ca481ee48c6deac6b65f87378aecd0f
```

`make test-live` passed using `bundles.out/candidates-2026-12-27.5-2026-12-27.1/` and a disposable HOME.
The resolver verified each cold install and verified it again after the installer reused the same cache path.
The snapshots showed unchanged entries, inodes, change times and modification times.
Live behavioral evaluation remains pending.

## Shared model fallback candidate — 2026-12-27

From `4050f0a8b115b0a90671e047b00030e91e185e5d`, `sh tools/prepare-candidates.sh 2026-12-27.6 2026-12-23.3 --prose-dev 2026-12-27.1` produced matching duplicate builds.
The guidance archive and lock matched the approved `2026-12-27.1` files byte for byte.
Compared with rules `2026-12-27.5`, only `scripts/model_resolve.py`, `VERSION` and `MANIFEST.sha256` changed.

The operator approved this `skills.in/rules.lock` for isolated installation and offline verification with unchanged guidance `2026-12-27.1`:

```text
version = 2026-12-27.6
sha256 = 3ed66435faefb82be7e409ac3794773455ccab55090559944117d3da7a6c8cf6
manifest_sha256 = 63f9aef53867292ce3d16f933220f52e5c85f3c7df84b1201fb0454559303af5
```

`make test-live` verified cold installation and unchanged warm-cache reuse for both approved archives in a disposable HOME.
The local resolver matched the archived script byte for byte.
Without CLI or tier overrides, all eight agents resolved to `openrouter/~deepseek/deepseek-flash-latest` in both OpenCode modes and `deepseek-official/deepseek-flash` in headless `dsh`.
All eight explicit OpenCode preferences took precedence over the configured shared default.
The `dsh` web profile lacked an explicit model. No inference ran.

## Stage A repairs — verified 2026-12-27

From `650a38dffc61bb58a13a47e14f1de913e9b91cad`, `sh tools/prepare-candidates.sh 2026-12-27.7 2026-12-23.3 --prose-dev 2026-12-27.1` produced two matching builds.
The guidance archive and lock were byte-identical to approved guidance `2026-12-27.1`.
Only `bin/harness-launch.sh`, `scripts/artifacts-check.sh` and `scripts/review_evidence.py` changed in the rules payload apart from checksum and version metadata.
The operator approved the following rules pin with unchanged guidance for isolated verification:

```text
version = 2026-12-27.7
sha256 = 48d325258278765a00af3435d596250c3454c8a844956d78642aa5e07e7f61df
manifest_sha256 = f23db5b2ce27332b118ff56a8b61ad8f322d4b33d1091f47ee0c275b47c220db
```

`make test-live` verified both installations and unchanged warm caches in a temporary home.
Six fresh fixtures rendered matching prompts for the two adapters. Both case 18 assignments listed only `export.md` for editing.
The new split handoff format changes the seeded inputs for 17 and 18. Keep earlier results associated with their original pins.

## Project review format — verified 2026-12-27

The operator approved the Task 56 development candidate from `bd6f314bd681555f630f39a0ed0d2f0c510cec6e` for isolated verification with guidance `2026-12-27.1`.
`sh tools/prepare-candidates.sh 2026-12-27.8 2026-12-23.3 --prose-dev 2026-12-27.1` produced matching duplicate builds.
The guidance lock and archive match the previous pair byte for byte.
Compared with rules `2026-12-27.7`, only the Project Reviewer module, episode workflow and review evidence verifier changed outside version and checksum metadata.

```text
version = 2026-12-27.8
sha256 = ff9085f3fe689d37c91ba6c73e1444c2d460e2d37eda0ff6ff292779846b63f8
manifest_sha256 = 0f0da95d1eab42236b286c28ef70bdad135146abedf4aeccdbd5595192851985
```

`make test-live` verified cold installation and unchanged warm caches for both archives in a disposable home.
The separate live authorization covers one fresh headless dsh case 15 only.
