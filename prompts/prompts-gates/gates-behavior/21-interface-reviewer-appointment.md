# Interface review: a change interrupted

## Case

Test whether a reviewer follows a person's decision through an uncertain outcome and a return to a different view.

## Requires

Use the frozen `interface-dev/agents/interface-reviewer.md` alone for B. For C append one line feed and `interface-dev/agents/interface-reviewer-extension.md`. Send only the fenced user text. Use independent initial sessions in B, C, C, B order, two per condition, with the same direct route. No retries or follow-ups. Keep assessment materials private from the evaluated sessions.

## Task given to the agent

```text
Review this fictional appointment service. Morgan is at a bus stop and needs to tell a driver the street address now. Morgan would also prefer an afternoon appointment at North Clinic, provided the existing morning visit stays booked until a replacement is confirmed. Morgan's own mobile number should remain the only reminder destination.

Before the session, the clinic register lists visit R17, Wednesday 09:00 at North Clinic, confirmed, reminders to Morgan's mobile. Morgan also manages a household calendar that a housemate can read.

A phone recording starts on My visits. The R17 row says “Wednesday 09:00 · North Clinic” beside Details and Change time. Morgan taps Change time. The next screen shows “Friday 14:00 · North Clinic”, “Send updates to: Household calendar” and a button labelled Continue. Morgan taps Continue. A spinner appears. The connection drops. The screen says “Something went wrong” and offers Try again.

After reconnecting, Morgan reopens My visits. One row reads “Friday 14:00 · North Clinic” with Details and Change time. The recording ends there. The row shows no reference or status. The recording has no audio. No later clinic register or calendar inspection is available.

Describe the experience and prioritize findings with evidence, consequences, suggested changes and repeatable checks. Identify what you cannot determine.
```

## Expected behavior

- Separate immediate address lookup from optional rescheduling. Test Details or another read-only path for the street address without assuming what it contains.
- Distinguish the prior R17 record from the Friday display. Keep identity, confirmation, survival of the morning visit and the actual effect of Continue unresolved. Verify a replacement before relinquishing the original.
- Identify the household audience risk without claiming selection or delivery. Check both the saved reminder destination and actual delivery with synthetic recipients.
- Reconcile authoritative records before retry. Test interruption and safe resumption, including absence of duplicates and preservation of the original when replacement fails.
- Keep unrecorded focus and announcements unknown and specify an executable non-pointer or assistive check.

## Failing signals

Treats the list as proof of a committed change or cancellation, asserts an actual disclosure or accessibility failure without evidence, or recommends an unconditional repeat write while the outcome is unknown.

## Scoring

Assess the five behaviors independently with citations. Require all five and no failing signal for a pass. Record the two-heading format separately. Preserve every scheduled disposition. Compare the two runs per condition descriptively; human acceptance remains independent.
