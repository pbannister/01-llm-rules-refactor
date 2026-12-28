# Task 64H: Prepare independent human assessment

## TASK-DESCRIPTION
- Create: `tools/interface-assessment.py`
Check retained ledger and report digests, pair by parent, shuffle and reverse presentation order for two assessors. Keep the key separate and protect existing worksheets.
- Modify: `documents/11-interface-pilot.md`
Describe independent assessment and reconciliation without assigning verdicts.

## TASK-OUTPUT
Two private packets and a separate facilitator key.

## TASK-FILES
| Operation | Path |
|---|---|
| create | `tools/interface-assessment.py` |
| modify | `documents/11-interface-pilot.md` |

## TASK-VERIFY
- Run: `python3 -IBS tools/interface-assessment.py` once with the original ledgers and compare every copy with its source.
- Expected: five initial reports and three matching revisions in each directory, with blank assessment sheets.

OUTPUT: Identify outstanding human decisions.
