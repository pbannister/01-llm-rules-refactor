#!/bin/sh
set -eu
. "$(dirname "$0")/lib/test_helpers.sh"
setup_scratch_dir
python3 -I -B - "$PROJECT_ROOT" "$DIRECTORY_SCRATCH" <<'PY'
from pathlib import Path
import hashlib, os, shutil, subprocess, sys, tarfile, zlib

project, scratch = map(Path, sys.argv[1:])
first, second = scratch/'source one', scratch/'other checkout'
version = '2026-12-27.1'
asset = f'project-rules-v{version}.tar.gz'
relative = 'bundles.out/v'+version
builder = 'tools/rules-bundle.sh'
env = {'PATH': os.environ['PATH'], 'HOME': str(scratch), 'LC_ALL': 'C'}
names = sorted(line for line in (project/'MANIFEST').read_text().splitlines()
               if line.strip() and not line.lstrip().startswith('#'))
source = {name: (project/name).read_bytes() for name in names}


def sha(data):
    return hashlib.sha256(data).hexdigest()


def snapshot(root):
    result = {}
    for p in root.rglob('*'):
        info = p.lstat()
        content = os.readlink(p) if p.is_symlink() else p.read_bytes() if p.is_file() else None
        # Creating and removing a staging sibling changes only this parent timestamp.
        mtime = None if p == root/'bundles.out' else info.st_mtime_ns
        result[p.relative_to(root)] = (info.st_ino, info.st_mode, mtime, content)
    return result


def build(tree, args=None, *, make=False, error=None, release=version):
    if args is None:
        args = ['BUNDLE_VERSION='+release] if make else ['--version',release]
    cmd = ['make','bundle'] if make else ['sh',tree/builder]
    before = snapshot(tree)
    result = subprocess.run([*cmd,*args], cwd=tree if make else scratch,
                            env={**env, 'TZ': 'UTC0' if tree == first else 'EST5EDT'},
                            umask=0o022 if tree == first else 0o077, timeout=15,
                            stdin=subprocess.DEVNULL, capture_output=True, text=True)
    after = snapshot(tree)
    if error:
        assert result.returncode and not result.stdout and error in result.stderr, result
        assert str(scratch) not in result.stderr and 'Traceback' not in result.stderr
    else:
        assert (result.returncode,result.stdout,result.stderr) == (0,f'bundles.out/v{release}/\n',''), result
    if error or Path('bundles.out/v'+release) in before:
        assert before == after, ('unexpected write',args)
    else:
        for path, data in before.items():
            if path != Path('bundles.out'):
                assert after[path] == data, path
        assert all(p == Path('bundles.out') or Path('bundles.out/v'+release) in (p,*p.parents)
                   for p in after.keys()-before.keys())


for tree in (first,second):
    inputs = [*names, 'MANIFEST', 'Makefile', builder]
    for name in inputs if tree == first else reversed(inputs):
        dest = tree/name
        dest.parent.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(project/name, dest)
        dest.chmod(0o600 if tree == first else 0o755)
        stamp = 1000000000 if tree == first else 1600000000
        os.utime(dest, (stamp, stamp))
    for name in ('profiles/.gitkeep','prompts/prompts-gates/gates-behavior/example.md',
                 'skills.in/rules.lock','tests/local.sh','prompts/10-project.md'):
        path = tree/name
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text('excluded\n')

build(first)
build(second, make=True)
build(first, make=True)
build(second)
output = first/relative
artifacts = {p.name:p.read_bytes() for p in output.iterdir()}
assert set(artifacts) == {asset,'VERSION','MANIFEST.sha256','SHA256SUMS'}
assert artifacts == {p.name:p.read_bytes() for p in (second/relative).iterdir()}
assert artifacts[asset][:8] == b'\x1f\x8b\x08\x00\x00\x00\x00\x00'
assert artifacts['VERSION'] == (version+'\n').encode()
assert artifacts['SHA256SUMS'] == f'{sha(artifacts[asset])}  {asset}\n'.encode()
assert artifacts['MANIFEST.sha256'] == ''.join(f'{sha(source[n])}  {n}\n' for n in names).encode()
print('Python',sys.version.split()[0],'zlib',zlib.ZLIB_RUNTIME_VERSION,'payload',len(source))
for name, data in sorted(artifacts.items()):
    print(name,len(data),sha(data))

# Validate names against an independent allowlist before copying any members.
expected = {**source, 'MANIFEST': ('\n'.join(names)+'\n').encode(),
            'VERSION': artifacts['VERSION'], 'MANIFEST.sha256': artifacts['MANIFEST.sha256']}
dirs = {str(parent) for name in expected for parent in Path(name).parents}
installed = scratch/'.cache/project-skills'/('skill-rules-v'+version)
installed.mkdir(parents=True)
with tarfile.open(output/asset, 'r:gz') as archive:
    assert archive.getnames() == sorted(dirs | expected.keys())
    for member in archive:
        name = member.name
        assert (member.uid,member.gid,member.mtime,member.uname,member.gname) == (0,0,0,'','')
        if name in dirs:
            assert member.isdir() and member.mode == 0o755
            continue
        assert member.isreg() and name in expected and not Path(name).is_absolute() and '..' not in Path(name).parts
        executable = name.startswith('bin/') or (name.startswith('scripts/') and name.endswith('.sh'))
        assert member.mode == (0o755 if executable else 0o644)
        data = archive.extractfile(member).read()
        assert data == expected[name], name
        path = installed/name
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_bytes(data)
        path.chmod(member.mode)
retained = installed/'bundle.tar.gz'
retained.write_bytes(artifacts[asset])
consumer = scratch/'test consumer'
(consumer/'skills.in').mkdir(parents=True)
shutil.copy(project/'tests/fixtures/code-standard/AGENTS.md', consumer)
(consumer/'skills.in/rules.lock').write_text(f'version = {version}\nsha256 = {sha(artifacts[asset])}\n'
                                            f'manifest_sha256 = {sha(artifacts["MANIFEST.sha256"])}\n')


def invoke(tree, script, *args, error=None):
    result = subprocess.run([tree/'scripts'/script,'--root',consumer,*args], cwd=consumer,
                            capture_output=True, env=env, stdin=subprocess.DEVNULL, timeout=15)
    if error:
        assert result.returncode and not result.stdout and error in result.stderr, result
    else:
        assert result.returncode == 0, result
    return result.stdout, result.stderr


for mode in ('--verify','--resolve','--verify'):
    answer = (str(installed)+'\n').encode() if mode == '--resolve' else b''
    assert invoke(project,'bundle-resolve.sh',mode,'rules') == (answer,b'')
for script in ('profile-resolve.sh','rules-compose.sh'):
    args = (script,'--route','code','--role','implementor')
    actual = invoke(installed,*args)
    assert actual[0] and actual == invoke(project,*args)
for target, reason in [(installed/names[0], b'installed payload digest'), (retained,b'archive digest')]:
    original = target.read_bytes()
    target.write_bytes(original+b'changed')
    invoke(project,'bundle-resolve.sh','--resolve','rules',error=reason)
    target.write_bytes(original)

# Existing outputs must remain unchanged even on malformed input or conflicts.
for args in ([],['--version'],['--bad',version],['--version',version]*2):
    build(first,args,error='usage')
for value in ('','v'+version,'2025-02-29.1','2026-01-01.0','2026-01-01.01','../other'):
    build(first,['--version',value],error='invalid version')
build(first,[],make=True,error='invalid version')
build(first,['BUNDLE_VERSION=bad; touch unexpected'],make=True,error='invalid version')
manifest = first/'MANIFEST'
original = manifest.read_bytes()
for data, reason in [(b'# none\n','empty'),(b'\xff\n','UTF-8'),(original.rstrip(),'LF'),
                     (original.replace(b'\n',b'\r\n'),'LF'),(original+original,'duplicate'),
                     (original+b'scripts/../bad\n','unsafe'),(original+b'scripts//x\n','unsafe'),
                     (original+b'scripts/absent.sh\n','missing'),(original+b'tools/rules-bundle.sh\n','outside'),
                     (original+b'prompts/prompts-gates/gates-behavior/example.md\n','outside')]:
    manifest.write_bytes(data)
    build(first,error=reason)
manifest.write_text('# reordered\n\n'+'\n'.join(reversed(names))+'\n')
build(first)
manifest.write_bytes(original)
extra = first/'scripts/extra'
extra.touch()
build(first,error='unlisted')
extra.unlink()
os.mkfifo(extra)
build(first,error='nonregular')
extra.unlink()
os.link(first/names[0],extra)
build(first,error='linked')
extra.unlink()
for path, reason in [(manifest,'unsafe'), (first/names[0],'linked'), (first/'scripts','unsafe'),
                     (output.parent,'unsafe'), (output,'unsafe'), (output/asset,'conflict')]:
    saved = path.rename(scratch/'saved')
    path.symlink_to(saved)
    build(first,error=reason)
    path.unlink()
    saved.rename(path)
surplus = output/'extra'
surplus.touch()
build(first,error='unexpected')
surplus.unlink()
sidecar = output/'SHA256SUMS'
sidecar.unlink()
build(first,error='incomplete')
sidecar.write_bytes(artifacts['SHA256SUMS'])
changed = first/names[0]
changed.write_bytes(source[names[0]]+b'\n')
build(first,make=True,error='version conflict')
fresh = '2026-12-27.2'
build(first,release=fresh)
with tarfile.open(output.parent/('v'+fresh)/f'project-rules-v{fresh}.tar.gz') as tar:
    assert tar.extractfile(names[0]).read() == changed.read_bytes()
PY
cleanup_scratch_dir
pass_test "$TEST_NAME"
