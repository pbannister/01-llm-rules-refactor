#!/bin/sh
set -eu
. "$(dirname "$0")/lib/test_helpers.sh"
setup_scratch_dir
python3 -I -B - "$PROJECT_ROOT" "$DIRECTORY_SCRATCH" <<'PY'
from pathlib import Path
import os, shutil, subprocess, sys

project, scratch = map(Path, sys.argv[1:])
bundle = scratch / 'rules bundle'
consumer = scratch / 'consumer project'
bundle.mkdir()
consumer.mkdir()
manifest = bundle / 'MANIFEST'
shutil.copy(project / 'MANIFEST', manifest)
listing = manifest.read_text()
for name in listing.splitlines():
    target = bundle / name
    target.parent.mkdir(parents=True, exist_ok=True)
    shutil.copy(project / name, target)
resolver = bundle / 'scripts/profile-resolve.sh'
profile = bundle / 'profiles/code-standard.yaml'
config = consumer / 'AGENTS.md'
env = {'HOME': str(scratch), 'PATH': os.defpath, 'LC_ALL': 'C'}


def fixture(name):
    shutil.copy(project / 'tests/fixtures' / name / 'AGENTS.md', config)


def snapshot():
    return {p: (p.lstat().st_mode, p.lstat().st_mtime_ns,
                os.readlink(p) if p.is_symlink() else p.read_bytes() if p.is_file() else None)
            for p in scratch.rglob('*')}


def run(args, error=None):
    before = snapshot()
    result = subprocess.run([resolver, *args], cwd=consumer, env=env, capture_output=True,
                            timeout=15, stdin=subprocess.DEVNULL)
    assert snapshot() == before, ('unexpected write', args)
    if error:
        assert result.returncode and not result.stdout and error in result.stderr.decode(), result
    else:
        assert result.returncode == 0 and not result.stderr, result
    return result.stdout, result.stderr


tiers = {'supervisor': 'fast', 'planner': 'fast', 'implementor': 'reasoning',
         'writer': 'prose', 'recorder': 'fast'}
allowed = {'code': {'supervisor','planner','implementor','recorder'},
           'documentation': {'supervisor','planner','writer','recorder'},
           'mixed': set(tiers), 'incident': {'supervisor','recorder'},
           'handoff': {'supervisor','recorder'}}
for name in ('code-standard', 'docs-only', 'full-stack'):
    fixture(name)
    prefix = f'SCHEMA=1\nPROFILE={name}\n'
    if name == 'full-stack':
        prefix += 'CAPABILITY=capabilities-execution/06-execution-boundary\nFLAVOR=01-semantic-sort-naming\n'
    prefix += 'TODO_FILE=TODO.md\nTASK_DIR=prompts/tasks\nRECORD_DIR=records\nSTATE_DIR=logs/harness\n'
    prefix += 'TEST_CMD=make check.local\n' if name == 'full-stack' else 'TEST_CMD=make test\n'
    for route, eligible in allowed.items():
        for i, (role, tier) in enumerate(tiers.items()):
            args = ['--root', '.', '--route', route, '--role', role]
            error = None
            if name == 'docs-only' and route in ('mixed', 'code'):
                error = 'disabled route'
            elif role not in eligible:
                error = 'disabled role'
            first = run(args, error)
            assert first == run(args, error)
            if error:
                continue
            expected = (prefix + f'ROUTE={route}\nROLE={role}\n'
                        f'ROLE_MODULE=prompts/prompts-roles/{i}0-rules-{role}.md\n'
                        f'MODEL_TIER={tier}\nREQUIRED_BUNDLE=rules\n')
            if name != 'code-standard' or route in ('mixed', 'documentation'):
                expected += 'REQUIRED_BUNDLE=guidance\n'
            assert first[0] == expected.encode(), (args, first, expected)

fixture('custom-paths')
code = ['--root', str(consumer), '--route', 'code', '--role', 'implementor']
baseline = run(code)[0]
assert baseline == b'''SCHEMA=1
PROFILE=code-standard
ARTIFACT_DIR=work
TODO_FILE=BACKLOG.md
TASK_DIR=work/tasks
RECORD_DIR=history
STATE_DIR=work/state
TEST_CMD=make test
ROUTE=code
ROLE=implementor
ROLE_MODULE=prompts/prompts-roles/20-rules-implementor.md
MODEL_TIER=reasoning
REQUIRED_BUNDLE=rules
'''
for args, reason in [([], 'required'), (code[:-1], 'missing'), (code+code, 'duplicate'),
                     (code+['--pass','1'], 'unknown option'), (code[:-1]+['other'], 'unknown role'),
                     (code[:3]+['other']+code[4:], 'unknown route'),
                     (['--root',str(config)]+code[2:], 'invalid consumer root')]:
    run(args, reason)

original = profile.read_text()
changed = original.replace('implementor: reasoning', 'implementor: fast')
shadow = consumer / 'profiles' / profile.name
shadow.parent.mkdir()
shadow.write_text(changed)
assert run(code)[0] == baseline
profile.write_text(changed)
assert run(code)[0] == baseline.replace(b'MODEL_TIER=reasoning', b'MODEL_TIER=fast')
profile.write_text(original.replace('  - code\n', ''))
run(code, 'disabled route')
profile.write_text(original.replace('guidance: writing', 'guidance: always'))
assert run(code)[0] == baseline + b'REQUIRED_BUNDLE=guidance\n'
for old, new in [('schema: 1', 'schema: 2'), ('schema: 1', 'schema: "1"'),
                 ('roles:', 'roles: {}'), ('routes:', 'routes: &list'),
                 ('  writer: prose', '  writer: ../other'), ('  writer: prose', '  other: fast'),
                 ('  writer: prose', '  writer: fast\n  writer: prose'),
                 ('  - mixed', '  - code'), ('  - mixed', '  - unknown'),
                 ('  - mixed', '\t- mixed'), ('guidance: writing', 'guidance: never'),
                 ('guidance: writing\n', ''), ('schema: 1', 'schema: 1\nschema: 1'),
                 ('schema: 1', 'schema: 1\nextra: true'), ('  writer: prose\n', ''),
                 ('  recorder: fast\n', ''), ('  supervisor: fast\n', ''), ('\n', '\r\n')]:
    profile.write_text(original.replace(old, new))
    run(code, 'profile-resolve:')
for data in (b'', b'\xff', original.rstrip().encode(),
             b'schema: 1\nroles:\nroutes:\n  - incident\nguidance: always\n',
             b'schema: 1\nroles:\n  recorder: fast\nroutes:\nguidance: writing\n'):
    profile.write_bytes(data)
    run(code, 'profile-resolve:')
profile.write_text(original)

# Even unused enabled roles and the parser must come from listed bundle files.
parser = bundle / 'scripts/manifest-parse.sh'
writer = bundle / 'prompts/prompts-roles/30-rules-writer.md'
for path in (resolver, parser, profile, writer):
    manifest.write_text(listing.replace(str(path.relative_to(bundle))+'\n', ''))
    run(code, 'unlisted')
    manifest.write_text(listing)
    if path == resolver:
        continue
    saved = path.rename(scratch / 'saved')
    run(code, 'missing or empty')
    path.touch()
    run(code, 'missing or empty')
    path.unlink()
    saved.rename(path)
for path in (manifest, parser, profile, writer, profile.parent, writer.parent, resolver.parent, resolver):
    saved = path.rename(path.with_name(path.name+'.saved'))
    path.symlink_to(saved)
    run(code, 'symlink')
    path.unlink()
    saved.rename(path)
config.write_text('---\nschema: 1\nprofile: unknown\n---\n')
run(code, 'unknown profile')
PY
cleanup_scratch_dir
pass_test "$TEST_NAME"
