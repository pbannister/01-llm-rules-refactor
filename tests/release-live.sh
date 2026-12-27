#!/bin/sh
set -eu
. "$(dirname "$0")/lib/test_helpers.sh"
[ "${APPROVE_RELEASE_TEST:-}" = yes ] || fail_test "$TEST_NAME" 'set APPROVE_RELEASE_TEST=yes only with reviewed release inputs'
: "${RELEASE_PROJECT:?consumer with approved pins required}" "${RULES_ARCHIVE:?local rules archive required}" "${GUIDANCE_ARCHIVE:?local guidance archive required}"
setup_scratch_dir
trap cleanup_scratch_dir EXIT
unset LLM_RULES_DIR GUIDANCE_WRITING_DIR
HOME=$DIRECTORY_SCRATCH/home
export HOME
mkdir -m 700 "$HOME"
snapshot() {
    python3 -I -B -S - "$1" <<'PY'
from pathlib import Path
import sys
root = Path(sys.argv[1])
for item in [root, *sorted(root.rglob('*'))]:
    info = item.lstat()
    print(repr(item.relative_to(root)), info.st_ino, info.st_ctime_ns, info.st_mtime_ns)
PY
}
for name in rules guidance; do
    archive=$RULES_ARCHIVE
    if [ "$name" = guidance ]; then archive=$GUIDANCE_ARCHIVE; fi
    first=$(sh "$PROJECT_ROOT/tools/bundle-install.sh" --root "$RELEASE_PROJECT" --name "$name" --archive "$archive")
    sh "$PROJECT_ROOT/scripts/bundle-resolve.sh" --root "$RELEASE_PROJECT" --verify "$name"
    before=$(snapshot "$first")
    second=$(sh "$PROJECT_ROOT/tools/bundle-install.sh" --root "$RELEASE_PROJECT" --name "$name" --archive "$archive")
    [ "$first" = "$second" ] || fail_test "$TEST_NAME" 'cache path changed'
    after=$(snapshot "$second")
    [ "$before" = "$after" ] || fail_test "$TEST_NAME" 'warm install changed cached files'
    sh "$PROJECT_ROOT/scripts/bundle-resolve.sh" --root "$RELEASE_PROJECT" --verify "$name"
    printf '%s: cold and warm verified\n' "$name"
done
pass_test "$TEST_NAME"
