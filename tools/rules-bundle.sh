#!/bin/sh
# Package the working corpus without consulting Git or running payload code.
set -eu
exec python3 -I -B -X utf8 - "$0" "$@" <<'PY'
import datetime
import fcntl
import gzip
import hashlib
import io
import os
from pathlib import Path
import re
import stat
import sys
import tarfile
import tempfile

ROOTS = ('prompts/prompts-common', 'prompts/prompts-roles', 'profiles',
         'prompts/prompts-capabilities', 'prompts/prompts-flavors', 'adapters', 'scripts', 'bin')
EXCLUDED = {'.git', '.gitkeep', '__pycache__', 'skills.in', 'tests.out', 'bundles.out',
            'site.out', 'dataflow.out', 'node_modules', '.venv', 'venv', 'logs'}


def require(condition, reason):
    if not condition:
        sys.exit('rules-bundle: ' + reason)


def get_version(args):
    require(len(args) == 2 and args[0] == '--version', 'usage: --version YYYY-MM-DD.N')
    version = args[1]
    require(re.fullmatch(r'[0-9]{4}-[0-9]{2}-[0-9]{2}\.[1-9][0-9]*', version), 'invalid version')
    try:
        datetime.date.fromisoformat(version[:10])
    except ValueError:
        sys.exit('rules-bundle: invalid version date')
    return version


def regular(path):
    info = path.lstat()
    return stat.S_ISREG(info.st_mode) and info.st_nlink == 1


def inventory(root):
    manifest = root / 'MANIFEST'
    require(regular(manifest), 'unsafe MANIFEST')
    text = manifest.read_bytes().decode('utf-8')
    require(text.endswith('\n') and '\r' not in text, 'MANIFEST requires LF lines')
    names = set()
    for name in text.split('\n'):
        if not name.strip() or name.lstrip().startswith('#'):
            continue
        parts = name.split('/')
        require(name.isprintable() and '\\' not in name and all(
            part and part == part.strip() and part not in ('.', '..') and part not in EXCLUDED
            for part in parts), 'unsafe MANIFEST path')
        require(any(name.startswith(base + '/') for base in ROOTS), 'outside distribution roots')
        require(name not in names, 'duplicate MANIFEST entry')
        names.add(name)
    require(names, 'empty MANIFEST')

    # Check every directory component before descending, including optional roots.
    require(not (root / 'prompts').is_symlink(), 'symlinked prompts directory')
    pending = []
    for base in ROOTS:
        path = root / base
        try:
            mode = path.lstat().st_mode
        except FileNotFoundError:
            continue
        require(stat.S_ISDIR(mode), f'unsafe distribution root: {base}')
        pending.append(path)
    found = set()
    while pending:
        for path in pending.pop().iterdir():
            if stat.S_ISDIR(path.lstat().st_mode):
                pending.append(path)
                continue
            require(regular(path), 'linked or nonregular distribution input')
            if path.name != '.gitkeep':
                found.add(path.relative_to(root).as_posix())
    require(not names - found, 'missing MANIFEST payload')
    require(not found - names, 'unlisted distribution file')
    return sorted(names, key=str.encode)


def sha(data):
    return hashlib.sha256(data).hexdigest()


def build(root, names, version, stage):
    # One snapshot supplies both the per-file checksums and the archive bytes.
    contents = {name: (root / name).read_bytes() for name in names}
    contents['VERSION'] = (version+'\n').encode()
    contents['MANIFEST'] = ''.join(name+'\n' for name in names).encode()
    contents['MANIFEST.sha256'] = ''.join(
        f'{sha(contents[name])}  {name}\n' for name in names).encode()
    for name in ('VERSION', 'MANIFEST.sha256'):
        (stage / name).write_bytes(contents[name])

    directories = {p.as_posix() for name in names for p in Path(name).parents}
    asset = stage / f'project-rules-v{version}.tar.gz'
    with asset.open('wb') as raw, gzip.GzipFile(filename='', fileobj=raw, mode='wb',
                                               compresslevel=9, mtime=0) as stream:
        with tarfile.open(fileobj=stream, mode='w', format=tarfile.PAX_FORMAT) as archive:
            for name in sorted(directories | contents.keys(), key=str.encode):
                member = tarfile.TarInfo(name)
                member.mtime = member.uid = member.gid = 0
                member.uname = member.gname = ''
                if name in directories:
                    member.type = tarfile.DIRTYPE
                    member.mode = 0o755
                    archive.addfile(member)
                else:
                    executable = name.startswith('bin/') or (name.startswith('scripts/') and name.endswith('.sh'))
                    member.mode = 0o755 if executable else 0o644
                    member.size = len(contents[name])
                    archive.addfile(member, io.BytesIO(contents[name]))
    (stage / 'SHA256SUMS').write_bytes(f'{sha(asset.read_bytes())}  {asset.name}\n'.encode())


def publish(stage, dest):
    # Serialize the final check and rename across builders using the same output root.
    fd = os.open(dest.parent, os.O_RDONLY | os.O_DIRECTORY | os.O_NOFOLLOW)
    try:
        fcntl.flock(fd, fcntl.LOCK_EX)
        try:
            info = dest.lstat()
        except FileNotFoundError:
            stage.rename(dest)
            return
        require(stat.S_ISDIR(info.st_mode), 'unsafe version destination')
        expected = {p.name for p in stage.iterdir()}
        require({p.name for p in dest.iterdir()} == expected, 'incomplete or unexpected version contents')
        for name in sorted(expected):
            existing = dest / name
            require(regular(existing) and existing.read_bytes() == (stage / name).read_bytes(),
                    f'version conflict: {name}; choose a fresh version')
    finally:
        os.close(fd)


def main():
    version = get_version(sys.argv[2:])
    root = Path(sys.argv[1]).resolve(strict=True).parent.parent
    names = inventory(root)
    output = root / 'bundles.out'
    output.mkdir(exist_ok=True)
    require(stat.S_ISDIR(output.lstat().st_mode), 'unsafe bundles.out directory')
    dest = output / ('v'+version)
    with tempfile.TemporaryDirectory(dir=output, prefix='.stage-') as temp:
        stage = Path(temp)
        build(root, names, version, stage)
        publish(stage, dest)
    print(dest.relative_to(root).as_posix() + '/')


try:
    main()
except UnicodeError:
    sys.exit('rules-bundle: invalid UTF-8 input')
except OSError as error:
    sys.exit(f'rules-bundle: check MANIFEST, source files and bundles.out: {error.strerror}')
except (RuntimeError, tarfile.TarError, ValueError):
    sys.exit('rules-bundle: cannot package the working tree; check paths and archive metadata')
PY
