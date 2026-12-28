# Accessibility across the journey

Test an entire consequential path, including errors and recovery, using each supported interaction method.
Record platform, build, viewport or window size, input method, assistive technology and relevant settings.
Use the product's applicable standard and platform guidance for acceptance thresholds.

## Run these passes

1. **Keyboard.** Start before the first action, follow focus through every decision, trigger the main action and leave a dialog without committing.
    Check focus visibility, logical order, escape from temporary surfaces and a sensible destination when an item disappears.
2. **Screen reader.** Inspect names, roles, values, selected state, relationships and available actions.
    Listen through a pending operation, an error and completion. Confirm status changes are conveyed without repeatedly interrupting or moving the person away from the task.
3. **Enlargement and contrast.** Enlarge text, narrow the window and try supported contrast settings. Check that the focused item, warning, current selection and action remain usable together.
4. **Pointer and touch.** Try adjacent controls, including an action next to a destructive one. Look for a practical alternative to precise dragging, hovering or timed gestures.
5. **Attention and sensory cues.** Try reduced motion and muted sound. Check that an essential change remains discoverable without color, animation, sound or a fleeting notification alone.

## Evidence limits

A tree inspection can show that a control has a name.
It cannot establish what a particular screen reader announces while focus moves.
A successful keyboard activation establishes that one action worked in that configuration.
It leaves the rest of the journey open for testing.

For web content, consult the [criteria and patterns in the source notes](../references/sources.md#accessibility-and-platforms).
For a GNOME application, use native widget semantics and test with the platform's keyboard and assistive technologies.
Record unavailable checks explicitly and avoid a blanket accessibility verdict from one walkthrough.
