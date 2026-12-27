# Generated data products
<!-- roles: implementor -->
<!-- rule: generated-data-products -->

Give each pipeline stage a common number across its feature, script, test and work product, for example `scripts/03-tiles.sh` and `dataflow.out/03_tiles.json`.
Check both content and timestamps before reuse.
Require `--refresh` to replace an existing product and support `--retry-failed` for filling gaps after partial failures where applicable.

Name the actual output as the Make target and use prerequisites with real producers.
Declare in-place annotation steps phony.
The default `all` target builds the pipeline and site and does no expensive work when current.
Keep raw inputs in `dataflow.out/raw/` with `SHA256SUMS` and `FETCHED-AT.txt` and fetch only on an authorized refresh.
Preserve raw caches on `make clean`.
When rebuilding is expensive or requires live access, print the cleanup command instead of removing the products automatically.

Write a neighboring `manifest.json` describing parameters, entries, source dataset, generation script, timestamp and Git commit.
Provide `check` and its `--check` alias to validate existing output against the manifest without rebuilding.
Read the artifact back and probe independent properties such as a digest, geometry or volume.
For exchange formats such as STEP, OBJ and glTF, declare units and test them by parsing the exported file.
