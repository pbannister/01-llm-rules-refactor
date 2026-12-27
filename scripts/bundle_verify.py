"""Read-only checks shared by the trusted installer and the bundle resolver."""
import datetime
import gzip
import hashlib
import os
from pathlib import Path
import re
import stat
import tarfile
import zlib

ARCHIVE = 'bundle.tar.gz'
METADATA = {'VERSION', 'MANIFEST', 'MANIFEST.sha256'}
OVERRIDES = {'rules': 'LLM_RULES_DIR', 'guidance': 'GUIDANCE_WRITING_DIR'}
HEX = r'[0-9a-f]{64}'
ARCHIVE_ERRORS = (tarfile.TarError, EOFError, zlib.error, ValueError, OverflowError)


class Failure(Exception):
    pass


def require(ok, message):
    if not ok:
        raise Failure(message)


def validate_name(name):
    require(re.fullmatch(r'[a-z][a-z0-9]*(-[a-z0-9]+)*', name), 'invalid bundle name')


def directory(base, relative, label):
    for part in relative.parts:
        require(part != '..', f'unsafe {label} path')
        base /= part
        require(not base.is_symlink() and base.is_dir(), f'missing or unsafe {label} directory')
    return base


def regular(path, label):
    try:
        info = path.lstat()
    except OSError:
        raise Failure(f'missing or unreadable {label}') from None
    require(stat.S_ISREG(info.st_mode) and info.st_nlink == 1, f'unsafe {label}')
    require(info.st_size, f'empty {label}')


def lines(raw, label):
    require(raw.endswith(b'\n') and b'\r' not in raw, f'invalid {label} line endings')
    try:
        return raw[:-1].decode('utf-8').split('\n')
    except UnicodeError:
        raise Failure(f'invalid {label} encoding') from None


def pin(root, name):
    validate_name(name)
    label = f'skills.in/{name}.lock'
    path = root / label
    require(not path.parent.is_symlink(), 'unsafe skills.in directory')
    regular(path, label)
    fields = {}
    required = {'version', 'sha256', 'manifest_sha256'}
    optional = {'repository', 'asset'}
    raw = path.read_bytes()
    for line in lines(raw, 'pin'):
        if not line or line.startswith('#'):
            continue
        key, sep, value = line.partition(' = ')
        require(sep and value and key in required | optional and key not in fields,
                'invalid or duplicate pin field')
        fields[key] = value
    require(set(fields) in (required, required | optional), 'incomplete pin')
    version = fields['version']
    require(re.fullmatch(r'[0-9]{4}-[0-9]{2}-[0-9]{2}\.[1-9][0-9]*', version), 'invalid version')
    try:
        datetime.date.fromisoformat(version[:10])
    except ValueError:
        raise Failure('invalid version date') from None
    for key in ('sha256', 'manifest_sha256'):
        require(re.fullmatch(HEX, fields[key]), f'invalid {key} pin')
    if 'repository' in fields:
        slug = r'[A-Za-z0-9][A-Za-z0-9_.-]*'
        require(re.fullmatch(slug + '/' + slug, fields['repository']), 'invalid repository')
        require(re.fullmatch(slug + re.escape(f'-v{version}.tar.gz'), fields['asset']),
                'invalid asset or asset version')
    return fields, raw


def cache_path(name, version):
    home = Path(os.environ.get('HOME', ''))
    require(home.is_absolute(), 'absolute HOME required for cache')
    home = home.resolve(strict=True)
    require(home.is_dir() and str(home).isprintable(), 'invalid HOME')
    return home, Path('.cache/project-skills') / f'skill-{name}-v{version}'


def installation(root, name, version, local):
    entry = f'skill-{name}-v{version}'
    override = os.environ.get(OVERRIDES[name]) if name in OVERRIDES else None
    if override is not None:
        require(not local, 'conflicting local and override selections')
        path = Path(override)
        require(path.is_absolute(), 'override must be an absolute directory')
        selected = directory(Path(path.anchor), path.relative_to(path.anchor), 'override')
    elif local:
        selected = directory(root, Path('skills.in') / entry, 'import')
    else:
        home, relative = cache_path(name, version)
        selected = directory(home, relative, 'cache')
    result = selected.resolve(strict=True)
    require(str(result).isprintable() and result != Path('/'), 'unsafe installation directory')
    return result


def digest(stream):
    checksum = hashlib.sha256()
    for chunk in iter(lambda: stream.read(131072), b''):
        checksum.update(chunk)
    return checksum.hexdigest()


def file_digest(path):
    with path.open('rb') as stream:
        return digest(stream)


def validate_path(name):
    require(name.isprintable() and '\\' not in name and not re.match(r'[A-Za-z]:', name)
            and all(part not in ('', '.', '..') for part in name.split('/')),
            'unsafe payload path')


def members(path, expected):
    """Consume to exhaustion, discarding any staged results if validation fails."""
    files, seen, directories = set(), set(), set()
    with path.open('rb') as stream:
        require(digest(stream) == expected, 'archive digest mismatch')
        stream.seek(0)
        with gzip.GzipFile(fileobj=stream) as decoded, tarfile.open(fileobj=decoded, mode='r:') as archive:
            for member in archive:
                name = member.name
                require(member.isdir() or member.type in (tarfile.REGTYPE, tarfile.AREGTYPE),
                        'unsupported archive member')
                if name == '.' and member.isdir():
                    require(name not in seen, 'duplicate archive root')
                    seen.add(name)
                    continue
                name = name.removeprefix('./')
                validate_path(name)
                require(name not in seen, 'duplicate archive member')
                seen.add(name)
                require(name.split('/')[0] != ARCHIVE, 'reserved archive name')
                directories.update(str(p) for p in Path(name).parents)
                if member.isdir():
                    directories.add(name)
                else:
                    require(member.sparse is None, 'unsupported sparse archive member')
                    files.add(name)
                    with archive.extractfile(member) as content:
                        yield name, member.mode, content
            # Tar iteration stops at the first end marker. Check remaining padding
            # and force gzip to validate the trailer before trusting the archive.
            for chunk in iter(lambda: decoded.read(131072), b''):
                require(not chunk.strip(b'\0'), 'unexpected data after tar end')
    require(not directories.intersection(files), 'conflicting archive paths')


def installed_files(root):
    pending = [root]
    while pending:
        for path in pending.pop().iterdir():
            validate_path(path.relative_to(root).as_posix())
            info = path.lstat()
            if stat.S_ISDIR(info.st_mode):
                pending.append(path)
            else:
                require(stat.S_ISREG(info.st_mode) and info.st_nlink == 1, 'unsafe installed entry')
                yield path.relative_to(root).as_posix()


def verify(root, fields):
    regular(root / ARCHIVE, ARCHIVE)
    archived = {name: digest(stream) for name, _, stream in members(root / ARCHIVE, fields['sha256'])}
    for name in sorted(METADATA):
        regular(root / name, name)
        require(archived.get(name) == file_digest(root / name), f'archive metadata mismatch: {name}')
    require(archived['MANIFEST.sha256'] == fields['manifest_sha256'], 'manifest digest mismatch')
    require(lines((root / 'VERSION').read_bytes(), 'VERSION') == [fields['version']], 'VERSION mismatch')
    payload = set()
    for name in lines((root / 'MANIFEST').read_bytes(), 'MANIFEST'):
        validate_path(name)
        require(name not in payload and name not in METADATA and name != ARCHIVE,
                'duplicate or reserved MANIFEST path')
        payload.add(name)
    checksums = {}
    for line in lines((root / 'MANIFEST.sha256').read_bytes(), 'MANIFEST.sha256'):
        checksum, sep, name = line.partition('  ')
        require(sep and re.fullmatch(HEX, checksum) and name not in checksums,
                'invalid or duplicate checksum record')
        validate_path(name)
        checksums[name] = checksum
    require(payload and payload == checksums.keys(), 'manifest inventory mismatch')
    require(archived.keys() == payload | METADATA, 'archive inventory mismatch')
    require(set(installed_files(root)) == payload | METADATA | {ARCHIVE}, 'installed inventory mismatch')
    for name, expected in checksums.items():
        require(archived[name] == expected, 'archive payload digest mismatch')
        require(file_digest(root / name) == expected, 'installed payload digest mismatch')
