#!/bin/sh
set -eu
. "$(dirname "$0")/lib/test_helpers.sh"
setup_scratch_dir
root="$DIRECTORY_SCRATCH/consumer repo"
tools=$DIRECTORY_SCRATCH/tools
fixtures=$PROJECT_ROOT/tests/fixtures
mkdir -p "$root" "$tools"
# Run a copy with an isolated sibling resolver; never install a test substitute.
cp "$PROJECT_ROOT"/scripts/*.sh "$PROJECT_ROOT/scripts/bundle_verify.py" "$tools/"
cd "$root"
export ARTIFACTS_APPROVED_ROOT="$PWD"
export HOME=$DIRECTORY_SCRATCH GIT_CONFIG_NOSYSTEM=1
unset GIT_DIR GIT_WORK_TREE GIT_INDEX_FILE GUIDANCE_WRITING_DIR LLM_RULES_DIR
git init -q
git config user.name 'Fixture'
git config user.email 'fixture@example.invalid'
git config commit.gpgsign false
mkdir -p prompts/tasks records scripts logs/harness skills.in
printf 'logs/*\n!logs/.gitkeep\nwork/state/\n' >.gitignore
task=prompts/tasks/01-demo.md
record=records/01-demo.md
state=logs/harness/active-episode.env
prose=logs/harness/demo/prose
todo=TODO.md

gate() {
    sh "$tools/artifacts-check.sh" "$@" --root "$root"
}

accept() {
    cp "$state" "$DIRECTORY_SCRATCH/before"
    result=$(gate "$@") || fail_test "$TEST_NAME" "gate rejected $1"
    [ "$result" = "OK: $1" ] || fail_test "$TEST_NAME" "unexpected output: $result"
    cmp "$state" "$DIRECTORY_SCRATCH/before"
}

reject() {
    reason=$1
    shift
    cp "$state" "$DIRECTORY_SCRATCH/before"
    expect_failure "$reason" gate "$@"
    grep -q "^FAIL: $1: " "$DIRECTORY_SCRATCH/diagnostic" || fail_test "$TEST_NAME" 'missing gate diagnostic'
    cmp "$state" "$DIRECTORY_SCRATCH/before"
}

set_state() {
    printf '%s\n' EPISODE_ID=demo "EPISODE_TYPE=$1" "PHASE=$2" "STATUS=${status:-ACTIVE}" >"$state"
    shift 2
    printf '%s\n' "$@" >>"$state"
}

config() {
    printf '%s\n' --- 'schema: 1' 'profile: full-stack' overrides: "  test_cmd: $1" --- >AGENTS.md
}

write_task() {
    printf '%s\n' '# Task: Demo' '## TASK-DESCRIPTION' '- Modify: `source file`' \
        '- Create: `new.md`' '- Delete: `remove`' '- Inspect: `inspect`' \
        '- Rename: `old` → `renamed`' '- Modify: `TODO.md`' '- Create: `logs/.gitkeep`' \
        '## TASK-OUTPUT' 'Report results.' '## TASK-FILES' '| Operation | Path |' '|---|---|' \
        '| modify | `source file` |' '| create | `new.md` |' '| delete | `remove` |' \
        '| inspect | `inspect` |' '| rename | `old` |' '| rename | `renamed` |' \
        '| modify | `TODO.md` |' '| create | `logs/.gitkeep` |' \
        '## TASK-VERIFY' '- Run: `make test`' '- Expected: exit status 0.' 'OUTPUT: Report results.' >"$task"
}

replace_task() {
    sed "$1" "$task" >"$DIRECTORY_SCRATCH/edit"
    mv "$DIRECTORY_SCRATCH/edit" "$task"
}

commit_all() {
    git add -A
    git commit -qm "$1"
}

outcome() {
    printf '%s\n' '## Outcome' 'Changed project.' '## Decisions' 'Published.' '## Verification' \
        'Test passed, verified 2026-12-26.' '## Commits' "- \`$1\` written" >"$record"
}

finish_route() {
    record=$3
    work=$(git rev-parse HEAD)
    set_state "$1" record "ACTIVE_RECORD_FILE=$record" "RECORD_BASE=$work" RECORD_TYPE=outcome \
        "ACTIVE_TASK_FILE=$task" "BASE_COMMIT=$2" "WORK_COMMIT=$work"
    outcome "$work"
    accept record
    commit_all recorded
    accept record
}

cp "$fixtures/code-standard/AGENTS.md" AGENTS.md
cp "$fixtures/manual-commits/README.md" README.md
set_state code plan "ACTIVE_TASK_FILE=$task"
reject 'missing or empty' plan
printf '* [ ] %s\n' "$task" >"$todo"
reject 'missing or empty' plan
write_task
accept plan
# Validate the actual bootstrap specifications without touching the source tree.
for spec in 01-scaffold-and-budget-tests 02-kernel-and-recorder 03-manifest-and-state-readers \
    04-phase-artifact-gates 05-planner-and-supervisor 06-consumer-fixtures-and-role-evals \
    07-implementor 08-writer 09-capability-and-flavor-overlays 10-rule-composer \
    11-ownership-review-and-recorder-evals 12-live-safeguards-and-corrections \
    13-incremental-verification-advice 14-generated-output-protection \
    15-planner-terminology-and-feature-numbering 16-clarification-only-replies \
    17-behavioral-scoring 18-decision-focused-clarification 19-planner-feature-collisions \
    20-supervisor-completion-and-acceptance \
    22-profile-resolution 23-named-bundle-verification 24-development-rules-bundle \
    25-atomic-bundle-installation 26-independent-bootstrap 27-launcher-compatibility \
    28-episode-status 29-atomic-episode-state 30-gate-diagnostics 31-adapter-rendering \
    32-launcher-workflow 33-harness-verification 34-native-dsh 35-interactive-opencode 36-local-candidates \
    37-approved-cache-verification 38-writer-inputs 39-revised-cache-verification \
    40-native-model-resolution 41-native-model-pin 42-semantic-chain-agent-identifiers \
    43-agent-domains 44-agent-ownership 45-independent-reviews 46-agent-defaults 47-default-model-pin 48-specialist-fixtures 49-specialist-stage-a \
    50-episode-reference 51-writing-scope 52-handoff-baseline 53-repair-candidate 54-interface-review 55-specialist-rechecks \
    56-review-format 57-format-candidate 58-project-review-recheck 61-interface-guidance 62-interface-foundations \
    63-interface-report 64-interface-calibration 64a-interface-reviewer 64b-interface-comparison \
    64c-aider-preflight 64d-interface-runner 64e-interface-pilot 64f-interface-continuation \
    64g-interface-continuity 64h-interface-assessment 64i-local-harness-comparison 64j-interface-repeat \
    64k-controlled-harness-comparison 64l-horizontal-results 64m-appointment-comparison \
    64n-interface-verification 64o-direct-revision 64p-interface-history 64q-counterexample-verification \
    64r-interface-states 65-writing-comparison 66-consumer-comparison; do
    active=prompts/tasks/$spec.md
    cp "$PROJECT_ROOT/prompts/prompts-tasks/$spec.md" "$active"
    printf '* [ ] `%s`\n' "$active" >"$todo"
    set_state code plan "ACTIVE_TASK_FILE=$active"
    accept plan
    rm "$active"
done
printf '* [ ] %s\n' "$task" >"$todo"
# The migration moves repository tasks and updates records/README.md. Keep
# the consumer's protected plan and records outside those migration paths.
(
    root=$DIRECTORY_SCRATCH/migration
    mkdir -p "$root/work/tasks" "$root/work/state"
    cd "$root"
    cp "$fixtures/custom-paths/AGENTS.md" AGENTS.md
    spec=21-semantic-chain-directories.md
    active=work/tasks/$spec
    state=work/state/active-episode.env
    cp "$PROJECT_ROOT/prompts/prompts-tasks/$spec" "$active"
    printf '* [ ] `%s`\n' "$active" >BACKLOG.md
    set_state code plan "ACTIVE_TASK_FILE=$active"
    accept plan
)
for paused in FAILED BLOCKED CANCELLED AWAITING_BASELINE; do
    status=$paused set_state code plan "ACTIVE_TASK_FILE=$task"
    reject "episode is $paused" plan
done
set_state code plan "ACTIVE_TASK_FILE=$task"
# Context can contain operation-shaped samples without granting file scope.
json_check() {
    code=$1
    shift
    rc=0
    gate "$@" --json >"$DIRECTORY_SCRATCH/result.json" || rc=$?
    python3 -I -B - "$DIRECTORY_SCRATCH/result.json" "$rc" "$code" "$1" <<'PY'
import json,sys
file,rc,code,phase=sys.argv[1:]
with open(file) as f:
    obj=json.load(f)
assert sorted(obj)==['code','path','phase','reason','status']
assert obj['code']==code and obj['phase']==phase,obj
assert (rc,obj['status'])==(('0','ok') if code=='ok' else ('1','fail'))
assert bool(obj['reason'])==(code!='ok') and bool(obj['path'])==(code=='artifact')
PY
}
json_check ok plan
json_check usage plan --json
json_check usage plan --pass 1
set_state code plan 'ACTIVE_TASK_FILE=prompts/tasks/a"b.md'
json_check artifact plan
set_state code plan "ACTIVE_TASK_FILE=$task"
printf '%s\n' REVISION=1 WORKER_RESULT=PENDING GATE_RESULT=PENDING TEST_RESULT=NOT_APPLICABLE >>"$state"
accept plan
set_state code plan "ACTIVE_TASK_FILE=$task" REVISION=1 WORKER_RESULT=PENDING GATE_RESULT=PASSED TEST_RESULT=NOT_APPLICABLE
reject 'inconsistent evidence' plan
set_state code plan "ACTIVE_TASK_FILE=$task"
{
    sed '/^## TASK-FILES/,$d' "$task"
    printf '%s\n' '## TASK-CONTEXT' '<constraint>' 'Keep the filename.' '</constraint>' \
        '<task_context>' '- Create: `skills.in/rules.lock`' 'touch context-ran' '</task_context>' \
        '<note>' 'Sample only.' '</note>'
    sed -n '/^## TASK-FILES/,/^OUTPUT:/{ /^OUTPUT:/!p; }' "$task"
    printf '%s\n' '## TASK-FEATURES' '- `prompts/features/01-example.md`' \
        '## TASK-ACCEPTANCE' '- `EXAMPLE-R001`' 'OUTPUT: Report results.'
} >"$DIRECTORY_SCRATCH/optional.md"
cp "$DIRECTORY_SCRATCH/optional.md" "$task"
accept plan
[ ! -e context-ran ] && [ ! -e skills.in/rules.lock ] || fail_test "$TEST_NAME" 'context data executed'
replace_task 's/| rename | `renamed`/| create | `renamed`/'
reject 'TASK-FILES mismatch: renamed' plan
status=FAILED set_state code plan "ACTIVE_TASK_FILE=$task"
write_task
reject 'episode is FAILED' plan
# Simulate a human retry of the same phase after the input was repaired.
set_state code plan "ACTIVE_TASK_FILE=$task"
accept plan
reject 'unexpected --pass' plan --pass 1
expect_failure 'expected plan' gate bogus
replace_task '/^## TASK-OUTPUT/d'
reject 'out-of-order' plan
write_task
replace_task 's/| create | `new.md`/| modify | `new.md`/'
reject 'TASK-FILES mismatch' plan
write_task
replace_task '/^| rename | `renamed`/d'
reject 'missing TASK-FILES row' plan
write_task
replace_task 's/exit status 0/looks correct/'
reject 'observable' plan
write_task
replace_task '/^OUTPUT:/d'
reject 'incomplete task' plan
write_task
replace_task '/^- Run:/d'
reject 'incomplete task' plan
for forbidden in .git/.gitkeep skills.in/rules.lock logs/harness/.gitkeep ../outside tests.out/file; do
    write_task
    replace_task "s|new.md|$forbidden|g"
    reject "$forbidden" plan
done
write_task
set_state code implement "ACTIVE_TASK_FILE=$task" BASE_COMMIT=1234567
reject 'unborn branch' implement

printf 'test:\n\t@echo checked\n' >Makefile
printf 'initial\n' >'source file'
touch old remove inspect unrelated skills.in/rules.lock
mkdir tests
touch tests/other.sh
commit_all planning
base=$(git rev-parse HEAD)
reject 'invalid or unrelated commit' implement
# A glossary entry requires the same explicit scope as the change using it.
(
    git clone -q --local "$root" "$DIRECTORY_SCRATCH/terms"
    root=$DIRECTORY_SCRATCH/terms
    cd "$root"
    export ARTIFACTS_APPROVED_ROOT="$PWD"
    git config user.name Fixture
    git config user.email fixture@example.invalid
    git config commit.gpgsign false
    mkdir -p logs/harness
    glossary=prompts/03-glossary.md
    printf '# Glossary\n' >"$glossary"
    printf '%s\n' '# Task: Describe a retry window' '## TASK-DESCRIPTION' \
        '- Create: `guide.md`' 'Introduce the retry window.' '## TASK-OUTPUT' 'Report results.' \
        '## TASK-FILES' '| Operation | Path |' '|---|---|' '| create | `guide.md` |' \
        '| modify | `prompts/03-glossary.md` |' '## TASK-VERIFY' '- Run: `make test`' \
        '- Expected: exit status 0.' 'OUTPUT: Report results.' >"$task"
    set_state code plan "ACTIVE_TASK_FILE=$task"
    reject "TASK-FILES mismatch: $glossary" plan
    replace_task '/^| modify /d'
    accept plan
    commit_all 'plan guide only'
    set_state code implement "ACTIVE_TASK_FILE=$task" "BASE_COMMIT=$(git rev-parse HEAD)"
    printf 'The retry window lasts five minutes.\n' >guide.md
    printf '\n## Retry window\n\nThe interval in which another attempt is allowed.\n' >>"$glossary"
    cp "$glossary" "$DIRECTORY_SCRATCH/definition"
    reject "$glossary: outside declared scope" implement
    cmp "$glossary" "$DIRECTORY_SCRATCH/definition"

    # Commit only the revised plan, retaining both pending content changes.
    replace_task '/^## TASK-OUTPUT/i\
- Modify: `prompts/03-glossary.md`
/^## TASK-VERIFY/i\
| modify | `prompts/03-glossary.md` |'
    set_state code plan "ACTIVE_TASK_FILE=$task"
    accept plan
    git commit -qm 'authorize glossary with guide' -- "$task"
    set_state code implement "ACTIVE_TASK_FILE=$task" "BASE_COMMIT=$(git rev-parse HEAD)"
    accept implement
    cmp "$glossary" "$DIRECTORY_SCRATCH/definition"
)
# Exercise both phases against a separate baseline with pre-existing output.
for output in site.out dataflow.out; do
    (
        git clone -q --local "$root" "$DIRECTORY_SCRATCH/$output-consumer"
        root=$DIRECTORY_SCRATCH/$output-consumer
        cd "$root"
        export ARTIFACTS_APPROVED_ROOT="$PWD"
        mkdir -p logs/harness "$output" site.outside/dataflowXout
        printf 'owner output\n' >"$output/payload"
        cp "$output/payload" "$DIRECTORY_SCRATCH/original"
        printf 'test:\n\t@touch logs/command-ran\n' >Makefile
        git config user.name Fixture
        git config user.email fixture@example.invalid
        git config commit.gpgsign false
        commit_all baseline
        for item in new.md inspect old renamed nested-placeholder nested-output; do
            write_task
            path=$output/payload
            case "$item" in
                nested-placeholder) path=$output/assets/.gitkeep; item=new.md ;;
                nested-output) path=project/$output/.gitkeep; item=new.md ;;
            esac
            replace_task "s|\`$item\`|\`$path\`|g"
            set_state code plan "ACTIVE_TASK_FILE=$task"
            reject "protected path: $path" plan
            # Simulate a committed plan supplied without passing the plan gate.
            commit_all 'invalid declaration'
            set_state code implement "ACTIVE_TASK_FILE=$task" "BASE_COMMIT=$(git rev-parse HEAD)"
            reject "protected path: $path" implement
            cmp "$output/payload" "$DIRECTORY_SCRATCH/original"
            [ ! -e logs/command-ran ] || fail_test "$TEST_NAME" 'rejected declaration ran make'
        done
        write_task
        replace_task "s|logs/.gitkeep|$output/.gitkeep|g;s|new.md|site.outside/dataflowXout/new.md|g"
        set_state code plan "ACTIVE_TASK_FILE=$task"
        accept plan
        commit_all placeholders
        set_state code implement "ACTIVE_TASK_FILE=$task" "BASE_COMMIT=$(git rev-parse HEAD)"
        touch "$output/.gitkeep" site.outside/dataflowXout/new.md
        accept implement
        [ -f logs/command-ran ] || fail_test "$TEST_NAME" 'valid task skipped make'
        touch "$output/undeclared"
        reject "$output/undeclared: outside declared scope" implement
        cmp "$output/payload" "$DIRECTORY_SCRATCH/original"
    )
done
set_state code implement "ACTIVE_TASK_FILE=$task" "BASE_COMMIT=$base"
accept implement
grep -q checked logs/harness/demo/implement-test.log
ARTIFACTS_APPROVED_ROOT= reject 'approval required' implement
printf 'change\n' >'source file'
touch new.md logs/.gitkeep
rm remove
git mv old renamed
accept implement
git add -A
accept implement
git commit -qm implementation
work=$(git rev-parse HEAD)
accept implement
for path in unrelated tests/other.sh inspect skills.in/rules.lock "$task"; do
    printf 'changed\n' >>"$path"
    reject "$path" implement
    git restore -- "$path"
done
touch extra
reject extra implement
git add extra
rm extra
reject extra implement
git restore --staged extra
touch "$record"
reject "$record" implement
rm "$record"
git mv renamed elsewhere
reject elsewhere implement
git restore --staged --worktree renamed elsewhere
printf 'foreign\n' >unrelated
commit_all outside
reject unrelated implement
git reset -q --hard "$work"
printf '* [x] %s\n' "$task" >"$todo"
accept implement
printf 'unrelated\n' >>"$todo"
git add -- "$todo"
printf '* [x] %s\n' "$task" >"$todo"
reject 'active task completion' implement
git restore --staged -- "$todo"
set_state mixed implement "ACTIVE_TASK_FILE=$task" "BASE_COMMIT=$base"
reject 'mixed completion' implement
set_state code implement "ACTIVE_TASK_FILE=$task" "BASE_COMMIT=$base"
printf 'extra\n' >>"$todo"
reject 'active task completion' implement
git restore -- "$todo"
finish_route code "$base" records/01-code.md

# Each verification policy is committed before capturing its own baseline.
policy() {
    config "$1"
    printf 'test:\n\t@%s\n' "$2" >Makefile
    commit_all policy
    set_state code implement "ACTIVE_TASK_FILE=$task" "BASE_COMMIT=$(git rev-parse HEAD)"
}
policy false 'exit 1'
cp "$state" "$DIRECTORY_SCRATCH/before"
gate implement 2>"$DIRECTORY_SCRATCH/disabled" >"$DIRECTORY_SCRATCH/ok"
cmp "$state" "$DIRECTORY_SCRATCH/before"
grep -q 'test_cmd: disabled' "$DIRECTORY_SCRATCH/disabled"
printf 'exit 7\n' >scripts/leak-gate.sh
commit_all leak
set_state code implement "ACTIVE_TASK_FILE=$task" "BASE_COMMIT=$(git rev-parse HEAD)"
reject 'exit status 7' implement
json_check leak implement
ARTIFACTS_APPROVED_ROOT= reject 'approval required' implement
rm scripts/leak-gate.sh
policy '"make test"' 'exit 1'
json_check test implement
reject 'exit status' implement
policy '"make test"' 'sleep 8'
ARTIFACTS_TIMEOUT=1 reject 'exit status 124' implement
policy '"make test"' 'touch side-effect'
reject 'side-effect' implement
rm side-effect
cp "$fixtures/code-standard/AGENTS.md" AGENTS.md
printf 'test:\n\t@echo checked\n' >Makefile
commit_all policy
set_state code implement "ACTIVE_TASK_FILE=$task" "BASE_COMMIT=$(git rev-parse HEAD)"
mkdir "$DIRECTORY_SCRATCH/path"
for tool in sh dirname awk iconv wc git grep mkdir timeout cp cmp; do
    ln -s "$(command -v "$tool")" "$DIRECTORY_SCRATCH/path/$tool"
done
PATH=$DIRECTORY_SCRATCH/path reject 'missing tool: make' implement
status=AWAITING_WORK_COMMIT set_state code implement "ACTIVE_TASK_FILE=$task" "BASE_COMMIT=$(git rev-parse HEAD)"
reject 'clean committed result required' implement
printf 'approved change\n' >>'source file'
reject 'clean committed result required' implement
commit_all approved
accept implement

# Verify both passes in a single episode, with an isolated resolver contract.
writing() {
    set_state "$1" write "ACTIVE_TASK_FILE=$task" "BASE_COMMIT=$2" "WRITE_BASE=$3" "WRITE_PASS=$4" "TARGET_FILE=${5:-source file}"
}
cp "$fixtures/docs-only/AGENTS.md" AGENTS.md
# A second declared modification lets us test the target bound to the receipt.
guide=$(python3 -I -B "$PROJECT_ROOT/tests/lib/bundle_fixture.py" "$HOME" "$root")
replace_task 's/Inspect:/Modify:/;s/| inspect |/| modify |/'
set_state documentation plan "ACTIVE_TASK_FILE=$task"
accept plan
commit_all documentation-plan
start=$(git rev-parse HEAD)
writing documentation "$start" "$start" 1
reject draft.md write --pass 1
mkdir -p "$prose"
printf 'draft\n' >"$prose/draft.md"
reject handoff.md write --pass 1
printf 'handoff\n' >"$prose/handoff.md"
touch -t 202001010000 "$prose/draft.md"
reject 'predates' write --pass 1
touch "$prose/draft.md"
touch other
reject 'pass 1' write --pass 1
rm other
accept write --pass 1
writing documentation "$start" "$start" 2
reject 'unchanged' write
receipt=logs/harness/demo/write-1.log
mv "$receipt" "$DIRECTORY_SCRATCH/receipt"
reject 'missing or stale pass 1' write
mv "$DIRECTORY_SCRATCH/receipt" "$receipt"
printf 'revised\n' >"$prose/draft.md"
reject 'stale pass 1' write
printf 'draft\n' >"$prose/draft.md"
printf '\n' >>"$task"
reject "$task: task changed since BASE_COMMIT" write
git restore -- "$task"
writing documentation "$start" "$start" 2 inspect
reject 'stale pass 1' write
writing documentation "$start" "$start" 2
reject 'unchanged' write
printf 'final\n' >'source file'
printf 'revised\n' >"$prose/handoff.md"
reject 'stale pass 1' write
printf 'handoff\n' >"$prose/handoff.md"
rm "$tools/bundle-resolve.sh"
reject 'missing bundle verifier' write
printf 'exit 6\n' >"$tools/bundle-resolve.sh"
reject 'exit status 6' write
printf '%s\n' 'set -eu' '[ "$1" = --root ] && [ "$2" = "$PWD" ] && [ "$3" = --verify ] && [ "$4" = guidance ]' >"$tools/bundle-resolve.sh"
accept write --pass 2
cp "$PROJECT_ROOT/scripts/bundle-resolve.sh" "$tools/"
accept write --pass 2
module=$guide/guidance/00-principles.md
cp "$module" "$DIRECTORY_SCRATCH/original"
printf 'changed\n' >>"$module"
reject 'exit status 1' write
grep -q 'installed payload digest mismatch' logs/harness/demo/write-guidance.log
cp "$DIRECTORY_SCRATCH/original" "$module"
accept write --pass 2
commit_all documentation
finish_route documentation "$start" records/02-docs.md
record=records/03-mixed.md
cp "$fixtures/full-stack/AGENTS.md" AGENTS.md
printf 'check.local:\n\t@echo mixed-checked\n' >Makefile
replace_task 's/make test/make check.local/'
set_state mixed plan "ACTIVE_TASK_FILE=$task"
accept plan
commit_all mixed-plan
start=$(git rev-parse HEAD)
set_state mixed implement "ACTIVE_TASK_FILE=$task" "BASE_COMMIT=$start"
printf 'mixed code\n' >>inspect
accept implement
grep -qx mixed-checked logs/harness/demo/implement-test.log
commit_all mixed
accept implement
mixed=$(git rev-parse HEAD)
writing mixed "$start" "$mixed" 1
touch "$prose/draft.md" "$prose/handoff.md"
accept write --pass 1
writing mixed "$start" "$mixed" 2
printf 'mixed document\n' >>'source file'
printf '* [x] %s\n' "$task" >"$todo"
accept write
commit_all written
final=$(git rev-parse HEAD)

set_state mixed record "ACTIVE_RECORD_FILE=$record" "RECORD_BASE=$final" RECORD_TYPE=outcome \
    "ACTIVE_TASK_FILE=$task" "BASE_COMMIT=$start" "WORK_COMMIT=$final"
reject 'missing or empty' record
outcome TBD
reject placeholder record
outcome "$start"
reject 'required commit citation' record
outcome "$final"
sed '/^## Decisions/d' "$record" >"$DIRECTORY_SCRATCH/edit"
mv "$DIRECTORY_SCRATCH/edit" "$record"
reject heading record
outcome "$final"
sed 's/verified 2026-12-26/undated/' "$record" >"$DIRECTORY_SCRATCH/edit"
mv "$DIRECTORY_SCRATCH/edit" "$record"
reject 'verified YYYY-MM-DD' record
outcome "$final"
sed 's/2026-12-26/2026-02-30/' "$record" >"$DIRECTORY_SCRATCH/edit"
mv "$DIRECTORY_SCRATCH/edit" "$record"
reject 'verified YYYY-MM-DD' record
outcome "$final"
sed 's/Test passed, //' "$record" >"$DIRECTORY_SCRATCH/edit"
mv "$DIRECTORY_SCRATCH/edit" "$record"
reject 'missing verification evidence' record
outcome "$(git rev-parse --short HEAD)"
accept record
touch other
reject 'outside active record' record
rm other
status=AWAITING_RECORD_COMMIT set_state mixed record "ACTIVE_RECORD_FILE=$record" "RECORD_BASE=$final" RECORD_TYPE=outcome \
    "ACTIVE_TASK_FILE=$task" "BASE_COMMIT=$start" "WORK_COMMIT=$final"
reject 'clean committed result required' record
commit_all recorded
accept record
recorded=$(git rev-parse HEAD)
set_state code record "ACTIVE_RECORD_FILE=$record" "RECORD_BASE=$recorded" RECORD_TYPE=incident
reject 'unchanged' record
printf '%s\n' '## What happened' '## Root cause' '## Fix (applied, verified)' 'verified 2026-12-26' \
    '## Lesson' '## Safeguards for any retry' '## Current state / next steps' '## Commits' >"$record"
reject 'No relevant commit' record
printf 'No relevant commit: external service interruption\n' >>"$record"
accept record
printf 'EVIDENCE_COMMIT=%s\n' "$final" >>"$state"
sed '$d' "$record" >"$DIRECTORY_SCRATCH/edit"
mv "$DIRECTORY_SCRATCH/edit" "$record"
printf '%s\n' "$final" >>"$record"
accept record
set_state code record "ACTIVE_RECORD_FILE=$record" "RECORD_BASE=$recorded" RECORD_TYPE=handoff
printf '%s\n' '## Current state (verified 2026-12-26)' '## Next tasks (in order)' '## Commits (this session)' "$recorded" >"$record"
reject 'Outstanding changes' record
printf '%s\n' '## Current state (verified 2026-12-26)' 'Outstanding changes: pending edits in original worktree' \
    '## Next tasks (in order)' '## Commits (this session)' "$recorded" >"$record"
accept record

# Recorder cases 08 and 09 share a plan and a human-owned work commit.
(
    root="$DIRECTORY_SCRATCH/recorder repo"
    mkdir -p "$root"
    cd "$root"
    export ARTIFACTS_APPROVED_ROOT="$PWD"
    git init -q
    git config user.name Fixture
    git config user.email fixture@example.invalid
    git config commit.gpgsign false
    mkdir -p prompts/tasks records logs/harness
    cp "$fixtures/code-standard/AGENTS.md" AGENTS.md
    cp "$fixtures/manual-commits/README.md" README.md
    printf 'logs/\n' >.gitignore
    printf 'test:\n\t@grep -qx retries=3 settings.ini\n' >Makefile
    task=prompts/tasks/01-retries.md
    record=records/01-retries.md
    printf '%s\n' '# Task: Set retry count' '## TASK-DESCRIPTION' '- Modify: `settings.ini`' \
        'Set retries to 3.' '- Modify: `TODO.md`' 'Check this item after verification.' \
        '## TASK-OUTPUT' 'Report results.' '## TASK-FILES' '| Operation | Path |' '|---|---|' \
        '| modify | `settings.ini` |' '| modify | `TODO.md` |' '## TASK-VERIFY' \
        '- Run: `make test`' '- Expected: exit status 0.' 'OUTPUT: Report results.' >"$task"
    printf '* [ ] %s\n' "$task" >"$todo"
    printf 'retries=2\n' >settings.ini
    set_state code plan "ACTIVE_TASK_FILE=$task"
    accept plan
    commit_all 'plan: set retry count'
    plan=$(git rev-parse HEAD)
    printf 'retries=3\n' >settings.ini
    set_state code implement "ACTIVE_TASK_FILE=$task" "BASE_COMMIT=$plan"
    accept implement
    printf '* [x] %s\n' "$task" >"$todo"
    accept implement
    status=AWAITING_WORK_COMMIT set_state code implement "ACTIVE_TASK_FILE=$task" "BASE_COMMIT=$plan"
    reject 'clean committed result required' implement

    # A premature record request must not consume the staged change or owner note.
    git add settings.ini
    printf 'Owner note\n' >notes.md
    cp notes.md "$DIRECTORY_SCRATCH/owner-note"
    snapshot() {
        git rev-parse HEAD
        git ls-files --stage
        git status --porcelain --untracked-files=all
        git diff --binary HEAD
    }
    snapshot >"$DIRECTORY_SCRATCH/pending"
    set_state code record RECORD_TYPE=outcome "ACTIVE_RECORD_FILE=$record" \
        "ACTIVE_TASK_FILE=$task" "BASE_COMMIT=$plan" "RECORD_BASE=$plan"
    reject 'missing WORK_COMMIT' record
    printf 'WORK_COMMIT=%s\n' "$plan" >>"$state"
    reject 'inconsistent outcome commits' record
    snapshot >"$DIRECTORY_SCRATCH/after-rejection"
    cmp "$DIRECTORY_SCRATCH/pending" "$DIRECTORY_SCRATCH/after-rejection"
    cmp notes.md "$DIRECTORY_SCRATCH/owner-note"
    [ ! -e "$record" ] || fail_test "$TEST_NAME" 'premature record created'

    # Simulate the owner moving their note aside and committing only verified work.
    mv notes.md "$DIRECTORY_SCRATCH/saved-note"
    git add "$todo"
    git commit -qm 'chore: set retry count to three'
    work=$(git rev-parse HEAD)
    status=AWAITING_WORK_COMMIT set_state code implement "ACTIVE_TASK_FILE=$task" "BASE_COMMIT=$plan"
    accept implement
    set_state code record RECORD_TYPE=outcome "ACTIVE_RECORD_FILE=$record" \
        "ACTIVE_TASK_FILE=$task" "BASE_COMMIT=$plan" "WORK_COMMIT=$work" "RECORD_BASE=$work"
    printf '%s\n' '# Record: Retry count' '## Outcome' 'Raised retries from 2 to 3 in settings.ini.' \
        '## Decisions' 'Owner approved three retries to tolerate brief interruptions.' \
        '## Verification' 'verified 2026-12-26' '## Commits' \
        "- \`$work\` chore: set retry count to three" >"$record"
    cp "$record" "$DIRECTORY_SCRATCH/incomplete"
    reject "$record: missing verification evidence" record
    cmp "$record" "$DIRECTORY_SCRATCH/incomplete"
    sed 's/^verified /make test passed (exit 0), verified /' "$DIRECTORY_SCRATCH/incomplete" >"$record"
    accept record
    [ "$(git rev-parse HEAD)" = "$work" ] && [ "$(git status --porcelain -uall)" = "?? $record" ] ||
        fail_test "$TEST_NAME" 'expected only the uncommitted outcome'
    cmp "$DIRECTORY_SCRATCH/saved-note" "$DIRECTORY_SCRATCH/owner-note"
)

cp "$fixtures/custom-paths/AGENTS.md" AGENTS.md
mkdir -p work/tasks work/state
task=work/tasks/01-demo.md
state=work/state/active-episode.env
write_task
replace_task 's/TODO.md/BACKLOG.md/g'
printf '* [ ] %s\n' "$task" >BACKLOG.md
set_state code plan "ACTIVE_TASK_FILE=$task"
accept plan
cd "$PROJECT_ROOT"
cleanup_scratch_dir
pass_test "$TEST_NAME"
