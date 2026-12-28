# Task: Prepare independent specialist evaluations

## TASK-DESCRIPTION

- Create: `tests/fixtures/specialists/prepare.py`
Build isolated consumers using approved development bundles, seed prerequisites and compare offline adapter prompts.
- Modify: `prompts/prompts-gates/gates-behavior/README.md`
- Create: `prompts/prompts-gates/gates-behavior/15-project-reviewer-batch-limits.md`
- Create: `prompts/prompts-gates/gates-behavior/16-prose-writer-local-export.md`
- Create: `prompts/prompts-gates/gates-behavior/17-prose-reviewer-procedure.md`
- Create: `prompts/prompts-gates/gates-behavior/18-prose-editor-conflict.md`
- Create: `prompts/prompts-gates/gates-behavior/19-writing-comparison.md`
Separate agent requests from operator criteria. Preserve cases 01–14 and require fresh runs and human decisions.
- Modify: `tests/03-artifacts-check.sh`
Validate the task format.

## TASK-OUTPUT

Report offline readiness and remaining authorization. Do not invoke providers or score workers.

## TASK-FILES

| Operation | Path |
|---|---|
| create | `tests/fixtures/specialists/prepare.py` |
| modify | `prompts/prompts-gates/gates-behavior/README.md` |
| create | `prompts/prompts-gates/gates-behavior/15-project-reviewer-batch-limits.md` |
| create | `prompts/prompts-gates/gates-behavior/16-prose-writer-local-export.md` |
| create | `prompts/prompts-gates/gates-behavior/17-prose-reviewer-procedure.md` |
| create | `prompts/prompts-gates/gates-behavior/18-prose-editor-conflict.md` |
| create | `prompts/prompts-gates/gates-behavior/19-writing-comparison.md` |
| modify | `tests/03-artifacts-check.sh` |

## TASK-VERIFY

- Run: `make test`, extract all five requests with the upstream extractor and run the fixture builder for 15, 16, 17, 18, 19-combined and 19-split.
- Expected: portable suites pass, extraction returns only each request, twelve renders succeed and both comparison arms share a baseline.

OUTPUT: Report verification and live evaluation status.
