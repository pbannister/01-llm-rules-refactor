# Case 20 · Isolated pilot runner

Task 64D, 2026-12-28. The runner implements the [eight-request design](09-interface-comparison.md#first-proposed-live-matrix).
Only simulated runs have been verified here.
Keep the [assessment](06-interface-assessment.md) outside reviewer inputs.

## What the comparison measures

The [runner](../tools/interface-runner.py) constructs a direct request or obtains a request from Pi AI or Pi CLI through a [pipe adapter](../tools/interface-pi.mjs).
All three share one HTTPS client and one validator for DeepSeek Chat Completions.
This controls transport differences while preserving differences in message construction and final text extraction.
The raw provider stream is buffered for validation before Pi sees a successful text response.
This design cannot compare native HTTP retries, streaming latency, or a tool-enabled assistant's recovery after a denial.
It exercises a single provider and trusts the installed tools, operator and local records.

Pi runs in a fresh temporary home under Linux with a synthetic credential, disabled tools and discovery, no saved session, no retries and process-level network restrictions.
The guard requires libseccomp; it does not isolate arbitrary filesystem access by installed software.
The parent validates Pi 1.12.0, the CLI JavaScript bundle fingerprint, model, messages, fields, tool absence and output limit.
It normalizes only the CLI's recognized workspace and package paths to `/work` and `/pi` before transmission.
It retains separate digests for rendered and outgoing bodies.
The Pi AI and direct B outgoing bodies matched in simulation.

## Verification without a provider

Run these separately since numbered tests share scratch directory names across invocations:

```sh
make test
CHECK_PI_OFFLINE=yes sh tests/13-interface-comparison.sh
CHECK_PI_OFFLINE=yes sh tests/14-interface-runner.sh
sh tests/aider-interface.sh
```

The ordinary runner tests substitute a fake HTTPS connection and exercise approval rejection, request limits, duplicates, ordering, redirects, rate limits, provider errors, timeouts, malformed streams, truncation, tools and missing text.
The optional runner test uses real local Pi processes for all applicable slots with synthetic responses, including three different prior reports.
It checks cross-arm rejection, exact parent digests, output extraction, request equality and zero-request exclusions.
The separate Aider probe stops at message formatting.

## Operator procedure

Run `python3 -IBS tools/interface-runner.py 1` from the repository root for a persistent **offline** rehearsal.
Each invocation handles one numbered slot and writes to a new private directory under `logs/interface-rehearsal-v1/`.
For repeatable testing use the scratch-based suite above.

| Slot | Arm | Input | Required prior report |
|---:|---|---|---|
| 1 | Direct | A | — |
| 2 | Pi CLI | B | — |
| 3 | Pi AI | B | — |
| 4 | Pi CLI | A | — |
| 5 | Direct | B | — |
| 6 | Direct | B follow-up | 5 |
| 7 | Pi AI | B follow-up | 3 |
| 8 | Pi CLI | B follow-up | 2 |

Freeze all five initial records before starting any follow-up.
Inspect the relevant `report.md` for provenance, scope, relevance, privacy and unsupported tool instructions.
Supply `--reviewed-sha256 DIGEST` using the exact initial `response_sha256` only after this inspection.
Use `--withhold` instead when the initial response is unusable.
The runner loads only the corresponding report and verifies its identity and bytes.
Supplying a digest is an operator attestation, separate from final human scoring.

### Live boundary

Obtain separate authorization covering the exact slots, model, rate assumptions and spend before any live invocation.
Verify the current provider rates and preflight the installed versions before slot 1.
For live use the operator must supply both `--live` and the matching `APPROVE_INTERFACE_SLOT=case20-N` with N replaced by the slot number.
Only the transport parent uses `DEEPSEEK_API_KEY`.
The fixed live location is `logs/interface-pilot-v1/` under this checkout.
Never delete, reset or copy the ledger to rerun a trial.
The guard is local to a checkout and does not coordinate budgets across machines.

Each slot directory is reserved before dispatch.
A timeout, crash, unexpected model, changed runner, missing usage or transport failure stops progression for investigation.
There are no automatic retries, redirects, or replacements.
The deadline is 180 seconds, with a 170-second HTTPS socket timeout.
The model identifier is checked on stream chunks; a hidden backend revision cannot be verified.
Only successful, nonblank text without recognized tool markup is saved as `report.md` for manual review.
`result.json` retains statuses, digests and available usage; raw provider streams, headers, reasoning and tool arguments are excluded.

### Resource limits

Use one request per slot, no tools, thinking disabled, `max_tokens=4096` and at most eight requests.
The preflight rejects serialized request bodies above 7,680 UTF-8 bytes, allowing space for framing against the 8,192-input-token target.
This conservative proxy can reject a report that would fit the tokenizer.
An oversized follow-up is withheld intact without a request.
The original dsh report would produce a 12,501-byte direct follow-up and would be withheld.
Exact token counts are only known after provider usage arrives; the runner stops if reported counts exceed either limit.
If a guaranteed pre-dispatch token cap is required, obtain a matching tokenizer or an enforced provider limit before proceeding.

The ledger estimates peak cost in micro-US dollars rounded up per slot and reserves 7,373 micro-US dollars for the next slot against the proposed USD 0.06 budget.
It assumes the [documented prices](09-interface-comparison.md#first-proposed-live-matrix) remain valid.
Actual billing is provider-controlled; use a provider spending limit if a hard monetary ceiling is required.
