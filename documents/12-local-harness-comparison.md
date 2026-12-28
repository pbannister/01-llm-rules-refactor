# Local request comparison · 2026-12-28

Task 64I used the frozen original case 20 user message (A). Three installed clients received synthetic streams from a disposable loopback server. No model generated these answers. The [baseline](../tests/fixtures/interface-local-v1.json) records the CLI versions, launcher and request fingerprints, observed provider fields and answer marker checks. Two fresh runs produced identical summaries after normalization.

| Client and route | Review protocol | Tool definitions | Requested output cap | Additional model requests observed |
|---|---|---:|---:|---|
| OpenCode 2.6.7, custom OpenAI-compatible provider, wildcard deny | Chat Completions | 12 | 32,000 | One conversation title, including the assignment |
| dsh 0.4.0-rc.1, headless, deepseek-official | Messages | 23 | 256,000 | One session title, with JSON context |
| Aider 0.86.2, Ask, dry run, Git and mapping disabled | Chat Completions | 0 | Unspecified | None at the fixture |

The OpenCode user message matched the packet. Its transmitted schema still advertised tools under the tested permission configuration. The [custom provider](https://opencode.ai/docs/providers#custom) differs from the historical OpenRouter route. dsh appended a 770-character reminder in this environment, enabled thinking and supplied `dsh_plugin_packages`. Aider included a synthetic file-sharing exchange and two trailing line feeds, as in the earlier [composition probe](09-interface-comparison.md#aider-ask-after-repair). Its provider request also set temperature to zero. An omitted request field leaves the service default unknown.

The title and review responses carried different synthetic text. Every CLI printed the review marker and omitted the title marker on stdout. This check covers successful text extraction only. Tool exposure and tool execution require separate evidence. The fixture never requested a tool. Counts cover requests reaching the fixture; other startup traffic can be blocked before reaching it.

### Implications for a matched trial

- Counting process launches underestimates possible charges. Enforce a single request at the transport boundary and account for title generation before considering a paid comparison. An auxiliary request can also contain the assignment.
- Each client differs from the controlled direct baseline. Resolve tool schemas, thinking, sampling, session metadata, protocol and output caps before attributing a difference to model quality. Preserve native behavior in a separately labelled comparison if parity would remove the feature being studied.
- These results describe the tested versions and disposable configurations. They cannot explain the historical OpenCode markup or dsh denial on their own. None of these three profiles is cleared for live dispatch.

## Offline revision check

Use `make test` for the portable fixture checks. On Linux x86-64 with Landlock ABI 4+, libseccomp and all three installed clients, run:

```sh
TMPDIR=/tmp/opencode CHECK_LOCAL_HARNESSES=yes sh tests/15-interface-local.sh
```

The [probe](../tools/interface-local.py) starts each client with a fresh home, working directory and synthetic credentials. OpenCode uses a private local server. The installed dsh wrapper depends on the real home, so the probe selects its Node 26.13.1 executable directly. Linux restricts outbound TCP connections by port to the fixture and, for OpenCode, the private service port. The configured URLs use loopback. Port filtering does not enforce destination IP or isolate the filesystem. Use only trusted installations and synthetic data. Server output and temporary credentials are discarded with the temporary home.

The comparison sorts calls by purpose, replaces temporary home paths and ISO dates in message text, and compares the resulting digests and request summaries. Launchers may be small scripts; their hashes do not cover every dependency. Changes in platform, prompt dates, installation paths, title scheduling or context can cause differences. Inspect the diff and retain the previous baseline. Do not update it automatically. For a new revision repeat twice in an isolated installation and retain both summaries alongside the results of the Pi offline tests and synthetic error replay.

## Proposed repeatability control · no live authorization

First measure variation without changing any harness. Use four fresh direct `deepseek-flash` initial requests in A, B, B, A order with the original role and user input, same route, thinking off, no tools or sampling overrides, no retries, one request and 180 seconds per trial. The two observations per condition are diagnostic only. Record all exclusions, completion and tool behavior, structural compliance, unsupported claims and independently assessed evidence coverage. Keep all reports, including failures. With 8,192 input and 4,096 output tokens per call at the pilot's USD 0.30/1.20 per million rates, four calls would cost at most an estimated USD 0.0294912. Recheck rates, approve a separate ledger and budget, and freeze the assessment plan before any new paid work.
