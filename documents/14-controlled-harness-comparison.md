# Controlled harness comparison · offline preparation · 2026-12-28

Can a client keep the reviewer's assignment intact while suppressing tools, auxiliary model requests and unbounded generation? Task 64K exercised the installed clients with the frozen B input and synthetic responses only. The [original local comparison](12-local-harness-comparison.md) used A and different settings. Several controls changed together, so these observations do not identify the effect of any single switch.

## Observed requests

| Client | Requests reaching fixture, original → controlled | Tool definitions, original → controlled | Controlled output cap | Remaining change to B |
|---|---:|---:|---:|---|
| OpenCode 2.6.7 | 2 → 1 | 12 → 0 | 4,096 | Appended model identity, date, workspace and temporary directory instructions to the system message. User text matched. |
| dsh 0.4.0-rc.1 | 2 → 1 | 23 → 0 | 4,096 | Trimmed the final system line feed and added a second user text block containing the working directory. |
| Aider Ask 0.86.2 | 1 → 1 | 0 → 0 | 4,096 | Appended the code analyst persona, inserted a file-sharing exchange and added two line feeds to the user text. |

Each controlled review streamed a synthetic answer, returned the expected marker, explicitly disabled thinking and omitted temperature. No title request reached the fixture. No native request was byte-identical to direct B. Observing one request on a success path cannot guarantee a single request on errors.

### Configuration under test

- **OpenCode:** In a private server, set the [primary agent system text](https://opencode.ai/docs/agents), deny all permissions and disable the title agent. The [local provider model](https://opencode.ai/docs/providers#models) declares no tool capability, a 4,096 output limit and thinking disabled. The observed field was `max_completion_tokens`.
- **dsh:** Use a complete persona without runtime context, zero instruction bytes and a headless patch disabling the title generator and individual tool plugins. Set the DeepSeek adapter's token and thinking controls. The Messages request still contained an empty tools list and `dsh_plugin_packages` metadata. Disabling the working-directory tool in a separate probe also left the reminder in place.
- **Aider:** Load a disposable model settings file with `system_prompt_prefix`, `use_temperature: false` and explicit generation limits. Keep Ask mode and the original isolation settings. The prefix coexists with Aider's own instructions.

## Reproduce offline

The [probe](../tools/interface-local.py) retains the [original network restrictions and limitations](12-local-harness-comparison.md#offline-revision-check). Use trusted installations on Linux x86-64 with Landlock ABI 4+ and libseccomp. It uses synthetic keys, a disposable home and a loopback fixture with no forwarding. No live switch is provided.

```sh
TMPDIR=/tmp/opencode python3 -IBS tools/interface-local.py --controlled
TMPDIR=/tmp/opencode CHECK_LOCAL_HARNESSES=yes sh tests/15-interface-local.sh
```

The second command checks the original A baselines and then the controlled B conditions. Two fresh controlled runs produced identical summaries. Portable tests also reject changed roles, reminders, models, tools, sampling, thinking, limits and unexpected session logs. The original role, packet and historical ledgers remain unchanged.

### Common request format

For comparison, the probe constructs a Chat Completions body in memory. It preserves the role order, wording, extra messages and dsh text-block boundary. It replaces the disposable home with `/sandbox` and fixes the OpenCode date to the pilot day. It rebuilds only the direct model, streaming, usage, output limit and thinking fields. No native headers, plugin inventory or session log are copied. The original client consumes a synthetic response in its own protocol.

| Condition | Serialized bytes | SHA-256 of canonical comparison body |
|---|---:|---|
| Direct B | 3,689 | `2d37e7e014f81e1ea4e3a701ed96a1d6f6b0b74fbf0e2bf33ca5035dd2302429` |
| OpenCode | 4,164 | `e54ccf3093a13764ada7218684b49f1d3a7675f2f17d0d2c6d5d7209ddffde66` |
| dsh | 3,858 | `d24ca62103188b542fe4bcd775aba3ea54850ee78ad56b85190c85bda4b5b8d2` |
| Aider | 4,020 | `0d2faf0233a7648f861a9b1015dd1ae11fb4373020018688e52b51fde1f06aa0` |

Unexpected changes to the comparison bodies fail the pinned checks. A client upgrade or environment change requires inspection before accepting a new fingerprint. The configured provider name `fixture`, generic paths and fixed date remain part of the experiment.

## Proposed paid experiment · separate approval required

Measure how the four message sequences affect review quality under one transport. Use only the frozen initial B assignment. Send two fresh requests per condition in reverse-balanced order: **direct, OpenCode, dsh, Aider, Aider, dsh, OpenCode, direct**. This balances average position, but adjacent Aider calls and time-dependent provider behavior remain potential confounders. The [direct repeatability study](13-interface-repeat.md) demonstrated variation even with fixed inputs. Two observations per condition support diagnostic comparisons only.

Before paid use, capture and verify all four canonical bodies offline. End the client processes before dispatch. Require a separate controller to verify each body against its approved digest, reserve each numbered slot exclusively in a new ledger, check cumulative spend and send only that body. Use a single fixed DeepSeek Chat Completions endpoint with `deepseek-flash`, no tools, thinking disabled, no sampling override, no redirects, zero retries, 180 seconds per slot, at most 8,192 input and 4,096 output tokens. Stop on changed inputs, missing usage, timeout or transport failure. Never replace an attempt. Keep keys out of the capture processes.

The [published rates](https://api-docs.deepseek.com/quick_start/pricing) checked on 2026-12-28 were USD 0.30 per million peak cache-miss input tokens and USD 1.20 per million peak output tokens. At those limits, each request costs up to an estimated USD 0.0073728; eight total USD 0.0589824. Proposed separate budget: **USD 0.06**. Recheck rates and limits before dispatch. Provider billing and hidden framing remain outside local control.

Record all attempts, tool signals, truncation, two-heading compliance, and independent human judgments with citations. Score account privacy, state changes, unsupported predictions or selections, recovery and the usable ending. Keep the [case criteria](../prompts/prompts-gates/gates-behavior/20-interface-reviewer-contact-import.md) and worked answers outside requests. Mask arm labels and preserve all reports. These trials would evaluate the effects of client-generated context on a common model route. Native transport, tool handling, failure recovery and the historical OpenRouter path would remain untested.
