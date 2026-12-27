#!/bin/sh
set -eu
export LC_ALL=C
DIRECTORY_SCRIPT=$(CDPATH= cd -P "$(dirname "$0")" && pwd)
cd "$DIRECTORY_SCRIPT/.."

passed=0
failed=0
skipped=0
for file in tests/[0-9][0-9]-*.sh; do
    [ -f "$file" ] || continue
    name=${file##*/}
    status=0
    output=$(sh "$file" </dev/null 2>&1) || status=$?
    case "$status:$output" in
        '0:SKIP: '?*)
            skipped=$((skipped + 1))
            printf 'SKIP %s -- %s\n' "$name" "${output#SKIP: }"
            ;;
        0:FAIL*|0:SKIP:*|[1-9]*)
            failed=$((failed + 1))
            printf 'FAIL %s\n%s\n' "$name" "$output" >&2
            ;;
        *)
            passed=$((passed + 1))
            printf 'PASS %s\n' "$name"
            ;;
    esac
done

if [ "$((passed + failed + skipped))" -eq 0 ]; then
    echo 'rules-test: no numbered tests found' >&2
    exit 1
fi
printf 'rules-test: %d passed, %d failed, %d skipped\n' "$passed" "$failed" "$skipped"
[ "$failed" -eq 0 ]
