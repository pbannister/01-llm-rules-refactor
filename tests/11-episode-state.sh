#!/bin/sh
set -eu
. "$(dirname "$0")/lib/test_helpers.sh"
setup_scratch_dir
python3 -I -B - "$PROJECT_ROOT" "$DIRECTORY_SCRATCH" <<'PY'
from pathlib import Path
import os, shutil, subprocess, sys, socket
os.umask(0o077)

project, scratch = map(Path,sys.argv[1:])
writer=project/'scripts/episode-state.sh'
reader=project/'scripts/episode-read.sh'
env=dict(PATH=os.defpath, HOME=str(scratch), GIT_CONFIG_NOSYSTEM='1', GIT_CONFIG_GLOBAL='/dev/null')
repo=scratch/'repo'
repo.mkdir()
def git(*args):
    return subprocess.check_output(['git','-c','core.hooksPath=/dev/null','-c','commit.gpgSign=false',
        '-c','user.name=Fixture','-c','user.email=fixture@example.invalid',*args],cwd=repo,env=env,timeout=10)
git('init','-q','--template=')
git('commit','-q','--allow-empty','-m','fixture')
head=git('rev-parse','HEAD')
task='prompts/tasks/a b=c.md'
record='records/r.md'
base='1234567'
work='abcdef0'
pending='PENDING'
na='NOT_APPLICABLE'

def setup(label):
    global root,state,expected,revision
    root=scratch/label
    git('worktree','add','-q','--detach',root,'HEAD')
    (root/'AGENTS.md').write_text('---\nschema: 1\nprofile: code-standard\noverrides:\n  state_dir: local state\n---\n')
    state=root/'local state/active-episode.env'
    expected={}
    revision=0

def command(op,*options):
    args=[writer,op,'--root',root,'--id','demo','--revision',str(revision)]
    if op!='start' and expected:
        args+=['--phase',expected['PHASE']]
        if 'WRITE_PASS' in expected:
            args+=['--pass',expected['WRITE_PASS']]
    return args+list(options)

def invoke(args,ok=True):
    result=subprocess.run(args,env=env,cwd=root,capture_output=True,timeout=10,stdin=subprocess.DEVNULL)
    if ok:
        assert not result.returncode and not result.stderr,result
    else:
        assert result.returncode and not result.stdout and result.stderr.startswith(b'episode-state:'),result
        assert b'Traceback' not in result.stderr and str(scratch).encode() not in result.stderr
    return result.stdout

def reject(*args):
    before=state.read_bytes()
    invoke(command(*args),False)
    assert state.read_bytes()==before

def step(op,*args,**changes):
    global revision
    output=invoke(command(op,*args))
    if changes.get('PHASE')=='record':
        expected.pop('WRITE_PASS',None)
    revision+=1
    expected.update(changes,REVISION=str(revision))
    if op in ('start','retry','advance') and changes.get('STATUS')!='COMPLETE':
        expected.update(STATUS='ACTIVE',WORKER_RESULT=pending,GATE_RESULT=pending,
                        TEST_RESULT=pending if expected['PHASE']=='implement' else na)
    raw=state.read_bytes()
    assert state.stat().st_mode & 0o777 == 0o600
    assert dict(x.split('=',1) for x in raw.decode().splitlines())==expected,(expected,raw)
    assert output==''.join(f'{k}={expected[k]}\n' for k in ('EPISODE_ID','REVISION','PHASE','STATUS')).encode()
    assert invoke([reader,'status','--root',root])==raw+b'TEST_POLICY=ENABLED\n'

def verify():
    result=na if expected['PHASE']=='plan' else 'PASSED'
    step('worker','--result',result,WORKER_RESULT=result)
    if expected['PHASE']=='implement':
        reject('gate','--result','PASSED','--test','FAILED')
        step('gate','--result','PASSED','--test','DISABLED',STATUS='VERIFIED',GATE_RESULT='PASSED',TEST_RESULT='DISABLED')
    else:
        step('gate','--result','PASSED',STATUS='VERIFIED',GATE_RESULT='PASSED')

def finish():
    verify()
    step('pause',STATUS='AWAITING_RECORD_COMMIT')
    reject('advance','--commit',expected['RECORD_BASE'])
    step('advance','--commit','9876543',STATUS='COMPLETE')
    reject('cancel')

for route in ('code','documentation','mixed'):
    setup(route)
    step('start','--route',route,'--task',task,EPISODE_ID='demo',PHASE='plan',EPISODE_TYPE=route,ACTIVE_TASK_FILE=task)
    reject('gate','--result','PASSED')
    reject('worker','--result','PASSED','--result','FAILED')
    reject('advance','--baseline',base)
    verify()
    if route!='mixed':
        step('pause',STATUS='AWAITING_BASELINE')
    if route!='documentation':
        step('advance','--baseline',base,PHASE='implement',BASE_COMMIT=base)
        step('block',STATUS='BLOCKED')
        reject('retry','--revalidated','no')
        step('retry','--revalidated','yes')
        step('worker','--result','FAILED',STATUS='FAILED',WORKER_RESULT='FAILED')
        step('retry','--revalidated','yes')
        step('worker','--result','PASSED',WORKER_RESULT='PASSED')
        step('gate','--result','FAILED','--test','PASSED',GATE_RESULT='FAILED',STATUS='FAILED',TEST_RESULT='PASSED')
        step('retry','--revalidated','yes')
        verify()
        reject('advance','--commit',work,'--record',record)
        step('pause',STATUS='AWAITING_WORK_COMMIT')
        reject('advance','--commit',base,'--record',record)
    if route!='code':
        flag,ref=('--baseline',base) if route=='documentation' else ('--commit','deaf123')
        step('advance',flag,ref,'--target','doc.md',PHASE='write',BASE_COMMIT=base,WRITE_BASE=ref,
             WRITE_PASS='1',TARGET_FILE='doc.md')
        verify()
        reject('pause')
        step('advance',WRITE_PASS='2')
        verify()
        step('pause',STATUS='AWAITING_WORK_COMMIT')
        for key in ('WRITE_BASE','TARGET_FILE'):
            del expected[key]
    step('advance','--commit',work,'--record',record,PHASE='record',RECORD_TYPE='outcome',
         ACTIVE_RECORD_FILE=record,WORK_COMMIT=work,RECORD_BASE=work)
    finish()
    if route=='code':
        first=state
        preserved=state.read_bytes()
for kind in ('incident','handoff'):
    setup(kind)
    step('start','--route','code','--kind',kind,'--baseline',base,'--record',record,
         EPISODE_ID='demo',EPISODE_TYPE='code',PHASE='record',RECORD_TYPE=kind,RECORD_BASE=base,ACTIVE_RECORD_FILE=record)
    finish()
assert first.read_bytes()==preserved and git('rev-parse','HEAD')==head

setup('legacy')
state.parent.mkdir()
expected=dict(EPISODE_ID='demo',EPISODE_TYPE='code',PHASE='plan',STATUS='BLOCKED',ACTIVE_TASK_FILE=task)
state.write_text(''.join(f'{k}={v}\n' for k,v in expected.items()))
reject('cancel')
step('retry','--revalidated','yes')
step('cancel',STATUS='CANCELLED')
reject('retry','--revalidated','yes')
state.write_text('bad\n')
reject('cancel')
state.unlink()
state.symlink_to(first)
reject('cancel')
state.unlink()
state.parent.chmod(0o777)
invoke(command('start','--route','code','--task',task),False)
state.parent.chmod(0o700)

setup('race')
def race(args):
    processes=[subprocess.Popen(args,env=env,cwd=root,stdin=subprocess.DEVNULL,stdout=subprocess.PIPE,
                                stderr=subprocess.PIPE) for _ in range(2)]
    try:
        results=[p.communicate(timeout=12) for p in processes]
        assert sorted(p.returncode for p in processes)==[0,1],results
        assert [bool(out) for out,err in results].count(True)==1
    finally:
        for p in processes:
            if p.poll() is None:
                p.kill()
            p.wait(timeout=3)

race(command('start','--route','code','--task',task))
expected={'PHASE':'plan'}
revision=1
race(command('worker','--result','PASSED'))
reject('block')
revision=2
before=state.read_bytes()
assert b'REVISION=2\n' in before
foreign=state.with_name('.episode-other')
foreign.write_text('keep')
(root/'product').write_text('preserve')

# Pause only the scratch reader at candidate validation via a bounded local socket.
tools=scratch/'tools'
tools.mkdir()
for file in (writer,reader,reader.with_name('manifest-parse.sh')):
    shutil.copy(file,tools)
copy=tools/reader.name
copy.write_text(copy.read_text().replace('file=./$state/', '''if [ -n "$candidate" ]; then
    python3 -I -B -c 'import socket; s=socket.socket(socket.AF_UNIX); s.settimeout(5); s.connect("sync"); assert s.recv(1)==b"1"'
fi
file=./$state/'''))
os.chdir(root)
for scenario in ('interrupt','config','invalid'):
    with socket.socket(socket.AF_UNIX) as server:
        Path('sync').unlink(missing_ok=True)
        server.bind('sync')
        server.listen()
        server.settimeout(8)
        proc=subprocess.Popen([tools/writer.name,*command('gate','--result','PASSED')[1:]],cwd=root,
              env=env,stdout=subprocess.PIPE,stderr=subprocess.PIPE)
        config=root/'AGENTS.md'
        original=config.read_bytes()
        try:
            with server.accept()[0] as conn:
                assert invoke([reader,'status','--root',root])==before+b'TEST_POLICY=ENABLED\n'
                if scenario=='interrupt':
                    proc.terminate()
                elif scenario=='config':
                    config.write_bytes(original+b'changed\n')
                else:
                    stage,=set(state.parent.glob('.episode-*'))-{foreign}
                    stage.write_text('invalid\n')
                conn.sendall(b'1')
                out,err=proc.communicate(timeout=10)
                assert proc.returncode and not out and err,(out,err)
        finally:
            if proc.poll() is None:
                proc.kill()
            proc.wait(timeout=3)
            config.write_bytes(original)
        assert state.read_bytes()==before and set(state.parent.iterdir())=={state,foreign}
assert foreign.read_text()=='keep' and (root/'product').read_text()=='preserve'
PY
cleanup_scratch_dir
pass_test "$TEST_NAME"
