#!/bin/sh
set -eu
. "$(dirname "$0")/lib/test_helpers.sh"
setup_scratch_dir
root="$DIRECTORY_SCRATCH/consumer project"
mkdir -p "$root"
primary=$root/AGENTS.md
fallback=$root/AGENT.md
manifest=$PROJECT_ROOT/scripts/manifest-parse.sh
episode=$PROJECT_ROOT/scripts/episode-read.sh
fixtures=$PROJECT_ROOT/tests/fixtures

parse() {
    sh "$manifest" --root "$root"
}

config() {
    printf '%s\n' --- 'schema: 1' "profile: $1" >"$primary"
    shift
    if [ "$#" -gt 0 ]; then printf '%s\n' "$@" >>"$primary"; fi
    printf '%s\n' --- >>"$primary"
}

reject_config() {
    reason=$1
    shift
    config code-standard "$@"
    expect_failure "$reason" parse
}

# Keep stdout separate: a rejected reader must emit no partial settings or state.
reject_reader() {
    diagnostic=$1
    shift
    if "$@" >"$DIRECTORY_SCRATCH/stdout" 2>"$DIRECTORY_SCRATCH/stderr"; then
        fail_test "$TEST_NAME" "expected rejection: $diagnostic"
    fi
    grep -Fq "$diagnostic" "$DIRECTORY_SCRATCH/stderr" || fail_test "$TEST_NAME" "missing $diagnostic"
    [ ! -s "$DIRECTORY_SCRATCH/stdout" ] || fail_test "$TEST_NAME" 'partial reader output'
}

expect_failure 'missing or invalid' parse
cp "$fixtures/legacy-import/AGENTS.md" "$primary"
expect_failure 'expected opening ---' parse
cp "$fixtures/custom-paths/AGENTS.md" "$primary"
actual=$(parse)
[ "$actual" = 'SCHEMA=1
PROFILE=code-standard
ARTIFACT_DIR=work
TODO_FILE=BACKLOG.md
TASK_DIR=work/tasks
RECORD_DIR=history
STATE_DIR=work/state
TEST_CMD=make test' ] || fail_test "$TEST_NAME" "wrong custom paths: $actual"
cp "$fixtures/full-stack/AGENTS.md" "$primary"
actual=$(parse)
[ "$actual" = 'SCHEMA=1
PROFILE=full-stack
CAPABILITY=capabilities-execution/06-execution-boundary
FLAVOR=01-semantic-sort-naming
TODO_FILE=TODO.md
TASK_DIR=prompts/tasks
RECORD_DIR=records
STATE_DIR=logs/harness
TEST_CMD=make check.local' ] || fail_test "$TEST_NAME" "wrong full-stack settings: $actual"
printf '%s\n' "$actual" >"$DIRECTORY_SCRATCH/full-stack"
while IFS='=' read -r key name; do
    case "$key" in
        CAPABILITY) path=prompts/prompts-capabilities/$name.md ;;
        FLAVOR) path=prompts/prompts-flavors/$name.md ;;
        *) continue ;;
    esac
    [ -s "$PROJECT_ROOT/$path" ] && grep -Fxq "$path" "$PROJECT_ROOT/MANIFEST" ||
        fail_test "$TEST_NAME" "missing distributed overlay: $path"
done <"$DIRECTORY_SCRATCH/full-stack"
for profile in code-standard docs-only full-stack; do
    if [ "$profile" = full-stack ]; then
        config "$profile"
    else
        cp "$fixtures/$profile/AGENTS.md" "$primary"
    fi
    actual=$(parse)
    [ "$actual" = "SCHEMA=1
PROFILE=$profile
TODO_FILE=TODO.md
TASK_DIR=prompts/tasks
RECORD_DIR=records
STATE_DIR=logs/harness
TEST_CMD=make test" ] || fail_test "$TEST_NAME" "wrong defaults: $actual"
done
mv "$primary" "$fallback"
parse >"$DIRECTORY_SCRATCH/defaults"
printf '%s\n' --- 'schema: 2' 'profile: docs-only' --- >"$primary"
expect_failure 'unsupported schema' parse
config code-standard
printf '%s\n' 'orientation: ignored' >>"$primary"
parse >"$DIRECTORY_SCRATCH/primary"
grep -qx 'PROFILE=code-standard' "$DIRECTORY_SCRATCH/primary"
grep -qx 'PROFILE=full-stack' "$DIRECTORY_SCRATCH/defaults"

# Include orientation prose and a final line without a newline in the limits.
config code-standard
awk 'BEGIN {for (i=1; i<=26; i++) print "text"}' >>"$primary"
parse >/dev/null
printf extra >>"$primary"
expect_failure 'exceeds 30 lines' parse
config code-standard
printf '%*s' "$((1024 - $(wc -c <"$primary")))" '' >>"$primary"
parse >/dev/null
printf x >>"$primary"
expect_failure 'exceeds 1024 bytes' parse
config code-standard
printf '\377' >>"$primary"
expect_failure 'invalid UTF-8' parse
config code-standard
printf '\r\n' >>"$primary"
expect_failure 'control character' parse
printf '%s\n' --- 'schema: 1' 'profile: code-standard' >"$primary"
expect_failure 'missing schema, profile or closing' parse
config unknown
expect_failure 'unknown profile' parse
reject_config 'duplicate key' 'schema: 1'
reject_config 'unknown key' 'other: value'
reject_config 'unknown override' overrides: '  other: value'
reject_config 'duplicate override' overrides: '  task_dir: a' '  task_dir: b'
reject_config 'duplicate list item' flavors: '  - one' '  - one'
reject_config 'empty block' capabilities:
reject_config 'additional document' ---
reject_config 'invalid list name' flavors: '  - ../one'
reject_config 'invalid scalar type' overrides: '  todo_file: false'
reject_config 'invalid test_cmd' overrides: '  test_cmd: "false"'
reject_config 'control character' "$(printf '\t- name')"
for syntax in 'flavors: [one]' 'overrides: {task_dir: a}' 'capabilities: &items' 'flavors: *items' '# comment' '  invalid: value'; do
    reject_config 'manifest-parse:' "$syntax"
done
for syntax in '    task_dir: a' '  task_dir: |' '  task_dir: !!str path' '  task_dir: "a\b"' '  task_dir: &id path' '  task_dir: *id'; do
    reject_config 'manifest-parse:' overrides: "$syntax"
done
for path in /abs ../outside a/../b a//b a/./b skills.in/pins .git/config; do
    reject_config 'path' overrides: "  record_dir: $path"
done
for output in site.out dataflow.out; do
    for key in todo_file task_dir record_dir state_dir artifact_dir; do
        for path in "$output" "work/$output/files" "$output/.gitkeep"; do
            config code-standard overrides: "  $key: $path"
            reject_reader "protected path: $key" parse
        done
    done
done
config code-standard overrides: '  artifact_dir: site.outside/dataflowXout/'
parse >"$DIRECTORY_SCRATCH/lookalike"
grep -Fxq 'TASK_DIR=site.outside/dataflowXout/tasks' "$DIRECTORY_SCRATCH/lookalike"
ln -s .. "$root/escape"
reject_config 'symlink' overrides: '  task_dir: escape/tasks'
rm "$root/escape"
reject_config 'expected directory' overrides: '  task_dir: AGENT.md/tasks'
reject_config 'overlaps' overrides: '  state_dir: prompts/tasks/state'
for cmd in 'make -n' 'make test extra' 'make test; touch executed' '$(touch executed)' 'sh check'; do
    reject_config 'invalid test_cmd' overrides: "  test_cmd: $cmd"
done
config code-standard overrides: '  test_cmd: false' '  artifact_dir: work/'
actual=$(parse)
for line in 'TEST_CMD=false' 'TASK_DIR=work/tasks' 'RECORD_DIR=work/records' 'STATE_DIR=work/state'; do
    case "$actual" in *"$line"*) ;; *) fail_test "$TEST_NAME" "missing $line" ;; esac
done

config '"full-stack"' capabilities: '  - capabilities-execution/check' '  - capabilities-artifacts/docs' \
    flavors: '  - "01-sort"' overrides: '  task_dir: "my tasks/"' \
    '  record_dir: history' '  state_dir: local/state/' '  todo_file: docs/TODO.md' \
    '  artifact_dir: "work/"' '  test_cmd: "make check.local"'
printf 'check.local:\n\ttouch executed\n' >"$root/Makefile"
state=$root/local/state/active-episode.env
mkdir -p "$root/local/state"
expect_failure 'active-episode.env' sh "$episode" plan --root "$root"
inspect() {
    sh "$episode" status --root "$root" "$@"
}
[ "$(inspect)" = STATUS=NONE ]
expect_failure 'unexpected --pass' inspect --pass 1
ln -s missing "$state"
reject_reader 'unsafe' inspect
rm "$state"
mkfifo "$state"
reject_reader 'unsafe' inspect
rm "$state"

write_state() {
    printf '%s\n' 'EPISODE_ID=test-01' "EPISODE_TYPE=$1" "PHASE=$2" "STATUS=$3" >"$state"
    shift 3
    printf '%s\n' "$@" >>"$state"
}

accept_state() {
    phase=$1
    shift
    sh "$episode" "$phase" --root "$root" "$@" >"$DIRECTORY_SCRATCH/result"
    cmp "$state" "$DIRECTORY_SCRATCH/result"
    printf 'TEST_POLICY=ENABLED\n' >>"$DIRECTORY_SCRATCH/result"
    inspect >"$DIRECTORY_SCRATCH/status"
    cmp "$DIRECTORY_SCRATCH/result" "$DIRECTORY_SCRATCH/status"
}

task='ACTIVE_TASK_FILE=my tasks/01-demo.md'
base=BASE_COMMIT=1234567
record=ACTIVE_RECORD_FILE=history/01-demo.md
baseline=RECORD_BASE=abcdef0
target='TARGET_FILE=docs/a=b.md'
for output in site.out dataflow.out; do
    write_state code plan ACTIVE "ACTIVE_TASK_FILE=my tasks/$output/01.md"
    reject_reader 'invalid path: ACTIVE_TASK_FILE' sh "$episode" plan --root "$root"
    write_state code record ACTIVE "ACTIVE_RECORD_FILE=history/$output/01.md" "$baseline" RECORD_TYPE=incident
    reject_reader 'invalid path: ACTIVE_RECORD_FILE' sh "$episode" record --root "$root"
    for path in "$output/.gitkeep" "docs/$output/index.md"; do
        write_state documentation write ACTIVE "$task" "$base" WRITE_BASE=1234567 WRITE_PASS=2 "TARGET_FILE=$path"
        reject_reader 'invalid path: TARGET_FILE' sh "$episode" write --root "$root"
    done
done
write_state documentation write ACTIVE "$task" "$base" WRITE_BASE=1234567 WRITE_PASS=2 TARGET_FILE=site.outside/dataflowXout/index.md
accept_state write
write_state code plan ACTIVE "$task"
cp -R "$root" "$DIRECTORY_SCRATCH/before"
actual=$(parse)
[ "$actual" = 'SCHEMA=1
PROFILE=full-stack
CAPABILITY=capabilities-execution/check
CAPABILITY=capabilities-artifacts/docs
FLAVOR=01-sort
ARTIFACT_DIR=work
TODO_FILE=docs/TODO.md
TASK_DIR=my tasks
RECORD_DIR=history
STATE_DIR=local/state
TEST_CMD=make check.local' ] || fail_test "$TEST_NAME" "unexpected overrides: $actual"
accept_state plan
diff -r "$DIRECTORY_SCRATCH/before" "$root"
expect_failure 'phase mismatch' sh "$episode" implement --root "$root"
expect_failure 'unexpected --pass' sh "$episode" plan --root "$root" --pass 1
for line in 'UNKNOWN=value' 'STATUS=FAILED' 'invalid line' 'KEY=' 'WRITE_PASS=2' '$(touch executed)'; do
    write_state code plan ACTIVE "$task" "$line"
    expect_failure 'episode-read:' sh "$episode" plan --root "$root"
done
write_state code implement ACTIVE "$task"
expect_failure 'missing BASE_COMMIT' sh "$episode" implement --root "$root"
write_state code implement AWAITING_WORK_COMMIT "$task" "$base"
accept_state implement
write_state documentation implement ACTIVE "$task" "$base"
expect_failure 'implementation route' sh "$episode" implement --root "$root"
write_state code plan COMPLETE "$task"
expect_failure 'invalid STATUS' sh "$episode" plan --root "$root"
write_state code plan ACTIVE 'ACTIVE_TASK_FILE=my tasks-extra/01.md'
expect_failure 'outside configured directory' sh "$episode" plan --root "$root"
write_state documentation write ACTIVE "$task" "$base" WRITE_BASE=1234567 WRITE_PASS=1 "$target"
accept_state write --pass 1
expect_failure 'pass mismatch' sh "$episode" write --root "$root"
write_state mixed write ACTIVE "$task" "$base" WRITE_BASE=abcdef0 WRITE_PASS=2 "$target"
accept_state write
write_state mixed write ACTIVE "$task" "$base" WRITE_BASE=1234567 WRITE_PASS=2 "$target"
expect_failure 'inconsistent WRITE_BASE' sh "$episode" write --root "$root"
reject_reader 'inconsistent WRITE_BASE' inspect
for pass in 0 01 2.0 3; do
    write_state mixed write ACTIVE "$task" "$base" WRITE_BASE=abcdef0 "WRITE_PASS=$pass" "$target"
    reject_reader 'invalid WRITE_PASS' inspect
done
write_state code status ACTIVE "$task"
reject_reader 'invalid PHASE' inspect
write_state code plan ACTIVE "$task" TEST_POLICY=DISABLED
reject_reader 'unexpected key' inspect
write_state code plan ACTIVE "$task"
ln "$state" "$root/alias"
reject_reader 'unsafe' inspect
rm "$root/alias"
write_state documentation write ACTIVE "$task" "$base" WRITE_BASE=1234567 WRITE_PASS=2 TARGET_FILE=skills.in/rules.lock
expect_failure 'invalid path' sh "$episode" write --root "$root"
write_state mixed record AWAITING_RECORD_COMMIT "$record" "$baseline" RECORD_TYPE=outcome "$task" "$base" WORK_COMMIT=abcdef0
accept_state record
write_state code record ACTIVE "$record" "$baseline" RECORD_TYPE=outcome "$task" "$base" WORK_COMMIT=fffffff
expect_failure 'inconsistent outcome' sh "$episode" record --root "$root"
reject_reader 'inconsistent outcome' inspect
write_state code record ACTIVE "$record" "$baseline" RECORD_TYPE=incident
accept_state record
printf 'EVIDENCE_COMMIT=1234567\n' >>"$state"
accept_state record
write_state code record COMPLETE "$record" "$baseline" RECORD_TYPE=handoff
accept_state record
write_state code record ACTIVE "$record" RECORD_BASE=0000000 RECORD_TYPE=handoff
expect_failure 'invalid commit ID' sh "$episode" record --root "$root"
write_state code record ACTIVE "$record" RECORD_BASE=1234567891234567891 RECORD_TYPE=outcome "$task" "$base" WORK_COMMIT=1234567891234567892
expect_failure 'inconsistent outcome' sh "$episode" record --root "$root"
write_state code record ACTIVE ACTIVE_RECORD_FILE=history/../other.md "$baseline" RECORD_TYPE=incident
expect_failure 'invalid path' sh "$episode" record --root "$root"
write_state code plan ACTIVE "$task"
config docs-only overrides: '  state_dir: local/state' '  task_dir: "my tasks"'
expect_failure 'route disabled' sh "$episode" plan --root "$root"
write_state documentation plan ACTIVE "$task"
accept_state plan
mkdir "$root/my tasks"
ln -s ../AGENTS.md "$root/my tasks/01-demo.md"
expect_failure 'symlink' sh "$episode" plan --root "$root"
cp "$fixtures/docs-only/AGENTS.md" "$primary"
state=$root/logs/harness/active-episode.env
mkdir -p "$root/logs/harness"
task=ACTIVE_TASK_FILE=prompts/tasks/01-demo.md
for route in code mixed; do
    write_state "$route" implement ACTIVE "$task" "$base"
    expect_failure 'route disabled' sh "$episode" implement --root "$root"
done
for pass in 1 2; do
    write_state documentation write ACTIVE "$task" "$base" WRITE_BASE=1234567 "WRITE_PASS=$pass" "$target"
    accept_state write --pass "$pass"
done
printf '%s\n' REVISION=1 WORKER_RESULT=PENDING GATE_RESULT=PENDING TEST_RESULT=NOT_APPLICABLE >>"$state"
accept_state write
candidate=$root/logs/harness/.episode-fixture
cp "$state" "$candidate"
chmod 600 "$candidate"
[ "$(inspect)" = "$(inspect --candidate .episode-fixture)" ]
reject_reader 'invalid candidate' inspect --candidate .episode-../bad
reject_reader 'invalid candidate' inspect --candidate active-episode.env
chmod 644 "$candidate"
reject_reader 'unsafe' inspect --candidate .episode-fixture
rm "$candidate"
ln -s active-episode.env "$candidate"
reject_reader 'unsafe' inspect --candidate .episode-fixture
for revision in 0 01 -1 1.0; do
    sed "s/REVISION=1/REVISION=$revision/" "$state" >"$root/bad"
    mv "$root/bad" "$state"
    reject_reader 'invalid revision' inspect
    sed 's/^REVISION=.*/REVISION=1/' "$state" >"$root/fixed"
    mv "$root/fixed" "$state"
done
printf 'REVISION=2\n' >>"$state"
reject_reader 'duplicate key' inspect
write_state documentation plan ACTIVE "$task" REVISION=1
reject_reader 'missing WORKER_RESULT' inspect
[ ! -e "$root/executed" ] || fail_test "$TEST_NAME" 'executed consumer command'
cleanup_scratch_dir
pass_test "$TEST_NAME"
