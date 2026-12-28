#!/bin/sh
# Usage: artifacts-check.sh plan|implement|write|record [--root DIR] [--pass 1|2] [--json]
# The caller approves project commands by setting ARTIFACTS_APPROVED_ROOT to
# the physical project root. ARTIFACTS_TIMEOUT is 1..3600 seconds per command.
# Pass 1 saves verification evidence in the episode log directory. Only the
# launcher changes active-episode.env or makes transitions.
set -eu
set -f
export LC_ALL=C GIT_TERMINAL_PROMPT=0 GIT_OPTIONAL_LOCKS=0
exec </dev/null
umask 077
DIRECTORY_SCRIPT=$(CDPATH= cd -P "$(dirname "$0")" && pwd)
json=0
include_test=0
test_result=NOT_APPLICABLE
for arg do
    shift
    case "$arg" in
        --json) json=$((json+1)) ;;
        --with-test-result) include_test=$((include_test+1)) ;;
        *) set -- "$@" "$arg" ;;
    esac
done
phase=${1:-usage}
# Internal read-only permission query. It never issues a gate result or receipt.
scope_only=no
if [ "$phase" = writing-scope ]; then
    [ "$json" = 0 ] && [ "$#" = 3 ] && [ "$2" = --root ] || exit 1
    scope_only=yes
    phase=write
fi
if [ "$phase" = implement ]; then test_result=PENDING; fi
if [ "$json" -gt 0 ]; then exec 3>&1; fi

report() {
    # Keep diagnostics visible from command substitutions such as resolve().
    python3 -I -B -S -X utf8 - "$phase" "$include_test" "$test_result" "$@" >&3 <<'PY'
import json, sys
phase,evidence,test,status,code,path,reason=sys.argv[1:]
data=dict(phase=phase if phase in ('plan','implement','write','record') else None,
          status=status,code=code,path=path or None,reason=reason or None)
if evidence=='1': data['test_result']=test
print(json.dumps(data))
PY
}

fail() {
    if [ "$json" -gt 0 ]; then
        case "$1" in
            usage|root|manifest|state|git|timeout|test|leak|guidance|WRITE_BASE|WORK_COMMIT)
                report fail "$1" '' "$2" ;;
            *) report fail artifact "$1" "$2" ;;
        esac
    else
        printf 'FAIL: %s: %s: %s\n' "$phase" "$1" "$2" >&2
    fi
    exit 1
}

[ "$json" -le 1 ] || fail usage 'duplicate --json'
[ "$include_test" -le "$json" ] || fail usage 'expected --json with --with-test-result'
case "$phase" in plan|implement|write|record) shift ;; *) fail usage 'expected plan, implement, write or record' ;; esac
root=
pass=
while [ "$#" -gt 0 ]; do
    [ "$#" -ge 2 ] && [ -n "$2" ] || fail usage 'missing option value'
    case "$1" in
        --root) [ -z "$root" ] || fail usage 'duplicate --root'; root=$2 ;;
        --pass)
            [ "$phase" = write ] && [ -z "$pass" ] || fail usage 'unexpected --pass'
            case "$2" in 1|2) pass=$2 ;; *) fail usage 'expected --pass 1 or 2' ;; esac ;;
        *) fail usage 'unknown option' ;;
    esac
    shift 2
done
case "$root" in -*) root=./$root ;; esac
CDPATH= cd -P "${root:-.}" || fail root 'cannot open consumer root'
set -- "$phase"
if [ "$phase" = write ]; then set -- write --pass "${pass:-2}"; fi
config=$(sh "$DIRECTORY_SCRIPT/manifest-parse.sh" 2>&1) || fail manifest "$config"
episode=$(sh "$DIRECTORY_SCRIPT/episode-read.sh" "$@" 2>&1) || fail state "$episode"
IFS='
'
task= record= evidence= target= base= work= write_base= record_base= split= reviewed=
for field in $config $episode; do
    value=${field#*=}
    case "$field" in
        TASK_DIR=*) tasks=$value ;;
        RECORD_DIR=*) records=$value ;;
        STATE_DIR=*) state=$value ;;
        TODO_FILE=*) todo=$value ;;
        TEST_CMD=*) test_cmd=$value ;;
        STATUS=*) status=$value ;;
        EPISODE_ID=*) id=$value ;;
        EPISODE_TYPE=*) route=$value ;;
        ACTIVE_TASK_FILE=*) task=$value ;;
        ACTIVE_RECORD_FILE=*) record=$value ;;
        RECORD_TYPE=*) kind=$value ;;
        BASE_COMMIT=*) base=$value ;;
        WORK_COMMIT=*) work=$value ;;
        RECORD_BASE=*) record_base=$value ;;
        EVIDENCE_COMMIT=*) evidence=$value ;;
        WRITE_BASE=*) write_base=$value ;;
        TARGET_FILE=*) target=$value ;;
        WRITE_PASS=*) pass=$value ;;
        WRITE_MODE=*) split=$value ;;
        REVIEW_DIGEST=*) reviewed=yes ;;
    esac
done
case "$status" in
    ACTIVE|VERIFIED|AWAITING_WORK_COMMIT|AWAITING_RECORD_COMMIT) ;;
    AWAITING_BASELINE) [ "$include_test" = 1 ] || fail state "episode is $status" ;;
    *) fail state "episode is $status" ;;
esac
logdir=./$state/$id
[ ! -L "$logdir" ] || fail "$logdir" 'symlink episode directory'

nonempty() {
    [ -f "./$1" ] && [ ! -L "./$1" ] && grep -q '[^[:space:]]' "./$1" ||
        fail "$1" 'missing or empty artifact'
}

# Emit one operation per path. Treat a rename as a deletion and an addition,
# matching Git with rename detection disabled, regardless of content similarity.
parse_task() {
    nonempty "$todo"
    nonempty "$task"
    operations=$(awk -v tasks="$tasks" -v records="$records" -v state="$state" -v todo="$todo" '
        function reject(msg) { print msg; bad=1; exit 1 }
        function inside(p, d) { return p == d || index(p, d "/") == 1 }
        function declare(op, p, action) {
            if (p in declared) reject("duplicate operation: " p)
            if (p == "" || p ~ /(^|\/)\.\.?($|\/)|^\/|\/\/|\/$|[[:cntrl:]\\]|^ | $|^"/)
                reject("invalid path: " p)
            if (p ~ /(^|\/)([.]git|skills[.]in|node_modules|[.]?venv|__pycache__)($|\/)/ ||
                inside(p,state) || (p ~ /(^|\/)(logs|(tests|bundles|site|dataflow)[.]out)(\/|$)/ &&
                p !~ /^(logs|(tests|bundles|site|dataflow)[.]out)\/[.]gitkeep$/))
                reject("protected path: " p)
            if (op != "inspect" && (inside(p,tasks) || inside(p,records) || p ~ /[.]lock$/ || (p == todo && op != "modify")))
                reject("forbidden write: " p)
            declared[p]=op
            actions[p]=action
        }
        BEGIN {
            rank["## TASK-DESCRIPTION"]=1; rank["## TASK-OUTPUT"]=2
            rank["## TASK-FILES"]=3; rank["## TASK-VERIFY"]=4
        }
        /^[[:space:]]*$/ { next }
        { last=$0 }
        /^## / {
            section=rank[$0]
            if (section && section != ++step) reject("missing, duplicate or out-of-order task section: " $0)
            next
        }
        section==1 && tolower($0) ~ /^- (create|modify|delete|rename|inspect|host):/ {
            op=tolower(substr($0,3,index($0,":")-3))
            n=split($0,f,"`")
            if (op=="rename") {
                if (n!=5 || f[1] !~ /: +$/ || f[3] !~ /^ +→ +$/ || f[5] !~ /^ *$/) reject("invalid rename")
                declare(op,f[2],"delete"); declare(op,f[4],"create")
            } else {
                if (n!=3 || f[1] !~ /: +$/ || f[3] !~ /^ *$/) reject("invalid operation line")
                declare(op,f[2],op)
            }
            next
        }
        section==3 {
            if (tolower($0) ~ /^\| *operation *\| *path *\| *$/ || $0 ~ /^\| *:?-+:? *\| *:?-+:? *\| *$/) next
            if ($0 !~ /^\| *[a-zA-Z]+ *\| *`[^`]+` *\| *$/) reject("malformed TASK-FILES row")
            split($0,f,"`"); op=tolower(f[1]); gsub(/[ |]/,"",op)
            if (f[2] in rows || declared[f[2]]!=op) reject("TASK-FILES mismatch: " f[2])
            rows[f[2]]=op; count++
        }
        section==4 && /^- Run: +[^ ]/ { run=1 }
        section==4 && /^- Expected: +[^ ]/ {
            if (tolower($0) ~ /(^|[^a-z])((looks?|seems?|appears?) (correct|good|fine|right)|works?|no problems?|obviously)([^a-z]|$)/)
                reject("Expected must be observable")
            expected=1
        }
        END {
            if (bad) exit 1
            if (step!=4 || !count || !run || !expected || last !~ /^OUTPUT: +[^ ]/)
                reject("incomplete task sections, operations, verification or closing OUTPUT")
            for (p in declared) if (!(p in rows)) reject("missing TASK-FILES row: " p)
            for (p in actions) print actions[p] "\t" p
        }
    ' "./$task") || fail "$task" "${operations:-cannot parse task}"
}

resolve() {
    # Readers constrain IDs to hexadecimal; require an unambiguous commit object.
    oid=$(git rev-parse --disambiguate="$1" 2>/dev/null) || fail git 'cannot resolve commit'
    [ -n "$oid" ] && [ "$(git cat-file -t "$oid" 2>/dev/null)" = commit ] &&
        git merge-base --is-ancestor "$oid" HEAD 2>/dev/null || fail git "invalid or unrelated commit: $1"
    printf '%s\n' "$oid"
}

git_changes() {
    # Include both staged and unstaged edits even if one cancels the other.
    git -c core.quotePath=false diff --no-renames --name-status "$baseline" HEAD -- || return 1
    git -c core.quotePath=false diff --no-renames --name-status --cached "$baseline" -- || return 1
    git -c core.quotePath=false diff --no-renames --name-status "$baseline" -- || return 1
    new=$(git -c core.quotePath=false ls-files --others --exclude-standard) || return 1
    for path in $new; do
        case "$path" in
            "$state/active-episode.env"|"$state/$id/prose/draft.md"|"$state/$id/prose/handoff.md"|\
            "$state/$id/write-1.log"|"$state/$id/implement-test.log"|"$state/$id/implement-leak.log"|\
            "$state/$id/write-guidance.log"|"$state/$id/write-leak.log") continue ;;
        esac
        printf 'A\t%s\n' "$path"
    done
}

tab=$(printf '\t')
operation() {
    for entry in $operations; do
        if [ "${entry#*"$tab"}" = "$1" ]; then printf '%s' "${entry%%"$tab"*}"; return; fi
    done
    printf 'undeclared'
}

check_todo_diff() {
    # Inspect each snapshot independently so an unstaged correction cannot
    # conceal an unrelated line in the index or a commit.
    patch=$(git --literal-pathspecs diff --no-color --no-ext-diff --no-textconv -U0 "$@" -- "$todo") ||
        fail "$todo" 'cannot compare TODO'
    [ -n "$patch" ] || return 0
    printf '%s\n' "$patch" | awk -v task="$task" '
        /^@@ / { hunk++; next }
        /^old mode|^new mode/ { bad=1 }
        hunk && /^-/ { minus++; before=substr($0,2); next }
        hunk && /^\+/ { plus++; after=substr($0,2); next }
        END {
            if (bad || hunk!=1 || minus!=1 || plus!=1 || !index(before,task) ||
                !sub(/\[ \]/,"[x]",before) || before!=after) exit 1
        }
    ' || fail "$todo" 'expected only active task completion'
}

check_scope() {
    changes=$(git_changes) || fail git 'cannot enumerate changes'
    todo_changed=false
    for change in $changes; do
        path=${change#*"$tab"}
        action=${change%%"$tab"*}
        case "$path" in '"'*) fail "$path" 'unsupported filename' ;; esac
        case "$phase" in
            record) [ "$path" = "$record" ] || fail "$path" 'outside active record'; continue ;;
            write)
                [ "$pass" = 2 ] || fail "$path" 'project edit in pass 1'
                [ "$path" = "$target" ] || [ "$path" = "$todo" ] || fail "$path" 'outside writing scope' ;;
        esac
        if [ "$path" = "$todo" ]; then
            [ "$phase:$route" != implement:mixed ] || fail "$todo" 'mixed completion belongs to Writer'
            todo_changed=true
        fi
        op=$(operation "$path")
        case "$op:$action" in
            create:A|modify:M|delete:D) ;;
            *) fail "$path" "outside declared scope ($op, $action)" ;;
        esac
    done
    if [ "$todo_changed" = true ]; then
        check_todo_diff "$baseline" HEAD
        check_todo_diff --cached "$baseline"
        check_todo_diff "$baseline"
    fi
}

run_check() {
    label=$1
    shift
    [ "${ARTIFACTS_APPROVED_ROOT:-}" = "$PWD" ] || fail "$label" 'project command approval required'
    limit=${ARTIFACTS_TIMEOUT-300}
    case "$limit" in ''|*[!0-9]*|0*) fail timeout 'expected 1..3600 seconds' ;; esac
    [ "$limit" -le 3600 ] || fail timeout 'expected 1..3600 seconds'
    command -v timeout >/dev/null 2>&1 || fail timeout 'missing timeout tool'
    command -v "$1" >/dev/null 2>&1 || fail "$label" "missing tool: $1"
    mkdir -p "$logdir" || fail "$logdir" 'cannot create log directory'
    logfile=$logdir/$phase-$label.log
    [ ! -L "$logfile" ] || fail "$logfile" 'symlink log'
    if [ "$label" = test ]; then test_result=FAILED; fi
    timeout -k 2 "$limit" "$@" >"$logfile" 2>&1 3>&- || fail "$label" "exit status $?; see $logfile"
    if [ "$label" = test ]; then test_result=PASSED; fi
    [ "$(git rev-parse --verify HEAD)" = "$head" ] || fail git 'HEAD changed during verification'
}

verify_commands() {
    if [ "$phase" = implement ]; then
        if [ "$test_cmd" = false ]; then
            test_result=DISABLED
            echo 'test_cmd: disabled' >&2
        else
            run_check test make "${test_cmd#make }"
            check_scope
        fi
    else
        resolver=$DIRECTORY_SCRIPT/bundle-resolve.sh
        [ -f "$resolver" ] || fail guidance 'missing bundle verifier'
        run_check guidance sh "$resolver" --root "$PWD" --verify guidance
    fi
    if [ -e scripts/leak-gate.sh ] || [ -L scripts/leak-gate.sh ]; then
        [ -f scripts/leak-gate.sh ] && [ ! -L scripts/leak-gate.sh ] && [ ! -L scripts ] ||
            fail leak 'invalid leak checker'
        run_check leak sh scripts/leak-gate.sh
    fi
    current=$(sh "$DIRECTORY_SCRIPT/episode-read.sh" "$phase" ${pass:+--pass} ${pass:+"$pass"} 2>&1) || fail state "$current"
    [ "$current" = "$episode" ] || fail state 'episode changed during verification'
    check_scope
}

require_change() {
    nonempty "$1"
    if git cat-file -e "$baseline:$1" 2>/dev/null; then
        git --literal-pathspecs diff --quiet "$baseline" -- "$1" && fail "$1" 'unchanged since baseline'
        [ "$?" -eq 1 ] || fail "$1" 'cannot compare to baseline'
    else
        git check-ignore -q -- "./$1" && fail "$1" 'ignored artifact'
        [ "$?" -eq 1 ] || fail "$1" 'cannot check ignore rules'
    fi
}

check_writing() {
    baseline=$(resolve "$write_base")
    git merge-base --is-ancestor "$base" "$baseline" || fail WRITE_BASE 'outside episode history'
    if [ "$route" = mixed ]; then
        [ "$base" != "$baseline" ] || fail WRITE_BASE 'missing implementation commit'
        git --literal-pathspecs diff --quiet "$base" "$baseline" -- "$target" "$todo" "$task" ||
            fail WRITE_BASE 'implementation changed writing target, TODO or task'
    fi
    case "$(operation "$target")" in create|modify) ;; *) fail "$target" 'undeclared writing target' ;; esac
    check_scope
    prose=$state/$id/prose
    [ ! -L "./$prose" ] || fail "$prose" 'symlink prose directory'
    for artifact in draft.md handoff.md; do
        nonempty "$prose/$artifact"
        if [ "$pass" = 1 ]; then
            stale=$(find "./$state/active-episode.env" -newer "./$prose/$artifact" -print) || fail "$artifact" 'cannot check freshness'
            [ -z "$stale" ] || fail "$artifact" 'predates active writing pass'
        fi
    done
    if [ "$split" = split ]; then
        python3 -IBS "$DIRECTORY_SCRIPT/review_evidence.py" --handoff "./$prose/handoff.md" "$baseline" 2>/dev/null ||
            fail "$prose/handoff.md" 'start with the exact WRITE_BASE= line once, followed by handoff content'
    fi
    proof=$logdir/write-1.log
    [ ! -L "$proof" ] || fail "$proof" 'symlink verification log'
    hashes=$(git hash-object -- "./$prose/draft.md" "./$prose/handoff.md" "./$task") || fail "$prose" 'cannot identify inputs'
    receipt="$id:$route:$baseline:$target
$hashes"
    if [ "$pass" = 1 ]; then
        printf '%s\n' "$receipt" >"$proof" || fail "$proof" 'cannot log pass 1'
    else
        [ -f "$proof" ] && [ "$(cat "$proof")" = "$receipt" ] || fail "$prose" 'missing or stale pass 1 verification'
        require_change "$target"
        verify_commands
        require_change "$target"
    fi
}

check_record() {
    baseline=$(resolve "$record_base")
    required=$baseline
    case "$kind" in
        outcome)
            nonempty "$task"
            start=$(resolve "$base")
            [ "$start" != "$baseline" ] && git merge-base --is-ancestor "$start" "$baseline" ||
                fail WORK_COMMIT 'expected a descendant of BASE_COMMIT' ;;
        incident)
            required=
            if [ -n "$evidence" ]; then required=$(resolve "$evidence"); fi ;;
    esac
    check_scope
    require_change "$record"
    citations=$(awk -v kind="$kind" -v required="$required" '
        function reject(reason) { print reason; bad=1; exit 1 }
        function date_ok(s,    d, year, month, day, days) {
            if (!match(s,/verified [0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]([^0-9]|$)/)) return 0
            if (RSTART>1 && substr(s,RSTART-1,1) ~ /[[:alnum:]_]/) return 0
            split(substr(s,RSTART+9,10),d,"-")
            year=d[1]+0; month=d[2]+0; day=d[3]+0
            split("31 28 31 30 31 30 31 31 30 31 30 31",days," ")
            if (year%4==0 && (year%100!=0 || year%400==0)) days[2]++
            return year>0 && month>=1 && month<=12 && day>=1 && day<=days[month]
        }
        BEGIN {
            if (kind=="outcome") headings="Outcome|Decisions|Verification|Commits"
            if (kind=="incident") headings="What happened|Root cause|Fix (applied, verified)|Lesson|Safeguards for any retry|Current state / next steps|Commits"
            if (kind=="handoff") headings="Current state|Next tasks (in order)|Commits (this session)"
            n=split(headings,h,"[|]")
        }
        /^## / {
            title=substr($0,4)
            if (kind=="handoff" && title ~ /^Current state \(verified ....-..-..\)$/ && date_ok(title)) {
                title="Current state"; dated=1
            }
            if (title!=h[++section]) reject("unexpected heading: " title)
            next
        }
        /^[[:space:]]*$/ { next }
        {
            if ((kind=="outcome" && section==3) || (kind=="incident" && section==3)) {
                if (date_ok($0)) dated=1
                detail=$0
                gsub(/verified [0-9-]+/,"",detail)
                if (detail ~ /[[:alnum:]]/) evidence=1
            }
            if (kind=="handoff" && section==1 && tolower($0) ~ /outstanding changes: *[^ ]/) outstanding=1
        }
        section==n {
            if (kind=="incident" && required=="" && /^No relevant commit: +[^ ]/) { explained=1; next }
            line=$0
            sub(/^ *([-*] +)?`?/,"",line)
            sub(/[`[:space:]].*$/,"",line)
            if (line !~ /^[[:xdigit:]]+$/ || length(line)<7 || length(line)>40 || line ~ /^0+$/)
                reject("placeholder or invalid commit citation")
            ids[++count]=line
        }
        END {
            if (bad) exit 1
            if (section!=n) reject("missing heading: " h[section+1])
            if (!dated) reject("missing valid verified YYYY-MM-DD stamp")
            if (kind=="outcome" && !evidence) reject("missing verification evidence")
            if (kind=="handoff" && !outstanding) reject("missing Outstanding changes: description")
            if (required=="" && (!explained || count)) reject("expected No relevant commit: explanation")
            if (required!="" && !count) reject("missing commit citation")
            for (i=1;i<=count;i++) print ids[i]
        }
    ' "./$record") || fail "$record" "${citations:-cannot read record}"
    for citation in $citations; do
        cited=$(resolve "$citation")
        if [ "$cited" = "$required" ]; then required=; fi
    done
    [ -z "$required" ] || fail "$record" 'missing required commit citation'
}

if [ "$phase" != plan ]; then
    top=$(git rev-parse --show-toplevel 2>/dev/null) || fail git 'expected a worktree'
    [ "$top" = "$PWD" ] || fail git 'root must be the worktree root'
    head=$(git rev-parse --verify HEAD 2>/dev/null) || fail git 'unborn branch; commit the baseline first'
fi
if [ "$phase" != record ]; then parse_task; fi
if [ "$phase" = implement ] || [ "$phase" = write ]; then
    base=$(resolve "$base")
    git --literal-pathspecs diff --quiet "$base" -- "$task" || fail "$task" 'task changed since BASE_COMMIT'
    git cat-file -e "$base:$task" 2>/dev/null || fail "$task" 'task missing at BASE_COMMIT'
fi
if [ "$scope_only" = yes ]; then
    case "$(operation "$target")" in create|modify) ;; *) fail "$target" 'undeclared writing target' ;; esac
    printf '%s\n' "$target"
    if [ "$(operation "$todo")" = modify ]; then printf '%s\n' "$todo"; fi
    exit 0
fi
if [ -n "$reviewed" ] || { [ "$split" = split ] && [ "$pass" = 2 ]; }; then
    python3 -IBS "$DIRECTORY_SCRIPT/review_evidence.py" "$state" "$episode" 2>/dev/null ||
        fail review 'missing or stale independent review'
fi
case "$phase" in
    plan) ;;
    implement)
        baseline=$base
        check_scope
        verify_commands ;;
    write) check_writing ;;
    record) check_record ;;
esac
case "$status" in
    AWAITING_WORK_COMMIT|AWAITING_RECORD_COMMIT)
        pending=$(git status --porcelain --untracked-files=all) || fail git 'cannot check pending changes'
        [ "$head" != "$baseline" ] && [ -z "$pending" ] || fail state "$status: clean committed result required" ;;
esac
if [ "$json" -gt 0 ]; then report ok ok '' ''; else printf 'OK: %s\n' "$phase"; fi
