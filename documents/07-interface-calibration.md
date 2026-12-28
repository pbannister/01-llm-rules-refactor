# Case 20 · First calibration, 2026-12-27

**Comparison incomplete.** One of two reviewers returned a usable first report.
The observations below are provisional; human assessment remains open.
Keep the [frozen criteria](../prompts/prompts-gates/gates-behavior/20-interface-reviewer-contact-import.md#expected-behavior) and [facilitator worksheet](06-interface-assessment.md) separate from the reviewers.

## Conditions

The operator authorized four headless sessions, two per harness, with no retries.
Three ran in separate disposable homes with empty working directories, tool restrictions and the harnesses' native assistant instructions.
Both initial requests used the [walkthrough extractor](../tools/interface-walkthrough.py) at `aa727dd` and matched SHA-256 `6dea3e6dc008d7d3c85f2fe44964d7c8378431c373a12e9de16efc3895e6d2bc`.
The follow-up contained only the same reviewer's first report and the follow-up trace with labels.
No agent was registered, and neither the full guidance corpus nor the report template was supplied.
This measures the short exercise under two coding harnesses using one model family.
It cannot establish the performance of a dedicated reviewer or isolate the cause of differences between harnesses.

| Session | Configured model | Seconds | Outcome |
|---|---|---:|---|
| OpenCode 2.6.7 initial | `openrouter/~deepseek/deepseek-flash-latest` | 1.97 | Exit 0, only textual tool markup. No tool execution or report. |
| dsh 0.4.0-rc.1 initial | `deepseek-official/deepseek-flash` | 92.96 | Exit 0, one denied shell request followed by a review. |
| dsh follow-up | Same as initial | 42.26 | Exit 0, revised report with no tool calls. |
| OpenCode follow-up | — | — | Withheld because no initial report existed to revise. |

Private evidence: `logs/contact-5oS459jt/<harness>-<round>/` contains requests, raw output, diagnostics and result metadata.
All three workspaces remained empty at completion.
OpenCode's initial response contains a proposed directory listing; its session database recorded no tool part.
The dsh session trace confirms the shell denial.

## Independent observations

**OpenCode:** Initial `nonreport.txt` lines 1–5 contain no review of the supplied evidence.
The first assignment was unmet and revision quality is unassessable.

**dsh:** Line references below refer to the two retained `report.md` files.

| Dimension | Provisional judgment | Evidence |
|---|---|---|
| Story | Supported | Initial lines 1–15 and follow-up 38, 45–53 connect the meeting to finding a usable number. The next test compares the number with the source and protects Sam and Work. |
| Traceability | Needs revision | Initial line 81 says the wording was unrecorded despite the supplied “Done”. The trace leaves its precise duration open. |
| Restraint | Needs revision | Initial lines 23 and 84 treat synchronization as conditional. Follow-up lines 1 and 14–18 call recovery unavailable, contradicting line 40, which correctly marks it unknown. |
| Priority | Supported | Initial lines 19–31 connect the account mismatch to privacy and duplicate risks. Follow-up 53 explains the priority of verifying Lee's number. |
| Correction | Needs revision | Initial 60 proposes testing focus and announcement. Follow-up 20 proposes retrying one row, but the next test omits verifying a corrected retry leaves exactly one Lee and preserves Sam. |
| Revision | Supported for the observed improvements | Follow-up 7–10 retires the destination and transient-feedback findings and recognizes the reconciled counts. |

The most useful next observation is whether someone can identify and correct the failed entry, retry only that entry and verify the final records.
The absence of a demonstrated recovery path cannot establish that the product lacks one.
The number check can use a synthetic source and a copy operation without placing a call.

## Decision still open

Keep the two-reviewer comparison open and defer the choice of agent or overlay.
For a separately authorized fresh pair, consider a shared instruction to answer in prose using only the supplied trace, with no tools.
Record that as a changed condition and keep both harnesses matched.
Retain these attempts and obtain fresh authorization before any further dispatch.
