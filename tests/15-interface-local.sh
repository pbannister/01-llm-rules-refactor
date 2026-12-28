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
assert set(module['CONTROL_PINS'])==set(baseline)
role = module['r']['walk']['reviewer']()
parts = [dict(type='text',text=module['packet']),dict(type='text',text='<system-reminder>\nThe following information describes your current session:\n\nCurrent working directory: "/tmp/mock/work".\n</system-reminder>')]
native = dict(model=module['model'],messages=[dict(role='user',content=parts)],stream=True,
              thinking=dict(type='disabled'),max_tokens=4096,system=role.rstrip('\n'),tools=[],
              dsh_plugin_packages=['discard-this'])
def project(request):
    return module['project']('dsh',request,'/tmp/mock','messages')
projected = project(native)
assert '/sandbox/work' in str(projected) and '/tmp/mock' not in str(projected)
assert 'discard-this' not in str(projected) and 'tools' not in projected
for changes in [dict(tools=['shell']),dict(model='other'),dict(max_tokens=8192),dict(temperature=0),
                dict(thinking=dict(type='enabled')),dict(system='changed'),dict(dsh_session_log='private'),
                dict(messages=[dict(role='user',content=[parts[0],dict(type='text',text='changed')])])]:
    try:
        project(dict(native,**changes))
    except ValueError:
        continue
    raise AssertionError('unexpected projection')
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
    for arm in baseline:
        candidate = module['probe'](arm,True)
        assert candidate['version']==baseline[arm]['version']
        assert candidate['launcher_sha256']==baseline[arm]['launcher_sha256']
        request, = candidate['requests']
        assert request['kind']=='review' and request['role_present'] and request['packet_present']
        assert request['tools']==0 and request['limit']==4096 and request['thinking']=='disabled'
        assert request['projected_sha256']==module['CONTROL_PINS'][arm] and not request['direct_body']
        print('PASS controlled',arm,request['projected_bytes'],'bytes')
PY
pass_test "$TEST_NAME"
