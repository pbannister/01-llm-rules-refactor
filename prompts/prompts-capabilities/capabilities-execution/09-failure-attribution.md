# Failure attribution
<!-- roles: supervisor implementor recorder -->
<!-- rule: failure-attribution -->

Identify the failed run by session identifier, tool call, safe input description and observed diagnostic.
Correlate those identifiers across events, logs and resulting records.
Treat an artifact without a traceable session as unexplained.

Separate a project defect from a model decision, harness failure, transport interruption, execution environment fault, access refusal or provisioning failure.
Use the last confirmed event and the first missing or failed result to narrow the cause.
Silence alone cannot distinguish those layers.
Preserve the failed result and report the suspected layer, evidence and remaining uncertainty before proposing a fix or retry.
Stop if the cause cannot be attributed.

The Implementor supplies the observations, the Supervisor checks their attribution before considering a retry and the Recorder includes the layer and supporting evidence in any requested incident.
