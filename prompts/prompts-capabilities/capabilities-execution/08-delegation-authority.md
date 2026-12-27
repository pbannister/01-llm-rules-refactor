# Delegation authority
<!-- roles: supervisor -->
<!-- rule: delegation-authority -->

For each authorized dispatch, intersect the parent scope, assigned phase, worker permissions and task operations.
Use the narrower applicable limit on conflict and stop when the remaining authority cannot cover the task.
A worker's operations grant no additional authority to the caller.

Declare a finite step, tool-call or elapsed-time budget in the dispatch.
On exhaustion require the worker to stop and report what remains.
Keep delegation one level deep and reject requests for a worker to extend its own budget or dispatch another worker.

Access to an execution environment conveys neither the previous operator's identity nor their credential or session.
Require the assigned worker's own authorized access and isolation.
Keep the caller accountable for delegated work, its evidence and the required independent gate result.
