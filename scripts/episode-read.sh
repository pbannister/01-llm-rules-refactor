#!/bin/sh
# Usage: sh scripts/episode-read.sh PHASE [--root DIR] [--pass 1|2]
# PHASE: plan, implement, write (default pass 2), or record.
# status [--root DIR] discovers phase and pass and appends current TEST_POLICY,
# or returns STATUS=NONE alone for absent state.
# Reads the consumer manifest, then STATE_DIR/active-episode.env. Emits only
# validated literal KEY=value state lines in input order. Split at the first
# equals sign; never source this data. Diagnostics go to stderr.
# The phase gate checks artifact contents and resolves Git object IDs.
set -eu
set -f
export LC_ALL=C

fail() {
    printf 'episode-read: %s\n' "$1" >&2
    exit 1
}

DIRECTORY_SCRIPT=$(CDPATH= cd -P "$(dirname "$0")" && pwd)
phase=${1:-}
case "$phase" in plan|implement|write|record|status) shift ;; *) fail 'expected plan, implement, write or record' ;; esac
root=
candidate=
pass=
while [ "$#" -gt 0 ]; do
    [ "$#" -ge 2 ] && [ -n "$2" ] || fail 'missing option value'
    case "$1" in
        --root) [ -z "$root" ] || fail 'duplicate --root'; root=$2 ;;
        --candidate)
            [ "$phase" = status ] && [ -z "$candidate" ] || fail 'unexpected candidate'
            case "$2" in
                *[!a-zA-Z0-9_.-]*) fail 'invalid candidate' ;;
                .episode-?*) candidate=$2 ;;
                *) fail 'invalid candidate' ;;
            esac ;;
        --pass)
            [ "$phase" = write ] && [ -z "$pass" ] || fail 'unexpected --pass'
            case "$2" in 1|2) pass=$2 ;; *) fail 'expected --pass 1 or 2' ;; esac
            ;;
        *) fail 'unknown option' ;;
    esac
    shift 2
done
case "$root" in -*) root=./$root ;; esac
CDPATH= cd -P "${root:-.}" || fail 'cannot open consumer root'
config=$(sh "$DIRECTORY_SCRIPT/manifest-parse.sh") || exit 1
IFS='
'
for field in $config; do
    case "$field" in
        PROFILE=*) profile=${field#*=} ;;
        TASK_DIR=*) tasks=${field#*=} ;;
        RECORD_DIR=*) records=${field#*=} ;;
        STATE_DIR=*) state=${field#*=} ;;
        TODO_FILE=*) todo=${field#*=} ;;
        TEST_CMD=false) policy=DISABLED ;;
        TEST_CMD=*) policy=ENABLED ;;
    esac
done
file=./$state/${candidate:-active-episode.env}
if [ "$phase" = status ]; then
    # Shell existence tests conflate inaccessible paths and absent entries.
    present=$(python3 -I -B -S -X utf8 - "$file" "$candidate" <<'PY'
from pathlib import Path
import os, stat, sys

path = Path('.')
try:
    for part in Path(sys.argv[1]).parts[:-1]:
        path /= part
        if not stat.S_ISDIR(path.lstat().st_mode) or not os.access(path, os.X_OK | os.R_OK):
            raise PermissionError
    info = Path(sys.argv[1]).lstat()
    if sys.argv[2] and (info.st_uid != os.geteuid() or stat.S_IMODE(info.st_mode) != 0o600):
        raise PermissionError
    if not stat.S_ISREG(info.st_mode) or info.st_nlink != 1 or not info.st_size:
        raise PermissionError
except FileNotFoundError:
    print('no')
except OSError:
    sys.exit(1)
else:
    print('yes')
PY
    ) || fail 'unsafe or inaccessible episode state'
    if [ "$present" = no ]; then
        [ -z "$candidate" ] || fail 'missing candidate'
        printf 'STATUS=NONE\n'
        exit 0
    fi
    [ "$present" = yes ] || fail 'cannot inspect episode state'
fi
[ -f "$file" ] && [ ! -L "$file" ] || fail "missing or invalid $file"

output=$(awk -v phase="$phase" -v pass="${pass:-2}" -v profile="$profile" \
    -v tasks="$tasks" -v records="$records" -v state="$state" -v todo="$todo" '
    function reject(reason) {
        print FILENAME ": " reason
        failed = 1
        exit 1
    }
    function require(keys,    n, i, fields) {
        n = split(keys, fields, " ")
        for (i=1; i<=n; i++) {
            allowed[fields[i]] = 1
            if (!(fields[i] in val)) reject("missing " fields[i])
        }
    }
    function within(path, dir) { return index(path, dir "/") == 1 }
    # Preserve leading zeroes and precision for all-digit object names.
    function same_id(a, b) { return ("id:" tolower(a)) == ("id:" tolower(b)) }
    function check_path(key, dir,    path) {
        path = val[key]
        if (path ~ /(^|\/)\.\.?($|\/)|^\/|\/\/|\/$|(^|\/) | ($|\/)|[[:cntrl:]\\]/ ||
            path ~ /(^|\/)([.]git|skills[.]in|logs|(tests|bundles|site|dataflow)[.]out|[.]?venv|node_modules|__pycache__)($|\/)/ ||
            path ~ /[.]lock$/ || path == state || within(path, state) || path == todo)
            reject("invalid path: " key)
        if (dir != "" && !within(path, dir)) reject("outside configured directory: " key)
        if (key == "TARGET_FILE" && (within(path, tasks) || within(path, records)))
            reject("protected TARGET_FILE")
    }
    {
        if ($0 !~ /^[A-Z_]+=[^[:space:]]/ || $0 ~ /[[:cntrl:]]| $/) reject("malformed line " FNR)
        pos = index($0, "=")
        key = substr($0, 1, pos-1)
        if (key in val) reject("duplicate key: " key)
        val[key] = substr($0, pos+1)
        order[FNR] = key
    }
    END {
        if (failed) exit 1
        require("EPISODE_ID EPISODE_TYPE STATUS PHASE")
        if (phase == "status") {
            phase = val["PHASE"]
            if (phase !~ /^(plan|implement|write|record)$/) reject("invalid PHASE")
            if (phase == "write") {
                if (val["WRITE_PASS"] !~ /^[12]$/) reject("invalid WRITE_PASS")
                pass = val["WRITE_PASS"]
            }
        }
        if (val["EPISODE_ID"] !~ /^[A-Za-z0-9_-]+$/) reject("invalid EPISODE_ID")
        if (val["PHASE"] != phase) reject("phase mismatch")
        route = val["EPISODE_TYPE"]
        if (route !~ /^(code|documentation|mixed)$/) reject("invalid EPISODE_TYPE")
        status = val["STATUS"]
        if (status !~ /^(ACTIVE|VERIFIED|BLOCKED|FAILED|CANCELLED)$/ &&
            !(status == "AWAITING_BASELINE" && phase == "plan") &&
            !(status == "AWAITING_WORK_COMMIT" && (phase == "implement" || (phase == "write" && pass == 2))) &&
            !(status ~ /^(AWAITING_RECORD_COMMIT|COMPLETE)$/ && phase == "record"))
            reject("invalid STATUS for phase")

        if (phase == "record") {
            require("ACTIVE_RECORD_FILE RECORD_BASE RECORD_TYPE")
            check_path("ACTIVE_RECORD_FILE", records)
            type = val["RECORD_TYPE"]
            if (type == "outcome") {
                require("ACTIVE_TASK_FILE BASE_COMMIT WORK_COMMIT")
                if (!same_id(val["RECORD_BASE"], val["WORK_COMMIT"]) || same_id(val["BASE_COMMIT"], val["WORK_COMMIT"]))
                    reject("inconsistent outcome commits")
            } else if (type == "incident") allowed["EVIDENCE_COMMIT"] = 1
            else if (type != "handoff") reject("invalid RECORD_TYPE")
        } else require("ACTIVE_TASK_FILE")
        if (allowed["ACTIVE_TASK_FILE"]) {
            check_path("ACTIVE_TASK_FILE", tasks)
            if (profile == "docs-only" && route != "documentation") reject("route disabled by profile")
        }
        if (phase == "implement") {
            if (route == "documentation") reject("invalid implementation route")
            require("BASE_COMMIT")
        }
        if (phase == "write") {
            if (route == "code") reject("invalid writing route")
            require("BASE_COMMIT WRITE_BASE WRITE_PASS TARGET_FILE")
            if ("WRITE_MODE" in val) {
                require("WRITE_MODE REVISION")
                if (val["WRITE_MODE"] != "split") reject("invalid writing mode")
            }
            if ("pass" val["WRITE_PASS"] != "pass" pass) reject("pass mismatch")
            if ((route == "documentation") != same_id(val["WRITE_BASE"], val["BASE_COMMIT"]))
                reject("inconsistent WRITE_BASE")
            check_path("TARGET_FILE", "")
        }
        if ("REVIEW_DIGEST" in val) {
            require("REVIEW_DIGEST REVISION")
            if (!(phase == "record" && type == "outcome") && !(phase == "write" && pass == 2 &&
                "WRITE_MODE" in val && val["WRITE_MODE"] == "split")) reject("review outside eligible phase")
            if (length(val["REVIEW_DIGEST"]) != 64 || val["REVIEW_DIGEST"] !~ /^[a-f0-9]+$/) reject("invalid review digest")
        }
        if ("REVISION" in val || "WORKER_RESULT" in val || "GATE_RESULT" in val || "TEST_RESULT" in val) {
            require("REVISION WORKER_RESULT GATE_RESULT TEST_RESULT")
            if (val["REVISION"] !~ /^[1-9][0-9]*$/) reject("invalid revision")
            w = val["WORKER_RESULT"]; g = val["GATE_RESULT"]; t = val["TEST_RESULT"]
            ready = w == "PASSED" || (phase == "plan" && w == "NOT_APPLICABLE")
            pending = g == "PENDING" && (ready || w == "PENDING")
            failure = (w == "FAILED" && g == "PENDING") || (ready && g == "FAILED")
            success = ready && g == "PASSED"
            if (phase != "implement") valid = t == "NOT_APPLICABLE"
            else if (g == "PENDING") valid = t == "PENDING"
            else if (g == "PASSED") valid = t ~ /^(PASSED|DISABLED)$/
            else valid = t ~ /^(PENDING|FAILED|PASSED|DISABLED)$/
            if (!valid) reject("invalid test evidence")
            if (status == "CANCELLED") valid = pending || failure || success
            else if (status == "FAILED") valid = failure
            else if (status ~ /^(ACTIVE|BLOCKED)$/) valid = pending
            else valid = success
            if (!valid) reject("inconsistent evidence")
        }
        for (key in val) {
            if (!allowed[key]) reject("unknown or unexpected key: " key)
            if (key ~ /(_COMMIT|_BASE)$/ && (val[key] !~ /^[[:xdigit:]]+$/ ||
                length(val[key]) < 7 || length(val[key]) > 40 || val[key] ~ /^0+$/))
                reject("invalid commit ID: " key)
        }
        for (i=1; i<=FNR; i++) print order[i] "=" val[order[i]]
    }
' "$file") || fail "$output"

for field in $output; do
    case "$field" in *_FILE=*) ;; *) continue ;; esac
    rest=${field#*=}
    prefix=.
    while [ -n "$rest" ]; do
        prefix=$prefix/${rest%%/*}
        [ ! -L "$prefix" ] || fail "symlink in path: $prefix"
        if [ -e "$prefix" ]; then
            case "$rest" in
                */*) [ -d "$prefix" ] || fail "expected directory: $prefix" ;;
                *) [ -f "$prefix" ] || fail "expected file: $prefix" ;;
            esac
        fi
        case "$rest" in */*) rest=${rest#*/} ;; *) break ;; esac
    done
done
printf '%s\n' "$output"
if [ "$phase" = status ]; then
    printf 'TEST_POLICY=%s\n' "$policy"
fi
