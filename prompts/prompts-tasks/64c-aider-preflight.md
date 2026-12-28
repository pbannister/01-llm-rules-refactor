# Task 64C: Verify the repaired Aider installation

## TASK-DESCRIPTION
- Create: `tools/isolated-process.py`
- Modify: `tests/13-interface-comparison.sh`
Share the Linux network restrictions between optional probes.
- Create: `tests/aider-interface.sh`
- Modify: `documents/09-interface-comparison.md`
Inspect Aider Ask message composition on the original packet without inference or changes to personal configuration.

## TASK-OUTPUT
Report version, observed inputs and limits.

## TASK-FILES
| Operation | Path |
|---|---|
| create | `tools/isolated-process.py` |
| modify | `tests/13-interface-comparison.sh` |
| create | `tests/aider-interface.sh` |
| modify | `documents/09-interface-comparison.md` |

## TASK-VERIFY
- Run: `sh tests/aider-interface.sh` and `CHECK_PI_OFFLINE=yes sh tests/13-interface-comparison.sh`
- Expected: Aider formats the packet and Pi fingerprints remain stable.

OUTPUT: Report the isolated results.
