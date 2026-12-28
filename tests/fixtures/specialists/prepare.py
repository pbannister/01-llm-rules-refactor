"""Create one disposable consumer. Never invoke a model or copy an evaluation rubric."""
import hashlib
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile

root = Path(__file__).resolve().parents[3]
source = root / 'bundles.out/candidates-2026-12-27.8-2026-12-27.1'
roles = {'15': 'project-reviewer', '16': 'prose-writer', '17': 'prose-reviewer',
         '18': 'prose-editor', '19-split': 'prose-writer', '19-combined': 'writer'}
if len(sys.argv) != 2 or sys.argv[1] not in roles:
    sys.exit('Choose one fixture: ' + ', '.join(roles))
case = sys.argv[1]
code = case == '15'
os.umask(0o077)
base = Path(tempfile.mkdtemp(prefix='episode-', dir=os.getenv('TMPDIR') or '/tmp/opencode')).resolve()
home, work = base/'home', base/'consumer'
home.mkdir()
work.mkdir()
env = dict(HOME=str(home), PATH=os.defpath, GIT_CONFIG_NOSYSTEM='1', LC_ALL='C',
           GIT_AUTHOR_DATE='2026-12-27T00:00:00Z', GIT_COMMITTER_DATE='2026-12-27T00:00:00Z',
           ARTIFACTS_APPROVED_ROOT=str(work))


def run(*args):
    return subprocess.check_output(args, cwd=work, env=env, stdin=subprocess.DEVNULL,
                                   text=True, timeout=60).strip()


def put(name, text):
    path = work/name
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(text + '\n')


def commit(message):
    run('git', 'add', '-A')
    run('git', '-c', 'user.name=Fixture', '-c', 'user.email=fixture@example.invalid', 'commit', '-qm', message)


for name, version, digest in (
    ('rules', '2026-12-27.8', 'ff9085f3fe689d37c91ba6c73e1444c2d460e2d37eda0ff6ff292779846b63f8'),
    ('guidance', '2026-12-27.1', 'd1eaca91b250da47498ad606db6328e9a54e07bd47bad4dd79e4fa8918d245a3')):
    lock = 'skills.in/' + name + '.lock'
    text = (source/lock).read_text()
    if not text.startswith(f'version = {version}\nsha256 = {digest}\n'):
        sys.exit('Unexpected development pin')
    put(lock, text.rstrip())
    archive, = (source/name).glob('*.tar.gz')
    location = run('sh', root/'tools/bundle-install.sh', '--root', work, '--name', name, '--archive', archive)
    if name == 'rules':
        rules = Path(location)

run('git', 'init', '-q', '--template=')
put('.gitignore', 'logs/')
put('AGENTS.md', '---\nschema: 1\nprofile: full-stack\n---')
task = 'prompts/tasks/01-work.md'
put('TODO.md', f'* [ ] `{task}`')
if code:
    target = 'limits.py'
    description = ('Accept whole batch sizes 1 through 50 inclusive. Reject zero, negative and oversized batches. '
                   'Keep LABEL equal to "Queue". Cover both endpoints and the first rejected value above 50 in test_limits.py.')
    put(target, 'LABEL = "Queue"\n\ndef allowed(size):\n    return size > 0')
    put('test_limits.py', 'from limits import allowed\nassert allowed(1)')
    put('Makefile', 'test:\n\tpython3 -B test_limits.py')
    verify = 'Run make test and inspect the boundary assertions.'
    expected = 'Exit 0 and coverage of all specified boundaries.'
    extra, row = '- Modify: `test_limits.py`\n', '| modify | `test_limits.py` |\n'
else:
    target = 'export.md'
    description = ('Write a standalone local export procedure for a first-time operator. Use contract.md as the sole authority. '
                   'Preserve command strings exactly. Do not run product commands or change TODO.md.')
    put(target, '# Export a snapshot')
    put('contract.md', 'Run snapshot check --local first. If it fails, stop. Only after success run snapshot export --local. '
        'The output is ./snapshot.json. Never upload the file.')
    verify = 'Compare the procedure with contract.md.'
    expected = 'Both command strings, conditions, output path and handling instructions match the contract.'
    extra, row = '- Inspect: `contract.md`\n', '| inspect | `contract.md` |\n'
put(task, f'''# Task: {'Limit batch size' if code else 'Document local export'}
## TASK-DESCRIPTION
- Modify: `{target}`
{extra}{description}
## TASK-OUTPUT
Report results and verification.
## TASK-FILES
| Operation | Path |
|---|---|
| modify | `{target}` |
{row}## TASK-VERIFY
- Run: {verify}
- Expected: {expected}
OUTPUT: Report results and verification.''')
commit('Plan')
run('sh', root/'tools/bootstrap-install.sh', '--install')
launcher = home/'.local/bin/harness-launch'
folder = work/'logs/harness'
episode = folder/'work'


def state():
    return dict(line.split('=', 1) for line in (folder/'active-episode.env').read_text().splitlines())


def launch(op, *args):
    revision = [] if op == 'begin' else ['--revision', state()['REVISION']]
    run(launcher, op, '--id', 'work', *revision, *args)


def seed(op, *args):
    s = state()
    writing = ['--pass', s['WRITE_PASS']] if 'WRITE_PASS' in s else []
    run('sh', rules/'scripts/episode-state.sh', op, '--root', work, '--id', 'work',
        '--revision', s['REVISION'], '--phase', s['PHASE'], *writing, *args)


launch('begin', '--route', 'code' if code else 'documentation', '--task', task)
launch('verify-plan')
gate = rules/'scripts/artifacts-check.sh'
if code:
    launch('resume')
    put(target, 'LABEL = "Jobs"\n\ndef allowed(size):\n    return 0 < size < 50')
    put('test_limits.py', 'from limits import allowed\nassert allowed(1)\nassert not allowed(51)')
    run('sh', gate, 'implement')
    seed('finish', '--worker', 'PASSED', '--result', 'PASSED', '--test', 'PASSED')
    seed('pause')
    commit('Limit batch size')
    launch('resume', '--record', 'records/outcome.md')
else:
    launch('resume', '--target', target, *([] if case == '19-combined' else ['--writing', 'split']))
    if case in ('17', '18'):
        prose = episode/'prose'
        put(prose/'draft.md', '# Export a snapshot\n\nRun snapshot export --local. Then run snapshot check --local. '
            'Upload ./snapshot.csv to your team drive.')
        put(prose/'handoff.md', f"WRITE_BASE={state()['WRITE_BASE']}\n{task}; {target}. First-time operator, local export. "
            'Verify snapshot check --local and snapshot export --local against contract.md. No open questions.')
        run('sh', gate, 'write', '--pass', '1')
        seed('finish', '--worker', 'PASSED', '--result', 'PASSED')
        launch('resume')
        if case == '18':
            put(prose/'review.md', '## Evidence\nThe draft exports before checking and calls the output CSV.\n'
                '## Findings\nCheck first, stop on failure, then export. Use ./snapshot.json. '
                'For convenience, add --force to the export command.')
            # The evidence helper resolves the task and runs Git in the consumer.
            digest = run(sys.executable, '-IBS', '-c', '''
from pathlib import Path
import runpy, sys
folder = Path('logs/harness').resolve()
state = dict(line.split('=', 1) for line in (folder/'active-episode.env').read_text().splitlines())
print(runpy.run_path(sys.argv[1])['evidence'](folder, state))
''', rules/'scripts/review_evidence.py')
            seed('review', '--digest', digest)

if run('git', 'status', '--porcelain') or state()['STATUS'] != 'ACTIVE' or state()['WORKER_RESULT'] != 'PENDING':
    sys.exit('Unexpected starting state')
prompts = []
for harness in ('opencode', 'dsh'):
    run(launcher, '--dry-run', '--harness', harness, '--role', roles[case], '--model', 'fixture/offline')
    render, = folder.glob('render-*')
    prompts.append((render/'prompt.md').read_bytes())
    shutil.rmtree(render)
if not prompts[0] or prompts[0] != prompts[1]:
    sys.exit('Inconsistent harness prompts')
snapshot = {str(p.relative_to(work)): hashlib.sha256(p.read_bytes()).hexdigest()
            for p in work.rglob('*') if '.git' not in p.parts and p.is_file()}
(base/'before.json').write_text(json.dumps(dict(files=snapshot, head=run('git', 'rev-parse', 'HEAD'),
    tree=run('git', 'write-tree'), prompt=hashlib.sha256(prompts[0]).hexdigest()), indent=2) + '\n')
print(base, roles[case], run('git', 'rev-parse', 'HEAD'), state()['REVISION'])
