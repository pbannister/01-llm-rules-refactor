# Generated documentation
<!-- roles: planner implementor writer -->
<!-- rule: generated-documentation -->

For documents derived from live state, identify the authoritative model in `sources/`, the generator in `scripts/` and the project-owned outputs.
Plan changes against that source and its validation checks.
Exclude inherited documents from the local generation pipeline and index.

Give the generator a validation mode that checks the model, diagnoses inconsistencies and exits nonzero on errors.
Run validation under `make test` where available and compare regenerated results with the expected output to detect drift.
Mark each generated entry in `documents/README.md` and give the document a provenance header:

`Generated from <model> by <script> — do not edit by hand.`

For prose review, trace discrepancies to the model or template and report them to its owner.
If the assigned target is generated, request a task for the authoritative input before editing.
For necessary hand-written live facts, cite the observation and its verification date.
