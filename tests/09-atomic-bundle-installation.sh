#!/bin/sh
set -eu
. "$(dirname "$0")/lib/test_helpers.sh"
setup_scratch_dir
python3 -I -B - "$PROJECT_ROOT" "$DIRECTORY_SCRATCH" <<'PY'
from contextlib import contextmanager
from pathlib import Path
import os, select, shutil, stat, subprocess, sys, tarfile

project, scratch = map(Path, sys.argv[1:])
sys.path.insert(0, str(project/'tests/lib'))
from bundle_fixture import VERSION, install as fixture, pack, sha

home, first, second = (scratch/n for n in ('private home','first project','second project'))
for p in (home,first,second):
    p.mkdir()
cache = home/'.cache/project-skills'
env = {'HOME': str(home), 'PATH': os.defpath, 'LC_ALL': 'C', 'PYTHONPATH': str(first)}
installer = project/'tools/bundle-install.sh'
resolver = project/'scripts/bundle-resolve.sh'
for consumer in (first,second):
    (consumer/'skills.in').mkdir()
    shutil.copy(project/'tests/fixtures/code-standard/AGENTS.md',consumer)
    (consumer/'bundle_verify.py').write_text('raise RuntimeError("untrusted module")\n')


def snapshot(root):
    result = {}
    for path in [root,*root.rglob('*')]:
        info = path.lstat()
        data = os.readlink(path) if path.is_symlink() else path.read_bytes() if path.is_file() else None
        result[path] = (info.st_ino, info.st_mtime_ns, info.st_mode, data)
    return result


def run(cmd, error=None, **overrides):
    result = subprocess.run(cmd, env={**env,**overrides}, cwd=first, capture_output=True,
                            stdin=subprocess.DEVNULL, timeout=15)
    if error:
        assert result.returncode and not result.stdout and error.encode() in result.stderr, result
        assert b'Traceback' not in result.stderr and str(scratch).encode() not in result.stderr
    else:
        assert not result.returncode, result
    return result.stdout, result.stderr


def command(consumer, name, archive):
    return [installer,'--archive',os.path.relpath(archive,first),'--name',name,'--root',consumer]


def answer(path):
    return (str(path)+'\n').encode(), b''


def check(consumer, name, dest):
    assert run([resolver,'--root',consumer,'--verify',name]) == (b'',b'')
    assert run([resolver,'--root',consumer,'--resolve',name]) == answer(dest)


# Independent builder, actual working-tree bytes, and a disposable five-field pin.
tree = scratch/'development tree'
names = (project/'MANIFEST').read_text().splitlines()
for name in [*names,'MANIFEST','tools/rules-bundle.sh']:
    target = tree/name
    target.parent.mkdir(parents=True, exist_ok=True)
    shutil.copy(project/name,target)


def release(version, consumer):
    run([tree/'tools/rules-bundle.sh','--version',version])
    output = tree/'bundles.out'/('v'+version)
    archive = output/f'project-rules-v{version}.tar.gz'
    checksum = sha(archive.read_bytes())
    assert (output/'SHA256SUMS').read_text() == f'{checksum}  {archive.name}\n'
    sums = ''.join(f'{sha((project/n).read_bytes())}  {n}\n' for n in sorted(names)).encode()
    assert (output/'MANIFEST.sha256').read_bytes() == sums
    with tarfile.open(archive,'r:gz') as tar:
        assert tar.extractfile('MANIFEST.sha256').read() == sums
        assert tar.extractfile('VERSION').read() == f'{version}\n'.encode()
        assert tar.extractfile('MANIFEST').read() == (project/'MANIFEST').read_bytes()
    (consumer/'skills.in/rules.lock').write_text(
        f'version = {version}\nrepository = example/rules\nasset = {archive.name}\n'
        f'sha256 = {checksum}\nmanifest_sha256 = {sha(sums)}\n')
    return archive


archive = release(VERSION,first)
pin = first/'skills.in/rules.lock'
shutil.copy(pin,second/'skills.in')
rules = cache/('skill-rules-v'+VERSION)
cmd = command(first,'rules',archive)
for args in ([],cmd[1:-1],cmd[1:]+['--local'],cmd[1:]+['--name','rules'],
             cmd[1:]+['extra'],['--root','','--name','rules','--archive','x']):
    run([installer,*args],'usage')
run(command(first,'../rules',archive),'invalid bundle name')
run(command(first,'missing',archive),'skills.in/missing.lock')
badpin = first/'skills.in/bad.lock'
badpin.write_text('version = secret\n')
run(command(first,'bad',archive),'incomplete pin')
run(cmd,'override',LLM_RULES_DIR=str(tree))
run(cmd,'absolute HOME',HOME='relative')
run(cmd,'overlaps',HOME=str(first))
run(command(first,'rules',scratch/'missing'),'source archive')
unsafe = scratch/'unsafe'
unsafe.symlink_to(archive)
run(command(first,'rules',unsafe),'unsafe source')
unsafe.unlink()
unsafe.symlink_to(archive.parent)
run(command(first,'rules',unsafe/archive.name),'linked archive directory')
unsafe.unlink()
os.mkfifo(unsafe)
run(command(first,'rules',unsafe),'unsafe source')
unsafe.unlink()
assert not (home/'.cache').exists()
(home/'.cache').symlink_to(first)
run(cmd,'unsafe cache')
(home/'.cache').unlink()

before = [snapshot(p) for p in (tree,first,second)]
assert run(cmd) == answer(rules)
check(first,'rules',rules)
expected = set(names) | {'MANIFEST','MANIFEST.sha256','VERSION','bundle.tar.gz'}
assert {str(p.relative_to(rules)) for p in rules.rglob('*') if p.is_file()} == expected
for name in [*names,'MANIFEST']:
    assert (rules/name).read_bytes() == (project/name).read_bytes()
for name in ('MANIFEST.sha256','VERSION'):
    assert (rules/name).read_bytes() == (archive.parent/name).read_bytes()
assert (rules/'bundle.tar.gz').read_bytes() == archive.read_bytes()
for path in [home/'.cache',cache,rules,*rules.rglob('*')]:
    executable = path.is_dir() or path == rules/'bin/harness-launch.sh' or (
        path.parent == rules/'scripts' and path.suffix == '.sh')
    assert stat.S_IMODE(path.stat().st_mode) == (0o700 if executable else 0o600), path
for name in ('profile-resolve.sh','rules-compose.sh'):
    args = ['--root',first,'--role','implementor','--route','code']
    assert run([rules/'scripts'/name,*args]) == run([project/'scripts'/name,*args])
warm = snapshot(cache)
assert run(command(second,'rules',archive)) == answer(rules)
assert snapshot(cache) == warm and [snapshot(p) for p in (tree,first,second)] == before
run(command(first,'rules',archive.parent/'VERSION'),'source archive digest')
assert snapshot(cache) == warm
archive.unlink()
check(second,'rules',rules)
run(cmd,'missing or unreadable')
new = release('2026-12-08.2',second)
assert run(command(second,'rules',new)) == answer(cache/'skill-rules-v2026-12-08.2')
check(first,'rules',rules)

# Publisher-style ./ members, three-field pins, permissions and occupied versions.
guide = fixture(scratch/'publisher',first,'guidance')
guide_cmd = command(first,'guidance',guide/'bundle.tar.gz')
installed = cache/('skill-guidance-v'+VERSION)
installed.symlink_to(guide)
run(guide_cmd,'unsafe occupied')
installed.unlink()
installed.touch()
run(guide_cmd,'unsafe occupied')
installed.unlink()
assert run(guide_cmd) == answer(installed)
check(first,'guidance',installed)
module = installed/'guidance/00-principles.md'
module.write_text('damaged')
damaged = snapshot(installed)
run(guide_cmd,'installed payload')
assert snapshot(installed) == damaged
module.unlink()
run(guide_cmd,'installed inventory')

name = 'example-2'
dest = cache/f'skill-{name}-v{VERSION}'
payload = {'scripts/unrun.sh': b'#!/bin/sh\ntouch executed\n', 'data': b'first'}
source = fixture(scratch/'publisher',first,name,payload)
alternate = fixture(scratch/'other publisher',second,name,{'data':b'second'})
localpin = first/'skills.in'/f'{name}.lock'
primary = command(first,name,source/'bundle.tar.gz')
conflict = command(second,name,alternate/'bundle.tar.gz')
for kind in (tarfile.SYMTYPE,tarfile.LNKTYPE,tarfile.FIFOTYPE):
    member = tarfile.TarInfo('unsafe')
    member.type = kind
    pack(source,localpin,extra=[member])
    run(primary,'unsupported archive member')
pack(source,localpin,extra=[tarfile.TarInfo('../escape')])
run(primary,'unsafe payload path')
pack(source,localpin,replace={'data':b'wrong'})
run(primary,'archive payload digest mismatch')
assert not dest.exists() and not list(cache.glob('.stage-*')) and not (cache/'escape').exists()
(source/'scripts/unrun.sh').chmod(0o7755)
pack(source,localpin)
foreign = cache/'.stage-foreign'
foreign.mkdir()
(foreign/'keep').write_text('preserve')
preserved = [snapshot(p) for p in (foreign,source,alternate,rules)]

# Only a scratch copy of the verifier pauses at the end of staged verification.
# Pipes bound the rendezvous without timing races or production test switches.
paused = scratch/'coordinated'
(paused/'tools').mkdir(parents=True)
(paused/'scripts').mkdir()
shutil.copy(installer,paused/'tools')
helper = paused/'scripts/bundle_verify.py'
shutil.copy(project/'scripts/bundle_verify.py',helper)
with helper.open('a') as out:
    out.write('''
original_verify = verify
def verify(root, fields):
    original_verify(root, fields)
    if root.name.startswith('.stage-'):
        os.write(int(os.environ['READY']), b'1')
        if os.read(int(os.environ['RESUME']), 1) != b'1':
            raise Failure('fixture disconnected')
''')


@contextmanager
def waiting(args):
    ready, writer = os.pipe()
    reader, resume = os.pipe()
    proc = subprocess.Popen([paused/'tools'/installer.name,*args[1:]], cwd=first,
                            env={**env,'READY':str(writer),'RESUME':str(reader)},
                            pass_fds=(writer,reader), stdout=subprocess.PIPE,
                            stderr=subprocess.PIPE, stdin=subprocess.DEVNULL)
    os.close(writer)
    os.close(reader)
    try:
        assert select.select([ready],[],[],10)[0] and os.read(ready,1) == b'1', 'stage not ready'
        assert not dest.exists()
        yield proc,resume
    finally:
        os.close(ready)
        os.close(resume)
        if proc.poll() is None:
            proc.kill()
        proc.wait(timeout=5)


with waiting(primary) as (proc, resume):
    proc.terminate()
    stdout, stderr = proc.communicate(timeout=10)
    assert proc.returncode and not stdout and b'interrupted' in stderr
assert not dest.exists() and list(cache.glob('.stage-*')) == [foreign]
saved = localpin.read_bytes()
with waiting(primary) as (proc, resume):
    localpin.write_bytes(b'# changed\n'+saved)
    os.write(resume,b'1')
    stdout, stderr = proc.communicate(timeout=10)
    assert proc.returncode and not stdout and b'pin changed' in stderr
localpin.write_bytes(saved)
assert not dest.exists() and list(cache.glob('.stage-*')) == [foreign]

# Both installers have verified private stages before either may publish.
for contender in (primary,conflict):
    with waiting(primary) as (a,ra), waiting(contender) as (b,rb):
        os.write(ra,b'1')
        os.write(rb,b'1')
        results = [(p,p.communicate(timeout=10)) for p in (a,b)]
        winners = [p for p,output in results if p.returncode == 0 and output == answer(dest)]
        assert len(winners) == (2 if contender == primary else 1), results
        if contender == primary:
            check(first,name,dest)
            assert stat.S_IMODE((dest/'scripts/unrun.sh').stat().st_mode) == 0o700
            previous = snapshot(dest)
            run(conflict,'archive digest mismatch')
            assert snapshot(dest) == previous
            dest.rename(scratch/'completed identical installation')
        else:
            loser, = [(p,output) for p,output in results if p not in winners]
            assert loser[0].returncode and not loser[1][0] and b'archive digest mismatch' in loser[1][1]
            check(first if a in winners else second,name,dest)
assert [snapshot(p) for p in (foreign,source,alternate,rules)] == preserved
assert list(cache.glob('.stage-*')) == [foreign]
assert not (first/'executed').exists()
for consumer in (first,second):
    assert all(p.is_file() and p.suffix == '.lock' for p in (consumer/'skills.in').iterdir())
PY
cleanup_scratch_dir
pass_test "$TEST_NAME"
