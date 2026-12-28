#!/bin/sh
# Optional offline Aider Ask composition probe for the pipx installation.
set -eu
. "$(dirname "$0")/lib/test_helpers.sh"
setup_scratch_dir
cd "$PROJECT_ROOT"
python3 -IBS - "$DIRECTORY_SCRATCH" <<'PY'
import hashlib
import json
import os
from pathlib import Path
import runpy
import shutil
import subprocess
import sys

home = Path(sys.argv[1])
work = home/'work'
work.mkdir()
launcher = Path(shutil.which('aider') or 'missing-aider')
line = launcher.read_text().splitlines()[0]
if not line.startswith('#!/') or ' ' in line:
    sys.exit('expected an Aider script with an absolute interpreter')
env = dict(PATH=os.defpath, HOME=str(home), TMPDIR=str(home),
           LITELLM_LOCAL_MODEL_COST_MAP='True', DEEPSEEK_API_KEY='synthetic-only')
guard = runpy.run_path('tools/isolated-process.py')['block_network']
packet = runpy.run_path('tools/interface-walkthrough.py')['render'](['initial'])
(home/'input.txt').write_text(packet)
probe = '''
from aider.main import main
from pathlib import Path
import json, sys
args = ('--model deepseek/deepseek-flash --chat-mode ask --no-git --no-auto-commits '
        '--no-check-update --no-show-release-notes --no-analytics --no-detect-urls '
        '--no-suggest-shell-commands --no-auto-test --no-auto-lint --no-pretty '
        '--no-show-model-warnings --dry-run --map-tokens 0').split()
coder = main(args, return_coder=True)
assert coder.edit_format == 'ask'
coder.cur_messages = [dict(role='user', content=Path('../input.txt').read_text())]
messages = coder.format_messages().all_messages()
Path('../result.json').write_text(json.dumps(messages))
print('Python', sys.version.split()[0])
'''
for command in ([launcher,'--version'],[line[2:],'-IB','-c',probe]):
    subprocess.run(command,env=env,cwd=work,preexec_fn=guard,stdin=subprocess.DEVNULL,timeout=45,check=True)
messages = json.loads((home/'result.json').read_text())
assert [m['role'] for m in messages] == ['system','user','assistant','user']
assert messages[0]['content'].startswith('Act as an expert code analyst.')
assert messages[-1]['content'] == packet+'\n\n'
print('Constructed messages:', [(m['role'],len(m['content'])) for m in messages])
print('Added user characters:', len(messages[-1]['content'])-len(packet))
print('Final suffix:', repr(messages[-1]['content'][len(packet):]))
print('Message digest:',hashlib.sha256((home/'result.json').read_bytes()).hexdigest())
PY
cleanup_scratch_dir
pass_test "$TEST_NAME"
