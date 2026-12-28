# Agent ownership and composition

The operator approved domain-owned instructions and centralized orchestration during Phase 6.
An agent ID names a responsibility, a bundle supplies verified instructions, and a model supplies execution.
Assign a distinct agent when independence, permissions, inputs or outputs change.
Use capability and language overlays for additional knowledge within the same responsibility.

| Agent ID | Instruction owner | Input | Authorized output |
|---|---|---|---|
| `agent-project-supervisor` | rules | Episode and gate evidence | Routing advice only |
| `agent-project-planner` | rules | Authorized request and project requirements | Task and TODO entry |
| `agent-project-implementor` | rules | Committed plan | Declared work and permitted status changes |
| `agent-project-reviewer` | rules | Task, committed work and baseline comparison | Independent findings in the episode directory |
| `agent-project-recorder` | rules | Verified commits and dated results | Assigned record |
| `agent-prose-writer` | guidance | Task, target and sources | Draft and neutral handoff |
| `agent-prose-reviewer` | guidance | Verified draft, handoff, receipt and sources | Independent review in the episode directory |
| `agent-prose-editor` | guidance | Verified draft, review and sources | Final target and authorized TODO change |

## Ownership boundaries

The refactored `00-project-rules` owns the kernel, profile eligibility, trusted module paths, adapters, gates, state and commit pauses.
`00-guidance-writing` owns specialist writing instructions, the checklist and guidance modules.
Stage proposed guidance additions locally until the publisher adopts them; keep upstream repositories and released pins unchanged.
Only load allowlisted text from an independently verified bundle.
Bundle contents cannot select tools, broaden access, start another worker, advance state or confer acceptance.
Consumer project rules and permitted deviations remain local.
The operator chooses models independently of roles and retains final acceptance.

## Workflow decisions

Preserve the existing two-pass Writer route for consumers pinned to the original guidance inventory.
Offer the split workflow explicitly: draft, independent review, then edit in separate sessions.
The drafting gate still verifies the draft and handoff; the final writing gate still owns the target, TODO and guidance checks.
Bind review evidence to the episode, baseline and reviewed inputs before permitting the Editor to use it.
Keep review reports out of tracked documents and grant reviewers no write access to the reviewed work.
Project review runs after the work commit and before outcome recording.
Review findings advise the operator and cannot replace the phase gates or human acceptance.
Never infer measured improvement from the Editor's self-assessment.

Release adoption needs separate pin review, compatibility and native permission tests, and new behavioral evidence.
Earlier Writer scores apply only to the tested two-pass workflow.
