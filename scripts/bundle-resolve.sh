#!/bin/sh
# Verify an already installed bundle. Never install or execute its contents.
set -eu
exec python3 -I -B -S -X utf8 - "$0" "$@" <<'PY'
from pathlib import Path
import runpy
import stat
import sys
from types import SimpleNamespace

label = 'bundle-resolve'
try:
    helper = Path(sys.argv[1]).resolve(strict=True).with_name('bundle_verify.py')
    info = helper.lstat()
    if not stat.S_ISREG(info.st_mode) or info.st_nlink != 1 or not info.st_size:
        sys.exit(f'{label}: unsafe bundle_verify.py')
    checks = SimpleNamespace(**runpy.run_path(str(helper)))
except (OSError, SyntaxError, ImportError, RuntimeError):
    sys.exit(f'{label}: missing or invalid bundle_verify.py')


def arguments(args):
    usage = 'usage: --root DIR [--local] (--verify NAME | --resolve NAME)'
    root = mode = name = None
    local = False
    it = iter(args)
    for flag in it:
        if flag == '--local' and not local:
            local = True
        elif flag == '--root' and root is None:
            root = next(it, None)
            checks.require(root and not root.startswith('--'), usage)
        elif flag in ('--verify', '--resolve') and mode is None:
            mode, name = flag, next(it, None)
        else:
            raise checks.Failure(usage)
    checks.require(root and name, usage)
    checks.validate_name(name)
    return root, name, mode, local


try:
    consumer, name, mode, local = arguments(sys.argv[2:])
    label += ': ' + name
    root = Path(consumer).resolve(strict=True)
    checks.require(root.is_dir(), 'invalid consumer root')
    fields, _ = checks.pin(root, name)
    selected = checks.installation(root, name, fields['version'], local)
    checks.verify(selected, fields)
    if mode == '--resolve':
        print(selected)
except checks.Failure as error:
    sys.exit(f'{label}: {error}')
except checks.ARCHIVE_ERRORS:
    sys.exit(f'{label}: invalid archive or metadata')
except (OSError, RuntimeError):
    sys.exit(f'{label}: cannot read consumer root, pin or installed bundle')
PY
