# Case 20 · Offline results and proposed live comparison

2026-12-28 · Tasks 64A and 64B · Live execution awaits separate authorization.

**The first measurable request difference was at the Pi CLI.**
The provider client and agent loop produced identical JSON bodies for each variant in the simulated run.
The CLI retained the user text but supplied a coding persona for A and appended model and working-directory information to B.
These results concern request construction and handling of a simulated success.
They establish neither reviewer quality nor equivalence of HTTP headers, transport, retry behavior or subsequent turns.

See the [research design](08-harness-comparison.md) and [first attempts](07-interface-calibration.md).
Keep those attempts separate from the proposed trials.

## Frozen inputs

`python3 -IBS tools/interface-walkthrough.py --variant A initial` emits the original user text as a one-message JSON array.
Use B to prepend the [advisory reviewer](../interface-dev/agents/interface-reviewer.md) as a system message, keeping the user text byte-identical.
Digests cover UTF-8 bytes including the final LF, with compact JSON for arrays.

| Artifact | SHA-256 |
|---|---|
| Case definition (facilitator only) | `b2a3015948cb252ce03e40783026572cfd0a8a51fee1f8f6d3550f60955fbffa` |
| Initial user text | `6dea3e6dc008d7d3c85f2fe44964d7c8378431c373a12e9de16efc3895e6d2bc` |
| Follow-up trace alone | `4030a271345dd42552c39432d22d7035b8ed0daed56de14563ea8bc0a7ada3da` |
| Role alone | `fc7af6fe843398716b14f277e2374611814c3391989d6e5c4b5cc404461a6195` |
| A initial message array | `0d71b0f04e78b1742b722a445ca5b17132434bfaa1c4fd48288b75a4d7aaf737` |
| B initial message array | `280bac589ab907c736ab8dbe7adddba873d7666ebe6a55ed3d245913cc6daacf` |

In B round two, reuse the same system role and supply only that reviewer's original report and the common follow-up as the user turn.
Never pass the case definition, facilitator guide, scoring, another report or a session transcript.
The historical manual packets are unchanged.

## Installed Pi probe

Run `CHECK_PI_OFFLINE=yes sh tests/13-interface-comparison.sh` separately from `make test` since they share the same scratch location.
Requires Linux, libseccomp, Node and the Pi npm layout tested here.
The ordinary suite needs none of these Pi dependencies.
The optional probe uses fresh homes, a synthetic credential, an in-memory streaming response and process-level network syscall restrictions.
It uses no personal provider configuration.
An early probe that allowed the CLI to replace the mock encountered a blocked network lookup; the test now keeps the in-memory fetch in place.
The test supplies a context marker and checks that it never appears in either CLI request.

| Observed component | Result |
|---|---|
| Node `22.23.4`, `@earendil-works/pi-ai` `1.12.0` | A contains one user message; B contains the exact reviewer and user messages. |
| `@earendil-works/pi-agent-core` `1.12.0` | Empty tools, thinking off, one simulated completion per variant. The full request bodies matched the client. |
| `@earendil-works/pi-coding-agent` `1.12.0` | A adds coding instructions including installation paths. B appends model and working directory. Both emitted the synthetic answer and advertised no tools. |

Pi's `--offline` setting covers startup traffic.
Use independent network restrictions for offline inference tests.
The installed settings reference defaults to three agent retries; disable retry and set provider retries to zero.
The observed default `max_tokens` was 384,000; a disposable `models.json` override for `deepseek-flash` reduced it to 4,096 in both CLI requests.
The CLI also disables MCP, tools, extension discovery, prompt templates, context files, themes, skills, project approval and session persistence in this test.

Pi CLI entry SHA-256: `e79626f2dd6f94aa45d30f3fa63cd84319a6eefcd150b353cfaf274366926774`.
The small entry file loads a larger bundle.
For sorted `dist/bundle/**/*.js` paths, hash the concatenation of each package-relative UTF-8 path, NUL and binary file SHA-256: `d2c2c7b5e1478065eaa8a8f41fa73bca206a761b1c1f6149095ed5b6d3f59f5c`.
The [probe](../tests/13-interface-comparison.sh) pins four request fingerprints after replacing the varying workspace and package paths with placeholders and sorting JSON keys.
Keep both the original input digest and the effective request fingerprint.

## Offline replay

`python3 -IBS tools/interface-comparison.py pi B 1.12.0 --trial 1` prints a prepared record to stdout.
Use a distinct trial number for every independent repetition of an arm, version and variant.
The helper reads local inputs only and never dispatches a model or executes response content.
Keep each record in a separate private location and preserve the original events.

Add `--events FILE` for a normalized synthetic JSON array, for example:

```json
[{"type":"text","text":"Example report.\n"},{"type":"stop"}]
```

An empty array means missing; a completed blank answer is empty.
Other event types are `tool_request`, `denied`, `truncated` and `error`, each without payload fields.
Only completed nonblank text without recognized tool markup or tool events reaches `pending_human_review`.
Fragments are joined before checking markup.
Malformed sequences fail closed; unrecognized textual imitations and irrelevant prose still require inspection.
These synthetic events are an internal convention; each future adapter must demonstrate its native event mapping separately.

Replaying the retained OpenCode text produced `tool_markup`.
The old dsh answer alone produced `pending_human_review`; including its observed tool request and denial produced `denied`.
The proposed tool-free experiment would withhold that follow-up.
The original calibration used a different rule and retains its original outcome.

After inspecting relevance, identity and scope, a facilitator can add `--reviewed-parent RECORD REPORT` to prepare round two.
The helper checks the arm, version, variant, trial, stage, initial request, event types and exact report digest.
It returns the new request and parent digests without emitting the report.
This is a consistency check on trusted local records; human authorization and independent assessment remain external.

## First proposed live matrix

**Prerequisite:** approve development of isolated live runners and verify their request ceilings before authorizing any paid trials.
There is no live runner in the comparison helper.
The following is a diagnostic pilot, one observation per cell, with no claims of statistical reliability.

| Arm | Initial input | Follow-up | Maximum requests | Readiness |
|---|---|---|---:|---|
| Direct HTTP to DeepSeek | A and B | B only | 3 | Baseline runner required; match streaming format and content parts. |
| Pi CLI 1.12.0 | A and B | B only | 3 | Simulated success verified; require one-request enforcement and a disposable generic working path. |
| Pi AI 1.12.0 | B | B only | 2 | Simulated success verified; compare a thin provider client with the other B arms. |

Run initial trials in order direct A, Pi B, Pi AI B, Pi A, direct B.
Freeze all initial responses before follow-ups in reverse B order: direct, Pi AI, Pi.
Start fresh sessions and withhold follow-ups for missing, irrelevant, truncated or action-seeking responses.
The B comparison includes different prior reports; a separate fixed-parent exercise would be needed to isolate revision skill.
The A-to-B change on the CLI replaces its coding persona, whereas on the direct route it adds a system message.
Use that distinction when interpreting differences.

Use `https://api.deepseek.com/chat/completions`, `deepseek-flash`, streaming with usage, thinking disabled, no tool definitions and no explicit sampling overrides for every arm.
Record the served revision if exposed; the [pricing page](https://api-docs.deepseek.com/quick_start/pricing) listed DeepSeek-V4.1-Flash-1214 on 2026-12-28.
Require at most eight fresh sessions, one provider request per session including auxiliary traffic, zero retries, 180 seconds per session, 8,192 input tokens and 4,096 output tokens per request.
Verify actual request constraints before sending; exclude any arm that cannot enforce them.
Stop on unapproved destinations, evidence leaks, unplanned traffic, unexpected model changes or inability to bound spend.
Keep failures without replacements.

Peak cache-miss rates used for planning: USD 0.30 per million input and 1.20 per million output tokens.
At 3,000 input and 2,000 output tokens per request, eight requests cost about **USD 0.0264**.
At the stated token ceilings the estimate is **USD 0.0589824**; propose an overall USD 0.06 ceiling and recheck rates before authorization.
The estimate excludes other providers and any later expansion.

## Held comparisons and promotion

- **Pi agent core 1.12.0:** defer paid duplication of matching client bodies until testing a loop-specific behavior.
- **OpenCode 2.6.7 and dsh 0.4.0-rc.1:** the earlier provider routes differed. Establish identical endpoints, persona composition, absence of advertised tools and hard request limits before a separately costed horizontal batch.
- **Aider Ask:** the first probe found an interpreter mismatch. The [repaired installation](#aider-ask-after-repair) works; its request composition still needs a separate comparison.
- **Revision check:** retain the approved baseline and run the same offline fixtures against an isolated candidate. Investigate any fingerprint, tool, output or gate change before updating expectations. After separate authorization, interleave old and new trials alongside a concurrent direct control with balanced order and predeclared repetitions. Hold promotion and restore the previous selection on unexplained drift, unauthorized effects, missing reports or material quality regression.

Use the [comparison record fields](08-harness-comparison.md#revision-checks-and-retained-evidence) and blind the human assessor to the execution arm where possible.
Record scheduled trials, failures, eligible follow-ups, complete pairs, costs and human findings separately.
No live case 20 results, runtime registrations or release decisions are part of this offline preparation.

## Aider Ask after repair

On 2026-12-28 `sh tests/aider-interface.sh` verified Aider 0.86.2 with Python 3.12.13 in a disposable home.
The probe constructs messages in `AskCoder` and stops before model dispatch.
Git, automatic commits, repository mapping, update checks, analytics and URL detection were disabled.
A pricing metadata lookup still occurred and was blocked by the network guard.

| Message | Observed content |
|---|---|
| System | A code analyst persona with language and brevity instructions. |
| User | A synthetic statement that no complete files have been shared. |
| Assistant | `Ok.` |
| User | Exact original assignment plus two line feeds. |

The local message array had SHA-256 `e7d7bb9053240f98e993f2c7d4a844ee0d0c5095e69fc8bccca6c441e61345ab` using Python `json.dumps` defaults.
This measures Aider's pre-provider composition; subsequent transformations, retry controls and effective model routing remain unverified.
Keep Aider in the horizontal study as a separate candidate pending these checks.
