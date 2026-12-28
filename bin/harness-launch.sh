#!/bin/sh
# Protocol 1. The independent bootstrap verifies this installation before entry.
set -eu
exec python3 -I -B -S -X utf8 - "$0" "$@" 4<&0 <<'PY'
from pathlib import Path
import re
import json, os, shlex, shutil, stat, tempfile
import runpy
import subprocess
import sys

PROTOCOL = 'scripts/launcher-protocol.txt'
INVENTORY = 'scripts/guidance-inventory.txt'
VERIFIER = 'scripts/bundle_verify.py'
WORKFLOW = 'scripts/episode_workflow.py'
OPERATIONS = ('begin','verify-plan','resume','retry','cancel','archive','agent-plan',
              'agent-implement','agent-write','agent-review','agent-record','interactive')
REQUIRED = ('bin/harness-launch.sh', PROTOCOL, INVENTORY, VERIFIER,
            'prompts/prompts-common/00-rules-kernel.md', 'scripts/manifest-parse.sh',
            'scripts/profile-resolve.sh', 'scripts/bundle-resolve.sh', 'scripts/rules-compose.sh')


class Failure(Exception):
    pass


def require(ok, message):
    if not ok:
        raise Failure(message)


def arguments(args):
    usage = 'usage: harness-launch (status | check --route ROUTE --role ROLE) [--project DIR]'
    command = None
    options = {}
    overlays = []
    it = iter(args)
    for flag in it:
        if flag in ('check', 'status','--dry-run',*OPERATIONS) and not command:
            command = flag
            continue
        require(flag in ('--project','--route','--role','--harness','--mode','--model','--pass',
                         '--capability','--flavor','--release-kind','--message','--id','--revision',
                         '--task','--record','--target','--kind','--evidence','--writing') and flag not in options, usage)
        value = next(it, None)
        require(value and not value.startswith('-'), usage)
        if flag in ('--capability','--flavor','--release-kind'):
            overlays.extend((flag,value))
        else:
            options[flag] = value
    require(command and '--project' in options, usage)
    if command in OPERATIONS:
        require('--id' in options and (command=='begin' or '--revision' in options),usage)
        options['overlays']=overlays
    elif command=='--dry-run':
        require(set(options)<= {'--role','--project','--route','--harness','--mode','--model','--pass','--message'},usage)
        require(options.get('--harness') in ('opencode','dsh') and '--role' in options
                and options.get('--mode','headless') in ('headless','interactive'), usage)
        options['overlays']=overlays
    else:
        required={'--project'} if command=='status' else {'--project','--route','--role'}
        require(not overlays and set(options)==required, usage)
    require(str(Path.cwd()) == options['--project'], 'project must match the physical working directory')
    return command, options


def helper(script, stage, *args, prefix=()):
    result = subprocess.run(['sh', rules/'scripts'/script, *prefix, '--root', project, *args],
                            stdin=subprocess.DEVNULL, capture_output=True)
    require(not result.returncode and not result.stderr, stage)
    return result.stdout


def profile(route, role):
    raw = helper('profile-resolve.sh', 'check AGENTS.md, profile schema and route/role eligibility',
                 '--route', route, '--role', role)
    error = 'invalid profile resolver records'
    require(raw.endswith(b'\n'), error)
    records = raw[:-1].decode('utf-8').split('\n')
    fields = {}
    order = []
    for line in records:
        key, sep, value = line.partition('=')
        require(re.fullmatch('[A-Z_]+', key) and sep and value and value.isprintable()
                and '=' not in value, error)
        order.append(key)
        values = fields.setdefault(key, [])
        require(value not in values, error)
        values.append(value)
    require(re.fullmatch(r'SCHEMA PROFILE (?:CAPABILITY )*(?:FLAVOR )*(?:ARTIFACT_DIR )?'
                         r'TODO_FILE TASK_DIR RECORD_DIR STATE_DIR TEST_CMD ROUTE ROLE ROLE_MODULE '
                         r'MODEL_TIER REQUIRED_BUNDLE(?: REQUIRED_BUNDLE)?', ' '.join(order)), error)
    deps = fields['REQUIRED_BUNDLE']
    require(deps in (['rules'], ['rules', 'guidance']), error)
    name, module, tier = (fields[k][0] for k in ('PROFILE', 'ROLE_MODULE', 'MODEL_TIER'))
    require(fields['SCHEMA'] == ['1'] and fields['ROUTE'] == [route] and fields['ROLE'] == [role]
            and re.fullmatch('[a-z]+', route) and re.fullmatch('[a-z]+|project-reviewer|prose-(writer|reviewer|editor)', role)
            and re.fullmatch('[a-z][a-z0-9-]*', name) and tier in ('fast', 'reasoning', 'prose')
            and (module==f'agents/{role}.md' and 'guidance' in deps if role.startswith('prose-') else
                 re.fullmatch(r'prompts/prompts-roles/[0-9]{2}-rules-'+role+r'\.md', module)), error)
    return name, module, tier, deps


def read_pin(name):
    try:
        return checks['pin'](project, name)
    except checks['Failure'] as error:
        raise Failure(f'check skills.in/{name}.lock: {error}') from None


def resolve(name):
    fields, pins[name] = read_pin(name)
    version = fields['version']
    raw = helper('bundle-resolve.sh', f'check {name} pin and installation', '--resolve', name)
    selected = checks['installation'](project, name, version, False)
    require(raw == (str(selected)+'\n').encode(), f'invalid {name} resolver result')
    actual = (selected/'VERSION').read_bytes()
    require(actual == (version+'\n').encode(), f'{name} version does not match pin')
    return selected, actual[:-1].decode('ascii')


def require_files(names):
    for name in names:
        require(name in entries and (rules/name).is_file() and (rules/name).stat().st_size,
                'missing rules interface: '+name)


def guidance_files():
    names = (rules/INVENTORY).read_bytes().decode('utf-8').split('\n')
    require(len(names) == 9 and not names[-1] and re.fullmatch(r'checklist/[a-z0-9-]+\.md', names[0])
            and names[1] == 'guidance/README.md'
            and all(re.fullmatch(fr'guidance/{i:02}-[a-z0-9-]+\.md', name)
                    for i, name in enumerate(names[2:-1])), 'invalid guidance inventory')
    return set(names[:-1])


def check_guidance(root, required):
    listed = set((root/'MANIFEST').read_text(encoding='utf-8').split('\n'))
    require(required <= listed, 'guidance release lacks required checklist or modules')
    modules = {n for n in listed if re.fullmatch(r'guidance/[0-9]{2}-[a-z0-9-]+\.md', n)}
    for name in sorted(required | modules):
        try:
            text = (root/name).read_bytes().decode('utf-8')
        except (OSError, UnicodeError):
            raise Failure('check guidance module permissions and UTF-8 encoding') from None
        require(text.strip() and not re.search(r'[\x00-\x08\x0b-\x1f\x7f]', text),
                'check guidance text and control characters')


def check(route, role, version):
    required = guidance_files()
    name, module, tier, deps = profile(route, role)
    require_files([f'profiles/{name}.yaml'])
    if role.startswith('prose-'):
        required.update('agents/prose-'+part+'.md' for part in ('writer','reviewer','editor'))
    else:
        require_files([module])
    output = ['SCHEMA=1', 'LAUNCHER_PROTOCOL=1', f'PROFILE={name}', f'ROUTE={route}',
              f'ROLE={role}', f'ROLE_MODULE={module}', f'MODEL_TIER={tier}', f'RULES_VERSION={version}']
    if 'guidance' in deps:
        guide, release = resolve('guidance')
        check_guidance(guide, required)
        output.append(f'GUIDANCE_VERSION={release}')
    return output


def status():
    require_files(['scripts/episode-read.sh'])
    raw = helper('episode-read.sh', 'check AGENTS.md and configured episode state', prefix=('status',))
    if raw == b'STATUS=NONE\n':
        return ['STATUS=NONE', 'NEXT_ACTION=NONE']

    # The reader owns saved-state validation. Check its record interface before reporting.
    error = 'invalid episode reader result'
    require(raw.endswith(b'\n'), error)
    fields = {}
    for line in raw[:-1].decode('utf-8').split('\n'):
        key, sep, value = line.partition('=')
        require(sep and key not in fields and value.strip() == value and value and value.isprintable(), error)
        fields[key] = value
    phase = fields.get('PHASE')
    saved = fields.get('STATUS')
    require(phase in ('plan','implement','write','record')
            and fields.get('EPISODE_TYPE') in ('code','documentation','mixed')
            and re.fullmatch('[A-Za-z0-9_-]+', fields.get('EPISODE_ID',''))
            and fields.get('TEST_POLICY') in ('ENABLED','DISABLED'), error)
    keys = ['EPISODE_ID', 'EPISODE_TYPE', 'PHASE']
    if phase == 'write':
        require(fields.get('WRITE_PASS') in ('1','2'), error)
        keys.append('WRITE_PASS')
        if 'WRITE_MODE' in fields:
            keys.append('WRITE_MODE')
    if 'REVIEW_DIGEST' in fields:
        keys.append('REVIEW_DIGEST')
    keys.append('STATUS')
    if phase != 'record' or fields.get('RECORD_TYPE') == 'outcome':
        keys.append('ACTIVE_TASK_FILE')
    if phase == 'record':
        require(fields.get('RECORD_TYPE') in ('outcome','incident','handoff'), error)
        keys.extend(['RECORD_TYPE','ACTIVE_RECORD_FILE'])
    internal = {'BASE_COMMIT','WRITE_BASE','TARGET_FILE','WORK_COMMIT','RECORD_BASE',
                'EVIDENCE_COMMIT','TEST_POLICY'}
    evidence = ('REVISION','WORKER_RESULT','GATE_RESULT','TEST_RESULT')
    if fields.keys() & set(evidence):
        require(all(k in fields for k in evidence) and re.fullmatch('[1-9][0-9]*',fields['REVISION']), error)
        internal.update(evidence)
    require(set(keys) <= fields.keys() <= set(keys) | internal, error)
    output = [f'{key}={fields[key]}' for key in keys]

    verified_action = {'plan':'ESTABLISH_BASELINE', 'implement':'CHECK_WORK_COMMIT',
                       'write':'PREPARE_FRESH_PASS_2' if fields.get('WRITE_PASS') == '1' else 'CHECK_WORK_COMMIT',
                       'record':'CHECK_RECORD_COMMIT'}[phase]
    actions = {
        'ACTIVE': ('PENDING', 'CHECK_CURRENT_PHASE'),
        'VERIFIED': ('PASSED', verified_action),
        'AWAITING_BASELINE': ('PASSED', 'ESTABLISH_BASELINE'),
        'AWAITING_WORK_COMMIT': ('PASSED', 'CHECK_WORK_COMMIT'),
        'AWAITING_RECORD_COMMIT': ('PASSED', 'CHECK_RECORD_COMMIT'),
        'BLOCKED': ('UNKNOWN', 'RESOLVE_PREREQUISITES'),
        'FAILED': ('FAILED_OR_WORKER_ERROR', 'REVIEW_FAILURE'),
        'COMPLETE': ('PASSED', 'NONE'),
        'CANCELLED': ('UNKNOWN', 'NONE'),
    }
    require(saved in actions, error)
    verification, action = actions[saved]
    if saved=='ACTIVE' and fields.get('WRITE_MODE')=='split' and fields['WRITE_PASS']=='2':
        action='EDIT_PROSE' if 'REVIEW_DIGEST' in fields else 'REVIEW_PROSE'
    policy = fields['TEST_POLICY'] if phase == 'implement' else 'NOT_APPLICABLE'
    output.extend([f"VERIFICATION={fields.get('GATE_RESULT',verification)}", f'TEST_POLICY={policy}'])
    if 'REVISION' in fields:
        output.extend(f'{k}={fields[k]}' for k in evidence)
    return output + [f'NEXT_ACTION={action}']


def records(script,*prefix):
    raw=helper(script,'check manifest or episode state',prefix=prefix)
    return dict(line.split('=',1) for line in raw.decode().rstrip('\n').split('\n'))


def git(*args):
    p=subprocess.run(['git','--no-optional-locks','--literal-pathspecs',*args],cwd=project,
                     capture_output=True,stdin=subprocess.DEVNULL)
    require(not p.returncode,'check worktree and ignored state directory')
    return p.stdout


def render(options,version):
    harness=options['--harness']
    role=options['--role']
    mode=options.get('--mode','headless')
    adapter='adapters/'+harness+'/'
    require_files([adapter+'render.sh',adapter+'launch.sh','scripts/episode-read.sh'])
    if harness=='dsh':
        require_files([adapter+'permissions.mjs'])
    config=records('manifest-parse.sh')
    episode=records('episode-read.sh','status')
    route=options.get('--route',episode.get('RECORD_TYPE') if episode.get('RECORD_TYPE') in ('incident','handoff')
                      else episode.get('EPISODE_TYPE'))
    require(route,'specify --route or select an active episode')
    result=dict(x.split('=',1) for x in check(route,role,version))
    agent_id=('agent-'+role if '-' in role else
              'agent-prose-writer' if role=='writer' else 'agent-project-'+role)
    resolver='scripts/model_resolve.py'
    require_files([resolver])
    try:
        model=runpy.run_path(str(rules/resolver))['resolve_model'](
            harness,agent_id,mode,result['MODEL_TIER'],options.get('--model'))
    except ValueError as error:
        raise Failure(str(error)) from None
    writing=options.get('--pass',episode.get('WRITE_PASS') if role=='writer' else None)
    compose=['sh',rules/'scripts/rules-compose.sh','--root',project,'--route',route,'--role',role,*options['overlays']]
    if writing:
        compose.extend(['--pass',writing])
    prompt=subprocess.run(compose,capture_output=True,stdin=subprocess.DEVNULL)
    require(not prompt.returncode and prompt.stdout,'check composition, selected overlays and writing pass')
    state=config['STATE_DIR']
    edits=[]
    review=[]
    if role=='planner':
        edits=[config['TODO_FILE']]+([episode['ACTIVE_TASK_FILE']] if 'ACTIVE_TASK_FILE' in episode else [])
    if role=='recorder' and 'ACTIVE_RECORD_FILE' in episode:
        edits=[episode['ACTIVE_RECORD_FILE']]
    if role=='project-reviewer' and episode.get('RECORD_TYPE')=='outcome':
        edits=[state+'/'+episode['EPISODE_ID']+'/project-review.md']
    if role=='recorder' and 'REVIEW_DIGEST' in episode and episode.get('RECORD_TYPE')=='outcome':
        review=[state+'/'+episode['EPISODE_ID']+'/project-review.md']
    if (role=='writer' or role.startswith('prose-')) and 'TARGET_FILE' in episode:
        prose=state+'/'+episode['EPISODE_ID']+'/prose/'
        draft=role=='prose-writer' or writing=='1'
        if draft:
            edits=[prose+'draft.md',prose+'handoff.md']
        elif role=='prose-reviewer':
            edits=[prose+'review.md']
        else:
            require_files(['scripts/artifacts-check.sh'])
            scope=helper('artifacts-check.sh','check committed writing scope',prefix=('writing-scope',))
            edits=scope.decode().removesuffix('\n').split('\n')
            target=episode['TARGET_FILE']
            require(edits in ([target],[target,config['TODO_FILE']]),'writing scope mismatch')
        if not draft and episode.get('WRITE_PASS')=='2' and episode['PHASE']=='write':
            review=[prose+'draft.md',prose+'handoff.md',state+'/'+episode['EPISODE_ID']+'/write-1.log']
            if role=='prose-editor':
                review.append(prose+'review.md')
    for path in [str(project),state,*edits,*review,config['TASK_DIR'],config['RECORD_DIR'],config['TODO_FILE']]:
        require(not re.search(r'[?*\[\]{}\\$]',path),'unsafe permission path')
    require(git('rev-parse','--show-toplevel')==os.fsencode(project)+b'\n' and
            not git('ls-files','--',state),'require an untracked worktree state directory')
    directory=project/state
    require(subprocess.run(['git','check-ignore','-q','--',state+'/render-test/prompt.md'],cwd=project,
                           capture_output=True).returncode==0,'ignore the state directory before rendering')
    path=project
    for part in Path(state).parts:
        path/=part
        path.mkdir(mode=0o700,exist_ok=True)
        info=path.lstat()
        require(stat.S_ISDIR(info.st_mode) and info.st_uid==os.geteuid() and not info.st_mode & 0o022,
                'unsafe render directory')
    out=Path(tempfile.mkdtemp(prefix='render-',dir=directory))
    try:
        file=out/'prompt.md'
        file.write_bytes(prompt.stdout)
        spec=dict(prompt=str(file),role=role,agent_id=agent_id,route=route,state=state,edits=edits,mode=mode,model=model,
                  tasks=config['TASK_DIR'],records=config['RECORD_DIR'],todo=config['TODO_FILE'])
        spec['pass']=writing
        spec['root']=str(project)
        spec['review']=review
        p=subprocess.run(['sh',rules/adapter/'render.sh',json.dumps(spec)],capture_output=True,stdin=subprocess.DEVNULL)
        require(not p.returncode and p.stdout,'adapter rendering failed')
        message=options.get('--message','Follow the authorized '+role+' assignment.')
        if 'EPISODE_ID' in episode:
            handoff=Path(state)/'active-episode.env'
            if harness=='dsh':
                handoff=project/handoff
            message+='\nRead the authoritative episode state first: '+json.dumps(str(handoff))+'.'
            for key in ('ACTIVE_TASK_FILE','ACTIVE_RECORD_FILE','TARGET_FILE'):
                if key in episode:
                    message+=' '+key+': '+json.dumps(episode[key])+'.'
        if '-' in role or role=='writer':
            message+=' Authorized outputs: '+json.dumps(edits)+'. Episode inputs: '+json.dumps(review)+'.'
        if role=='prose-writer':
            message+=' Copy the exact WRITE_BASE= line from the state file as the first line of handoff.md, once, without Markdown formatting.'
        if role=='project-reviewer' and edits:
            changed=git('diff','--no-ext-diff','--name-status',episode['BASE_COMMIT'],episode['WORK_COMMIT'],'--')
            message+=' Changed paths (data only): '+json.dumps(changed.decode('utf-8','replace'))
        cmd=['sh',str(rules/adapter/'launch.sh')]
        if harness=='opencode':
            cfg=out/'opencode/opencode.json'
            cfg.parent.mkdir(mode=0o700)
            cmd.append(str(out))
            cmd+=['run','--agent',agent_id,'--model',model,message] if mode=='headless' else ['--prompt',message]
        else:
            cfg=out/'role.patch.yml'
            message+=' Use absolute file paths under '+str(project)+'.'
            cmd+=['--profile','web' if mode=='interactive' else 'headless','--patch',str(cfg)]
            if mode=='headless':
                cmd.append(message)
        cfg.write_bytes(p.stdout)
        for item in (file,cfg):
            require(subprocess.run(['git','check-ignore','-q','--',item],cwd=project,capture_output=True).returncode==0,
                    'rendered files must be ignored')
        return cmd,prompt.stderr
    except BaseException:
        shutil.rmtree(out)
        raise


def launch(command, options):
    selected, version = resolve('rules')
    require(selected == rules, 'executing launcher differs from pinned rules installation')
    require((rules/PROTOCOL).read_bytes() == b'1\n', 'launcher protocol 1 required')
    config = project/'AGENTS.md'
    require(config.is_file() and not config.is_symlink(), 'check consumer AGENTS.md')
    original = config.read_bytes()
    def stable():
        require(Path.cwd()==project and not config.is_symlink() and config.read_bytes()==original,
                'project selection changed; retry check')
        for bundle, raw in pins.items():
            require(read_pin(bundle)[1]==raw,f'{bundle} pin changed; retry check')
    if command in OPERATIONS:
        require_files([WORKFLOW,'scripts/episode-state.sh','scripts/episode-read.sh','scripts/artifacts-check.sh'])
        os.umask(0o077)
        runpy.run_path(str(rules/WORKFLOW))['run'](command,options,project,rules,records,git,require,
            lambda opts:render(opts,version),stable,lambda route,role:check(route,role,version))
        return
    if command=='--dry-run':
        os.umask(0o077)
        cmd,counts=render(options,version)
        output=[shlex.join(cmd)]
    else:
        output = status() if command == 'status' else check(options['--route'], options['--role'], version)
    stable()
    if command=='--dry-run':
        sys.stderr.buffer.write(counts)
    print('\n'.join(output))


command = 'check'
try:
    command, options = arguments(sys.argv[2:])
    project = Path.cwd()
    rules = Path(sys.argv[1]).resolve(strict=True).parent.parent
    entries = set((rules/'MANIFEST').read_text(encoding='utf-8').split('\n'))
    require_files(REQUIRED)
    checks = runpy.run_path(str(rules/VERIFIER))
    pins = {}
    try:
        launch(command, options)
    except checks['Failure'] as error:
        raise Failure(str(error)) from None
except Failure as error:
    sys.exit(f'harness-launch {command}: {error}')
except (OSError, ValueError, RuntimeError, SyntaxError, ImportError, KeyError, subprocess.CalledProcessError):
    sys.exit(f'harness-launch {command}: check project and bundle interfaces, permissions and UTF-8 encoding')
PY
