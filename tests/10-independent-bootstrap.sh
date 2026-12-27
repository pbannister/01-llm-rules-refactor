#!/bin/sh
set -eu
. "$(dirname "$0")/lib/test_helpers.sh"
setup_scratch_dir
python3 -I -B - "$PROJECT_ROOT" "$DIRECTORY_SCRATCH" <<'PY'
from pathlib import Path
import os, select, shutil, stat, subprocess, sys

project, scratch = map(Path, sys.argv[1:])
sys.path.insert(0, str(project/'tests/lib'))
from bundle_fixture import install, pack, sha, VERSION

home = scratch/'private home'
home.mkdir()
source = scratch/'reviewed sources'
installer = source/'tools/bootstrap-install.sh'
entry = source/'tools/harness-bootstrap.py'
helper = source/'scripts/bundle_verify.py'
for path in (installer,entry,helper):
    path.parent.mkdir(parents=True,exist_ok=True)
    shutil.copy(project/path.relative_to(source),path)
original = entry.read_bytes()
verifier = helper.read_bytes()
binary = home/'.local/bin/harness-launch'
witness = scratch/'delegation witness'
env = {'HOME':str(home), 'PATH':os.environ['PATH'], 'LC_ALL':'C', 'WITNESS':str(witness)}


def snapshot(*roots):
    result = {}
    for root in roots:
        for p in [root,*root.rglob('*')]:
            info = p.lstat()
            data = os.readlink(p) if p.is_symlink() else p.read_bytes() if p.is_file() else None
            result[p] = (info.st_ino,info.st_mtime_ns,info.st_mode,data)
    return result


def run(args, error=None, cwd=scratch, **extra):
    result = subprocess.run(args, cwd=cwd, env={**env,**extra}, stdin=subprocess.DEVNULL,
                            capture_output=True, timeout=15)
    if error:
        assert result.returncode and not result.stdout and error.encode() in result.stderr, result
        assert str(scratch).encode() not in result.stderr and b'Traceback' not in result.stderr
    else:
        assert not result.returncode and not result.stderr, result
    assert not witness.exists(), 'unexpected code execution'
    return result.stdout


def setup(mode, error=None, **extra):
    return run(['sh',installer,mode],error,**extra)


def check_version(expected):
    assert run([binary,'--version'],HOME='',PATH='') == f'harness-launch {expected}\n'.encode()


for args in ([],['--update'],['--install','--upgrade'],['--upgrade','--upgrade']):
    run(['sh',installer,*args],'usage')
setup('--install','absolute HOME',HOME='relative')
setup('--upgrade','no installed')
assert setup('--install') == b'installed harness-launch 1.0.0\n'
assert stat.S_IMODE(binary.stat().st_mode) == 0o700
check_version('1.0.0')
unrelated = binary.with_name('keep')
unrelated.write_text('unrelated')
before = snapshot(binary,unrelated)
assert setup('--install') == b'unchanged harness-launch 1.0.0\n'
assert snapshot(binary,unrelated) == before
entry.write_bytes(original+b'\n# changed release\n')
setup('--upgrade','same bootstrap version')
entry.write_bytes(original.replace(b"'1.0.0'",b"'0.9.0'"))
setup('--upgrade','downgrade')
helper.unlink()
setup('--upgrade','reviewed sources')
helper.symlink_to(project/'scripts/bundle_verify.py')
setup('--upgrade','unsafe source')
helper.unlink()
helper.write_bytes(verifier)
assert snapshot(binary,unrelated) == before
for path in (binary, binary.parent, home/'.local'):
    saved = path.rename(scratch/'saved')
    path.symlink_to(saved)
    setup('--install','unsafe installation')
    path.unlink()
    saved.rename(path)
binary.parent.chmod(0o777)
setup('--install','unsafe installation directory')
binary.parent.chmod(0o700)
binary.unlink()
binary.write_text('#!/bin/sh\ntouch "$WITNESS"\n')
binary.chmod(0o700)
setup('--upgrade','unrecognized')
assert binary.read_text().startswith('#!/bin/sh')
binary.unlink()
assert setup('--install') == b'installed harness-launch 0.9.0\n'
old = snapshot(binary)
entry.write_bytes(original)
setup('--install','occupied')
helper.write_bytes(verifier+b'\nraise RuntimeError("broken fixture")\n')
setup('--upgrade','staged bootstrap validation failed')
assert snapshot(binary) == old
check_version('0.9.0')
helper.write_bytes(verifier)
assert setup('--upgrade') == b'upgraded harness-launch 1.0.0\n'
assert not list(binary.parent.glob('.bootstrap-*')) and unrelated.read_text() == 'unrelated'
check_version('1.0.0')

# A separate scratch installation supplies a bounded rendezvous just after verification.
# No scheduling hooks are present in the shipped bootstrap or the verifier.
paused = scratch/'paused home'
paused.mkdir()
helper.write_bytes(verifier+b'''
original_verify = verify
def verify(root, fields):
    original_verify(root, fields)
    os.write(int(os.environ['READY']),b'1')
    if os.read(int(os.environ['RESUME']),1) != b'1':
        raise Failure('fixture disconnected')
''')
setup('--install',HOME=str(paused))
entry.write_text('raise RuntimeError("changed checkout")\n')
check_version('1.0.0')
shutil.rmtree(source)
check_version('1.0.0')

launcher = 'bin/harness-launch.sh'
protocol = 'scripts/launcher-protocol.txt'
program = b'''#!/bin/sh
set -eu
printf '%s\\n' "$$" >"$WITNESS"
printf '%s\\0' "$PWD" "$0" "$@"
printf 'launcher stderr\\n' >&2
/bin/cat
exit "$RESULT"
'''
trap = b'from pathlib import Path\nimport os\nPath(os.environ["WITNESS"]).touch()\n'
valid = {launcher:program, protocol:b'1\n', 'docs/data':b'payload\n',
         'scripts/bundle_verify.py':trap, 'scripts/bundle-resolve.sh':b'touch "$WITNESS"\n'}


def populate(label, payload, executable=True):
    root = scratch/label
    root.mkdir()
    (root/'bundle_verify.py').write_bytes(trap)
    (root/'sitecustomize.py').write_bytes(trap)
    (root/'AGENTS.md').write_text('consumer parsing belongs to the launcher\n')
    pub = install(root/'publisher', root, 'rules', payload)
    if executable and launcher in payload:
        (pub/launcher).chmod(0o755)
        pack(pub,root/'skills.in/rules.lock')
    local_home = scratch/(label+' home')
    local_home.mkdir()
    out = run([project/'tools/bundle-install.sh','--root',root,'--name','rules',
               '--archive',pub/'bundle.tar.gz'], HOME=str(local_home))
    return root,local_home,Path(out.decode().strip())


def reject(root, local_home, reason, args=('status',), **extra):
    before = snapshot(root,local_home,binary)
    run([binary,*args],reason,cwd=root,HOME=str(local_home),PYTHONPATH=str(root),**extra)
    assert before == snapshot(root,local_home,binary)


root, local_home, rules = populate('consumer with spaces',valid)
alias = scratch/'link to project'
alias.symlink_to(root)
selector = ['--project',str(root)]
pin = root/'skills.in/rules.lock'
original_pin = pin.read_bytes()


def dispatch(args, expected, cwd, result=0, **extra):
    before = snapshot(root,local_home,binary)
    payload = b'interactive input\nsecond line\n'
    config = {**env,'HOME':str(local_home),'PYTHONPATH':str(root),'RESULT':str(result),**extra}
    with subprocess.Popen([binary,*args],cwd=cwd,env=config,stdin=subprocess.PIPE,
                          stdout=subprocess.PIPE,stderr=subprocess.PIPE) as proc:
        try:
            stdout,stderr = proc.communicate(payload,timeout=10)
        finally:
            if proc.poll() is None:
                proc.kill()
        assert proc.returncode == result and stderr == b'launcher stderr\n', (stdout,stderr)
        assert witness.read_text() == f'{proc.pid}\n'
        witness.unlink()
    path = Path(extra.get('LLM_RULES_DIR',rules))/launcher
    assert stdout == b''.join(os.fsencode(a)+b'\0' for a in [root,path,*expected])+payload
    assert before == snapshot(root,local_home,binary)


dispatch(['status'],['status',*selector],root)
literals = ['--','space here','', '$HOME', '*', 'a;b', 'line\nbreak']
dispatch(['status',*literals],['status',*selector,*literals],root,23)
dispatch(['--dry-run','--project',alias.name,'--role','planner'],
         ['--dry-run',*selector,'--role','planner'],scratch)
for args in (['--project'],['--project',''],['--project','--role'],['--project','.','--project','.'],
             ['--project=.'],['--root','.'],['-p','.'],['--','--project','.']):
    reject(root,local_home,'project',args)
override = scratch/'explicit rules'
shutil.copytree(rules,override)
dispatch(['status'],['status',*selector],root,LLM_RULES_DIR=str(override))
reject(root,local_home,'override',LLM_RULES_DIR='relative')
(override/'docs/data').write_text('changed')
reject(root,local_home,'payload digest',LLM_RULES_DIR=str(override))
pin.unlink()
reject(root,local_home,'skills.in/rules.lock')
pin.write_text('unknown = bad\n')
reject(root,local_home,'pin field')
pin.write_bytes(original_pin)
moved = rules.rename(scratch/'moved')
reject(root,local_home,'cache')
rules.symlink_to(moved)
reject(root,local_home,'unsafe')
rules.unlink()
moved.rename(rules)
for name,reason in [('bundle.tar.gz','archive digest'),('MANIFEST','metadata'),
                    ('MANIFEST.sha256','metadata'),('VERSION','metadata'),
                    ('docs/data','payload digest'),(protocol,'payload digest'),(launcher,'payload digest')]:
    path = rules/name
    data = path.read_bytes()
    path.write_bytes(data+b'changed')
    reject(root,local_home,reason)
    path.write_bytes(data)
dispatch(['status'],['status',*selector],root)

for label,decl in [('absent',None),('invalid',b'1'),('extra',b'1\n2\n'),('future',b'2\n')]:
    payload = dict(valid)
    if decl is None:
        del payload[protocol]
    else:
        payload[protocol] = decl
    other,other_home,_ = populate(label,payload)
    reject(other,other_home,'upgrade')
other,other_home,_ = populate('no launcher',{protocol:b'1\n'})
reject(other,other_home,'missing launcher')
other,other_home,_ = populate('no execute',valid,False)
reject(other,other_home,'not executable')

# The scheduled pin edit must be detected after otherwise successful verification.
ready, writer = os.pipe()
reader, resume = os.pipe()
proc = subprocess.Popen([paused/'.local/bin/harness-launch','status'],cwd=root,
                        env={**env,'HOME':str(local_home),'READY':str(writer),'RESUME':str(reader)},
                        pass_fds=(writer,reader),stdin=subprocess.DEVNULL,
                        stdout=subprocess.PIPE,stderr=subprocess.PIPE)
os.close(writer)
os.close(reader)
try:
    assert select.select([ready],[],[],10)[0] and os.read(ready,1) == b'1'
    pin.write_bytes(b'# changed\n'+original_pin)
    os.write(resume,b'1')
    stdout,stderr = proc.communicate(timeout=10)
    assert proc.returncode and not stdout and b'pin changed' in stderr and not witness.exists()
finally:
    os.close(ready)
    os.close(resume)
    if proc.poll() is None:
        proc.kill()
    proc.wait(timeout=5)
    pin.write_bytes(original_pin)

# Build and install the actual current distribution with its unmodified inventory.
tree = scratch/'development tree'
for name in [*(project/'MANIFEST').read_text().splitlines(),'MANIFEST','tools/rules-bundle.sh']:
    dest = tree/name
    dest.parent.mkdir(parents=True,exist_ok=True)
    shutil.copy(project/name,dest)
run([tree/'tools/rules-bundle.sh','--version',VERSION])
output = tree/'bundles.out'/('v'+VERSION)
asset = output/f'project-rules-v{VERSION}.tar.gz'
consumer = scratch/'development consumer'
(consumer/'skills.in').mkdir(parents=True)
(consumer/'skills.in/rules.lock').write_text(f'version = {VERSION}\nsha256 = {sha(asset.read_bytes())}\n'
                                             f'manifest_sha256 = {sha((output/"MANIFEST.sha256").read_bytes())}\n')
run([project/'tools/bundle-install.sh','--root',consumer,'--name','rules','--archive',asset])
run([project/'scripts/bundle-resolve.sh','--root',consumer,'--verify','rules'])
shutil.copy(project/'tests/fixtures/code-standard/AGENTS.md',consumer)
assert run([binary,'check','--route','code','--role','implementor'],cwd=consumer) == (
    b'SCHEMA=1\nLAUNCHER_PROTOCOL=1\nPROFILE=code-standard\nROUTE=code\nROLE=implementor\n'
    b'ROLE_MODULE=prompts/prompts-roles/20-rules-implementor.md\nMODEL_TIER=reasoning\n'
    + f'RULES_VERSION={VERSION}\n'.encode())
PY
cleanup_scratch_dir
pass_test "$TEST_NAME"
