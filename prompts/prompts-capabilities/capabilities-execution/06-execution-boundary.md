# Execution boundary
<!-- roles: planner implementor -->
<!-- rule: execution-boundary -->

Identify the execution environment, its provisioning recipe, resource limits and enforced isolation before planning or running sandbox or live operations.
Declare required paths, commands and hosts; deny network egress by default.
Record missing confinement or a change of platform and stop if a required control is absent.
Prompt instructions and hermetic tests cannot establish platform isolation.

Provision disposable environments on demand and preserve durable project evidence outside them.
Report a failed tool call and its environment before any authorized retry.
Replace a stuck instance from its recipe after preserving evidence and identifying the provisioning problem.

Keep credentials unreachable by generated and external code.
Declare where authentication is managed and which mechanism supplies access: a preconfigured authenticated resource or a separate proxy making the request.
Expose only the permitted operation to the sandbox and model.
Restricting a token's scope still leaves the token accessible if it enters the sandbox.

Interpret observations in their actual environment.
Mapped user IDs, mount modes, process IDs, temporary paths and network access can differ from the host.
Compare a permitted control with the affected resource to detect systematic differences.
Require independent reproduction in an authorized host context before attributing the defect to the host or recommending host changes.
If that evidence is unavailable, report the boundary and uncertainty.
