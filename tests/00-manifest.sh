#!/bin/sh
set -eu
. "$(dirname "$0")/lib/test_helpers.sh"

validate_prompt_tree() (
    cd "$1" || exit 1
    for path in $prompt_dirs; do
        [ -d "$path" ] && [ ! -L "$path" ] || fail_test "$TEST_NAME" "missing prompt directory: $path"
    done
    find prompts \( -type d -o -type l \) >"$DIRECTORY_SCRATCH/directories" || exit 1
    while IFS= read -r path; do
        [ "$path" != prompts ] || continue
        grep -Fxq -e "$path" "$DIRECTORY_SCRATCH/expected-dirs" ||
            fail_test "$TEST_NAME" "unexpected prompt directory: $path"
    done <"$DIRECTORY_SCRATCH/directories"
)

validate_manifest() (
    cd "$1" || exit 1
    [ -f MANIFEST ] || fail_test "$TEST_NAME" 'missing MANIFEST'
    awk '!/^[[:space:]]*(#|$)/ {print}' MANIFEST >"$DIRECTORY_SCRATCH/list" || exit 1
    sort "$DIRECTORY_SCRATCH/list" >"$DIRECTORY_SCRATCH/sorted" || exit 1
    duplicates=$(uniq -d "$DIRECTORY_SCRATCH/sorted") || exit 1
    [ -z "$duplicates" ] || fail_test "$TEST_NAME" "duplicate entry: $duplicates"
    while IFS= read -r path; do
        case "/$path/" in
            *//*|*/../*|*/./*) fail_test "$TEST_NAME" "invalid path: $path" ;;
        esac
        [ -f "$path" ] || fail_test "$TEST_NAME" "missing file: $path"
    done <"$DIRECTORY_SCRATCH/list"

    for dir in prompts/prompts-common prompts/prompts-roles profiles prompts/prompts-capabilities prompts/prompts-flavors adapters scripts bin; do
        [ -d "$dir" ] || continue
        find "$dir" -type f ! -name .gitkeep >"$DIRECTORY_SCRATCH/files" || exit 1
        while IFS= read -r path; do
            grep -Fxq -e "$path" "$DIRECTORY_SCRATCH/list" ||
                fail_test "$TEST_NAME" "unlisted file: $path"
        done <"$DIRECTORY_SCRATCH/files"
    done
)

[ "$#" -le 1 ] || fail_test "$TEST_NAME" 'usage: 00-manifest.sh [root]'
setup_scratch_dir
validate_manifest "${1:-$PROJECT_ROOT}"

# The repository tree includes local gates, plans and specifications outside MANIFEST.
prompt_dirs='prompts/prompts-capabilities
prompts/prompts-capabilities/capabilities-artifacts
prompts/prompts-capabilities/capabilities-execution
prompts/prompts-common
prompts/prompts-episodes
prompts/prompts-features
prompts/prompts-flavors
prompts/prompts-gates
prompts/prompts-gates/gates-behavior
prompts/prompts-roles
prompts/prompts-tasks'
printf '%s\n' "$prompt_dirs" >"$DIRECTORY_SCRATCH/expected-dirs"
validate_prompt_tree "$PROJECT_ROOT"
tree=$DIRECTORY_SCRATCH/layout
for path in $prompt_dirs; do mkdir -p "$tree/$path"; done
validate_prompt_tree "$tree"
rmdir "$tree/prompts/prompts-features"
expect_failure 'missing prompt directory: prompts/prompts-features' validate_prompt_tree "$tree"
mkdir "$tree/prompts/prompts-features"
for path in prompts/tasks prompts/prompts-gates/behavior prompts/prompts-gates/prompts-gates-behavior; do
    mkdir "$tree/$path"
    expect_failure "unexpected prompt directory: $path" validate_prompt_tree "$tree"
    rmdir "$tree/$path"
done

fixture=$DIRECTORY_SCRATCH/root
mkdir -p "$fixture/prompts/prompts-common" "$fixture/prompts/prompts-roles" "$fixture/prompts/prompts-capabilities/nested" "$fixture/prompts/prompts-flavors"
touch "$fixture/prompts/prompts-roles/.gitkeep" "$fixture/prompts/prompts-capabilities/nested/one.md"
touch "$fixture/prompts/03-glossary.md" "$fixture/prompts/10-project.md"
entry=prompts/prompts-capabilities/nested/one.md
printf '# comment\n\n%s' "$entry" >"$fixture/MANIFEST"
validate_manifest "$fixture"
for dir in prompts/prompts-common prompts/prompts-roles prompts/prompts-capabilities prompts/prompts-flavors; do
    touch "$fixture/$dir/extra.md"
    expect_failure "unlisted file: $dir/extra.md" validate_manifest "$fixture"
    rm "$fixture/$dir/extra.md"
done
printf '\n%s\n' "$entry" >>"$fixture/MANIFEST"
expect_failure "duplicate entry: $entry" validate_manifest "$fixture"
printf 'prompts/prompts-roles/missing.md\n' >"$fixture/MANIFEST"
expect_failure 'missing file: prompts/prompts-roles/missing.md' validate_manifest "$fixture"
: >"$fixture/MANIFEST"
expect_failure "unlisted file: $entry" validate_manifest "$fixture"

# Use a miniature project so the failure never invokes this suite recursively.
mkdir -p "$fixture/tools" "$fixture/tests"
cp "$PROJECT_ROOT/Makefile" "$fixture/"
cp "$PROJECT_ROOT/tools/rules-test.sh" "$fixture/tools/"
printf 'echo PASS\n' >"$fixture/tests/01-pass.sh"
printf 'echo "SKIP: fixture"\n' >"$fixture/tests/02-skip.sh"
printf 'exit 1\n' >"$fixture/tests/03-fail.sh"
summary='rules-test: 1 passed, 1 failed, 1 skipped'
expect_failure "$summary" make -C "$fixture" test
grep -Fq "$summary" "$fixture"/logs/*-test-run.log || fail_test "$TEST_NAME" 'missing failure log'
cleanup_scratch_dir
pass_test "$TEST_NAME"
