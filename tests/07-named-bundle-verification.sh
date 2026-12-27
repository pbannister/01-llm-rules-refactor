#!/bin/sh
set -eu
. "$(dirname "$0")/lib/test_helpers.sh"
setup_scratch_dir
python3 -I -B - "$PROJECT_ROOT" "$DIRECTORY_SCRATCH" <<'PY'
from pathlib import Path
import os, shutil, subprocess, sys, tarfile

project, scratch = map(Path, sys.argv[1:])
sys.path.insert(0, str(project / 'tests/lib'))
from bundle_fixture import install, pack, sha, VERSION

home, consumer = scratch / 'private home', scratch / 'consumer project'
consumer.mkdir()
env = {'HOME': str(home), 'PATH': os.defpath, 'LC_ALL': 'C'}
resolver = project / 'scripts/bundle-resolve.sh'
root = ['--root', str(consumer)]
verify = root + ['--verify','rules']
resolve = root + ['--resolve','rules']
pin = consumer / 'skills.in/rules.lock'
payload = {'docs/a.md': b'Fixture\n', 'scripts/example.sh': b'#!/bin/sh\ntouch executed\n'}
rules = install(home, consumer, 'rules', payload)
guide = install(home, consumer, 'guidance')
other = install(home, consumer, 'example-2', payload)
original = pin.read_text()


def snapshot():
    return {p: (p.lstat().st_mode, p.lstat().st_mtime_ns,
                os.readlink(p) if p.is_symlink() else p.read_bytes() if p.is_file() else None)
            for p in scratch.rglob('*')}


def run(args, error=None, path=None, **overrides):
    before = snapshot()
    result = subprocess.run([resolver, *args], cwd=consumer, env={**env, **overrides},
                            stdin=subprocess.DEVNULL, capture_output=True, timeout=10)
    assert before == snapshot(), ('unexpected write', args)
    if error:
        assert result.returncode and not result.stdout and error in result.stderr.decode(), result
        assert str(scratch).encode() not in result.stderr and b'Traceback' not in result.stderr
        assert b'secret-value' not in result.stderr
    else:
        expected = (str(path.resolve())+'\n').encode() if path else b''
        assert (result.returncode, result.stdout, result.stderr) == (0, expected, b''), result


# Module lookup is anchored to the trusted entry point, even in a consumer cwd.
shadow = consumer/'bundle_verify.py'
shadow.write_text('raise RuntimeError("consumer module executed")\n')
run(verify, PYTHONPATH=str(consumer))
alias = consumer/'bundle-resolve.sh'
alias.symlink_to(resolver)
trusted = resolver
resolver = alias
run(verify)
resolver = trusted
empty = scratch/'empty home'
empty.mkdir()
for args in (verify,resolve):
    run(args,'cache',HOME=str(empty))
assert not (empty/'.cache').exists()
resolver = scratch/'helpers'/trusted.name
resolver.parent.mkdir()
shutil.copy(trusted,resolver)
helper = resolver.with_name('bundle_verify.py')
run(verify,'missing or invalid bundle_verify.py')
helper.symlink_to(trusted.with_name(helper.name))
run(resolve,'unsafe bundle_verify.py')
helper.unlink()
os.link(shadow,helper)
run(verify,'unsafe bundle_verify.py')
helper.unlink()
resolver = trusted

for name, path in [('rules', rules), ('guidance', guide), ('example-2', other)]:
    for _ in range(2):
        run(root + ['--verify', name])
        run(root + ['--resolve', name], path=path)
assert all(p.is_file() for p in (consumer/'skills.in').iterdir())
shutil.copy(project/'tests/fixtures/code-standard/AGENTS.md', consumer)
for route, expected in [('code',['rules']), ('documentation',['rules','guidance'])]:
    output = subprocess.check_output([project/'scripts/profile-resolve.sh', *root, '--route',
                                      route, '--role','planner'], env=env, text=True)
    names = [line.partition('=')[2] for line in output.splitlines() if line.startswith('REQUIRED_BUNDLE=')]
    assert names == expected
    for name in names:
        run(root + ['--verify',name])

for bad in ([], root, verify+root, verify+['--resolve','rules'], verify+['--bad'],
            verify+['--local','--local'], ['--verify','rules']):
    run(bad, 'usage')
for bad in ('../rules','Rules','a--b','/abs','name-', 'a.b','1-x'):
    run(root+['--resolve',bad], 'invalid bundle name')
run(root+['--verify','missing'], 'skills.in/missing.lock')
run(verify, 'absolute HOME', HOME='relative')
run(verify, GUIDANCE_WRITING_DIR='unrelated')
run(verify, 'override', LLM_RULES_DIR='')
run(verify, 'override', LLM_RULES_DIR='relative')
run(verify+['--local'], 'conflicting', LLM_RULES_DIR=str(rules))
run(verify+['--local'], 'import')
local = consumer / 'skills.in' / rules.name
shutil.copytree(rules, local)
run(resolve+['--local'], path=local)
run(verify+['--local'])
run(resolve, path=local, LLM_RULES_DIR=str(local))
run(resolve, path=rules)
away = rules.rename(scratch/'absent')
run(verify, 'cache')
away.rename(rules)
(local/'docs/a.md').write_text('changed')
run(resolve+['--local'], 'installed payload')
run(verify, 'installed payload', LLM_RULES_DIR=str(local))
run(verify)
override = scratch / 'alternate guidance'
shutil.copytree(guide, override)
run(root+['--resolve','guidance'], path=override, GUIDANCE_WRITING_DIR=str(override))
(override/'VERSION').unlink()
run(root+['--verify','guidance'], 'VERSION', GUIDANCE_WRITING_DIR=str(override))

metadata = f'repository = owner/project-rules\nasset = project-rules-v{VERSION}.tar.gz\n'
pin.write_text('# rules.lock\n\n'+metadata+original)
run(verify)
for text in ('', original+original, original.rstrip(), original+'unknown = secret-value\n',
             original+'asset = x\n', original.replace('sha256 = ', 'sha256 = X', 1),
             original.replace(VERSION,'v'+VERSION), original.replace(VERSION,'2025-02-29.1'),
             original.replace(VERSION,'2025-01-01.01'), original.replace(' = ', '='),
             original.replace('\n','\r\n'), original+metadata.replace('owner','..'),
             original+metadata.replace(VERSION,'2026-01-01.1'), original+metadata.replace('asset = ','asset = ../')):
    pin.write_text(text)
    run(resolve, 'bundle-resolve: rules:')
pin.write_bytes(b'\xff\n')
run(verify, 'encoding')
for field, reason in [('sha256','archive digest'), ('manifest_sha256','manifest digest')]:
    pin.write_text(''.join(f'{field} = {"0"*64}\n' if line.startswith(field+' = ') else line
                           for line in original.splitlines(keepends=True)))
    run(resolve, reason)
pin.write_text(original)

for path in (pin, pin.parent, rules, rules.parent, rules/'docs', rules/'docs/a.md',
             rules/'bundle.tar.gz', rules/'MANIFEST'):
    saved = path.rename(scratch/'saved')
    path.symlink_to(saved)
    run(resolve, 'unsafe')
    path.unlink()
    saved.rename(path)
for name, reason in [('VERSION','metadata'), ('MANIFEST','metadata'), ('MANIFEST.sha256','metadata'),
                     ('bundle.tar.gz','archive digest'), ('docs/a.md','installed payload')]:
    path = rules/name
    data = path.read_bytes()
    path.write_bytes(data+b'changed')
    run(resolve, reason)
    path.unlink()
    run(verify, 'inventory' if name == 'docs/a.md' else 'missing')
    path.write_bytes(data)
run(verify)
extra = rules/'extra'
extra.touch()
run(verify, 'installed inventory')
extra.unlink()
os.mkfifo(extra)
run(verify, 'unsafe installed')
extra.unlink()
os.link(rules/'docs/a.md', extra)
run(verify, 'unsafe installed')
extra.unlink()

# Pin each malformed tar independently so checks reach the archive reader.
archive = rules/'bundle.tar.gz'
data = archive.read_bytes()
archive.write_bytes(data[:-4])
pin.write_text(original.replace(sha(data), sha(data[:-4])))
run(resolve, 'invalid archive')
for name, reason in [('../escape','unsafe'), ('/absolute','unsafe'), ('a//b','unsafe'),
                     ('././x','unsafe'), ('a\\b','unsafe'), ('docs/a.md','duplicate'),
                     ('docs','duplicate'), ('docs/a.md/b','conflicting'),
                     ('bundle.tar.gz','reserved'), ('unlisted','archive inventory')]:
    pack(rules, pin, extra=[tarfile.TarInfo(name)])
    run(resolve, reason)
for kind in (tarfile.SYMTYPE, tarfile.LNKTYPE, tarfile.FIFOTYPE, tarfile.CHRTYPE):
    entry = tarfile.TarInfo('extra')
    entry.type = kind
    entry.linkname = 'docs/a.md'
    pack(rules, pin, extra=[entry])
    run(verify, 'unsupported')
pack(rules, pin, omit=['docs/a.md'])
run(verify, 'archive inventory')
pack(rules, pin, replace={'docs/a.md': b'different'})
run(resolve, 'archive payload')
for name, data, reason in [('VERSION','2025-01-01.1\n','VERSION mismatch'),
                           ('MANIFEST','docs/a.md\n','manifest inventory'),
                           ('MANIFEST','docs/a.md\ndocs/a.md\n','duplicate'),
                           ('MANIFEST','../bad\n','unsafe'),
                           ('MANIFEST.sha256','bad  docs/a.md\n','checksum'),
                           ('MANIFEST.sha256',('0'*64+'  docs/a.md\n')*2,'duplicate')]:
    path = rules/name
    saved = path.read_bytes()
    path.write_text(data)
    pack(rules, pin)
    run(verify, reason)
    path.write_bytes(saved)
pack(rules, pin)
run(verify)
PY
cleanup_scratch_dir
pass_test "$TEST_NAME"
