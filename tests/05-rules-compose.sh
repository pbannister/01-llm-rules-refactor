#!/bin/sh
set -eu
. "$(dirname "$0")/lib/test_helpers.sh"
setup_scratch_dir
python3 -I -B - "$PROJECT_ROOT" "$DIRECTORY_SCRATCH" <<'PY'
from pathlib import Path
import os, shutil, subprocess, sys

project, scratch = map(Path, sys.argv[1:])
sys.path.insert(0, str(project / 'tests/lib'))
from bundle_fixture import install
os.environ['HOME'] = str(scratch)
os.environ.pop('GUIDANCE_WRITING_DIR', None)
os.environ.pop('LLM_RULES_DIR', None)
rules = scratch / 'rules bundle'
consumer = scratch / 'consumer with spaces'
guide = scratch / 'verified guidance'
for root in (consumer, guide, rules):
    root.mkdir()
manifest = rules / 'MANIFEST'
shutil.copy(project / 'MANIFEST', manifest)
for name in manifest.read_text().splitlines():
    dest = rules / name
    dest.parent.mkdir(parents=True, exist_ok=True)
    shutil.copy(project / name, dest)
composer = rules / 'scripts/rules-compose.sh'
resolver = rules / 'scripts/bundle-resolve.sh'
config = consumer / 'AGENTS.md'
kernel = rules / 'prompts/prompts-common/00-rules-kernel.md'
roles = {name: rules / f'prompts/prompts-roles/{i}0-rules-{name}.md'
         for i, name in enumerate(('supervisor','planner','implementor','writer','recorder'))}
cap = rules / 'prompts/prompts-capabilities'
flavor = rules / 'prompts/prompts-flavors'
boundary = 'capabilities-execution/06-execution-boundary'
naming = '01-semantic-sort-naming'
release = 'capabilities-artifacts/04-release-and-publishing'
version = 'capabilities-artifacts/02-version-information'
code = ['--role','implementor','--route','code']
review = ['--role','writer','--route','documentation','--pass','2']

def fixture(profile):
    shutil.copy(project / 'tests/fixtures' / profile / 'AGENTS.md', config)

def snapshot():
    return {p.relative_to(scratch): (p.lstat().st_mode, p.lstat().st_mtime_ns,
            os.readlink(p) if p.is_symlink() else p.read_bytes() if p.is_file() else None)
            for p in scratch.rglob('*')}

def run(args, error=None, cwd=scratch):
    before = snapshot()
    result = subprocess.run([composer, '--root', os.path.relpath(consumer, cwd), *args],
                            capture_output=True, stdin=subprocess.DEVNULL, cwd=cwd, timeout=15)
    assert before == snapshot(), ('unexpected write', args)
    if error:
        assert result.returncode and not result.stdout and error in result.stderr.decode(), (args, result)
    else:
        assert result.returncode == 0, (args, result.stderr)
    return result.stdout, result.stderr

def check(args, files, edited=None):
    chunks, report = [], []
    for path in files:
        prefix = '' if not chunks else '\n'
        data = (edited or {}).get(path, path.read_text())
        chunk = (prefix + data + ('' if data.endswith('\n') else '\n')).encode()
        chunks.append(chunk)
        root = next(r for r in (rules, consumer, guide) if r in path.parents)
        name = str(path.relative_to(root))
        if root == consumer:
            name = 'project/' + name
        replacement = len(b'Use full labels.\n') if path in (edited or {}) else 0
        report.append(f'{len(chunk)-replacement}\t{name}\n')
        if replacement:
            report.append(f'{replacement}\tproject/prompts/20-deviations.md:{name}\n')
    expected = b''.join(chunks)
    report.append(f'{len(expected)}\tTOTAL\n')
    actual = run(args)
    assert actual == (expected, ''.join(report).encode()), (args, actual[1], report)
    assert actual == run(args, cwd=consumer)
    return actual

fixture('code-standard')
baseline = check(code, [kernel, roles['implementor']])
profile_path = rules / 'profiles/code-standard.yaml'
original_profile = profile_path.read_text()
profile_path.write_text(original_profile.replace('implementor: reasoning', 'implementor: fast'))
assert check(code, [kernel, roles['implementor']]) == baseline
profile_path.write_text(original_profile.replace('writer: prose', 'writer: invalid'))
run(code, 'invalid role or tier')
profile_path.write_text(original_profile)
for extra, reason in [(['--root','.'],'duplicate'), (['--role','writer'],'duplicate'),
                      (['--pass','1'],'pass'), (['--pass'],'missing'), (['--bad','x'],'unknown'),
                      (['--flavor',naming],'undeclared'), (['--release-kind','assets'],'release-kind'),
                      (['--capability','../outside'],'invalid')]:
    run(code + extra, reason)
run([], 'required')
run(['--role','unknown','--route','code'], 'role')
run(['--role','planner','--route','unknown'], 'route')
run(review[:-2], 'pass')
run(review[:-1]+['3'], 'pass')
run(review, 'skills.in/guidance.lock')

# Check the production resolver before substituting isolated diagnostic fixtures.
guide_names = ['checklist/writing-checklist.md','guidance/README.md',
               'guidance/00-principles.md','guidance/01-sentences-and-words.md',
               'guidance/02-structure-and-flow.md','guidance/03-ui-and-procedures.md',
               'guidance/04-warnings-and-errors.md','guidance/05-accessibility-and-review.md']
synthetic = guide
guide = install(scratch, consumer, 'guidance')
guidance = [guide / n for n in guide_names]
check(review, [kernel, roles['writer'], *guidance])
inventory = rules/'scripts/guidance-inventory.txt'
original = inventory.read_bytes()
assert original == ('\n'.join(guide_names)+'\n').encode()
listing = manifest.read_bytes()
inventory.unlink()
run(review, 'missing file: scripts/guidance-inventory.txt')
check(review[:-1]+['1'], [kernel, roles['writer']])
check(code, [kernel, roles['implementor']])
for malformed in (original.rstrip(), original+original, original.replace(b'04-', b'../')):
    inventory.write_bytes(malformed)
    run(review, 'invalid guidance inventory')
inventory.write_bytes(original)
manifest.write_bytes(listing.replace(b'scripts/guidance-inventory.txt\n',b''))
run(review, 'unlisted bundle file: scripts/guidance-inventory.txt')
manifest.write_bytes(listing)
guidance[-1].write_text('changed\n')
run(review, 'installed payload digest mismatch')
check(review[:-1]+['1'], [kernel, roles['writer']])
check(code, [kernel, roles['implementor']])
guide = synthetic
guidance = [guide / n for n in guide_names]
for p in guidance:
    p.parent.mkdir(exist_ok=True)
    p.write_text('Fixture: ' + p.name + '\n')
(guide / 'MANIFEST').write_text('\n'.join(reversed(guide_names))+'\n')
resolver.write_text('exit 6\n')
run(review, 'exit 6')
resolver.write_text('echo relative\n')
run(review, 'absolute')
resolver.write_text('echo /first\necho /second\n')
run(review, 'absolute')
resolver.write_text('set -eu\nbase=$(dirname "$0")/../..\nbase=$(cd "$base" && pwd -P)\n'
                    '[ "$#" = 4 ] && [ "$1" = --root ] && [ "$2" = "$base/consumer with spaces" ] && '
                    '[ "$3" = --resolve ] && [ "$4" = guidance ] || exit 7\n'
                    'echo "$base/verified guidance"\n')
guidance[-1].unlink()
run(review, '05-accessibility-and-review.md')
guidance[-1].write_text('Fixture: '+guidance[-1].name+'\n')
saved_manifest = (guide/'MANIFEST').read_text()
extension = guide/'guidance/06-extra.md'
extension.write_text('Additional guidance\n')
(guide/'MANIFEST').write_text('guidance/06-extra.md\n'+saved_manifest)
check(review,[kernel,roles['writer'],*guidance,extension])
extension.unlink()
(guide/'MANIFEST').write_text('\n'.join(guide_names[1:]))
run(review, 'unlisted bundle file: checklist')
(guide/'MANIFEST').write_text(saved_manifest)
for profile in ('code-standard','docs-only','full-stack'):
    fixture(profile)
    for route in ('code','documentation','mixed','incident','handoff'):
        for role, path in roles.items():
            args = ['--role',role,'--route',route]
            if role == 'writer':
                args += ['--pass','1']
            enabled = role in ('supervisor','recorder') or route in {
                'planner': ('code','mixed','documentation'), 'implementor': ('code','mixed'),
                'writer': ('documentation','mixed')}[role]
            if not enabled or (profile == 'docs-only' and route in ('code','mixed')):
                run(args, 'disabled')
                continue
            check(args, [kernel,path])
            if role == 'writer':
                check(args[:-1]+['2'], [kernel,path,*guidance])

selected = code + ['--capability',boundary,'--flavor',naming]
check(selected, [kernel,roles['implementor'],cap/(boundary+'.md'),flavor/(naming+'.md')])
run(selected+['--flavor',naming], 'duplicate')
run(['--role','planner','--route','code','--flavor',naming], 'ineligible')
original = config.read_text()
for current in (boundary, release):
    stale = current[len('capabilities-'):]
    reason = f'obsolete capability ID: {stale}; use {current}'
    run(code+['--capability',stale], reason)
    config.write_text(original.replace(boundary,stale))
    run(code, reason)
    config.write_text(original)
for item in ('capabilities-artifacts/99-unknown','capabilities-execution/06-execution-boundary.md','../other'):
    config.write_text(original.replace(boundary,item))
    run(code, 'invalid' if item != 'capabilities-artifacts/99-unknown' else 'unlisted')
config.write_text(original)
source = cap/(boundary+'.md')
saved = source.read_text()
for text, reason in [(saved.replace('planner implementor','implementor planner'),'roles'),
                     (saved.replace('execution-boundary','wrong-marker'),'marker'),
                     (saved+'<!-- requires: flavor:missing -->\n','dependency'),
                     (saved+f'<!-- conflicts: flavor:{naming} -->\n','conflict')]:
    source.write_text(text)
    run(selected, reason)
source.write_text(saved+f'<!-- requires: flavor:{naming} -->\n')
run(code+['--capability',boundary], 'missing dependency')
check(selected, [kernel,roles['implementor'],source,flavor/(naming+'.md')])
other = flavor/(naming+'.md')
other_saved = other.read_text()
other.write_text(other_saved+f'<!-- requires: capability:{boundary} -->\n')
run(selected, 'dependency cycle')
other.write_text(other_saved)
source.write_text(saved)
config.write_text(original.replace(boundary,release))
publish = code+['--capability',release]
run(publish, 'release-kind')
run(publish+['--release-kind','program'], 'dependency')
check(publish+['--release-kind','assets'], [kernel,roles['implementor'],cap/(release+'.md')])

caps = sorted(cap.glob('*/*.md'))
flavors = sorted(flavor.glob('*.md'))
def identifier(path):
    return str(path.relative_to(cap if cap in path.parents else flavor).with_suffix(''))
config.write_text('---\nschema: 1\nprofile: full-stack\ncapabilities:\n'+
                  ''.join('  - '+identifier(p)+'\n' for p in reversed(caps))+'flavors:\n'+
                  ''.join('  - '+identifier(p)+'\n' for p in reversed(flavors))+'---\n')
run(publish+['--release-kind','program'], 'dependency')
planner = ['--role','planner','--route','code','--capability',release,'--release-kind','program']
check(planner,[kernel,roles['planner'],cap/(release+'.md')])
for role, indices in [('implementor',[0,1,2,3,4,5,8]), ('supervisor',[6,7,8]), ('recorder',[6,8])]:
    paths = [caps[i] for i in indices] + (flavors if role == 'implementor' else [])
    options = [['--capability' if p in caps else '--flavor',identifier(p)] for p in paths]
    args = ['--role',role,'--route','code']
    if role == 'implementor':
        args += ['--release-kind','program']
    expected = check(args+sum(options,[]),[kernel,roles[role],*paths])
    assert expected == run(args+sum(reversed(options),[]))

local = consumer/'prompts/10-project.md'
local.parent.mkdir()
local.write_bytes('Café rules'.encode())
fixture('docs-only')
_, counts = check(review,[kernel,roles['writer'],*guidance,local])
print('docs-only Writer pass 2 (synthetic guidance and local rules):')
print(counts.decode(), end='')
fixture('full-stack')
deviations = local.with_name('20-deviations.md')
anchor = 'Prefer short labels.'
marked = saved+'<!-- overridable -->\n'+anchor+'\n'
source.write_text(marked)
entry = f'Source: {source.relative_to(rules)}\n> {anchor}\nReplace: Use full labels.\nReason: Accessibility.\n'
deviations.write_text(entry)
_, counts = check(selected, [kernel,roles['implementor'],source,flavor/(naming+'.md'),local],
                  {source:marked.replace(anchor,'Use full labels.')})
print('full-stack Implementor (synthetic marked line, deviation and local rules):')
print(counts.decode(), end='')
check(code, [kernel,roles['implementor'],local])
for value, reason in [(entry.replace(anchor,'Gone.'),'anchor'),(entry+'\n'+entry,'duplicate'),
                      (entry.replace(str(source.relative_to(rules)),str(kernel.relative_to(rules))),'protected'),
                      (entry.replace(str(source.relative_to(rules)),str(roles['writer'].relative_to(rules))),'protected'),
                      (entry.replace('Reason: Accessibility.',''),'deviation'),
                      (entry.replace('prompts/prompts-capabilities','../escape'),'protected')]:
    deviations.write_text(value)
    run(selected, reason)
deviations.write_text(entry)
source.write_text(marked+anchor+'\n')
run(selected,'anchor')
source.write_text(marked.replace('<!-- overridable -->',''))
run(selected,'overridable')
deviations.unlink()
source.write_text(saved)
for value in (b'',b'\xff',b'\x00',b'bad\rtext'):
    local.write_bytes(value)
    run(code,'10-project.md')
local.unlink()
local.symlink_to(kernel)
run(code,'symlink')
local.unlink()
local.parent.rmdir()
local.parent.symlink_to(rules/'prompts')
run(code,'symlink')
source.unlink()
source.symlink_to(kernel)
run(code,'symlink')
PY
cleanup_scratch_dir
pass_test "$TEST_NAME"
