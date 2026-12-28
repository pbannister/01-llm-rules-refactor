# From research to a design decision

Imagine a person moving an appointment to Thursday.
They select a time, check the train schedule, then return to find the calendar showing Thursday in blue.
Do they have a booking, a selection or an expired offer?
Use the following research to ask different questions about the same moment.
The suggested tests are applications of the work, using fictional data.

## What looks connected?

Gestalt research describes how proximity, similarity and other cues influence grouping.
[Wagemans and colleagues (2012)](https://doi.org/10.1037/a0029333) review a century of work on perceptual grouping and the distinction between figure and ground.

Place “Booked” between two dates, close to Tuesday but aligned with Thursday.
Ask which date it describes, then repeat with enlarged text and a longer translation.
If people disagree, try keeping the status inside the date's group and repeat the question.
Predicting a grouping from a screenshot leaves the person's interpretation open.

## What must the person remember?

[Miller (1956)](https://doi.org/10.1037/h0043158) examined absolute judgment and immediate memory, including how people recode information into meaningful chunks.
The paper supplies no universal limit on menu length.

List the facts needed on return: old time, proposed time, clinic, time zone and confirmation status.
Cover the previous screen and ask someone to compare the two appointments.
Record which facts they must recall or look up again.
Try a persistent comparison and check whether they notice a change of clinic without prompting.

## Can the person reach the intended action?

[Fitts (1954)](https://doi.org/10.1037/h0055392) studied the relationship between movement amplitude, target width and performance in aimed movements.
Inspect the actual interactive area along the approach direction, including any clickable label or padding.

From the selected date, try reaching Confirm beside Cancel with the intended device.
Record missed activations and which action fired.
Compare a larger target and more separation, keeping the start position and task constant.
This experiment cannot determine keyboard usability or establish a universal pixel threshold.

## Can the person express and recognize the change?

[Hutchins, Hollan and Norman (1985), sections 3.2–3.5](https://doi.org/10.1207/s15327051hci0104_2), distinguish the gulf of execution from the gulf of evaluation.
Ask first how someone would reserve Thursday while protecting Tuesday, then ask which reservation they hold after acting.

If someone cannot find a way to submit the change, inspect the actions offered and their relationship to the selection.
If they can submit but cannot tell what happened, inspect the evidence of commitment.
Making the button more prominent addresses only the first possibility.

## What happens off the usual path?

Following [Parnas (1969)](https://doi.org/10.1145/800195.805945), map reachable states and transitions.
Draw two paths to the same visible calendar: one after a confirmation response and another after a lost response.
For each path record the last known reservation, what the person sees and what a second submission could do.
If the views look identical, test whether the person can safely choose a next action in both.
Check the [transition table](../guidance/04-interaction-and-feedback.md) against the actual service contract.

## How much work does a familiar task take?

The [keystroke-level model of Card, Moran and Newell (1980)](https://doi.org/10.1145/358886.358895) estimates skilled, error-free execution time for a specified method.
For an initial qualitative comparison, trace pointing, key presses, movement between devices, mental preparation and system waits on two familiar routes.
Record where a shortcut saves work and whether it preserves the chance to check the destination.
Counting clicks alone gives no time estimate, and expert performance leaves first-use discovery untested.

## Where does the story end?

Brenda Laurel's *Computers as Theatre* (1991) offers a way to reason about human agency and the consequences of action over time.
Give the person two legitimate endings: move to Thursday or keep Tuesday after exploring the alternatives.
Verify both through the ordinary appointment list after reopening it.
If the design counts every cancellation as failure, it loses evidence of a successful decision to keep Tuesday.
Record the chosen ending in the [worksheet](../checklist/interface-checklist.md).
