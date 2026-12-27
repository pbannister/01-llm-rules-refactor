#!/bin/sh
# Source from a numbered script in tests/.
set -eu
export LC_ALL=C
DIRECTORY_SCRIPT=$(CDPATH= cd -P "$(dirname "$0")" && pwd)
PROJECT_ROOT=$(CDPATH= cd -P "$DIRECTORY_SCRIPT/.." && pwd)
export PROJECT_ROOT
TEST_NAME=${0##*/}
TEST_NAME=${TEST_NAME%.sh}

skip_test() {
    printf 'SKIP: %s\n' "$1"
    exit 0
}

skip_unless_tool() {
    command -v "$1" >/dev/null 2>&1 || skip_test "missing tool: $1"
}

fail_test() {
    printf '%s: %s\n' "$1" "$2" >&2
    exit 1
}

pass_test() {
    printf 'PASS %s\n' "$1"
    exit 0
}

cleanup_scratch_dir() {
    case "$TEST_NAME" in
        ''|.*|*[!A-Za-z0-9_.-]*) fail_test "$TEST_NAME" 'invalid test name' ;;
    esac
    [ ! -L "$PROJECT_ROOT/tests.out" ] || fail_test "$TEST_NAME" 'tests.out is a symlink'
    rm -rf "$PROJECT_ROOT/tests.out/$TEST_NAME"
}

setup_scratch_dir() {
    cleanup_scratch_dir
    DIRECTORY_SCRATCH=$PROJECT_ROOT/tests.out/$TEST_NAME
    mkdir -p "$DIRECTORY_SCRATCH"
    export TMPDIR="$DIRECTORY_SCRATCH"
}

# Require a specific diagnostic so unrelated setup errors cannot pass a fixture.
expect_failure() {
    expected=$1
    shift
    if "$@" >"$DIRECTORY_SCRATCH/diagnostic" 2>&1; then
        fail_test "$TEST_NAME" "expected rejection: $expected"
    fi
    if ! grep -Fq -e "$expected" "$DIRECTORY_SCRATCH/diagnostic"; then
        cat "$DIRECTORY_SCRATCH/diagnostic" >&2
        fail_test "$TEST_NAME" "missing diagnostic: $expected"
    fi
}
