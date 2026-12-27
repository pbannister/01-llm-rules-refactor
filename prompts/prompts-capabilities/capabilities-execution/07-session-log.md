# Session log
<!-- roles: supervisor recorder -->
<!-- rule: session-log -->

Use the project's durable append-only event log for continuity across harness replacement and context compaction.
Identify the session and the project's first recovery source: its configured backlog, a record or repository state.
Stop if the session identifier cannot be resolved.

The logging service persists each step in order with `emitEvent(id, event)` and records the session boundary before harness replacement.
On `wake(sessionId)`, recover the last durable event with `getSession(id)` and use positional slices from `getEvents()` to reconstruct the lead-up when needed.
Retain access to events omitted from the current context subject to the project's privacy and retention rules.

The Supervisor requests recovery through the launcher and checks the recovered position against current state before resumption.
The Recorder derives a requested handoff from log evidence and includes the session identifier.
These roles consume the log through the available service interface; neither role writes launcher state or rewrites history.
