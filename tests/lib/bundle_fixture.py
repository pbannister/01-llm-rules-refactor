"""Build independent, disposable publisher-style installations for offline tests."""
import hashlib
import io
from pathlib import Path
import sys
import tarfile

VERSION = '2026-12-08.1'
GUIDES = ['checklist/writing-checklist.md', 'guidance/README.md',
          'guidance/00-principles.md', 'guidance/01-sentences-and-words.md',
          'guidance/02-structure-and-flow.md', 'guidance/03-ui-and-procedures.md',
          'guidance/04-warnings-and-errors.md', 'guidance/05-accessibility-and-review.md']


def sha(data):
    return hashlib.sha256(data).hexdigest()


def pack(root, pin, extra=(), replace=None, omit=()):
    """Re-pin a synthetic archive, optionally varying its members only."""
    archive = root / 'bundle.tar.gz'
    with tarfile.open(archive, 'w:gz') as tar:
        tar.add(root, arcname='.', recursive=False)
        for path in sorted(root.rglob('*')):
            name = path.relative_to(root).as_posix()
            if path == archive or name in omit:
                continue
            if replace and name in replace:
                data = replace[name]
                member = tarfile.TarInfo('./' + name)
                member.size = len(data)
                tar.addfile(member, io.BytesIO(data))
            else:
                tar.add(path, arcname='./'+name, recursive=False)
        for member in extra:
            tar.addfile(member)
    pin.parent.mkdir(exist_ok=True)
    pin.write_text(f'version = {VERSION}\nsha256 = {sha(archive.read_bytes())}\n'
                   f'manifest_sha256 = {sha((root / "MANIFEST.sha256").read_bytes())}\n')


def install(home, consumer, name, payload=None):
    root = home / '.cache/project-skills' / f'skill-{name}-v{VERSION}'
    root.mkdir(parents=True)
    if payload is None:
        payload = {p: f'Fixture: {Path(p).name}\n'.encode() for p in GUIDES}
    for rel, data in payload.items():
        path = root / rel
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_bytes(data)
    (root / 'VERSION').write_text(VERSION+'\n')
    (root / 'MANIFEST').write_text(''.join(p+'\n' for p in sorted(payload)))
    (root / 'MANIFEST.sha256').write_text(''.join(
        f'{sha(payload[p])}  {p}\n' for p in sorted(payload)))
    pack(root, consumer / 'skills.in' / (name+'.lock'))
    return root


if __name__ == '__main__':
    print(install(Path(sys.argv[1]), Path(sys.argv[2]), 'guidance'))
