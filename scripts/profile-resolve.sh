#!/bin/sh
# Resolve a local profile; the production bootstrap verifies bundle pins separately.
set -eu
exec python3 -I -B - "$0" "$@" <<'PY'
from pathlib import Path
import re
import subprocess
import sys

ROLES = ('supervisor', 'planner', 'implementor', 'writer', 'recorder')
MODULES = {role: f'prompts/prompts-roles/{i}0-rules-{role}.md'
           for i, role in enumerate(ROLES)}
SPECIALISTS = {'project-reviewer': 'prompts/prompts-roles/50-rules-project-reviewer.md',
               **{role: f'agents/{role}.md' for role in ('prose-writer','prose-reviewer','prose-editor')}}
ROUTES = {
    'code': ('supervisor', 'planner', 'implementor', 'recorder'),
    'documentation': ('supervisor', 'planner', 'writer', 'recorder'),
    'mixed': ROLES,
    'incident': ('supervisor', 'recorder'),
    'handoff': ('supervisor', 'recorder'),
}


def require(condition, message):
    if not condition:
        raise ValueError(message)


def arguments(args):
    flags = ('--root', '--route', '--role')
    options = {}
    for i in range(0, len(args), 2):
        key = args[i]
        require(key in flags, f'unknown option: {key}')
        require(key not in options, f'duplicate option: {key}')
        require(i+1 < len(args) and args[i+1] and not args[i+1].startswith('--'),
                f'missing value for {key}')
        options[key] = args[i+1]
    for key in flags:
        require(key in options, f'{key} required')
    require(options['--route'] in ROUTES, 'unknown route')
    require(options['--role'] in MODULES or options['--role'] in SPECIALISTS, 'unknown role')
    root = Path(options['--root']).resolve(strict=True)
    require(root.is_dir(), 'invalid consumer root')
    return root, options['--route'], options['--role']


def bundle_file(root, name, entries):
    if name != 'MANIFEST':
        require(name in entries, f'unlisted bundle file: {name}')
    path = root
    for part in name.split('/'):
        path /= part
        require(not path.is_symlink(), f'symlink in {name}')
    require(path.is_file() and path.stat().st_size, f'missing or empty bundle file: {name}')
    return path


def parse_profile(path):
    data = path.read_bytes().decode('utf-8')
    require(data.endswith('\n') and '\r' not in data, 'profile requires LF lines')
    fields, roles, routes = set(), {}, set()
    section = guidance = None
    for number, line in enumerate(data[:-1].split('\n'), 1):
        where = f'{path.name}:{number}'
        if not line.startswith(' '):
            section = line.partition(':')[0]
            require(section not in fields, f'{where}: duplicate field')
            fields.add(section)
            if section == 'guidance':
                require(line in ('guidance: always', 'guidance: writing'), f'{where}: invalid guidance')
                guidance = line.split()[1]
            else:
                require(line in ('schema: 1', 'roles:', 'routes:'), f'{where}: invalid profile field')
        elif section == 'roles':
            match = re.fullmatch(r'  ([a-z]+): (fast|reasoning|prose)', line)
            require(match and match[1] in MODULES, f'{where}: invalid role or tier')
            require(match[1] not in roles, f'{where}: duplicate role')
            roles[match[1]] = match[2]
        elif section == 'routes':
            match = re.fullmatch(r'  - ([a-z]+)', line)
            require(match and match[1] in ROUTES, f'{where}: invalid route')
            require(match[1] not in routes, f'{where}: duplicate route')
            routes.add(match[1])
        else:
            raise ValueError(f'{where}: unexpected indentation')
    require(len(fields) == 4 and roles and routes, 'missing or empty profile field')
    for route in sorted(routes):
        for worker in ROUTES[route]:
            require(worker in roles, f'{route} requires {worker}')
    return roles, routes, guidance


def resolve():
    consumer, route, role = arguments(sys.argv[2:])
    script = Path(sys.argv[1]).absolute()
    root = script.parent.parent.resolve(strict=True)
    entries = set()
    manifest = bundle_file(root, 'MANIFEST', entries)
    for line in manifest.read_bytes().decode('utf-8').split('\n'):
        if not line.strip() or line.lstrip().startswith('#'):
            continue
        require(line not in entries, f'duplicate MANIFEST entry: {line}')
        entries.add(line)
    require(script.parent.name == 'scripts' and script.name == 'profile-resolve.sh',
            'invalid resolver location')
    bundle_file(root, 'scripts/profile-resolve.sh', entries)
    parser = bundle_file(root, 'scripts/manifest-parse.sh', entries)
    result = subprocess.run(['sh', str(parser), '--root', str(consumer)], cwd=consumer,
                            stdin=subprocess.DEVNULL, capture_output=True)
    if result.returncode:
        raise ValueError(result.stderr.decode('utf-8', 'replace').strip() or 'manifest parser failed')
    records = result.stdout.decode('utf-8')
    profiles = [line[8:] for line in records.split('\n') if line.startswith('PROFILE=')]
    require(records.startswith('SCHEMA=1\n') and records.endswith('\n') and len(profiles) == 1
            and re.fullmatch('[a-z][a-z0-9-]*', profiles[0]), 'invalid manifest parser output')
    profile = profiles[0]
    path = bundle_file(root, f'profiles/{profile}.yaml', entries)
    roles, routes, guidance = parse_profile(path)
    for worker in roles:
        bundle_file(root, MODULES[worker], entries)
    require(route in routes, f'{profile}: disabled route: {route}')
    if role=='project-reviewer':
        require(route in ('code','documentation','mixed'), 'review requires outcome route')
        module, tier = SPECIALISTS[role], 'reasoning'
        bundle_file(root, module, entries)
    else:
        worker = 'writer' if role in SPECIALISTS else role
        require(worker in ROUTES[route], f'{route}: disabled role: {role}')
        module, tier = SPECIALISTS.get(role, MODULES[worker]), roles[worker]
    output = [f'ROUTE={route}', f'ROLE={role}', f'ROLE_MODULE={module}',
              f'MODEL_TIER={tier}', 'REQUIRED_BUNDLE=rules']
    if guidance == 'always' or route in ('documentation', 'mixed'):
        output.append('REQUIRED_BUNDLE=guidance')
    sys.stdout.buffer.write(result.stdout + ('\n'.join(output)+'\n').encode('ascii'))


try:
    resolve()
except (OSError, ValueError, RuntimeError) as error:
    sys.exit(f'profile-resolve: {error}')
PY
