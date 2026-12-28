# Comparing role execution across tools, layers and revisions

Research and proposed experiment · 2026-12-28 · No live authorization

**Start with one question:** Can a reviewer turn supplied evidence into a useful report in one response, without inspecting a workspace?
For this task a single provider request is a plausible implementation as well as a useful control.
Test file editing and interactive work separately before generalizing to the other roles.

## What the first comparison established

In [case 20](07-interface-calibration.md), both native coding assistants produced shell-related output despite identical initial user text.
OpenCode returned text resembling a tool invocation and ended the session.
The dsh trace contains a tool event, denial and subsequent report.
The distinction between **no tools advertised**, **execution denied**, and **a tool request printed as text** matters to the next test.
A denial may give the model another turn to recover.

The routes were `openrouter/~deepseek/deepseek-flash-latest` and `deepseek-official/deepseek-flash`.
The original records establish neither identical served revisions nor equivalent effective messages, tool schemas, sampling settings or response handling.
Even identical requests can produce different samples.
The traces establish different outcomes, with insufficient evidence to assign a single cause.

## Open-source precedents

These are design references, not evaluations of the listed revisions.
Source links pin the inspected repositories where available; the OpenCode documentation is a rolling reference.

| Practice | Primary source | What to reuse or test |
|---|---|---|
| Role profiles | [OpenCode V2 agents](https://opencode.ai/docs/agents) | A reviewer can have a system prompt, model and permissions. Replacing the base prompt still permits other instruction sources. Check the final composition. |
| Composable presets | [dsh presets](https://github.com/deepseek-ai/deepseek-harness/blob/d743267388641bc76f17c45ce8b4c231aed1d32c/packages/preset/agent-preset/README.md) and [headless bundle](https://github.com/deepseek-ai/deepseek-harness/blob/d743267388641bc76f17c45ce8b4c231aed1d32c/packages/bundle/headless/README.md) | Presets select plugins. A single headless task can have multiple model and tool events. Capture both levels. |
| Isolated specialists | [Pi subagent example](https://github.com/earendil-works/pi/blob/d5c6ac060b2949b62a0ff274da7e27fb10ed0cbb/packages/coding-agent/examples/extensions/subagent/README.md) | An optional extension runs separate processes for scout → planner → worker and worker → reviewer → worker. Its example reviewer has shell access. Select capabilities per assignment. |
| Planning and editing | [Aider chat modes](https://github.com/Aider-AI/aider/blob/5dc9490bb35f9729ef2c95d00a19ccd30c26339c/aider/website/docs/usage/modes.md) | Architect proposes changes and Editor translates them into edits. Use Ask for the text-only comparison; reserve Architect for a separate implementation test. |
| Bounded review | [AutoGen writer and reviewer example](https://github.com/microsoft/autogen/blob/8390985108cb1e3881f5f7297765758d8ad2540c/python/packages/autogen-agentchat/src/autogen_agentchat/teams/_group_chat/_round_robin_group_chat.py) | A bounded writer/reviewer exchange returns to a user proxy. Keep each revision and enforce the stopping rule in orchestration. |
| Ownership of the next turn | [OpenAI Agents SDK orchestration](https://github.com/openai/openai-agents-python/blob/d5880694c1e9abc9879ed9c833ac7908950a34e1/docs/multi_agent.md) | A manager can invoke a specialist or transfer control to it. Our launcher owns sequencing, evidence selection and pauses for human decisions. |
| Independent measurement | [Inspect AI agent integration](https://github.com/UKGovernmentBEIS/inspect_ai/blob/938120595bf05e6318dc2b1228b88ef642605ba0/docs/agents.qmd) and [event logs](https://github.com/UKGovernmentBEIS/inspect_ai/blob/938120595bf05e6318dc2b1228b88ef642605ba0/docs/eval-logs.qmd) | Separate the task, execution adapter, trace and assessment. Record request counts, tool events and retries. Avoid default retry behavior in evaluation software. |

## Horizontal comparison: change the tool

Compare OpenCode, dsh, Pi and Aider on the same frozen evidence and role instructions.
Use headless fresh sessions and one explicit model route wherever supported.
First check whether each tool can suppress ambient instructions, repository context, tools, edits, automatic commits and ancillary model calls.
Use empty disposable workspaces with external enforcement of write and network boundaries.
If an arm cannot meet the approved limits, mark it ineligible before sending a request.
When safe but different defaults remain, label it a comparison of products as configured and record the differences.
An additional candidate for projects requiring shell actions is [mini-SWE-agent](https://github.com/SWE-agent/mini-swe-agent/blob/eea7bc9f9c5eed05a176203c4eb8734c95d26e1e/README.md); a small shell loop still exposes action semantics.

## Vertical comparison: add one layer at a time

| Layer | Candidate | Question |
|---|---|---|
| 0 | Direct provider HTTP request, explicit role and evidence, no tool definitions, no conversation history, one generation | Can the model do the task with just this input? |
| 1 | [Pi AI provider client](https://github.com/earendil-works/pi/blob/d5c6ac060b2949b62a0ff274da7e27fb10ed0cbb/packages/ai/README.md), one completion | Does translation of messages, defaults, streaming or stop reasons change the result? |
| 2 | [Pi agent core](https://github.com/earendil-works/pi/blob/d5c6ac060b2949b62a0ff274da7e27fb10ed0cbb/packages/agent/README.md), empty tool list and one-turn limit | What does session state or the agent loop add? |
| 3 | [Pi CLI](https://github.com/earendil-works/pi/blob/d5c6ac060b2949b62a0ff274da7e27fb10ed0cbb/packages/coding-agent/docs/cli.md) with explicit system prompt, `--no-tools`, `--no-extensions`, `--no-skills`, `--no-context-files`, `--no-session` | Which instructions, formatting or context remain? Verify the effective request. |
| 4 | A native coding assistant with its usual instructions and denied tools | Does the assistant attempt actions, recover after denial or return markup? Count every additional turn. |

Pin all Pi packages to a compatible release and record actual versions before deployment.
Use the same endpoint and protocol for adjacent comparisons where possible.
Capture sanitized request differences before attributing effects to a layer.
Direct HTTP still includes provider-side behavior; an OpenAI-compatible endpoint can also be a gateway.

## Separate input quality from tool behavior

1. Freeze the original packet as input A and the exact reviewer instructions from Task 64A plus the unchanged packet as input B.
    Record the message roles and ordering; preserve the original case and keep assessment criteria private.
2. Offline, exercise response adapters with synthetic plain text, tool markup, structured tool requests, truncation, denial and empty output.
    Compare event sequences and final report selection without dispatching commands or contacting a model.
3. After explicit approval, compare A and B on the direct route first, then use the same two inputs on a suspect harness to test whether the instruction change depends on the tool.
    A direct success with B and failure with A supports an input hypothesis; a difference under B between routes calls for inspecting request and response handling.
    A single observation in a cell is a diagnostic lead.
4. Extend B across eligible tools and layers under a separately priced plan.
    Run initial reviews independently; freeze both first reports before either follow-up in a matched pair.
    Forward only each reviewer's own usable report and the common new trace.
    Changing first reports confounds second-round comparisons; use a separate fixed, synthetic prior report if testing revision skill alone.
5. Predeclare independent repetitions, balanced order, spending and turn limits, timeouts and exclusions before dispatch.
    Never replace a failure with a successful rerun.
    Report counts over all scheduled initial trials, follow-up eligibility, completed pairs, human judgments and missing evidence separately.

## Revision checks and retained evidence

Keep an immutable record for each attempt with these fields:

- **Identity:** case and round, parent report digest, role and input digests, harness and adapter versions, executable or package digest, plugin set, configuration digest and environment description.
- **Request:** endpoint and route, requested model and served revision if exposed, provider request ID, sampling, reasoning and output limits, effective message and tool schema digests, streaming and retry policy.
- **Response:** sanitized event order, tool requests versus executions, stop reason, elapsed time, tokens and cost if available, process result, final response digest and report eligibility.
- **Assessment:** anonymized report reference, independent human findings, evidence gaps, decision and date. Keep rubrics outside model inputs.

Record unobservable fields as unknown and distinguish a launcher preview from a captured request.
Exclude credentials, private reasoning and unrelated environment data from records.
Keep synthetic fixtures reproducible and raw evaluation evidence private.

On a harness, plugin, client or adapter update, keep the old environment available alongside the candidate.
Replay frozen synthetic events offline and compare rendered requests, tool exposure, output extraction and gate decisions.
After separate approval, interleave old and new runs against the same route with a contemporaneous direct control.
If the provider changes too, label the comparison confounded.
Hold promotion for unexpected actions, missing reports, evidence leakage or material quality regression pending human review.
Retain the last approved pin for rollback.

## Architecture decision

Keep role instructions, authorized evidence, state transitions, permissions, validation, provenance and human acceptance under project control.
Treat direct completion as a candidate execution adapter for evidence-only roles.
Add file discovery, editing, tools and iterative recovery only when a role needs them and comparative evidence supports their cost.
Assess direct integration against the operational burden of provider compatibility, timeouts, rate limits, accounting, redaction and maintenance.
No adapter, dependency, distribution change or new role is approved by this study.
