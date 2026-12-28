# Task 64P: Revise from reconstructed critique conversations

## TASK-DESCRIPTION
- Create: `tools/interface-history.py`
- Modify: `tests/16-interface-horizontal.sh`
- Create: `documents/19-interface-history.md`
Reconstruct four case 21 histories with their original critiques as assistant messages. Scope the verifier's output restriction to the first turn. Preserve all earlier records, isolate evaluation materials and use the standing ledger without retries.

## TASK-OUTPUT
Compare the four approaches and prepare private masked assessment packets.

## TASK-FILES
| Operation | Path |
|---|---|
| create | `tools/interface-history.py` |
| modify | `tests/16-interface-horizontal.sh` |
| create | `documents/19-interface-history.md` |

## TASK-VERIFY
- Run: `make test` and reconcile retained messages, responses and spending offline.
- Expected: four matched turns, both message pairs counted, duplicate and oversized requests refused.

OUTPUT: Distinguish reconstructed history from native session persistence and human acceptance.
