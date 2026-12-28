"""Trusted orchestration shared by the packaged launcher's role commands."""
import fcntl
import json
import os
import re
import runpy
import subprocess
import sys

ROLES = {'plan':'planner','implement':'implementor','write':'writer','record':'recorder'}


def run(command, opts, project, rules, records, git, require, render, stable, check):
    require(os.environ.get('ARTIFACTS_APPROVED_ROOT') == str(project), 'explicit project approval required')
    require(not any(k in os.environ for k in ('GIT_DIR','GIT_WORK_TREE','GIT_INDEX_FILE','GIT_COMMON_DIR')),
            'clear Git worktree overrides')
    require(git('rev-parse','--show-toplevel') == os.fsencode(project)+b'\n','select the worktree root')
    # The launcher serializes the whole request. The writer independently serializes publication.
    lock = os.open(project, os.O_RDONLY | os.O_DIRECTORY)
    try:
        fcntl.flock(lock,fcntl.LOCK_EX | fcntl.LOCK_NB)
    except BlockingIOError:
        require(False,'another launcher owns this worktree')
    config=records('manifest-parse.sh')
    folder=config['STATE_DIR']
    path=project/folder/'active-episode.env'
    identity=opts['--id']
    require(re.fullmatch('[A-Za-z0-9_-]+',identity),'invalid episode ID')
    require(not git('ls-files','--',folder),'state must be untracked')
    for name in ('active-episode.env','closed-'+identity+'.env',identity+'/prose/draft.md',
                 identity+'/project-review.md',identity+'/prose/review.md'):
        require(subprocess.run(['git','check-ignore','-q','--',folder+'/'+name],cwd=project,
                               capture_output=True).returncode==0,'ignore the state directory')
    state=records('episode-read.sh','status')
    initial=path.read_bytes() if state['STATUS']!='NONE' else None
    writer=rules/'scripts/episode-state.sh'
    gate=rules/'scripts/artifacts-check.sh'
    common={'--project','--id','--revision','overlays'}

    def allowed(*keys):
        require(set(opts)<=common.union(keys) and (not opts['overlays'] or '--harness' in keys),
                'unexpected workflow options')

    def update(op,*args):
        nonlocal initial,state
        stable()
        require((not os.path.lexists(path) if initial is None else path.read_bytes()==initial),
                'episode changed during operation')
        request=['sh',writer,op,'--root',project,'--id',identity,'--revision',state.get('REVISION','0')]
        if op!='start':
            request+=['--phase',state['PHASE']]
            if 'WRITE_PASS' in state:
                request+=['--pass',state['WRITE_PASS']]
        result=subprocess.run([*request,*args],stdin=subprocess.DEVNULL,capture_output=True,timeout=30)
        require(not result.returncode,'state update rejected: '+op)
        if op!='archive':
            state=records('episode-read.sh','status')
            initial=path.read_bytes()
        return result.stdout

    def clean():
        require(not git('status','--porcelain','--untracked-files=all'),'clean worktree required')

    def head():
        return git('rev-parse','--verify','HEAD').decode().strip()

    def current_head():
        p=subprocess.run(['git','rev-parse','--verify','--quiet','HEAD'],cwd=project,capture_output=True)
        require(p.returncode==0 or (phase=='plan' and p.returncode==1),'cannot read HEAD')
        return p.stdout

    def verify():
        args=['sh',gate,phase,'--root',project,'--json','--with-test-result']
        if phase=='write':
            args+=['--pass',state['WRITE_PASS']]
        p=subprocess.run(args,capture_output=True,stdin=subprocess.DEVNULL)
        report=json.loads(p.stdout)
        require(report['phase']==phase and report['status']==('fail' if p.returncode else 'ok'),
                'invalid gate response')
        if p.returncode:
            sys.stderr.buffer.write(p.stdout)
        return p.returncode,report['test_result']

    if command=='begin':
        require(state['STATUS']=='NONE' and '--revision' not in opts and '--route' in opts,
                'begin requires a route and absent episode')
        clean()
        params=['--route',opts['--route']]
        if '--kind' in opts:
            allowed('--route','--kind','--record','--evidence')
            require('--record' in opts,'record path required')
            params+=['--kind',opts['--kind'],'--record',opts['--record'],'--baseline',head()]
            if '--evidence' in opts:
                require(re.fullmatch('[a-fA-F0-9]{7,40}',opts['--evidence']),'invalid evidence commit')
                git('merge-base','--is-ancestor',opts['--evidence'],'HEAD')
                params+=['--evidence',opts['--evidence']]
        else:
            allowed('--route','--task')
            require('--task' in opts,'task path required')
            params+=['--task',opts['--task']]
        sys.stdout.buffer.write(update('start',*params))
        return

    require(state.get('EPISODE_ID')==identity and state.get('REVISION')==opts['--revision'],
            'expected current episode ID and revision')
    phase,saved=state['PHASE'],state['STATUS']
    if command in ('cancel','archive'):
        allowed()
        sys.stdout.buffer.write(update(command))
        return

    baseline=state.get('RECORD_BASE') or state.get('WRITE_BASE') or state.get('BASE_COMMIT')
    if baseline:
        git('merge-base','--is-ancestor',baseline,'HEAD')
        if command!='resume':
            require(head()==baseline,'worktree moved from phase baseline')
    if command=='retry':
        allowed()
        clean()
        if phase!='plan' and 'ACTIVE_TASK_FILE' in state:
            require((project/state['ACTIVE_TASK_FILE']).is_file(),'restore the saved task before retry')
        sys.stdout.buffer.write(update('retry','--revalidated','yes'))
        return

    first_pass=state.get('WRITE_PASS')=='1'
    if command=='resume':
        allowed('--target','--record','--writing')
        require(saved in ('VERIFIED','AWAITING_BASELINE','AWAITING_WORK_COMMIT','AWAITING_RECORD_COMMIT'),
                'no verified phase to resume')
        if '--writing' in opts:
            require(opts['--writing']=='split' and '--target' in opts and
                    (phase,state['EPISODE_TYPE']) in (('plan','documentation'),('implement','mixed')),
                    'select split writing only when entering the writing phase')
            check(state['EPISODE_TYPE'],'prose-writer')
        if saved=='VERIFIED' and not first_pass:
            update('pause')
        clean()
        commit=head()
        if first_pass:
            require(commit==baseline,'writing baseline changed')
            # The final writing gate checks the receipt created before the verified update.
            require((path.parent/identity/'write-1.log').is_file(),'missing first-pass receipt')
            params=[]
        else:
            if phase=='plan':
                git('ls-files','--error-unmatch','--',state['ACTIVE_TASK_FILE'],config['TODO_FILE'])
            else:
                require(commit!=baseline and git('diff','--name-only',baseline,commit),'commit scoped work first')
            code,_=verify()
            require(not code,'committed phase verification failed')
            clean()
            require(commit==head(),'HEAD changed during revalidation')
            params=['--baseline' if phase=='plan' else '--commit',commit]
        for flag in ('--target','--record','--writing'):
            if flag in opts:
                params.extend([flag,opts[flag]])
        sys.stdout.buffer.write(update('advance',*params))
        return

    require(saved=='ACTIVE' and state['WORKER_RESULT']=='PENDING','active pending worker required')
    clean()
    if command=='verify-plan':
        allowed()
        require(phase=='plan','expected planning phase')
        worker='NOT_APPLICABLE'
    else:
        allowed('--harness','--model','--message','--role')
        interactive=command=='interactive'
        split=state.get('WRITE_MODE')=='split'
        assigned=('prose-writer' if first_pass else 'prose-editor') if split else ROLES[phase]
        reviewer=None
        if 'REVIEW_DIGEST' not in state:
            if split and not first_pass:
                reviewer='prose-reviewer'
            elif state.get('RECORD_TYPE')=='outcome':
                reviewer='project-reviewer'
        if interactive:
            role=opts.get('--role','supervisor')
            require(role in ('supervisor',assigned,reviewer),'requested role does not match phase')
        else:
            role=reviewer if command=='agent-review' else assigned
            require(role and command in ('agent-review','agent-'+phase) and '--role' not in opts,
                    'requested role does not match phase')
        reviewing=role==reviewer
        require(role!='prose-editor' or 'REVIEW_DIGEST' in state,'independent review required before editing')
        require(opts.get('--harness') in ('opencode','dsh'),'harness required')
        require(os.environ.get('HARNESS_APPROVED_ROOT')==str(project),'explicit model launch approval required')
        if reviewing or 'REVIEW_DIGEST' in state:
            verifier=runpy.run_path(str(rules/'scripts/review_evidence.py'))
            evidence=verifier['evidence']
            if reviewing:
                if role=='project-reviewer':
                    (path.parent/identity).mkdir(mode=0o700,exist_ok=True)
                inputs=evidence(path.parent,state,pending=True)
            else:
                require(evidence(path.parent,state)==state['REVIEW_DIGEST'],'stale review')
        opts.update({'--role':role,'--mode':'interactive' if interactive else 'headless'})
        cmd,counts=render(opts)
        sys.stderr.buffer.write(counts)
        stable()
        require(initial==path.read_bytes(),'state changed before launch')
        before=current_head()
        child={k:v for k,v in os.environ.items() if k not in ('ARTIFACTS_APPROVED_ROOT','HARNESS_APPROVED_ROOT')}
        proc=subprocess.run(cmd,stdin=4 if interactive else subprocess.DEVNULL,stdout=sys.stderr,env=child)
        require(before==current_head(),'worker changed Git history; inspect before retry')
        if role=='supervisor':
            clean()
            require(initial==path.read_bytes(),'supervisor changed state')
            sys.exit(proc.returncode)
        if proc.returncode:
            update('worker','--result','FAILED')
            sys.exit(proc.returncode if proc.returncode>0 else 1)
        if reviewing:
            stable()
            clean()
            require(initial==path.read_bytes(),'reviewer changed state')
            try:
                digest=evidence(path.parent,state,expected=inputs)
            except (ValueError,OSError,RuntimeError,subprocess.CalledProcessError) as error:
                update('worker','--result','FAILED')
                if isinstance(error,verifier['ReviewFormatError']):
                    require(False,str(error))
                require(False,'missing or invalid review report or changed review inputs')
            sys.stdout.buffer.write(update('review','--digest',digest))
            return
        worker='PASSED'
    stable()
    require(path.read_bytes()==initial,'state changed before gate')
    code,test=verify()
    extra=['--test',test] if phase=='implement' else []
    update('finish','--worker',worker,'--result','FAILED' if code else 'PASSED',*extra)
    if code:
        sys.exit(code)
    sys.stdout.buffer.write(update('advance' if first_pass else 'pause'))
