#!/bin/sh
set -eu
. "$(dirname "$0")/lib/test_helpers.sh"
setup_scratch_dir
python3 -I -B - "$PROJECT_ROOT" "$DIRECTORY_SCRATCH" <<'PY'
from pathlib import Path
import os, shutil, subprocess, sys
os.umask(0o077)

project, scratch = map(Path, sys.argv[1:])
sys.path.insert(0, str(project/'tests/lib'))
from bundle_fixture import GUIDES, VERSION, install, pack, sha

home, consumer, tree = (scratch/n for n in ('private home','consumer project','rules source'))
home.mkdir()
(consumer/'skills.in').mkdir(parents=True)
config = consumer/'AGENTS.md'
pin = consumer/'skills.in/rules.lock'
guidance_pin = pin.with_name('guidance.lock')
binary = home/'.local/bin/harness-launch'
witness = scratch/'unexpected execution'
env = {'PATH':os.defpath, 'HOME':str(home), 'LC_ALL':'C', 'WITNESS':str(witness)}
version = '2026-12-27.1'


def run(args, error=None, cwd=consumer, **extra):
    result = subprocess.run(args, cwd=cwd, env={**env, **extra}, capture_output=True,
                            stdin=subprocess.DEVNULL, timeout=15)
    if error:
        assert result.returncode and not result.stdout and error.encode() in result.stderr, result
        assert all(x not in result.stderr for x in (b'Traceback',str(scratch).encode(),b'PRIVATE')), result
    else:
        assert not result.returncode and not result.stderr, result
    assert not witness.exists()
    return result.stdout


def snapshot():
    return {p:(p.lstat().st_ino,p.lstat().st_mode,p.lstat().st_mtime_ns,
               os.readlink(p) if p.is_symlink() else p.read_bytes() if p.is_file() else None)
            for p in scratch.rglob('*')}


def check(args, error=None, **extra):
    before = snapshot()
    output = run([binary,*args],error,**extra)
    assert snapshot() == before, args
    return output


def fixture(profile):
    shutil.copy(project/'tests/fixtures'/profile/'AGENTS.md',config)


def publish(name, archive):
    output = run([project/'tools/bundle-install.sh','--root',consumer,'--name',name,'--archive',archive])
    return Path(output.decode().strip())


names = (project/'MANIFEST').read_text().splitlines()
for name in [*names,'MANIFEST','tools/rules-bundle.sh']:
    dest = tree/name
    dest.parent.mkdir(parents=True, exist_ok=True)
    shutil.copy(project/name,dest)
run(['sh',project/'tools/bootstrap-install.sh','--install'])
run([tree/'tools/rules-bundle.sh','--version',version])
out = tree/'bundles.out'/('v'+version)
asset = out/f'project-rules-v{version}.tar.gz'
sums = ''.join(f'{sha((tree/n).read_bytes())}  {n}\n' for n in sorted(names)).encode()
assert (out/'MANIFEST.sha256').read_bytes() == sums
pin.write_text(f'version = {version}\nsha256 = {sha(asset.read_bytes())}\nmanifest_sha256 = {sha(sums)}\n')
original = pin.read_bytes()
rules = publish('rules',asset)
fixture('code-standard')
trap = b'#!/bin/sh\ntouch "$WITNESS"\nexit 77\n'
(consumer/'scripts').mkdir()
for name in ('profile-resolve.sh','manifest-parse.sh','bundle-resolve.sh'):
    path = consumer/'scripts'/name
    path.write_bytes(trap)
    path.chmod(0o755)
(consumer/'Makefile').write_text('test check.local:\n\ttouch "$$WITNESS"\n')
code = ['check','--route','code','--role','implementor']
docs = ['check','--route','documentation','--role','planner']
baseline = check(code)
check(docs, 'guidance.lock')
guidance_pin.write_text('PRIVATE invalid pin\n')
assert check(code,GUIDANCE_WRITING_DIR='relative') == baseline
check(docs,'pin field')
payload = {n:b'PRIVATE fixture text\n' for n in GUIDES}
payload.update({'scripts/guidance-check.sh':trap, 'guidance/06-extension.md':b'Extension\n'})
publisher = install(scratch/'publisher',consumer,'guidance',payload)
(publisher/'scripts/guidance-check.sh').chmod(0o755)
pack(publisher,guidance_pin)
guide = publish('guidance',publisher/'bundle.tar.gz')
approved = guidance_pin.read_bytes()

# Independent expectations, including disabled routes for otherwise eligible roles.
tiers = {'supervisor':'fast','planner':'fast','implementor':'reasoning','writer':'prose','recorder':'fast'}
eligible = {'code':{'supervisor','planner','implementor','recorder'},
            'documentation':{'supervisor','planner','writer','recorder'},'mixed':set(tiers),
            'incident':{'supervisor','recorder'},'handoff':{'supervisor','recorder'}}
accepted = denied = 0
for profile in ('code-standard','docs-only','full-stack'):
    fixture(profile)
    for route, roles in eligible.items():
        for i,(role,tier) in enumerate(tiers.items()):
            args = ['check','--role',role,'--route',route]
            if role not in roles or (profile == 'docs-only' and route in ('code','mixed')):
                check(args,'eligibility')
                denied += 1
                continue
            expected = (f'SCHEMA=1\nLAUNCHER_PROTOCOL=1\nPROFILE={profile}\nROUTE={route}\nROLE={role}\n'
                        f'ROLE_MODULE=prompts/prompts-roles/{i}0-rules-{role}.md\nMODEL_TIER={tier}\n'
                        f'RULES_VERSION={version}\n')
            if profile != 'code-standard' or route in ('documentation','mixed'):
                expected += f'GUIDANCE_VERSION={VERSION}\n'
            assert check(args) == expected.encode()
            accepted += 1
assert (accepted,denied) == (42,33)

fixture('code-standard')
assert check(['--project',consumer.name,*code],cwd=scratch) == baseline == check(code)
expected = check(docs)
copy = scratch/'other installation'
shutil.copytree(rules,copy)
assert check(docs,LLM_RULES_DIR=str(copy),GUIDANCE_WRITING_DIR=str(publisher)) == expected
check(docs,'guidance pin',GUIDANCE_WRITING_DIR='relative')
for args in ([],['status','status'],['status','--pass','1'],['status','--role','planner'],
             ['status','--route','code'],['status','check'],['--dry-run'],['agent-plan'],code[:-1],code+['--role','planner'],
             code+['--other','x'],code+['check'],code[:-1]+[''],code+['--']):
    check(args,'usage')
direct = [copy/'bin/harness-launch.sh',*code,'--project',consumer]
run(direct,'differs from pinned')
run(direct,'working directory',cwd=scratch)
config.write_text('---\nschema: 2\nprofile: code-standard\n---\nPRIVATE\n')
check(code,'AGENTS.md')
fixture('code-standard')
pin.write_bytes(original.replace(version.encode(),b'2026-12-27.2'))
check(code,'VERSION mismatch',LLM_RULES_DIR=str(rules))
pin.write_bytes(original)
guidance_pin.write_bytes(approved.replace(VERSION.encode(),b'2026-12-08.2'))
check(docs,'guidance pin',GUIDANCE_WRITING_DIR=str(guide))
guidance_pin.write_bytes(approved)
(guide/GUIDES[0]).write_text('changed')
check(docs,'guidance pin')
(guide/GUIDES[0]).write_bytes(payload[GUIDES[0]])

# Separately pinned and internally consistent installations isolate interface failures.
for i,(key,data,reason) in enumerate([(GUIDES[-1],None,'lacks required'),(GUIDES[0],b'  ','guidance text'),
                                      ('guidance/06-extension.md',b'\xff','UTF-8')]):
    files = dict(payload)
    if data is None:
        del files[key]
    else:
        files[key] = data
    variant = install(scratch/f'guidance {i}',consumer,'guidance',files)
    check(docs,reason,GUIDANCE_WRITING_DIR=str(variant))
guidance_pin.write_bytes(approved)
launcher = 'bin/harness-launch.sh'
resolver = 'scripts/profile-resolve.sh'
profile_path = 'profiles/code-standard.yaml'
source = {name:(tree/name).read_bytes() for name in names}


def variant(label, key, data):
    files = dict(source)
    if data is None:
        del files[key]
    else:
        files[key] = data
    root = install(scratch/label,consumer,'rules',files)
    (root/launcher).chmod(0o755)
    pack(root,pin)
    return str(root)


records = run([rules/resolver,'--root',consumer,*code[1:]])
for i,(key,data,reason) in enumerate([
        ('scripts/launcher-protocol.txt',b'2\n','upgrade'),
        ('scripts/rules-compose.sh',None,'missing rules interface'),
        ('scripts/guidance-inventory.txt',b'../bad\n','invalid guidance inventory'),
        (profile_path,source[profile_path].replace(b'schema: 1',b'schema: 2'),'profile schema'),
        ('scripts/bundle-resolve.sh',b'echo /wrong\n','invalid rules resolver'),
        (resolver,b'echo PRIVATE >&2\nexit 1\n','AGENTS.md')]):
    check(code,reason,LLM_RULES_DIR=variant(f'rules {i}',key,data))
for i,bad in enumerate([records+b'REQUIRED_BUNDLE=rules\n',records.replace(b'ROUTE=code',b'ROUTE=mixed'),
                        records.replace(b'BUNDLE=rules',b'BUNDLE=other'),records.rstrip(),
                        records+b'PRIVATE=1\n',records.replace(b'MODEL_TIER=reasoning\n',b'')]):
    script = b"printf '%s' '"+bad+b"'\n"
    check(code,'invalid profile resolver',LLM_RULES_DIR=variant(f'records {i}',resolver,script))

# A fixture resolver makes one deterministic pin edit between initial and final reads.
edited = source[resolver].replace(b'set -eu\n',b'set -eu\nprintf "# changed\\n" >> skills.in/rules.lock\n')
selected = variant('authorization change',resolver,edited)
before = snapshot()
run([binary,*code],'rules pin changed',LLM_RULES_DIR=selected)
after = snapshot()
assert pin.read_bytes() == before[pin][-1]+b'# changed\n'
assert {p for p in before.keys() | after.keys() if before.get(p) != after.get(p)} == {pin}
pin.write_bytes(original)
assert check(docs) == expected
print(f'launcher matrix: {accepted} accepted, {denied} rejected')

# A saved episode can be inspected even without a usable guidance installation.
guidance_pin.unlink()
query = ['status']
none = b'STATUS=NONE\nNEXT_ACTION=NONE\n'
assert check(query) == none
state = consumer/'logs/harness/active-episode.env'
state.parent.mkdir(parents=True)
state.with_name('private.env').write_text('PRIVATE=neighbor\n')
assert check(query) == none
task = 'ACTIVE_TASK_FILE=prompts/tasks/a b=c.md'
base = 'BASE_COMMIT=1234567'
record = 'ACTIVE_RECORD_FILE=records/01-entry.md'
for phase,route,flag,extra,shown,action in [
    ('plan','code','VERIFIED',[task],[task],'ESTABLISH_BASELINE'),
    ('plan','code','AWAITING_BASELINE',[task],[task],'ESTABLISH_BASELINE'),
    ('implement','mixed','VERIFIED',[task,base],[task],'CHECK_WORK_COMMIT'),
    ('implement','code','AWAITING_WORK_COMMIT',[task,base],[task],'CHECK_WORK_COMMIT'),
    ('write','documentation','VERIFIED',[task,base,'WRITE_BASE=1234567','TARGET_FILE=a.md','WRITE_PASS=1'],
     [task],'PREPARE_FRESH_PASS_2'),
    ('write','mixed','VERIFIED',[task,base,'WRITE_BASE=abcdef0','TARGET_FILE=a.md','WRITE_PASS=2'],
     [task],'CHECK_WORK_COMMIT'),
    ('record','mixed','VERIFIED',[task,base,record,'RECORD_TYPE=outcome','WORK_COMMIT=abcdef0','RECORD_BASE=abcdef0'],
     [task,'RECORD_TYPE=outcome',record],'CHECK_RECORD_COMMIT'),
    ('record','code','AWAITING_RECORD_COMMIT',[record,'RECORD_TYPE=incident','RECORD_BASE=abcdef0','EVIDENCE_COMMIT=1234567'],
     ['RECORD_TYPE=incident',record],'CHECK_RECORD_COMMIT'),
    ('record','documentation','COMPLETE',[record,'RECORD_TYPE=handoff','RECORD_BASE=abcdef0'],
     ['RECORD_TYPE=handoff',record],'NONE')]:
    header = ['EPISODE_ID=example-01',f'EPISODE_TYPE={route}',f'PHASE={phase}']
    state.write_text('\n'.join(reversed([*header,'STATUS='+flag,*extra]))+'\n')
    policy = 'ENABLED' if phase == 'implement' else 'NOT_APPLICABLE'
    output = [*header,*[s for s in extra if s.startswith('WRITE_PASS=')], 'STATUS='+flag,*shown,
              'VERIFICATION=PASSED','TEST_POLICY='+policy,'NEXT_ACTION='+action]
    assert check(query,GUIDANCE_WRITING_DIR='relative') == ('\n'.join(output)+'\n').encode()

config.write_text('---\nschema: 1\nprofile: code-standard\noverrides:\n  state_dir: local state\n  test_cmd: false\n---\n')
custom = consumer/'local state/active-episode.env'
assert check(query) == none  # Never fall back to the completed episode above.
custom.parent.mkdir()
for flag,verification,action in [('ACTIVE','PENDING','CHECK_CURRENT_PHASE'),
                                 ('BLOCKED','UNKNOWN','RESOLVE_PREREQUISITES'),
                                 ('FAILED','FAILED_OR_WORKER_ERROR','REVIEW_FAILURE'),
                                 ('CANCELLED','UNKNOWN','NONE')]:
    header = f'EPISODE_ID=custom\nEPISODE_TYPE=code\nPHASE=implement\nSTATUS={flag}\n{task}\n'
    custom.write_text(header+base+'\n')
    output = (header+f'VERIFICATION={verification}\nTEST_POLICY=DISABLED\nNEXT_ACTION={action}\n').encode()
    assert check(query) == check(['--project',consumer,'status'],cwd=scratch) == output

for flag,worker,gate,test,action in [('ACTIVE','PENDING','PENDING','PENDING','CHECK_CURRENT_PHASE'),
                                    ('FAILED','FAILED','PENDING','PENDING','REVIEW_FAILURE'),
                                    ('FAILED','PASSED','FAILED','FAILED','REVIEW_FAILURE'),
                                    ('VERIFIED','PASSED','PASSED','PASSED','CHECK_WORK_COMMIT'),
                                    ('VERIFIED','PASSED','PASSED','DISABLED','CHECK_WORK_COMMIT')]:
    header = f'EPISODE_ID=custom\nEPISODE_TYPE=code\nPHASE=implement\nSTATUS={flag}\n{task}\n'
    results = f'REVISION=9\nWORKER_RESULT={worker}\nGATE_RESULT={gate}\nTEST_RESULT={test}\n'
    custom.write_text(header+base+'\n'+results)
    assert check(query) == (header+f'VERIFICATION={gate}\nTEST_POLICY=DISABLED\n'+results+f'NEXT_ACTION={action}\n').encode()
for op in ('start','retry','cancel','gate','advance'):
    check([op],'usage')
for invalid in ('',header,header+base+'\nREVISION=1\n',header+base+'\nSTATUS=ACTIVE\n',header+base+'\nPRIVATE=bad\n',
                header.replace('implement','other')+base+'\n',
                header.replace('implement','write').replace('code','documentation')+base+
                '\nWRITE_BASE=1234567\nTARGET_FILE=a.md\nWRITE_PASS=01\n'):
    custom.write_text(invalid)
    check(query,'episode state')
custom.unlink()
custom.symlink_to(state)
check(query,'episode state')
custom.unlink()
os.link(state,custom)
check(query,'episode state')
custom.unlink()
custom.parent.rmdir()
custom.parent.symlink_to(state.parent)
check(query,'episode state')
custom.parent.unlink()
config.write_text('PRIVATE invalid manifest\n')
check(query,'AGENTS.md')
fixture('code-standard')
bad_reader = variant('bad reader','scripts/episode-read.sh',b'echo STATUS=NONE\necho PRIVATE=bad\n')
check(query,'invalid episode reader',LLM_RULES_DIR=bad_reader)
pin.write_bytes(original)

# Two detached worktrees share only disposable Git history. Queries also snapshot Git metadata.
repo = scratch/'scratch repository'
repo.mkdir()
def git(*args):
    run(['git','-c','core.hooksPath=/dev/null','-c','commit.gpgSign=false',
         '-c','user.name=Fixture','-c','user.email=fixture@example.invalid',*args],
        cwd=repo,GIT_CONFIG_NOSYSTEM='1',GIT_CONFIG_GLOBAL='/dev/null')

git('init','-q','--template=')
git('commit','-q','--allow-empty','-m','Disposable fixture')
reports = {}
for name in ('alpha','beta'):
    work = scratch/('worktree '+name)
    git('worktree','add','-q','--detach',work,'HEAD')
    shutil.copy(config,work)
    (work/'skills.in').mkdir()
    shutil.copy(pin,work/'skills.in')
    saved = work/state.relative_to(consumer)
    saved.parent.mkdir(parents=True)
    header = f'EPISODE_ID={name}\nEPISODE_TYPE=code\nPHASE=plan\nSTATUS=ACTIVE\n{task}\n'
    saved.write_text(header)
    reports[work] = (header+'VERIFICATION=PENDING\nTEST_POLICY=NOT_APPLICABLE\nNEXT_ACTION=CHECK_CURRENT_PHASE\n').encode()
first,second = reports
for work,output in reports.items():
    assert check(query,cwd=work) == check(['status','--project',work],cwd=consumer) == output
(first/state.relative_to(consumer)).unlink()
assert check(['status','--project',first],cwd=second) == none
assert check(query,cwd=second) == reports[second]

import json,shlex,fnmatch
(first/'skills.in/guidance.lock').write_bytes(approved)
(first/'.gitignore').write_text('logs/\ncustom state/\n')
args=['--dry-run','--harness','opencode','--role','supervisor','--route','code','--model','fixture/model']
run([binary,*args],'ignore the state',cwd=second)
def git_status():
    return subprocess.check_output(['git','status','--porcelain'],cwd=first,env=env)
before=git_status()
# Resolve preferences before assigning the private runtime configuration home.
alias='openrouter/~deepseek/deepseek-flash-latest'
agent_ids={
    'supervisor':'agent-project-supervisor',
    'planner':'agent-project-planner',
    'implementor':'agent-project-implementor',
    'writer':'agent-prose-writer',
    'recorder':'agent-project-recorder',
}
assert set(agent_ids)==set(tiers)
writer=['--role','writer','--route','documentation','--pass','2']
def preference(harness, expected, extra=(), mode='headless', flags=writer, **settings):
    cmd=[binary,'--dry-run','--harness',harness,'--mode',mode,*flags,*extra]
    proc=subprocess.run(cmd,cwd=first,env={**env,**settings},capture_output=True,timeout=15)
    assert proc.returncode==0 and proc.stderr.endswith(b'\tTOTAL\n'),proc
    argv=shlex.split(proc.stdout.decode())
    if harness=='opencode':
        data=json.loads((Path(argv[2])/'opencode/opencode.json').read_text())
        agent_id=agent_ids[flags[1]]
        assert list(data['agents'])==[agent_id] and data['default_agent']==agent_id
        agent=data['agents'][agent_id]
        assert data['model']==agent['model']==expected
        assert agent['permissions'][0]['effect']=='deny'
        assert not any(rule['action']=='*' and rule['effect']=='allow' for rule in agent['permissions'])
        assert agent['system']=='{file:'+str(Path(argv[2])/'prompt.md')+'}'
        if mode=='headless':
            assert argv[argv.index('--model')+1]==expected
            assert argv[argv.index('--agent')+1]==agent_id
    else:
        data=json.loads(Path(argv[5]).read_text())
        provider,model=expected.split('/',1)
        assert data[0]['config']==dict(provider=provider,model=model)
    # Cordis embeds the entire composed prompt, including PRIVATE fixture guidance.
    assert 'PRIVATE_NATIVE' not in json.dumps(data) and b'PRIVATE' not in proc.stderr+proc.stdout

oc=home/'.config/opencode/opencode.jsonc'
oc.parent.mkdir(parents=True)
query_model=[binary,'--dry-run','--harness','opencode',*writer]
run(query_model,'HARNESS_PROSE_MODEL',cwd=first)
oc.write_text('{"agents":{"writer":{"model":"other/bare","system":"PRIVATE_NATIVE",'
              '"permissions":[{"action":"*","effect":"allow"}]}}}')
run(query_model,'agents.agent-prose-writer.model',cwd=first)
preference('opencode','tier/prose',HARNESS_PROSE_MODEL='tier/prose')
oc.write_text(json.dumps({'agents':{name:{'model':'other/legacy'} for name in
    ('agent-project-rules-writer','agent-guidance-writer','agent-project-writer')}}))
run(query_model,'agents.agent-prose-writer.model',cwd=first)
oc.write_text('''{ // literal aliases and comments
    "agents": {"writer": {"model":"other/bare","system":"PRIVATE_NATIVE"},
        "agent-project-rules-writer": {"model":"other/legacy"},
        "agent-prose-writer": {"model": "'''+alias+'''", "system":"PRIVATE_NATIVE https://example.org/*,}*/",
        "permissions":[{"action":"*","effect":"allow"}],}, /* ignored */
        "planner": {"model": "other/planner"},},
    "providers": {"PRIVATE_NATIVE": {}},
}''')
for mode in ('interactive','headless'):
    preference('opencode',alias,mode=mode,HARNESS_PROSE_MODEL='ignored/tier')
preference('opencode','tier/fast',flags=args[3:7],HARNESS_FAST_MODEL='tier/fast')
preference('opencode','override/model',extra=['--model','override/model'])
oc.with_suffix('.json').write_text('{"agents":{"agent-prose-writer":{"model":"PRIVATE/conflict"}}}')
run(query_model,'OpenCode',cwd=first)
oc.with_suffix('.json').unlink()
defaults={'model':alias,'system':'PRIVATE_NATIVE','permissions':[{'action':'*','effect':'allow'}]}
oc.write_text(json.dumps({'agents':{'agent-defaults':defaults,'agent-prose-writer':{}}}))
for mode in ('interactive','headless'):
    preference('opencode',alias,mode=mode,HARNESS_PROSE_MODEL='ignored/tier')
preference('opencode',alias,flags=args[3:7])
other_config=oc.with_suffix('.json')
other_config.write_text('{"agents":{"agent-prose-writer":{"model":"specific/model"},"agent-defaults":{"model":"other/default"}}}')
preference('opencode','specific/model')
run([binary,'--dry-run','--harness','opencode',*args[3:7]],'agent-defaults',cwd=first)
other_config.write_text('{"agents":{"agent-prose-writer":{"model":null}}}')
run(query_model,'OpenCode',cwd=first)
other_config.unlink()
for bad in (None,{'model':None},{'model':'{env:PRIVATE}'}):
    oc.write_text(json.dumps({'agents':{'agent-defaults':bad}}))
    run(query_model,'agent-defaults',cwd=first,HARNESS_PROSE_MODEL='ignored/tier')
preference('opencode','override/model',extra=['--model','override/model'])
xdg=home/'custom config'
(xdg/'opencode').mkdir(parents=True)
(xdg/'opencode/opencode.json').write_text('{"agents":{"agent-prose-writer":{"model":"xdg/selected"}}}')
preference('opencode','xdg/selected',XDG_CONFIG_HOME=str(xdg))
for invalid in ('{"PRIVATE":', '{"agents":{"agent-prose-writer":{"model":null}}}',
                '{"agents":{"agent-prose-writer":{"model":"PRIVATE/x","model":"PRIVATE/y"}}}',
                '{"agents":{"agent-prose-writer":{"model":"{env:PRIVATE}"}}}'):
    oc.write_text(invalid)
    run(query_model,'OpenCode',cwd=first,HARNESS_PROSE_MODEL='ignored/fallback')
preference('opencode',alias,extra=['--model',alias])
for invalid in ('~bad/provider','bad//model','bad/../model','bad/;PRIVATE','bad/model\n','bad/~'):
    run([*query_model,'--model',invalid],'invalid --model',cwd=first)
oc.unlink()
preference('opencode',alias,HARNESS_PROSE_MODEL=alias)
dh=home/'custom dsh'
for profile,mode in [('headless','headless'),('web','interactive')]:
    patch=dh/'profiles'/profile/'cordis.patch.yml'
    patch.parent.mkdir(parents=True)
    patch.write_text('# user patch\n- id: unrelated\n  config: PRIVATE_NATIVE\n- id: agent-default-model\n  config:\n'
                     '    provider: "fixture"\n    model: '+profile+' # selection\n')
    preference('dsh','fixture/'+profile,mode=mode,DSH_HOME=str(dh),HARNESS_PROSE_MODEL='ignored/tier')
global_patch=dh/'cordis.patch.yml'
global_patch.write_text('[{"id":"agent-default-model","config":{"provider":"beast","model":"local"}}]')
preference('dsh','beast/local',DSH_HOME=str(dh))
global_patch.write_text('- id: agent-default-model\n  config:\n    provider: PRIVATE\n')
run([binary,'--dry-run','--harness','dsh',*writer],'agent-default-model',cwd=first,DSH_HOME=str(dh))
global_patch.write_text('- id: agent-default-model\n  config:\n    provider: PRIVATE\n    model: !!js dangerous()\n')
run([binary,'--dry-run','--harness','dsh',*writer],'agent-default-model',cwd=first,DSH_HOME=str(dh),HARNESS_PROSE_MODEL='fallback/model')
preference('dsh','manual/choice',extra=['--model','manual/choice'],DSH_HOME=str(dh))
preference('dsh','tier/prose',HARNESS_PROSE_MODEL='tier/prose')
print('native model preferences, override precedence and isolation verified')
for harness in ('opencode','dsh'):
    for mode in ('headless','interactive'):
        for role in tiers:
            agent_id=agent_ids[role]
            route='documentation' if role=='writer' else 'code'
            flags=['--role',role,'--route',route]+(['--pass','2'] if role=='writer' else [])
            model='fixture/model' if harness=='opencode' else 'beast/fixture'
            cmd=[binary,'--dry-run','--harness',harness,'--mode',mode,'--model',model,*flags]
            p=subprocess.run(cmd,cwd=first,env=env,capture_output=True,timeout=15)
            assert not p.returncode and p.stderr.endswith(b'\tTOTAL\n'),p
            actual=shlex.split(p.stdout.decode())
            assert actual[:2]==['sh',str(rules/'adapters'/harness/'launch.sh')]
            expected=subprocess.run([rules/'scripts/rules-compose.sh','--root',first,*flags],
                                     cwd=first,env=env,capture_output=True,timeout=12,check=True)
            assert p.stderr==expected.stderr
            if harness=='opencode':
                folder=Path(actual[2])
                obj=json.loads((folder/'opencode/opencode.json').read_text())
                assert list(obj['agents'])==[agent_id] and obj['default_agent']==agent_id
                if mode=='headless': assert actual[actual.index('--agent')+1]==agent_id
                agent=obj['agents'][agent_id]
                assert agent['system']=='{file:'+str(folder/'prompt.md')+'}'
                def effect(tool,path):
                    return [r['effect'] for r in agent['permissions'] if r['action'] in ('*',tool)
                            and fnmatch.fnmatchcase(path,r['resource'])][-1]
                assert effect('read','logs/harness/active-episode.env')=='allow'
                assert effect('edit','logs/harness/active-episode.env')=='deny'
                assert effect('read','logs/harness/private.env')=='deny'
                assert effect('shell','git push')=='deny'
                assert ('run' in actual)==(mode=='headless')
            else:
                assert actual[2:5]==['--profile','web' if mode=='interactive' else 'headless','--patch']
                patch=Path(actual[5])
                folder=patch.parent
                rows=json.loads(patch.read_text())
                assert rows[0]['config']=={'provider':'beast','model':'fixture'}
                assert rows[1]['config']['maxBytes']==0
                assert rows[2]['config']['providers']['beast']=={
                    'compat':{'supportsDeveloperRole':False,'maxTokensField':'max_tokens'},
                    'reasoning':'off'}
                persona=rows[3]['insert'][0]
                assert rows[4]['insert'][0]['config']['role']==role
                if mode=='interactive':
                    assert persona['id']=='preset-'+agent_id and persona['config']['id']==agent_id
                    persona=persona['config']['plugins'][0]
                assert persona['id']=='persona'
                assert persona['config']['complete'] and persona['config']['prefix'].encode()==expected.stdout
            assert (folder/'prompt.md').read_bytes()==expected.stdout
            assert folder.stat().st_mode & 0o777 == 0o700
assert git_status()==before and not (first/state.relative_to(consumer)).exists()
(first/'AGENTS.md').write_text('---\nschema: 1\nprofile: code-standard\noverrides:\n  state_dir: custom state\n---\n')
p=subprocess.run([binary,*args],cwd=first,env=env,capture_output=True,timeout=15,check=True)
folder=Path(shlex.split(p.stdout.decode())[2])
assert folder.parent==first/'custom state'
assert 'custom state/active-episode.env' in (folder/'opencode/opencode.json').read_text()
(first/'AGENTS.md').write_text((first/'AGENTS.md').read_text().replace('custom state','custom*'))
run([binary,*args],'manifest',cwd=first)
print('20 role and mode renders verified')

# The fixture harnesses are local executables; the launcher, Git and phase gates are real.
fixture('code-standard')
shutil.copy(config,first)
taskfile=first/'prompts/tasks/01-demo.md'
taskfile.parent.mkdir(parents=True)
taskfile.write_text('''# Task: Demo
## TASK-DESCRIPTION
- Modify: `product`
- Modify: `TODO.md`
## TASK-OUTPUT
Report results.
## TASK-FILES
| Operation | Path |
|---|---|
| modify | `product` |
| modify | `TODO.md` |
## TASK-VERIFY
- Run: `make test`
- Expected: exit 0.
OUTPUT: Report results.
''')
(first/'TODO.md').write_text('* [ ] `prompts/tasks/01-demo.md`\n')
(first/'product').write_text('baseline\n')
(first/'Makefile').write_text('test:\n\t@test "$$FAIL_TEST" != yes\n')
def commit(label):
    git('-C',first,'add','-A')
    git('-C',first,'commit','-qm',label)
commit('baseline')
fake=scratch/'fixture executables'
fake.mkdir()
for tool in ('opencode','dsh'):
    exe=fake/tool
    exe.write_text('''#!/bin/sh
set -eu
case "$JOB" in
    fail) exit 17 ;;
    project-review|extra-heading)
        [ "$4" = agent-project-reviewer ] || exit 20
        level='###'
        if [ "$JOB" = extra-heading ]; then level='##'; fi
        printf '## Evidence\\n%s\\n## Findings\\nNo defects found.\\n%s Limitations\\nInspection only.\\n' "$(git rev-parse HEAD)" "$level" >logs/harness/flow/project-review.md ;;
    split-draft)
        [ "$4" = agent-prose-writer ] || exit 21
        mkdir -p logs/harness/split/prose
        printf 'Draft.\\n' >logs/harness/split/prose/draft.md
        printf 'WRITE_BASE=%s\\nSource.\\n' "$(git rev-parse HEAD)" >logs/harness/split/prose/handoff.md ;;
    split-review)
        [ "$4" = agent-prose-reviewer ] || exit 22
        printf '## Evidence\\nDraft.\\n## Findings\\nCheck terminology.\\n' >logs/harness/split/prose/review.md ;;
    split-edit)
        [ "$4" = agent-prose-editor ] || exit 23
        printf 'Edited.\\n' >product ;;
    work) printf 'updated\\n' >product ;;
    review)
        [ "$3" = --agent ] && [ "$4" = agent-prose-writer ] || exit 19
        [ "$5" = --model ] && [ "$6" = 'openrouter/~deepseek/deepseek-flash-latest' ] || exit 18
        printf 'reviewed\\n' >product ;;
    draft)
        mkdir -p logs/harness/docs/prose
        printf 'draft\\n' >logs/harness/docs/prose/draft.md
        printf 'handoff\\n' >logs/harness/docs/prose/handoff.md ;;
    record)
        mkdir -p records
        printf '%s\\n' '## Outcome' 'Changed product.' '## Decisions' 'Kept scope.' '## Verification' \\
            'Test passed, verified 2026-12-26.' '## Commits' "- $(git rev-parse HEAD) work" >records/r.md ;;
esac
''')
    exe.chmod(0o700)
approved={**env,'PATH':str(fake)+':'+os.defpath,'ARTIFACTS_APPROVED_ROOT':str(first),
          'HARNESS_APPROVED_ROOT':str(first),'GIT_CONFIG_NOSYSTEM':'1','GIT_CONFIG_GLOBAL':'/dev/null'}
active=first/'logs/harness/active-episode.env'
episode_id='flow'
def workflow(op,*extra,job='noop',error=False,**settings):
    args=[binary,op,'--id',episode_id,*extra]
    if op!='begin':
        rev=dict(l.split('=',1) for l in active.read_text().splitlines())['REVISION']
        args+=['--revision',rev]
    if op.startswith('agent-') or op=='interactive':
        args+=['--harness','dsh' if op=='agent-record' else 'opencode']
        if op!='agent-write': args+=['--model','fixture/model']
    p=subprocess.run(args,cwd=first,env={**approved,'JOB':job,**settings},stdin=subprocess.DEVNULL,
                     capture_output=True,timeout=20)
    assert bool(p.returncode)==error and b'Traceback' not in p.stderr,p
    if job=='extra-heading': assert b'exactly two nonempty sections' in p.stderr,p
    return dict(x.split('=',1) for x in active.read_text().splitlines()) if active.exists() else {}
start=['begin','--route','code','--task','prompts/tasks/01-demo.md']
assert workflow(*start)['REVISION']=='1'
workflow('agent-implement',error=True)
workflow('agent-plan',error=True,HARNESS_APPROVED_ROOT='')
assert workflow('interactive')['REVISION']=='1'
assert workflow('agent-plan')['STATUS']=='AWAITING_BASELINE'
assert workflow('resume')['PHASE']=='implement'
assert workflow('agent-implement',job='fail',error=True)['WORKER_RESULT']=='FAILED'
workflow('retry')
failed=workflow('agent-implement',error=True,FAIL_TEST='yes')
assert failed['GATE_RESULT']==failed['TEST_RESULT']=='FAILED'
workflow('retry')
worked=workflow('interactive','--role','implementor',job='work')
assert worked['STATUS']=='AWAITING_WORK_COMMIT' and worked['TEST_RESULT']=='PASSED'
workflow('resume','--record','records/r.md',error=True)
commit('work')
assert workflow('resume','--record','records/r.md')['PHASE']=='record'
for harness in ('opencode','dsh'):
    preview=[binary,'--dry-run','--harness',harness,'--role','project-reviewer',
             '--model','fixture/model','--message','Review this change.']
    message=shlex.split(subprocess.check_output(preview,cwd=first,env=approved,stderr=subprocess.PIPE).decode())[-1]
    assert message.startswith('Review this change.') and 'logs/harness/active-episode.env' in message
    assert 'prompts/tasks/01-demo.md' in message and 'records/r.md' in message
    if harness=='dsh': assert str(active) in message
rejected=workflow('agent-review',job='extra-heading',error=True)
assert rejected['STATUS']=='FAILED' and 'REVIEW_DIGEST' not in rejected
(active.parent/'flow/project-review.md').rename(scratch/'failed-report.md')
workflow('retry')
reviewed=workflow('agent-review',job='project-review')
assert len(reviewed['REVIEW_DIGEST'])==64 and reviewed['WORKER_RESULT']=='PENDING'
workflow('agent-review',error=True)
assert workflow('agent-record',job='record')['STATUS']=='AWAITING_RECORD_COMMIT'
commit('record')
assert workflow('resume')['STATUS']=='COMPLETE'
assert not workflow('archive') and active.with_name('closed-flow.env').is_file()
workflow(*start,error=True)
episode_id='docs'
workflow('begin','--route','documentation','--task','prompts/tasks/01-demo.md')
assert workflow('verify-plan')['WORKER_RESULT']=='NOT_APPLICABLE'
assert workflow('resume','--target','product')['WRITE_PASS']=='1'
oc.write_text(json.dumps({'agents':{agent_ids['writer']:{'model':alias}}}))
assert workflow('agent-write',job='draft')['WRITE_PASS']=='2'
preview=subprocess.check_output([binary,'--dry-run','--harness','opencode','--role','writer',
                                 '--model','fixture/model'],cwd=first,env=approved,stderr=subprocess.PIPE)
cfg=Path(shlex.split(preview.decode())[2])/'opencode/opencode.json'
reads=[r['resource'] for r in json.loads(cfg.read_text())['agents'][agent_ids['writer']]['permissions']
       if r['action']=='read' and r['effect']=='allow' and r['resource'].startswith('logs/harness/docs/')]
assert reads==['logs/harness/docs/'+x for x in ('prose/draft.md','prose/handoff.md','write-1.log')]
assert 'Authorized outputs: ["product", "TODO.md"]' in shlex.split(preview.decode())[-1]
assert workflow('agent-write',job='work',error=True)['GATE_RESULT']=='FAILED'
assert workflow('retry')['WRITE_PASS']=='2'
assert workflow('agent-write',job='review')['STATUS']=='AWAITING_WORK_COMMIT'
assert workflow('cancel')['STATUS']=='CANCELLED'
assert not workflow('archive')
git('-C',first,'restore','product')
specialists={f'agents/prose-{r}.md':(project/f'guidance-dev/agents/prose-{r}.md').read_bytes()
             for r in ('writer','reviewer','editor')}
assert all(0<len(data)<=8192 for data in specialists.values())
run([binary,'check','--route','documentation','--role','prose-editor'],'lacks required',cwd=first)
guide2=install(scratch/'domain guidance',first,'guidance',{**payload,**specialists})
approved['GUIDANCE_WRITING_DIR']=str(guide2)
taskfile.write_text(taskfile.read_text().replace('- Modify: `TODO.md`','- Inspect: `TODO.md`').replace(
    '| modify | `TODO.md` |','| inspect | `TODO.md` |'))
commit('select specialist guidance')
episode_id='split'
workflow('begin','--route','documentation','--task','prompts/tasks/01-demo.md')
workflow('verify-plan')
assert workflow('resume','--target','product','--writing','split')['WRITE_MODE']=='split'
workflow('agent-review',error=True)
oc.write_text(json.dumps({'agents':{'agent-prose-writer':{'model':alias},'agent-prose-editor':{'model':'fixture/editor'}}}))
prose=active.parent/'split/prose'
prose.mkdir(parents=True)
(prose/'draft.md').write_text('Draft.\n')
line='WRITE_BASE='+dict(x.split('=',1) for x in active.read_text().splitlines())['WRITE_BASE']+'\n'
for bad in ('Source.\n','WRITE_BASE=/tmp/example\nSource.\n','WRITE_BASE='+'a'*40+'\nSource.\n',
            line, line+line+'Source.\n'):
    (prose/'handoff.md').write_text(bad)
    run(['sh',rules/'scripts/artifacts-check.sh','write','--pass','1'],'exact WRITE_BASE=',cwd=first,**approved)
    assert not (prose.parent/'write-1.log').exists()
for harness in ('opencode','dsh'):
    cmd=[binary,'--dry-run','--harness',harness,'--role','prose-writer','--model','fixture/model','--message','Draft.']
    message=shlex.split(subprocess.check_output(cmd,cwd=first,env=approved,stderr=subprocess.PIPE).decode())[-1]
    assert 'active-episode.env' in message and 'exact WRITE_BASE=' in message and line.strip() not in message
assert workflow('agent-write',job='split-draft')['WRITE_PASS']=='2'
workflow('agent-write',job='split-edit',error=True)
workflow('interactive','--role','writer',error=True)
for role in ('prose-reviewer','prose-editor'):
    cmd=[binary,'--dry-run','--harness','opencode','--role',role,'--model','fixture/model']
    folder=Path(shlex.split(subprocess.check_output(cmd,cwd=first,env=approved,stderr=subprocess.PIPE).decode())[2])
    prompt=(folder/'prompt.md').read_bytes()
    for name,data in specialists.items(): assert (data in prompt)==(name=='agents/'+role+'.md')
    assert b'PRIVATE fixture text' in prompt and b'## Pass 1: draft and handoff' not in prompt
    agent=json.loads((folder/'opencode/opencode.json').read_text())['agents']['agent-'+role]
    writes={x['resource'] for x in agent['permissions'] if x['action']=='edit' and x['effect']=='allow'}
    assert writes==({'logs/harness/split/prose/review.md'} if role=='prose-reviewer' else {'product'})
cmd[3]='dsh'
argv=shlex.split(subprocess.check_output(cmd,cwd=first,env=approved,stderr=subprocess.PIPE).decode())
assert 'Authorized outputs: ["product"]' in argv[-1]
assert json.loads(Path(argv[5]).read_text())[-1]['insert'][0]['config']['edits']==['product']
original_task=taskfile.read_text()
taskfile.write_text(original_task.replace('Inspect:', 'Modify:').replace('| inspect |','| modify |'))
run(cmd,'committed writing scope',cwd=first,**approved)
taskfile.write_text(original_task)
assert workflow('agent-review',error=True)['STATUS']=='FAILED'
assert not (prose/'review.md').exists()
workflow('retry')
workflow('agent-review',job='split-review')
assert b'NEXT_ACTION=EDIT_PROSE' in run([binary,'status'],cwd=first,**approved)
for file in (prose/'review.md',prose/'draft.md',prose/'handoff.md',prose.parent/'write-1.log'):
    data=file.read_bytes();file.write_bytes(data+b'changed')
    workflow('agent-write',job='split-edit',error=True)
    file.write_bytes(data)
assert workflow('agent-write',job='split-edit')['STATUS']=='AWAITING_WORK_COMMIT'
commit('edit prose')
assert 'REVIEW_DIGEST' not in workflow('resume','--record','records/new.md')
workflow('cancel');workflow('archive')
print('verified independent project review, split prose roles, handoff binding and commit revalidation')
print('verified worker failures, gate failures, retries, manual work and record commits and archival')
PY
cleanup_scratch_dir
pass_test "$TEST_NAME"
