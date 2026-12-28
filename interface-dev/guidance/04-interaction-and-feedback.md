# Interaction and feedback

An action makes a promise.
Check the visible control, accessible name, default key, immediate feedback and resulting data against the same promise.

## Specify transitions

For each consequential action, write the starting state, trigger, immediate response, committed effect and escape route.
For example, assume the service keeps the old booking until the replacement is confirmed:

| State and action | Immediate response | What is known | Safe next action |
|---|---|---|---|
| Browse Thursday | Preview a time | Tuesday is booked | Compare or go back |
| Confirm Thursday | Acknowledge submission and prevent duplicate submission | A request was sent | Wait or leave with a way to check later |
| Service confirms | Show the new reservation | Thursday replaced Tuesday | Open the updated booking |
| Service refuses | Explain that the slot was taken | Tuesday remains booked | Choose another time |
| Connection drops | Show that the result is unknown | The request may have succeeded | Check current booking status before retrying |

Verify the actual service contract before promising any of these effects.
If the product cannot establish the outcome, show the uncertainty and give a safe way to resolve it.

## Match feedback to the action

For an immediate local change, updating the affected object may be enough.
For longer work, show that it started, identify what is happening and make completion discoverable if the person looks away.
Show measured progress only when the system can estimate it meaningfully.
Distinguish stopping the operation from closing a progress view.

Test a second activation, slow response and late response after navigation.
Check both the visual response and the number of actual operations.
