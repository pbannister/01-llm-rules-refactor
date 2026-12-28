# Task 64M: Test reviewer guidance on an interrupted appointment change

## TASK-DESCRIPTION
- Create: `interface-dev/agents/interface-reviewer-extension.md`
- Modify: `interface-dev/README.md`
- Modify: `interface-dev/guidance/01-user-stories-and-goals.md`
Separate immediate needs from lasting changes while preserving the original reviewer.
- Create: `prompts/prompts-gates/gates-behavior/21-interface-reviewer-appointment.md`
- Modify: `prompts/prompts-gates/gates-behavior/README.md`
- Create: `tools/interface-appointment.py`
- Modify: `tests/16-interface-horizontal.sh`
- Create: `documents/16-appointment-comparison.md`
Compare B and C twice each on one frozen fictional request, with independent sessions, cumulative spending controls, no retries and separate assessment materials.

## TASK-OUTPUT
Report evidence and limitations without promoting the extension.

## TASK-FILES
| Operation | Path |
|---|---|
| create | `interface-dev/agents/interface-reviewer-extension.md` |
| modify | `interface-dev/README.md` |
| modify | `interface-dev/guidance/01-user-stories-and-goals.md` |
| create | `prompts/prompts-gates/gates-behavior/21-interface-reviewer-appointment.md` |
| modify | `prompts/prompts-gates/gates-behavior/README.md` |
| create | `tools/interface-appointment.py` |
| modify | `tests/16-interface-horizontal.sh` |
| create | `documents/16-appointment-comparison.md` |

## TASK-VERIFY
- Run: `python3 -IBS tools/interface-appointment.py` and `make test` offline. Verify original role integrity, new packet isolation and retained costs and digests.
- Expected: four independent initial results, separate B and C fingerprints and matching user text.

OUTPUT: Preserve the private evidence for independent assessment.
