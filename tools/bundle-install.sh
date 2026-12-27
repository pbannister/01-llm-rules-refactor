#!/bin/sh
# Install a local pinned archive from a trusted checkout. Never run payload code.
set -eu
exec python3 -I -B -S -X utf8 - "$0" "$@" <<'PY'
from contextlib import contextmanager
import fcntl
import os
from pathlib import Path
import runpy
import shutil
import signal
import stat
import sys
import tempfile
from types import SimpleNamespace

label = 'bundle-install'
try:
    helper = Path(sys.argv[1]).resolve(strict=True).parent.parent / 'scripts/bundle_verify.py'
    info = helper.lstat()
    if helper.parent.is_symlink() or not stat.S_ISREG(info.st_mode) or info.st_nlink != 1 or not info.st_size:
        sys.exit(f'{label}: unsafe bundle_verify.py')
    checks = SimpleNamespace(**runpy.run_path(str(helper)))
except (OSError, SyntaxError, ImportError, RuntimeError):
    sys.exit(f'{label}: missing or invalid bundle_verify.py')


def arguments(args):
    usage = 'usage: --root DIR --name NAME --archive FILE'
    options = {}
    it = iter(args)
    for flag in it:
        checks.require(flag in ('--name', '--root', '--archive') and flag not in options, usage)
        value = next(it, None)
        checks.require(value and not value.startswith('--'), usage)
        options[flag] = value
    checks.require(len(options) == 3, usage)
    checks.validate_name(options['--name'])
    return options['--root'], options['--name'], Path(options['--archive']).absolute()


def destination(root, name, version):
    if name in checks.OVERRIDES:
        checks.require(checks.OVERRIDES[name] not in os.environ,
                       'unset the applicable development override before installation')
    home, relative = checks.cache_path(name, version)
    parent = home / relative.parent
    checks.require(not parent.is_relative_to(root) and not root.is_relative_to(parent),
                   'cache overlaps consumer')
    for path in (home/'.cache', parent):
        path.mkdir(mode=0o700, exist_ok=True)
        info = path.lstat()
        checks.require(stat.S_ISDIR(info.st_mode) and info.st_uid == os.geteuid()
                       and not info.st_mode & 0o022, 'unsafe cache directory')
    return home / relative


@contextmanager
def publication_lock(cache):
    fd = os.open(cache, os.O_RDONLY | os.O_DIRECTORY | os.O_NOFOLLOW)
    try:
        fcntl.flock(fd, fcntl.LOCK_EX)
        yield
    finally:
        os.close(fd)


def occupied(dest):
    try:
        mode = dest.lstat().st_mode
    except FileNotFoundError:
        return False
    checks.require(stat.S_ISDIR(mode), 'unsafe occupied cache entry')
    return True


def prepare(stage, source, fields):
    retained = stage / checks.ARCHIVE
    with retained.open('xb') as out:
        shutil.copyfileobj(source, out)
    # The reader verifies the retained bytes before yielding any member.
    for name, mode, stream in checks.members(retained, fields['sha256']):
        path = stage / name
        path.parent.mkdir(parents=True, exist_ok=True)
        with path.open('xb') as out:
            shutil.copyfileobj(stream, out)
            if name not in checks.METADATA and mode & stat.S_IXUSR:
                os.fchmod(out.fileno(), 0o700)
    checks.verify(stage, fields)


def install(root, name, archive):
    checks.require(root.is_dir(), 'invalid consumer root')
    fields, original = checks.pin(root, name)

    def check_existing(dest):
        # Called only under the publication lock, both on a warm hit and after staging.
        exists = occupied(dest)
        if exists:
            checks.verify(dest, fields)
        checks.require(checks.pin(root, name)[1] == original, 'pin changed during installation')
        return exists

    checks.require(not any(p.is_symlink() for p in archive.parents), 'linked archive directory')
    checks.regular(archive, 'source archive')
    with archive.open('rb') as source:
        checks.require(checks.digest(source) == fields['sha256'], 'source archive digest mismatch')
        dest = destination(root, name, fields['version'])
        with publication_lock(dest.parent):
            if check_existing(dest):
                return dest
        source.seek(0)
        with tempfile.TemporaryDirectory(prefix='.stage-', dir=dest.parent) as tmp:
            stage = Path(tmp)
            prepare(stage, source, fields)
            with publication_lock(dest.parent):
                if not check_existing(dest):
                    stage.rename(dest)
    return dest


def interrupt(signum, frame):
    raise KeyboardInterrupt


try:
    os.umask(0o077)
    for sig in (signal.SIGHUP, signal.SIGINT, signal.SIGTERM):
        signal.signal(sig, interrupt)
    consumer, name, archive = arguments(sys.argv[2:])
    label += ': ' + name
    print(install(Path(consumer).resolve(strict=True), name, archive))
except KeyboardInterrupt:
    sys.exit(f'{label}: interrupted')
except checks.Failure as error:
    sys.exit(f'{label}: {error}')
except checks.ARCHIVE_ERRORS:
    sys.exit(f'{label}: invalid archive or metadata')
except (OSError, RuntimeError):
    sys.exit(f'{label}: check consumer, source archive and cache paths and permissions')
PY
