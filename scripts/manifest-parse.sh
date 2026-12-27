#!/bin/sh
# Usage: sh scripts/manifest-parse.sh [--root DIR]
# Emit literal KEY=value lines: SCHEMA, PROFILE, repeated CAPABILITY and FLAVOR
# in declaration order, optional ARTIFACT_DIR, then TODO_FILE, TASK_DIR,
# RECORD_DIR, STATE_DIR and TEST_CMD. Directory values have no trailing slash.
# Split on the first equals sign; never source the output. Errors go to stderr.
set -eu
set -f
export LC_ALL=C

fail() {
    printf 'manifest-parse: %s\n' "$1" >&2
    exit 1
}

case $# in
    0) root=. ;;
    2) [ "$1" = --root ] && [ -n "$2" ] || fail 'expected --root DIR'
       root=$2 ;;
    *) fail 'usage: manifest-parse.sh [--root DIR]' ;;
esac
case "$root" in -*) root=./$root ;; esac
CDPATH= cd -P "$root" || fail 'cannot open consumer root'
file=AGENTS.md
if [ ! -e "$file" ] && [ ! -L "$file" ]; then file=AGENT.md; fi
[ -f "$file" ] && [ ! -L "$file" ] || fail "missing or invalid $file"
[ "$(wc -c <"$file")" -le 1024 ] || fail "$file exceeds 1024 bytes"
iconv -f UTF-8 -t UTF-8 "$file" >/dev/null || fail "$file: invalid UTF-8"

# This grammar deliberately covers only the schema-1 frontmatter subset.
output=$(awk '
    function reject(reason) {
        print FILENAME ":" FNR ": " reason
        failed = 1
        exit 1
    }
    function scalar(s) {
        if (s ~ /^"[^"\\]+"$/) return substr(s, 2, length(s)-2)
        if (s ~ /^(true|false|null|~|[-+]?[0-9]+([.][0-9]+)?)$/ || s ~ /["\\]/)
            reject("invalid scalar type")
        return s
    }
    function path(s, key) {
        if (key ~ /_dir$/) sub(/\/$/, "", s)
        if (s !~ /^[[:alnum:]_.-][[:alnum:]_. -]*(\/[[:alnum:]_.-][[:alnum:]_. -]*)*$/ ||
            s ~ /(^|\/)\.\.?($|\/)| ($|\/)/) reject("invalid relative path: " key)
        if (s ~ /(^|\/)(skills[.]in|[.]git|(tests|bundles|site|dataflow)[.]out|node_modules|[.]?venv|__pycache__)($|\/)/ ||
            (key != "state_dir" && s ~ /^logs(\/|$)/) || s ~ /[.]lock$/)
            reject("protected path: " key)
        return s
    }
    function finish_block() {
        if (block != "" && !items) reject("empty block: " block)
        block = ""
        items = 0
    }
    function overlaps(a, b) { return index(a "/", b "/") == 1 || index(b "/", a "/") == 1 }
    FNR > 30 { reject("exceeds 30 lines") }
    /[\r\t]/ || index($0, sprintf("%c", 0)) { reject("invalid control character") }
    FNR == 1 {
        if ($0 != "---") reject("expected opening ---")
        next
    }
    $0 == "---" {
        if (closed) reject("additional document")
        finish_block()
        closed = 1
        next
    }
    closed { next }
    /[[:cntrl:]#]/ { reject("invalid frontmatter character") }
    /^[a-z_]+:/ {
        finish_block()
        key = substr($0, 1, index($0, ":")-1)
        if (seen[key]++) reject("duplicate key: " key)
        if (key ~ /^(capabilities|flavors|overrides)$/) {
            if ($0 != key ":") reject("expected block: " key)
            block = key
        } else if (key == "schema") {
            if ($0 != "schema: 1") reject("unsupported schema")
        } else if (key == "profile") {
            if ($0 !~ /^profile: /) reject("expected profile value")
            profile = scalar(substr($0, 10))
            if (profile !~ /^(code-standard|docs-only|full-stack)$/) reject("unknown profile")
        } else reject("unknown key: " key)
        next
    }
    block == "overrides" && /^  [a-z_]+: [^ ]/ {
        pos = index($0, ":")
        key = substr($0, 3, pos-3)
        raw = substr($0, pos+2)
        if (key in value) reject("duplicate override: " key)
        if (key == "test_cmd") {
            cmd = raw == "false" ? raw : scalar(raw)
            if (raw != "false" && cmd !~ /^make [a-zA-Z0-9][a-zA-Z0-9_.-]*$/)
                reject("invalid test_cmd")
            value[key] = cmd
        } else if (key ~ /^(todo_file|task_dir|record_dir|state_dir|artifact_dir)$/) {
            value[key] = path(scalar(raw), key)
        } else reject("unknown override: " key)
        items++
        next
    }
    block ~ /^(capabilities|flavors)$/ && /^  - / {
        name = scalar(substr($0, 5))
        if (name !~ /^[[:alnum:]_-][[:alnum:]_.-]*(\/[[:alnum:]_-][[:alnum:]_.-]*)*$/)
            reject("invalid list name")
        if (listed[block,name]++) reject("duplicate list item")
        if (block == "capabilities") cap[++nc] = name
        else flavor[++nf] = name
        items++
        next
    }
    { reject("invalid schema-1 syntax or indentation") }
    END {
        if (failed) exit 1
        if (!closed || !seen["schema"] || !seen["profile"]) reject("missing schema, profile or closing ---")
        base = value["artifact_dir"]
        todo = value["todo_file"] ? value["todo_file"] : "TODO.md"
        tasks = value["task_dir"] ? value["task_dir"] : (base ? base "/tasks" : "prompts/tasks")
        records = value["record_dir"] ? value["record_dir"] : (base ? base "/records" : "records")
        state = value["state_dir"] ? value["state_dir"] : (base ? base "/state" : "logs/harness")
        if (overlaps(tasks, state) || overlaps(records, state) || overlaps(todo, state))
            reject("state directory overlaps project artifacts")
        print "SCHEMA=1"
        print "PROFILE=" profile
        for (i=1; i<=nc; i++) print "CAPABILITY=" cap[i]
        for (i=1; i<=nf; i++) print "FLAVOR=" flavor[i]
        if (base) print "ARTIFACT_DIR=" base
        print "TODO_FILE=" todo
        print "TASK_DIR=" tasks
        print "RECORD_DIR=" records
        print "STATE_DIR=" state
        print "TEST_CMD=" (value["test_cmd"] ? value["test_cmd"] : "make test")
    }
' "$file") || fail "$output"

# Reject links even when a later component does not yet exist.
IFS='
'
for field in $output; do
    case "$field" in *_DIR=*|TODO_FILE=*) ;; *) continue ;; esac
    rest=${field#*=}
    prefix=.
    while [ -n "$rest" ]; do
        prefix=$prefix/${rest%%/*}
        [ ! -L "$prefix" ] || fail "symlink in path: $prefix"
        if [ -e "$prefix" ]; then
            case "${field%%=*}:$rest" in
                */*) [ -d "$prefix" ] || fail "expected directory: $prefix" ;;
                TODO_FILE:*) [ -f "$prefix" ] || fail "expected file: $prefix" ;;
                *) [ -d "$prefix" ] || fail "expected directory: $prefix" ;;
            esac
        fi
        case "$rest" in */*) rest=${rest#*/} ;; *) break ;; esac
    done
done
printf '%s\n' "$output"
