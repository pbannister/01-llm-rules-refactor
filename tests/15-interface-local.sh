#!/bin/sh
set -eu
. "$(dirname "$0")/lib/test_helpers.sh"
cd "$PROJECT_ROOT"
python3 -IBS - <<'PY'
import difflib
import json
import os
from pathlib import Path
import runpy
import socket
import subprocess
import sys

module = runpy.run_path('tools/interface-local.py')
baseline = json.loads(Path('tests/fixtures/interface-local-v1.json').read_text())
assert sorted(baseline)==['aider','dsh','opencode']
for arm, expected in baseline.items():
    review,*other = expected['requests']
    assert review['kind']=='review' and review['packet_present'] and review['stream']
    assert [c['kind'] for c in other]==([] if arm=='aider' else ['title'])
    assert expected['review_marker_in_stdout'] and not expected['title_marker_in_stdout']
    assert all(c['model']==module['model'] for c in expected['requests'])
body = module['r']['payload']([dict(role='user',content=module['packet'])])
describe = module['describe']
def sample(home,day):
    msg = dict(role='system',content=f'{home}/work {day}')
    return describe(dict(body,messages=[msg,*body['messages']]),home,'chat')
first = sample('/tmp/a','2026-12-28')
assert first==sample('/tmp/b','2027-01-01')
assert first!=sample('/tmp/b','changed instructions')
assert first['extra_characters']==0 and first['packet_present']
if os.getenv('CHECK_LOCAL_HARNESSES')=='yes':
    with socket.socket() as server:
        server.bind(('127.0.0.1',0))
        server.listen()
        port = server.getsockname()[1]
        subprocess.run([sys.executable,'-IBS','-c',f'''import errno,socket
assert socket.socket().connect_ex(('127.0.0.1',{port}))==errno.EACCES
try: socket.socket(socket.AF_INET,socket.SOCK_DGRAM)
except PermissionError: pass
else: raise AssertionError('UDP available')
'''],preexec_fn=lambda:module['restrict'](port-1),env={},check=True,timeout=5)
    actual = {arm:module['probe'](arm) for arm in baseline}
    def lines(value):
        return json.dumps(value,sort_keys=True,indent=2).splitlines(True)
    if baseline!=actual:
        sys.exit(''.join(difflib.unified_diff(lines(baseline),lines(actual),'baseline','candidate')))
    print('PASS isolated OpenCode, dsh and Aider request comparison')
PY
pass_test "$TEST_NAME"
