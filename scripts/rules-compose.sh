#!/bin/sh
# Compose one prompt on stdout; byte counts or a diagnostic go to stderr.
set -eu
exec python3 -I -B - "$0" "$@" <<'PY'
from pathlib import Path
import re
import subprocess
import sys

ROLES = ('supervisor', 'planner', 'implementor', 'writer', 'recorder')
RELEASE = 'capability:capabilities-artifacts/04-release-and-publishing'
VERSION = 'capability:capabilities-artifacts/02-version-information'
DIRECTORIES = {'capability': 'prompts-capabilities', 'flavor': 'prompts-flavors'}


def require(condition, message):
    if not condition:
        raise ValueError(message)


def overlay_path(key):
    kind, _, name = key.partition(':')
    pattern = r'[0-9]{2}-[a-z][a-z0-9-]*'
    if kind == 'capability':
        if name.startswith(('artifacts/', 'execution/')):
            raise ValueError(f'obsolete capability ID: {name}; use capabilities-{name}')
        pattern = r'capabilities-(artifacts|execution)/' + pattern
    require(kind in DIRECTORIES and re.fullmatch(pattern, name), f'invalid overlay: {key}')
    return f'prompts/{DIRECTORIES[kind]}/{name}.md'


def arguments(argv):
    options, selected = {}, set()
    for i in range(0, len(argv), 2):
        flag = argv[i]
        require(flag in ('--root', '--role', '--route', '--pass', '--release-kind',
                         '--capability', '--flavor'), f'unknown argument: {flag}')
        require(i+1 < len(argv) and argv[i+1] and not argv[i+1].startswith('--'),
                f'missing value for {flag}')
        value = argv[i+1]
        if flag[2:] in DIRECTORIES:
            key = flag[2:] + ':' + value
            overlay_path(key)
            require(key not in selected, f'duplicate selection: {key}')
            selected.add(key)
        else:
            require(flag not in options, f'duplicate argument: {flag}')
            options[flag] = value
    for flag in ('--root', '--role', '--route'):
        require(flag in options, f'{flag} required')
    role = options['--role']
    require(options.get('--pass') in (('1', '2') if role == 'writer' else (None,)),
            'only Writer requires --pass 1 or 2')
    kinds = ('program', 'assets') if RELEASE in selected else (None,)
    require(options.get('--release-kind') in kinds, 'invalid or missing --release-kind')
    return options, selected


def file_at(root, name, optional=False):
    path = root
    for part in name.split('/'):
        require(part not in ('', '.', '..') and '\\' not in part, f'invalid path: {name}')
        path /= part
        try:
            path.lstat()
        except FileNotFoundError:
            if optional:
                return None
            raise ValueError(f'missing file: {name}') from None
        require(not path.is_symlink(), f'symlink in {name}')
    require(path.is_file(), f'expected regular file: {name}')
    return path


def text(path):
    data = path.read_bytes()
    try:
        value = data.decode('utf-8')
    except UnicodeError:
        raise ValueError(f'{path.name}: invalid UTF-8') from None
    require(value.strip() and not re.search(r'[\x00-\x08\x0b-\x1f\x7f]', value),
            f'{path.name}: empty file or invalid control character')
    return value


class Bundle:
    def __init__(self, root):
        self.root = root
        self.entries = set()
        for line in text(file_at(root, 'MANIFEST')).split('\n'):
            if not line.strip() or line.lstrip().startswith('#'):
                continue
            require(line not in self.entries, f'duplicate MANIFEST entry: {line}')
            self.entries.add(line)

    def path(self, name):
        require(name in self.entries, f'unlisted bundle file: {name}')
        return file_at(self.root, name)

    def read(self, name):
        return text(self.path(name))

    def helper(self, script, consumer, *args):
        result = subprocess.run(['sh', str(self.path('scripts/' + script)), '--root',
                                 str(consumer), *args], stdin=subprocess.DEVNULL,
                                capture_output=True, cwd=consumer)
        if result.returncode:
            detail = result.stderr.decode('utf-8', 'replace').strip()
            raise ValueError(f'{script}: exit {result.returncode}: {detail}')
        return result.stdout.decode('utf-8')


def metadata(key, value):
    fields = {}
    for line in value.split('\n'):
        if not re.search(r'<!--\s*(roles|rule|requires|conflicts)\b', line):
            continue
        match = re.fullmatch(r'<!-- (roles|rule|requires|conflicts): (\S+(?: \S+)*) -->', line)
        require(match, f'{key}: malformed overlay metadata')
        field, words = match.groups()
        require(field not in fields, f'{key}: duplicate {field} declaration')
        fields[field] = words.split(' ')
    roles = fields.get('roles', [])
    require(roles and roles == [r for r in ROLES if r in roles], f'{key}: invalid roles')
    if key.startswith('flavor:'):
        require(roles == ['implementor'], f'{key}: invalid flavor roles')
    marker = Path(overlay_path(key)).stem[3:]
    require(fields.get('rule') == [marker], f'{key}: invalid ownership marker')
    return fields


def overlays(bundle, declared, selected, role, kind):
    sources, fields, markers = {}, {}, set()
    for key in sorted(declared):
        path = overlay_path(key)
        sources[path] = bundle.read(path)
        fields[key] = metadata(key, sources[path])
        marker = fields[key]['rule'][0]
        require(marker not in markers, f'duplicate ownership marker: {marker}')
        markers.add(marker)
    for key, data in fields.items():
        for field in ('requires', 'conflicts'):
            refs = data.get(field, [])
            require(len(set(refs)) == len(refs) and key not in refs, f'{key}: invalid {field}')
            for ref in refs:
                try:
                    known = overlay_path(ref) in bundle.entries
                except ValueError:
                    known = False
                require(known, f'{key}: unknown dependency or conflict: {ref}')
    for key in sorted(selected):
        require(key in fields, f'undeclared overlay: {key}')
        require(role in fields[key]['roles'], f'{key}: ineligible for {role}')
        for ref in fields[key].get('requires', []):
            require(ref in selected, f'{key}: missing dependency: {ref}')
        for ref in fields[key].get('conflicts', []):
            require(ref not in selected, f'{key}: conflict with {ref}')
    if kind == 'program':
        require(VERSION in declared and (role != 'implementor' or VERSION in selected),
                f'program release: missing dependency: {VERSION}')
    # Dependencies constrain selection, never the canonical output order.
    pending = {key: set(fields[key].get('requires', [])) for key in selected}
    if kind == 'program' and role == 'implementor':
        pending[RELEASE].add(VERSION)
    while pending:
        ready = [key for key, deps in pending.items() if deps.isdisjoint(pending)]
        require(ready, 'dependency cycle: ' + ', '.join(sorted(pending)))
        for key in ready:
            del pending[key]
    return sources


def deviations(path, sources):
    # Locate every anchor against the original text, including inactive overlays.
    edits = {}
    for block in text(path).rstrip('\n').split('\n\n'):
        match = re.fullmatch(r'Source: (\S+)\n> (.+)\nReplace: (.+)\nReason: (.+)', block)
        require(match, 'invalid deviation: expected Source, quote, Replace and Reason')
        name, quote, replacement, reason = match.groups()
        require(name in sources, f'protected or undeclared deviation source: {name}')
        require(replacement.strip() and reason.strip() and '<!--' not in replacement,
                f'{name}: invalid deviation')
        lines = sources[name].split('\n')
        require(lines.count(quote) == 1, f'{name}: missing or ambiguous anchor')
        index = lines.index(quote)
        require(index and lines[index-1] == '<!-- overridable -->' and '<!--' not in quote,
                f'{name}: anchor is not overridable')
        changes = edits.setdefault(name, {})
        require(index not in changes, f'{name}: duplicate anchor')
        changes[index] = replacement
    return edits


def guidance(bundle, consumer, specialist=None):
    inventory = bundle.read('scripts/guidance-inventory.txt').split('\n')
    require(len(inventory) == 9 and not inventory[-1]
            and re.fullmatch(r'checklist/[a-z0-9-]+\.md', inventory[0])
            and inventory[1] == 'guidance/README.md'
            and all(re.fullmatch(fr'guidance/{i:02}-[a-z0-9-]+\.md', name)
                    for i, name in enumerate(inventory[2:-1])), 'invalid guidance inventory')
    result = bundle.helper('bundle-resolve.sh', consumer, '--resolve', 'guidance')
    directory = result[:-1] if result.endswith('\n') else result
    require(not re.search(r'[\x00-\x1f\x7f]', directory) and Path(directory).is_absolute(),
            'guidance resolver must return one absolute directory')
    root = Path(directory)
    require(root.is_dir() and root.resolve(strict=True) == root, 'invalid guidance directory')
    guide = Bundle(root)
    modules = sorted(n for n in guide.entries if re.fullmatch(r'guidance/[0-9]{2}-[a-z0-9-]+\.md', n))
    for name in inventory[2:-1]:
        require(name in modules, f'unlisted guidance module: {name}')
    parts = []
    if specialist:
        require(specialist in ('agents/prose-writer.md','agents/prose-reviewer.md','agents/prose-editor.md'),
                'unknown guidance agent')
        parts.append((specialist,guide.read(specialist)))
        if specialist == 'agents/prose-writer.md':
            return parts
    return parts + [(name, guide.read(name)) for name in (*inventory[:2], *modules)]


def compose():
    options, selected = arguments(sys.argv[2:])
    role, route = options['--role'], options['--route']
    consumer = Path(options['--root']).resolve(strict=True)
    require(consumer.is_dir(), 'invalid consumer root')
    bundle = Bundle(Path(sys.argv[1]).resolve(strict=True).parent.parent)
    config = bundle.helper('profile-resolve.sh', consumer, '--role', role, '--route', route)
    module, declared = None, set()
    for line in config.split('\n'):
        key, _, value = line.partition('=')
        if key == 'ROLE_MODULE':
            require(module is None, 'duplicate role module')
            module = value
        elif key in ('CAPABILITY', 'FLAVOR'):
            declared.add(key.lower() + ':' + value)
    require(module, 'missing role module')
    sources = overlays(bundle, declared, selected, role, options.get('--release-kind'))
    dev = file_at(consumer, 'prompts/20-deviations.md', optional=True)
    edits = deviations(dev, sources) if dev else {}
    kernel = 'prompts/prompts-common/00-rules-kernel.md'
    components = [(kernel, bundle.read(kernel))]
    if role.startswith('prose-'):
        require(module == f'agents/{role}.md', 'mismatched guidance agent')
        components.extend(guidance(bundle, consumer, module))
    else:
        components.append((module, bundle.read(module)))
    for key in sorted(selected):
        name = overlay_path(key)
        components.append((name, sources[name]))
    if options.get('--pass') == '2':
        components.extend(guidance(bundle, consumer))
    local = file_at(consumer, 'prompts/10-project.md', optional=True)
    if local:
        components.append(('project/prompts/10-project.md', text(local)))

    output, report = bytearray(), []
    for name, value in components:
        lines = value.split('\n')
        added = 0
        for index, replacement in edits.get(name, {}).items():
            lines[index] = replacement
            added += len(replacement.encode('utf-8')) + 1
        chunk = ('\n' if output else '') + '\n'.join(lines)
        if not chunk.endswith('\n'):
            chunk += '\n'
        data = chunk.encode('utf-8')
        output.extend(data)
        report.append(f'{len(data)-added}\t{name}')
        if added:
            report.append(f'{added}\tproject/prompts/20-deviations.md:{name}')
    report.append(f'{len(output)}\tTOTAL')
    sys.stdout.buffer.write(output)
    sys.stderr.buffer.write(('\n'.join(report)+'\n').encode('utf-8'))


try:
    compose()
except (OSError, ValueError, RuntimeError) as error:
    sys.exit(f'rules-compose: {error}')
PY
