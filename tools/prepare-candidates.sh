#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
exec python3 -I -B -S -X utf8 - "$@" <<'PY'
import hashlib, os, re, runpy, shutil, subprocess, sys, tempfile
from pathlib import Path

os.umask(0o077)
root = Path.cwd()
guide = root.parent/'00-guidance-writing'
verify = runpy.run_path('scripts/bundle_verify.py')

def require(ok, message):
    if not ok:
        sys.exit('prepare-candidates: '+message)

def git(repo, *args):
    return subprocess.check_output(['git', '--no-optional-locks', *args], cwd=repo, stdin=subprocess.DEVNULL)

def sha(data):
    return hashlib.sha256(data).hexdigest()

require(len(sys.argv)==3 and all(re.fullmatch(r'\d{4}-\d{2}-\d{2}\.[1-9][0-9]*', x, re.ASCII)
                                for x in sys.argv[1:]), 'expected RULES_VERSION GUIDANCE_VERSION')
rules_version, guide_version = sys.argv[1:]
tag = 'refs/tags/v'+guide_version
rules_id = git(root, 'rev-parse', 'HEAD').decode().strip()
guide_id = git(guide, 'rev-parse', '--verify', tag+'^{commit}').decode().strip()
require(git(guide, 'show', guide_id+':VERSION').decode().strip()==guide_version, 'guidance tag mismatch')
require(git(guide, 'show', guide_id+':tools/guidance-bundle.sh') == (guide/'tools/guidance-bundle.sh').read_bytes(),
        'guidance builder differs from selected tag')
output = root/'bundles.out'
require(not output.is_symlink(), 'linked output directory')
output.mkdir(exist_ok=True)
dest = output/f'candidates-{rules_version}-{guide_version}'
require(not os.path.lexists(dest), 'candidate output already exists; preserve it for review')

def build(stage, name, repo, commit, version):
    folder = stage/name
    if name=='rules':
        tree = stage/'source'
        tree.mkdir()
        # Materialize the committed distribution and its builder without touching the worktree.
        paths = git(repo,'ls-tree','-r','--name-only','-z',commit,'--','MANIFEST','tools/rules-bundle.sh',
                    'prompts/prompts-common','prompts/prompts-roles','prompts/prompts-flavors',
                    'prompts/prompts-capabilities','profiles','adapters','bin','scripts')
        for rel in paths.decode().strip('\0').split('\0'):
            path = tree/rel
            path.parent.mkdir(parents=True,exist_ok=True)
            path.write_bytes(git(repo,'show',commit+':'+rel))
        subprocess.run(['sh','tools/rules-bundle.sh','--version',version],cwd=tree,check=True,
                       stdin=subprocess.DEVNULL,stdout=subprocess.DEVNULL)
        (tree/'bundles.out'/('v'+version)).rename(folder)
        shutil.rmtree(tree)
    else:
        # The upstream tar records directory modes. Match its 0775 directories
        # while retaining the private 0700 parent around both staging trees.
        subprocess.run(['sh',guide/'tools/guidance-bundle.sh','--from-tag','--version',version,
                        '--output-dir',folder],env={**os.environ,'TMPDIR':str(stage)},check=True,
                       stdin=subprocess.DEVNULL,stdout=subprocess.DEVNULL,umask=0o002)
    archive, = folder.glob('*.tar.gz')
    digest = sha(archive.read_bytes())
    if name=='guidance':
        existing = guide/'bundles.out'/('v'+version)/archive.name
        if existing.exists():
            require(existing.read_bytes()==archive.read_bytes(), 'guidance differs from existing upstream archive')
    require((folder/'SHA256SUMS').read_text()==f'{digest}  {archive.name}\n', 'checksum mismatch')
    files = {p:stream.read() for p,_,stream in verify['members'](archive,digest)}
    names = sorted(git(repo,'show',commit+':MANIFEST').decode().splitlines())
    expected = {p:git(repo,'show',commit+':'+p) for p in names}
    sums = ''.join(f'{sha(expected[p])}  {p}\n' for p in names).encode()
    expected.update({'VERSION':(version+'\n').encode(),'MANIFEST':('\n'.join(names)+'\n').encode(),
                     'MANIFEST.sha256':sums})
    require(files==expected and (folder/'MANIFEST.sha256').read_bytes()==sums, name+' differs from source')
    pin = f'version = {version}\nsha256 = {digest}\nmanifest_sha256 = {sha(sums)}\n'
    return archive, pin, f'{name} {commit} {len(names)} files {archive.name}\n'

with tempfile.TemporaryDirectory(dir=output) as tmp:
    first, second = Path(tmp)/'first', Path(tmp)/'second'
    first.mkdir()
    second.mkdir()
    pins = first/'skills.in'
    pins.mkdir()
    sources = ''
    for args in [('rules',root,rules_id,rules_version),('guidance',guide,guide_id,guide_version)]:
        archive,pin,source = build(first,*args)
        repeat,other,_ = build(second,*args)
        require(pin==other and archive.read_bytes()==repeat.read_bytes(), 'builds differ')
        (pins/(args[0]+'.lock')).write_text(pin)
        verify['pin'](first,args[0])
        sources += source
        print(source+pin,end='')
    (first/'SOURCES').write_text(sources)
    first.rename(dest)
print('Proposed pins only:',dest.relative_to(root))
PY
