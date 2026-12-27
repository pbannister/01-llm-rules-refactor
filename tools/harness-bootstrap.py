"""Entry point for the independently installed harness-launch archive."""
import os
from pathlib import Path
import sys

import bundle_verify as checks

VERSION = '1.0.0'
LAUNCHER = 'bin/harness-launch.sh'
PROTOCOL = 'scripts/launcher-protocol.txt'


def project(args):
    boundary = args.index('--') if '--' in args else len(args)
    index = None
    for i, arg in enumerate(args):
        if arg == '--project':
            checks.require(i < boundary and index is None, 'duplicate or misplaced --project')
            checks.require(i+1 < boundary and args[i+1] and not args[i+1].startswith('-'),
                           '--project requires a directory')
            index = i
        elif arg.partition('=')[0] in ('--project', '--project-dir', '--root', '-p'):
            raise checks.Failure('use only --project DIR to select the project')
    root = Path('.' if index is None else args[index+1]).resolve(strict=True)
    checks.require(root.is_dir() and str(root).isprintable(), 'invalid project directory')
    if index is None:
        args[boundary:boundary] = ['--project', str(root)]
    else:
        args[index+1] = str(root)
    return root


def main(args):
    if args == ['--version']:
        print('harness-launch ' + VERSION)
        return
    root = project(args)
    fields, original = checks.pin(root, 'rules')
    rules = checks.installation(root, 'rules', fields['version'], False)
    checks.verify(rules, fields)
    inventory = checks.lines((rules/'MANIFEST').read_bytes(), 'MANIFEST')
    checks.require(LAUNCHER in inventory, 'missing launcher; select a rules release with bin/harness-launch.sh')
    launcher = rules / LAUNCHER
    checks.regular(launcher, LAUNCHER)
    checks.require(os.access(launcher, os.X_OK), 'rules launcher is not executable')
    checks.require(PROTOCOL in inventory and (rules/PROTOCOL).read_bytes() == b'1\n',
                   'launcher protocol 1 required; upgrade the bootstrap or select a compatible rules release')
    os.chdir(root)
    os.environ['PWD'] = str(root)
    checks.require(checks.pin(root, 'rules')[1] == original, 'rules pin changed before delegation')
    try:
        os.execv(launcher, [str(launcher), *args])
    except OSError:
        raise checks.Failure('cannot execute verified launcher; check its format and interpreter') from None


if __name__ == '__main__':
    try:
        main(sys.argv[1:])
    except checks.Failure as error:
        sys.exit(f'harness-launch: {error}')
    except checks.ARCHIVE_ERRORS:
        sys.exit('harness-launch: invalid rules archive or metadata')
    except (OSError, RuntimeError):
        sys.exit('harness-launch: check project directory, rules pin and installed files')
