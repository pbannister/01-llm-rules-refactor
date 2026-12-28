# Task 64R: Compare executable conditions with model explanations

## TASK-DESCRIPTION
- Create: `tools/interface-states.py`
- Create: `tools/interface-state-review.py`
- Create: `tests/17-interface-states.sh`
- Create: `documents/21-interface-states.md`
Translate selected appointment and transfer conditions into bounded state models. Check hand-written examples offline before comparing explanations with and without raw traces. Keep verdicts and scoring outside evaluated sessions. Preserve the cumulative ledger and no-retry policy.

## TASK-OUTPUT
Report assumptions, counterexamples, limitations and private assessment arrangements.

## TASK-FILES
| Operation | Path |
|---|---|
| create | `tools/interface-states.py` |
| create | `tools/interface-state-review.py` |
| create | `tests/17-interface-states.sh` |
| create | `documents/21-interface-states.md` |

## TASK-VERIFY
- Run: `make test`, `python3 -IBS tools/interface-states.py 21` and `python3 -IBS tools/interface-states.py 22 --all` offline. Reconcile retained requests and costs.
- Expected: six suspect checks have counterexamples, two controls agree, and paired review inputs differ only by synthetic states.

OUTPUT: Keep model findings separate from human acceptance and real observations.
