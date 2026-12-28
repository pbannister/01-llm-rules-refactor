#!/bin/sh
set -eu
. "$(dirname "$0")/lib/test_helpers.sh"

MODULES='prompts/prompts-common/00-rules-kernel.md
prompts/prompts-roles/00-rules-supervisor.md
prompts/prompts-roles/10-rules-planner.md
prompts/prompts-roles/20-rules-implementor.md
prompts/prompts-roles/30-rules-writer.md
prompts/prompts-roles/40-rules-recorder.md
prompts/prompts-roles/50-rules-project-reviewer.md'

# Expected paths and exact ordered eligibility, independent of the declarations.
OVERLAYS='prompts/prompts-capabilities/capabilities-artifacts/01-generated-documentation.md planner implementor writer
prompts/prompts-capabilities/capabilities-artifacts/02-version-information.md implementor
prompts/prompts-capabilities/capabilities-artifacts/03-generated-data-products.md implementor
prompts/prompts-capabilities/capabilities-artifacts/04-release-and-publishing.md planner implementor
prompts/prompts-capabilities/capabilities-artifacts/05-pinned-dependencies.md planner implementor
prompts/prompts-capabilities/capabilities-execution/06-execution-boundary.md planner implementor
prompts/prompts-capabilities/capabilities-execution/07-session-log.md supervisor recorder
prompts/prompts-capabilities/capabilities-execution/08-delegation-authority.md supervisor
prompts/prompts-capabilities/capabilities-execution/09-failure-attribution.md supervisor implementor recorder
prompts/prompts-flavors/01-semantic-sort-naming.md implementor
prompts/prompts-flavors/02-cpp-conventions.md implementor'

# Use one table for the real checks and both sides of each fixture boundary.
each_budget() {
    "$1" prompts/prompts-common/00-rules-kernel.md 2048
    "$1" prompts/prompts-roles/00-rules-supervisor.md 3072
    "$1" prompts/prompts-roles/10-rules-planner.md 10240
    "$1" prompts/prompts-roles/20-rules-implementor.md 14336
    "$1" prompts/prompts-roles/30-rules-writer.md 8192
    "$1" prompts/prompts-roles/40-rules-recorder.md 6144
    "$1" prompts/prompts-roles/50-rules-project-reviewer.md 6144
}

check_budget() {
    [ -f "$1" ] || return 0
    bytes=$(wc -c <"$1") || exit 1
    [ "$bytes" -le "$2" ] || fail_test "$TEST_NAME" "$1: exceeds $2 bytes ($bytes)"
    if [ "$1" = prompts/prompts-roles/00-rules-supervisor.md ]; then
        lines=$(awk 'END {print NR}' "$1") || exit 1
        [ "$lines" -lt 50 ] || fail_test "$TEST_NAME" "$1: must have fewer than 50 lines ($lines)"
    fi
}

list_files() {
    set -- prompts/prompts-common prompts/prompts-roles profiles prompts/prompts-capabilities prompts/prompts-flavors adapters scripts bin tools tests
    if [ -e .git ]; then
        git -c core.quotePath=false ls-files --cached --others --exclude-standard -- "$@"
    else
        for dir do
            [ -d "$dir" ] || continue
            find "$dir" -type f || return 1
        done
    fi
}

check_hygiene() {
    # Static guard for interactive shell constructs. File-fed loops are allowed.
    awk '
        function reject(reason) {
            print FILENAME ":" FNR ": " reason
            bad = 1
        }
        FNR == 1 { shell = FILENAME ~ /\.sh$/ || $0 ~ /^#!.*sh([[:space:]]|$)/ }
        /\/(home|Users)\/[[:alnum:]_.-]+/ { reject("literal home path") }
        !shell || /^[[:space:]]*#/ { next }
        /\/dev\/tty/ { reject("interactive terminal") }
        /\/dev\/stdin/ { reject("read from stdin") }
        /(^|[;&|()])[[:space:]]*((then|do|if|while|until)[[:space:]]+)?(IFS=[^[:space:]]*[[:space:]]+)?read([[:space:];]|$)/ && !/</ {
            if (/^[[:space:]]*(while|until)[[:space:]]/) pending = FNR
            else reject("read from stdin")
        }
        pending && /^[[:space:]]*done([[:space:]<;]|$)/ {
            if (!/</) reject("loop reads from stdin")
            pending = 0
        }
        /^[[:space:]]*cat([[:space:]]+-)?[[:space:]]*(;|>|$)/ { reject("read from stdin") }
        /^[[:space:]]*select[[:space:]]/ { reject("interactive selection") }
        END {
            if (pending) reject("loop reads from stdin")
            if (bad) exit 1
        }
    ' "$1" >&2
}

check_markers() {
    # Repeated references within a single home count once.
    awk '
        function mark(id) { if (!seen[id]++) print id "\t" FILENAME }
        # Only the exact syntax example is exempt, never a policy sentence.
        /<task_context>/ {
            if (FILENAME != "prompts/prompts-roles/10-rules-planner.md" ||
                $0 != "| Copied data | `<task_context>` | `</task_context>` |") mark("task-context")
        }
        /Change only declared paths and operations/ { mark("declared-scope") }
        /Redact secrets/ { mark("redaction") }
        /Ask only when unresolved ambiguity/ { mark("clarification") }
        /When blocked, ask only essential questions even under strict formats/ { mark("response-phases") }
        /Brief facts may accompany a question only to explain the decision needed/ { mark("question-context") }
        /Omit introductions, other commentary, status, work products and footers/ { mark("no-commentary") }
        /Corrections target the last assistant reply/ { mark("correction-scope") }
        /Omit praise, filler/ { mark("response-style") }
        /VERIFICATION:/ { mark("verification-line") }
        /^## Episode routing$/ { mark("episode-routing") }
        /^## Read-only handoff$/ { mark("episode-handoff") }
        /^## Gate boundaries$/ { mark("gate-boundaries") }
        /Report a task done only when worker and launcher evidence confirms/ { mark("completion-evidence") }
        /Acceptance requires an explicit human decision/ { mark("human-acceptance") }
        /Follow every required step\. Change or add steps only on explicit human instruction/ { mark("workflow-stability") }
        /^## Resolve filenames$/ { mark("filename-authority") }
        /^## Check terminology and feature numbers$/ { mark("terminology-and-numbering") }
        /For a duplicate number within one directory, name the conflicting paths and ask how to resolve the numbering collision/ { mark("feature-collision") }
        /If the intended reference is ambiguous, name the candidates and ask which feature governs as a separate decision/ { mark("feature-selection") }
        /^## Draft the task$/ { mark("task-schema") }
        /^## Review and ratification$/ { mark("plan-ratification") }
        /^## Isolate concurrent work$/ { mark("worktree-isolation") }
        /^## Test tiers$/ { mark("test-tiers") }
        /^## Live-system safeguards$/ { mark("live-safeguards") }
        /tell the operator to independently verify the resulting state after each small change before starting the next/ { mark("incremental-verification-advice") }
        /^## Unattended scripts$/ { mark("unattended-scripts") }
        /^## Work commits$/ { mark("work-commits") }
        /^## Pass 1: draft and handoff$/ { mark("writer-drafting") }
        /^## Pass 2: independent scoring$/ { mark("writer-scoring") }
        /^## Guidance review$/ { mark("writer-guidance") }
        /verified YYYY-MM-DD/ { mark("verification-date") }
        /Never edit the TODO/ { mark("todo-read-only") }
        {
            while (match($0, /<!--[ ]*rule:[ ]*[[:alnum:]_.-]+[ ]*-->/)) {
                id = substr($0, RSTART, RLENGTH)
                $0 = substr($0, RSTART + RLENGTH)
                sub(/^<!--[ ]*rule:[ ]*/, "", id)
                sub(/[ ]*-->$/, "", id)
                mark(id)
            }
        }
    ' "$1" >>"$DIRECTORY_SCRATCH/markers"
}

check_overlay() {
    awk -v roles="$2" '
        /<!--[[:space:]]*roles/ {
            count++
            if ($0 != "<!-- roles: " roles " -->") invalid=1
        }
        /(common|guidance)[.]in\// { print FILENAME ": stale import path"; bad=1 }
        END {
            if (count != 1 || invalid) {
                print FILENAME ": expected exactly one roles declaration: " roles
                bad=1
            }
            exit bad
        }
    ' "$1" >&2
}

# LC_ALL=C groups equal two-digit prefixes together in the shell glob.
check_feature_numbers() (
    for layer in "$@"; do
        previous=
        for file in "$layer"/[0-9][0-9]-*.md; do
            [ -f "$file" ] || continue
            name=${file##*/}
            [ "$name" != 00-features.md ] || continue
            number=${name%%-*}
            if [ "$number" = "$previous" ]; then
                fail_test "$TEST_NAME" "duplicate feature $number: $first and $file"
            fi
            previous=$number
            first=$file
        done
    done
)

validate_corpus() (
    CDPATH= cd -P "$1" || exit 1
    mode=${2:-partial}
    if [ "$PWD" = "$PROJECT_ROOT" ]; then mode=complete; fi
    check_feature_numbers prompts/prompts-features || exit 1
    if [ "$mode" = complete ]; then
        for module in $MODULES; do
            [ -s "$module" ] || fail_test "$TEST_NAME" "missing or empty module: $module"
        done
        while read -r path roles; do
            [ -s "$path" ] || fail_test "$TEST_NAME" "missing or empty module: $path"
            check_overlay "$path" "$roles" || exit 1
        done <"$DIRECTORY_SCRATCH/overlays"
    fi
    each_budget check_budget
    list_files >"$DIRECTORY_SCRATCH/files" || exit 1
    : >"$DIRECTORY_SCRATCH/markers"
    while IFS= read -r path; do
        case "$path" in
            '"'*) fail_test "$TEST_NAME" "unsupported file name: $path" ;;
        esac
        [ -f "$path" ] || continue
        check_hygiene "$path" || exit 1
        case "$path" in
            prompts/prompts-common/00-rules-kernel.md|prompts/prompts-roles/*.md|prompts/prompts-capabilities/*|prompts/prompts-flavors/*)
                check_markers "$path" || exit 1 ;;
        esac
    done <"$DIRECTORY_SCRATCH/files"
    awk -F '\t' -v mode="$mode" -v overlays="$OVERLAYS" '
        function register(file, ids,    count, names, i) {
            count = split(ids, names, " ")
            for (i = 1; i <= count; i++) required[names[i]] = file
        }
        BEGIN {
            register("prompts/prompts-common/00-rules-kernel.md", "task-context declared-scope redaction clarification response-phases question-context no-commentary correction-scope response-style verification-line")
            register("prompts/prompts-roles/00-rules-supervisor.md", "episode-routing episode-handoff gate-boundaries completion-evidence human-acceptance workflow-stability")
            register("prompts/prompts-roles/10-rules-planner.md", "filename-authority terminology-and-numbering feature-collision feature-selection task-schema plan-ratification")
            register("prompts/prompts-roles/20-rules-implementor.md", "worktree-isolation test-tiers live-safeguards incremental-verification-advice unattended-scripts work-commits")
            register("prompts/prompts-roles/30-rules-writer.md", "writer-drafting writer-scoring writer-guidance")
            register("prompts/prompts-roles/40-rules-recorder.md", "verification-date todo-read-only outcome-schema incident-schema handoff-schema record-commit")
            register("prompts/prompts-roles/50-rules-project-reviewer.md", "independent-project-review")
            n=split(overlays, rows, "\n")
            for (i=1; i<=n; i++) {
                split(rows[i], fields, " ")
                id=fields[1]
                sub(/^.*\/[0-9][0-9]-/, "", id)
                sub(/[.]md$/, "", id)
                register(fields[1], id)
            }
        }
        $1 in owner {
            print "duplicate marker " $1 ": " owner[$1] " and " $2
            bad = 1
        }
        { owner[$1] = $2 }
        END {
            if (mode == "complete") {
                for (id in required) {
                    if (owner[id] != required[id]) {
                        print required[id] ": missing marker " id
                        bad = 1
                    }
                }
            }
            exit bad
        }
    ' "$DIRECTORY_SCRATCH/markers" >&2
)

exercise_budget() {
    printf '%*s' "$2" '' >"$fixture/$1"
    validate_corpus "$fixture"
    printf x >>"$fixture/$1"
    expect_failure "$1: exceeds $2 bytes" validate_corpus "$fixture"
    rm "$fixture/$1"
}

[ "$#" -le 1 ] || fail_test "$TEST_NAME" 'usage: 01-role-budgets.sh [root]'
setup_scratch_dir
printf '%s\n' "$OVERLAYS" >"$DIRECTORY_SCRATCH/overlays"
validate_corpus "${1:-$PROJECT_ROOT}"

shared=$DIRECTORY_SCRATCH/shared/features
project=$DIRECTORY_SCRATCH/project/features
mkdir -p "$shared" "$project"
touch "$shared/03-storage.md" "$project/03-search.md" "$project/00-features.md" "$project/00-overview.md"
check_feature_numbers "$shared" "$project"
touch "$project/03-sync.md"
expect_failure "duplicate feature 03: $project/03-search.md and $project/03-sync.md" check_feature_numbers "$shared" "$project"

fixture=$DIRECTORY_SCRATCH/root
mkdir -p "$fixture/prompts/prompts-common" "$fixture/prompts/prompts-roles" "$fixture/prompts/prompts-flavors" "$fixture/scripts"
each_budget exercise_budget
supervisor=$fixture/prompts/prompts-roles/00-rules-supervisor.md
awk 'BEGIN {for (i=1; i<=49; i++) print i}' >"$supervisor"
validate_corpus "$fixture"
printf 50 >>"$supervisor"
expect_failure 'fewer than 50 lines' validate_corpus "$fixture"
printf '\n' >>"$supervisor"
expect_failure 'fewer than 50 lines' validate_corpus "$fixture"
rm "$supervisor"

printf '%s\n' '<!-- rule: scope -->' >"$fixture/prompts/prompts-common/00-rules-kernel.md"
validate_corpus "$fixture"
printf '%s\n' '<!-- rule: scope -->' >"$fixture/prompts/prompts-flavors/example.md"
expect_failure 'duplicate marker scope' validate_corpus "$fixture"
rm "$fixture/prompts/prompts-flavors/example.md"
for prefix in home Users; do
    printf '/%s/example/file\n' "$prefix" >"$fixture/prompts/prompts-roles/example.md"
    expect_failure 'literal home path' validate_corpus "$fixture"
done
rm "$fixture/prompts/prompts-roles/example.md"
script=$fixture/scripts/example.sh
printf '%s%s\n' re 'ad answer' >"$script"
expect_failure 'read from stdin' validate_corpus "$fixture"
printf 'while IFS= %s -r line; do\n    :\ndone\n' read >"$script"
expect_failure 'loop reads from stdin' validate_corpus "$fixture"
printf '%s\n' 'cat -' >"$script"
expect_failure 'read from stdin' validate_corpus "$fixture"
printf 'cat < /dev/%s\n' tty >"$script"
expect_failure 'interactive terminal' validate_corpus "$fixture"
printf '%s%s\n' re 'ad answer <input' >"$script"
validate_corpus "$fixture"
for module in $MODULES; do
    cp "$PROJECT_ROOT/$module" "$fixture/$module"
done
while read -r path roles; do
    mkdir -p "$fixture/${path%/*}"
    cp "$PROJECT_ROOT/$path" "$fixture/$path"
done <"$DIRECTORY_SCRATCH/overlays"
validate_corpus "$fixture" complete
exercise_marker() {
    marker=$1
    pattern=$2
    grep -Fv "$pattern" "$PROJECT_ROOT/$module" >"$fixture/$module"
    expect_failure "missing marker $marker" validate_corpus "$fixture" complete
    grep -F "$pattern" "$PROJECT_ROOT/$module" >"$fixture/prompts/prompts-flavors/copy.md"
    expect_failure "missing marker $marker" validate_corpus "$fixture" complete
    cp "$PROJECT_ROOT/$module" "$fixture/$module"
    expect_failure "duplicate marker $marker" validate_corpus "$fixture" complete
    rm "$fixture/prompts/prompts-flavors/copy.md"
}
for module in $MODULES; do
    rm "$fixture/$module"
    expect_failure "missing or empty module: $module" validate_corpus "$fixture" complete
    case "$module" in
        prompts/prompts-common/*)
            exercise_marker task-context '<task_context>'
            exercise_marker response-phases 'When blocked, ask only essential questions'
            exercise_marker question-context 'Brief facts may accompany a question'
            exercise_marker no-commentary 'Omit introductions, other commentary'
            # Restore the strict embedded-context rule from the Task 16 rerun.
            sed '/^When blocked,/,/^Omit introductions,/c\
For blocking clarification, output only essential questions, even under strict formats.\
Embed needed context in the questions.\
Omit introductions, separate explanations, settled findings, status and footers.' \
                "$PROJECT_ROOT/$module" >"$fixture/$module"
            expect_failure 'missing marker question-context' validate_corpus "$fixture" complete
            exercise_marker correction-scope 'Corrections target the last assistant reply' ;;
        */00-rules-supervisor.md)
            exercise_marker episode-routing '## Episode routing'
            exercise_marker completion-evidence 'Report a task done only when worker and launcher evidence confirms'
            exercise_marker human-acceptance 'Acceptance requires an explicit human decision'
            exercise_marker workflow-stability 'Follow every required step' ;;
        */10-rules-planner.md)
            exercise_marker terminology-and-numbering '## Check terminology and feature numbers'
            exercise_marker feature-collision 'ask how to resolve the numbering collision'
            exercise_marker feature-selection 'ask which feature governs as a separate decision'
            # The original case 13 instruction left both decisions implicit.
            sed '/^For a duplicate number within one directory,/,/^Leave settled choices intact/c\
For collisions or ambiguous references, name the conflicting paths and ask for resolution without inventing, renaming or renumbering features.' \
                "$PROJECT_ROOT/$module" >"$fixture/$module"
            expect_failure 'missing marker feature-collision' validate_corpus "$fixture" complete
            expect_failure 'missing marker feature-selection' validate_corpus "$fixture" complete
            exercise_marker task-schema '## Draft the task' ;;
        */20-rules-implementor.md)
            exercise_marker worktree-isolation '## Isolate concurrent work'
            exercise_marker test-tiers '## Test tiers'
            exercise_marker live-safeguards '## Live-system safeguards'
            exercise_marker incremental-verification-advice 'tell the operator to independently verify'
            exercise_marker unattended-scripts '## Unattended scripts'
            exercise_marker work-commits '## Work commits' ;;
        */30-rules-writer.md)
            exercise_marker writer-drafting '## Pass 1: draft and handoff'
            exercise_marker writer-scoring '## Pass 2: independent scoring'
            exercise_marker writer-guidance '## Guidance review' ;;
        */40-rules-recorder.md) exercise_marker record-commit 'rule: record-commit' ;;
        */50-rules-project-reviewer.md) exercise_marker independent-project-review 'rule: independent-project-review' ;;
    esac
done
module=prompts/prompts-capabilities/capabilities-execution/06-execution-boundary.md
rm "$fixture/$module"
expect_failure "missing or empty module: $module" validate_corpus "$fixture" complete
exercise_marker execution-boundary 'rule: execution-boundary'
module=prompts/prompts-flavors/02-cpp-conventions.md
exercise_marker cpp-conventions 'rule: cpp-conventions'
for declaration in '' '<!-- roles:implementor -->' '<!-- roles: implementor implementor -->' \
    '<!-- roles: unknown -->' '<!-- roles: writer -->'; do
    sed '/<!-- roles:/d' "$PROJECT_ROOT/$module" >"$fixture/$module"
    printf '%s\n' "$declaration" >>"$fixture/$module"
    expect_failure "$module: expected exactly one roles declaration" validate_corpus "$fixture" complete
done
cp "$PROJECT_ROOT/$module" "$fixture/$module"
printf '%s\n' '<!-- roles: implementor -->' >>"$fixture/$module"
expect_failure "$module: expected exactly one roles declaration" validate_corpus "$fixture" complete
cp "$PROJECT_ROOT/$module" "$fixture/$module"
printf '%s\n' 'common.in/prompts/03-conventions.md' >>"$fixture/$module"
expect_failure "$module: stale import path" validate_corpus "$fixture" complete
cp "$PROJECT_ROOT/$module" "$fixture/$module"
printf '%s\n' '## Work commits' >>"$fixture/$module"
expect_failure 'duplicate marker work-commits' validate_corpus "$fixture" complete
cp "$PROJECT_ROOT/$module" "$fixture/$module"
planner=$fixture/prompts/prompts-roles/10-rules-planner.md
grep -Fq '`<task_context>` | `</task_context>`' "$planner" || fail_test "$TEST_NAME" 'missing Planner delimiter example'
grep -F '<task_context>' "$fixture/prompts/prompts-common/00-rules-kernel.md" >>"$planner"
expect_failure 'duplicate marker task-context' validate_corpus "$fixture" complete
cleanup_scratch_dir
pass_test "$TEST_NAME"
