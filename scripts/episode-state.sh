#!/bin/sh
# Internal: OP --root DIR --id ID --revision N [--phase PHASE [--pass PASS]]
# start --route TYPE (--task PATH | --kind KIND --record PATH --baseline ID [--evidence ID])
# worker --result RESULT | gate --result RESULT [--test RESULT] | block | pause | cancel
# advance [--baseline ID | --commit ID] [--target PATH | --record PATH] | retry --revalidated yes
# finish --worker PASSED|NOT_APPLICABLE --result PASSED|FAILED [--test RESULT] | archive
set -eu
exec python3 -I -B -S -X utf8 - "$0" "$@" <<'PY'
import fcntl, os, re, signal, stat, subprocess, sys, tempfile
from pathlib import Path

scripts = Path(sys.argv[1]).resolve().parent


def require(ok, reason='illegal transition'):
    if not ok:
        sys.exit('episode-state: '+reason)


def take(key):
    require(key in args, 'missing required option')
    return args.pop(key)


def helper(name, *params):
    p = subprocess.run(['sh', scripts/name, *params, '--root', root], stdin=subprocess.DEVNULL,
                       capture_output=True, timeout=15)
    require(not p.returncode and not p.stderr and p.stdout, name+' validation failed')
    return dict(line.split('=',1) for line in p.stdout.decode().rstrip('\n').split('\n'))


def reset(s):
    s.update(STATUS='ACTIVE', WORKER_RESULT='PENDING', GATE_RESULT='PENDING',
             TEST_RESULT='PENDING' if s['PHASE']=='implement' else 'NOT_APPLICABLE')


def commit(key, *exclude):
    value = take(key)
    require(re.fullmatch('[0-9a-fA-F]{7,40}',value) and value.strip('0')
            and value.lower() not in {x.lower() for x in exclude}, 'invalid or unchanged commit')
    return value


def advance(s, phase, status):
    if phase == 'plan':
        require(status in ('VERIFIED','AWAITING_BASELINE'))
        s['BASE_COMMIT'] = commit('baseline')
        if s['EPISODE_TYPE']=='documentation':
            s.update(PHASE='write',WRITE_PASS='1',WRITE_BASE=s['BASE_COMMIT'],TARGET_FILE=take('target'))
        else:
            s['PHASE'] = 'implement'
    elif phase == 'write' and s['WRITE_PASS']=='1':
        require(status=='VERIFIED')
        s['WRITE_PASS']='2'
    elif phase == 'record':
        require(status=='AWAITING_RECORD_COMMIT' and 'REVISION' in s)
        commit('commit',s['RECORD_BASE'],s.get('BASE_COMMIT',''))
        s['STATUS']='COMPLETE'
        return
    else:
        require(status=='AWAITING_WORK_COMMIT')
        work = commit('commit',s['BASE_COMMIT'],s.get('WRITE_BASE',''))
        if phase=='implement' and s['EPISODE_TYPE']=='mixed':
            s.update(PHASE='write',WRITE_PASS='1',WRITE_BASE=work,TARGET_FILE=take('target'))
        else:
            for key in ('WRITE_BASE','WRITE_PASS','TARGET_FILE','WRITE_MODE','REVIEW_DIGEST'):
                s.pop(key,None)
            s.update(PHASE='record',RECORD_TYPE='outcome',ACTIVE_RECORD_FILE=take('record'),
                     WORK_COMMIT=work,RECORD_BASE=work)
    if 'writing' in args:
        require(phase in ('plan','implement') and s['PHASE']=='write' and take('writing')=='split')
        s['WRITE_MODE']='split'
    reset(s)


def transition(s):
    if op=='start':
        require(not s and revision=='0','occupied state or invalid initial revision')
        s.update(EPISODE_ID=identity, EPISODE_TYPE=take('route'))
        if 'kind' in args:
            kind=take('kind')
            require(kind in ('incident','handoff'))
            s.update(PHASE='record',RECORD_TYPE=kind,RECORD_BASE=commit('baseline'),
                     ACTIVE_RECORD_FILE=take('record'))
            if kind=='incident' and 'evidence' in args:
                s['EVIDENCE_COMMIT']=commit('evidence')
        else:
            s.update(PHASE='plan',ACTIVE_TASK_FILE=take('task'))
        reset(s)
        return
    require(s and s['EPISODE_ID']==identity and s.get('REVISION','0')==revision,'stale episode or revision')
    phase,status=s['PHASE'],s['STATUS']
    require(take('phase')==phase and (phase!='write' or take('pass')==s['WRITE_PASS']), 'stale phase or pass')
    require(status not in ('CANCELLED','COMPLETE'),'terminal episode')
    require('REVISION' in s or op in ('retry','advance'),'ambiguous legacy evidence')
    if op=='advance':
        advance(s,phase,status)
    elif op=='review':
        require(status=='ACTIVE' and s['WORKER_RESULT']=='PENDING' and 'REVIEW_DIGEST' not in s)
        require((s.get('WRITE_MODE')=='split' and s.get('WRITE_PASS')=='2') or s.get('RECORD_TYPE')=='outcome')
        s['REVIEW_DIGEST']=take('digest')
    elif op=='retry':
        require(status in ('BLOCKED','FAILED') and take('revalidated')=='yes')
        reset(s)
    elif op=='cancel':
        s['STATUS']='CANCELLED'
    elif op=='pause':
        require(status=='VERIFIED' and s.get('WRITE_PASS')!='1')
        s['STATUS']={'plan':'AWAITING_BASELINE','record':'AWAITING_RECORD_COMMIT'}.get(phase,'AWAITING_WORK_COMMIT')
    else:
        require(status=='ACTIVE')
        if op=='block':
            s['STATUS']='BLOCKED'
        elif op=='worker':
            require(s['WORKER_RESULT']=='PENDING')
            result=take('result')
            require(result in ('PASSED','FAILED') or (phase=='plan' and result=='NOT_APPLICABLE'))
            s['WORKER_RESULT']=result
            if result=='FAILED':
                s['STATUS']='FAILED'
        elif op in ('gate','finish'):
            if s.get('WRITE_MODE')=='split' and s['WRITE_PASS']=='2':
                require('REVIEW_DIGEST' in s)
            if op=='finish':
                require(s['WORKER_RESULT']=='PENDING')
                s['WORKER_RESULT']=take('worker')
            require(s['WORKER_RESULT'] in ('PASSED','NOT_APPLICABLE'))
            result=take('result')
            require(result in ('PASSED','FAILED'))
            s.update(GATE_RESULT=result,STATUS='VERIFIED' if result=='PASSED' else 'FAILED')
            if phase=='implement':
                s['TEST_RESULT']=take('test')
        else:
            require(False,'unknown operation')


def configuration():
    file=root/'AGENTS.md'
    if not file.exists():
        file=root/'AGENT.md'
    config=helper('manifest-parse.sh')
    return config['STATE_DIR'],file,file.read_bytes()


def storage(relative):
    path=root
    for part in Path(relative).parts:
        path/=part
        if op=='start':
            path.mkdir(mode=0o700,exist_ok=True)
        info=path.lstat()
        require(stat.S_ISDIR(info.st_mode) and info.st_uid==os.geteuid() and not info.st_mode & 0o022,
                'unsafe state directory')
    return path


def current(file):
    try:
        info=file.lstat()
    except FileNotFoundError:
        return None
    require(stat.S_ISREG(info.st_mode) and info.st_nlink==1 and info.st_uid==os.geteuid()
            and not info.st_mode & 0o022,'unsafe state file')
    return file.read_bytes()


def publish(directory, config):
    file=directory/'active-episode.env'
    before=current(file)
    s={} if before is None else helper('episode-read.sh','status')
    s.pop('TEST_POLICY',None)
    require(re.fullmatch('[A-Za-z0-9_-]+',identity),'invalid identity')
    archive=directory/('closed-'+identity+'.env')
    if op=='archive':
        require(s and s['EPISODE_ID']==identity and s.get('REVISION')==revision and
                s['STATUS'] in ('CANCELLED','COMPLETE') and s['PHASE']==take('phase'))
        if s['PHASE']=='write':
            require(take('pass')==s['WRITE_PASS'])
        require(not args and current(archive) is None and configuration()==config and current(file)==before)
        file.rename(archive)
        print('ARCHIVED='+identity)
        return
    if op=='start':
        require(current(archive) is None and not os.path.lexists(directory/identity),'episode ID already used')
    transition(s)
    require(not args,'unexpected option')
    s['REVISION']=str(int(revision)+1)
    data=''.join(f'{k}={v}\n' for k,v in s.items()).encode()
    fd,name=tempfile.mkstemp(prefix='.episode-',dir=directory)
    stage=Path(name)
    try:
        with os.fdopen(fd,'wb') as stream:
            stream.write(data)
        validated=helper('episode-read.sh','status','--candidate',stage.name)
        validated.pop('TEST_POLICY',None)
        require(validated==s and current(stage)==data,'candidate mismatch')
        require(configuration()==config and storage(config[0])==directory and current(file)==before,
                'configuration or state changed')
        stage.replace(file)
    finally:
        stage.unlink(missing_ok=True)
    for key in ('EPISODE_ID','REVISION','PHASE','STATUS'):
        print(f'{key}={s[key]}')


def interrupted(*unused):
    sys.exit('episode-state: interrupted')


try:
    os.umask(0o077)
    for sig in (signal.SIGHUP,signal.SIGINT,signal.SIGTERM):
        signal.signal(sig,interrupted)
    require(len(sys.argv)>=3 and len(sys.argv)%2==1,'expected operation and option pairs')
    op=sys.argv[2]
    args={}
    for flag,value in zip(sys.argv[3::2],sys.argv[4::2]):
        require(flag.startswith('--') and flag[2:] not in args and value and value.isprintable()
                and not value.startswith('--'),'duplicate or invalid argument')
        args[flag[2:]]=value
    root=Path(take('root'))
    require(root.is_absolute() and root.resolve(strict=True)==root,'physical root required')
    identity,revision=take('id'),take('revision')
    config=configuration()
    directory=storage(config[0])
    lock=os.open(directory,os.O_RDONLY|os.O_DIRECTORY|os.O_NOFOLLOW)
    try:
        fcntl.flock(lock,fcntl.LOCK_EX)
        require(configuration()==config,'configuration changed')
        publish(directory,config)
    finally:
        os.close(lock)
except (OSError,ValueError,RuntimeError,KeyError,subprocess.TimeoutExpired):
    sys.exit('episode-state: check storage, configuration and state validation')
PY
