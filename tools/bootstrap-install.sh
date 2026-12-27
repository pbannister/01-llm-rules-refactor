#!/bin/sh
# Install from reviewed sources, independently of any consumer or selected bundle.
set -eu
exec python3 -I -B -S -X utf8 - "$0" "$@" <<'PY'
import fcntl
import hashlib
import io
import os
from pathlib import Path
import re
import stat
import subprocess
import sys
import tempfile
import zipfile

RELEASE = rb'(?:0|[1-9][0-9]*)(?:\.(?:0|[1-9][0-9]*)){2}'
MARKER = b'# harness-launch bootstrap '


def require(condition, reason):
    if not condition:
        sys.exit('bootstrap-install: ' + reason)


def reviewed(path):
    info = path.lstat()
    require(not path.parent.is_symlink() and stat.S_ISREG(info.st_mode) and info.st_nlink == 1
            and info.st_size, f'missing or unsafe source: {path.name}')
    data = path.read_bytes()
    compile(data, path.name, 'exec')
    return data


def fingerprint(header, version, body):
    return hashlib.sha256(header + b'\n' + version + b'\n' + body).hexdigest().encode()


def package(root):
    interpreter = os.fsencode(Path(sys.executable).resolve(strict=True))
    header = b'#!' + interpreter + b' -IBS'
    require(not re.search(rb'\s', interpreter) and len(header) < 127, 'unsupported interpreter path')
    entry = reviewed(root/'tools/harness-bootstrap.py')
    verifier = reviewed(root/'scripts/bundle_verify.py')
    versions = re.findall(rb"^VERSION = '([^']+)'$", entry, re.M)
    require(len(versions) == 1 and re.fullmatch(RELEASE, versions[0]), 'invalid bootstrap version')
    version = versions[0]
    buffer = io.BytesIO()
    with zipfile.ZipFile(buffer, 'w') as archive:
        # Explicit ZipInfo values keep the timestamp independent of the install time.
        archive.writestr(zipfile.ZipInfo('__main__.py'), entry)
        archive.writestr(zipfile.ZipInfo('bundle_verify.py'), verifier)
    body = buffer.getvalue()
    tag = MARKER + version + b' ' + fingerprint(header, version, body)
    return version, header + b'\n' + tag + b'\n' + body


def installed_version(data):
    # Recognize our installation format as data. Never execute the old destination.
    header, _, rest = data.partition(b'\n')
    tag, _, body = rest.partition(b'\n')
    version, _, digest = tag.removeprefix(MARKER).partition(b' ')
    require(re.fullmatch(rb'#!/\S+ -IBS', header) and tag.startswith(MARKER)
            and re.fullmatch(RELEASE, version) and body.startswith(b'PK\x03\x04')
            and digest == fingerprint(header, version, body), 'unrecognized or damaged destination')
    return version


def destination():
    home = Path(os.environ.get('HOME',''))
    require(home.is_absolute() and home.is_dir(), 'existing absolute HOME required')
    parent = home.resolve(strict=True)
    for part in ('.local', 'bin'):
        parent /= part
        parent.mkdir(mode=0o700, exist_ok=True)
        info = parent.lstat()
        require(stat.S_ISDIR(info.st_mode) and info.st_uid == os.geteuid()
                and not info.st_mode & 0o022, 'unsafe installation directory')
    return parent/'harness-launch'


def publish(dest, stage, version, content, upgrade):
    try:
        info = dest.lstat()
    except FileNotFoundError:
        require(not upgrade, 'no installed bootstrap to upgrade')
        stage.rename(dest)
        return 'installed'
    require(stat.S_ISREG(info.st_mode) and info.st_nlink == 1 and info.st_uid == os.geteuid()
            and stat.S_IMODE(info.st_mode) == 0o700, 'unsafe installation destination')
    previous = dest.read_bytes()
    old = installed_version(previous)
    if previous == content:
        return 'unchanged'
    require(upgrade, 'occupied destination; use --upgrade for an older bootstrap')
    require(version != old, 'different bytes at the same bootstrap version')
    require(tuple(map(int, version.split(b'.'))) > tuple(map(int, old.split(b'.'))),
            'refusing bootstrap downgrade')
    stage.replace(dest)
    return 'upgraded'


def main():
    require(sys.argv[2:] in (['--install'], ['--upgrade']), 'usage: --install | --upgrade')
    os.umask(0o077)
    version, content = package(Path(sys.argv[1]).resolve(strict=True).parent.parent)
    dest = destination()
    with tempfile.TemporaryDirectory(dir=dest.parent, prefix='.bootstrap-') as temp:
        stage = Path(temp)/dest.name
        stage.write_bytes(content)
        stage.chmod(0o700)
        probe = subprocess.run([stage, '--version'], stdin=subprocess.DEVNULL,
                               capture_output=True, timeout=10)
        require(probe.returncode == 0 and not probe.stderr and stage.read_bytes() == content
                and probe.stdout == b'harness-launch '+version+b'\n', 'staged bootstrap validation failed')
        fd = os.open(dest.parent, os.O_RDONLY | os.O_DIRECTORY | os.O_NOFOLLOW)
        try:
            fcntl.flock(fd, fcntl.LOCK_EX)
            action = publish(dest, stage, version, content, sys.argv[2] == '--upgrade')
        finally:
            os.close(fd)
    print(f'{action} harness-launch {version.decode()}')


try:
    main()
except (OSError, ValueError, RuntimeError, SyntaxError, subprocess.TimeoutExpired):
    sys.exit('bootstrap-install: check reviewed sources, interpreter and installation permissions')
PY
