# Sources and limits

The modules synthesize design and review practices.
The appointment example and worksheet are original exercises.
Use the source appropriate to the claim: historical work explains a design idea, platform guidance describes conventions, and a technical standard defines its own scope and criteria.

## How the ideas developed

See the [research walkthrough](foundations.md) for practical tests and limits, including Fitts on movement, Miller on memory, Card and colleagues on skilled performance, Hutchins and colleagues on directness and Wagemans and colleagues on perceptual grouping.

| Source | Application in this draft |
|---|---|
| D. L. Parnas, [On the Use of Transition Diagrams in the Design of a User Interface for an Interactive Computer System](https://www.semanticscholar.org/paper/1f8a6f774f3baed6b8c7c84a47344b394fbdc6a7), 1969 | [Interaction and feedback](../guidance/04-interaction-and-feedback.md): make alternative states and escape paths explicit. |
| Ben Shneiderman, [Direct Manipulation: A Step Beyond Programming Languages](https://doi.org/10.1109/MC.1983.1654471), 1983 | [Principles](../guidance/00-principles.md): keep the object visible and give people immediate evidence of incremental changes. |
| Ben Shneiderman, [The Eight Golden Rules of Interface Design](https://www.cs.umd.edu/users/ben/goldenrules.html), first list 1985, linked account based on the 2016 edition | [Information architecture](../guidance/02-information-architecture.md), [recovery](../guidance/05-errors-and-recovery.md) and [navigation](../guidance/07-navigation-and-continuity.md): reduce memory demands, support reversal and make completion apparent. |
| Donald A. Norman, *The Psychology of Everyday Things*, 1988 | [People and goals](../guidance/01-user-stories-and-goals.md): compare intended action, perceived controls and interpreted results. |
| Brenda Laurel, *Computers as Theatre*, 1991 | [Principles](../guidance/00-principles.md): follow the person's agency and the consequences of choices across time. |
| Colin Ware, *Information Visualization: Perception for Design*, 2000 | [Visual hierarchy](../guidance/03-visual-hierarchy.md): investigate how proximity, contrast and grouping influence what people perceive. |

## Accessibility and platforms

- [GNOME design principles](https://developer.gnome.org/hig/principles.html) and [GNOME accessibility guidance](https://developer.gnome.org/hig/guidelines/accessibility.html) inform desktop behavior, control selection and testing.
    Check the implementation against the relevant toolkit version.
- [WCAG 2.2](https://www.w3.org/TR/WCAG22/) provides web success criteria.
    Starting points for a walkthrough include [Keyboard](https://www.w3.org/TR/WCAG22/#keyboard), [Focus Order](https://www.w3.org/TR/WCAG22/#focus-order), [Focus Not Obscured (Minimum)](https://www.w3.org/TR/WCAG22/#focus-not-obscured-minimum), [Reflow](https://www.w3.org/TR/WCAG22/#reflow), [Error Identification](https://www.w3.org/TR/WCAG22/#error-identification) and [Status Messages](https://www.w3.org/TR/WCAG22/#status-messages).
    Record the applicable version, conformance level, exceptions and test conditions when making a standards claim.
- [WAI-ARIA Authoring Practices](https://www.w3.org/WAI/ARIA/apg/patterns/) provides examples and interaction patterns for web widgets.
    Use native controls where appropriate and verify actual behavior with the intended browser and assistive technology.

Neither this checklist nor a single successful test establishes conformance.
Use the [evaluation guide](../guidance/08-evaluation-and-testing.md) to state what the evidence supports.
