#!/bin/sh
set -eu
. "$(dirname "$0")/lib/test_helpers.sh"
setup_scratch_dir
cd "$PROJECT_ROOT"
python3 -IBS - "$DIRECTORY_SCRATCH" <<'PY'
from pathlib import Path
import json
import os
import runpy
import subprocess
import sys

tmp = Path(sys.argv[1])
script = 'tools/interface-runner.py'
r = runpy.run_path(script)
slot, fixture = r['slot'], r['fixture']
env = {'TMPDIR':str(tmp),'DEEPSEEK_API_KEY':'synthetic-only'}
for args in (['1','--live'], ['0'], ['9'], ['1','--liv']):
    p = subprocess.run([sys.executable,'-IBS',script,*args],env=env,capture_output=True)
    assert p.returncode and not p.stdout and b'Traceback' not in p.stderr

def reject(fn, *args):
    try:
        fn(*args)
    except (OSError,ValueError):
        return
    raise AssertionError('unexpected acceptance')

repeat = runpy.run_path('tools/interface-repeat.py')
trial = repeat['slot']
root = tmp/'repeat'
reject(trial,r,root,2)
reject(trial,r,root,1,True)
for n,v in enumerate('ABBA',1):
    result = trial(r,root,n)
    assert result['body_sha256']==repeat['PINS'][v] and result['requests']==1
    assert result['status']=='pending_human_review' and not result['live']
    reject(trial,r,root,n)
reject(trial,r,root,5)
continuation = runpy.run_path('tools/interface-continuation.py')
pins, admit = continuation['PINS'], continuation['admit']
assert set(pins)=={6,7,8}
for number,(fingerprint,tokens) in pins.items():
    admit(number,fingerprint,tokens)
    reject(admit,number,'0'*64,tokens)
    reject(admit,number,fingerprint,tokens+1)
    reject(admit,5,fingerprint,tokens)
pins[6] = (fingerprint,7681)
reject(admit,6,fingerprint,7681)

request = r['payload'](r['walk']['messages']('A','initial'))
for change in [dict(tools=['shell']),dict(max_tokens=4097),dict(model='different'),dict(messages=[])]:
    reject(r['verify_body'], dict(request,**change),r['walk']['messages']('A','initial'),'direct','A')
stream = fixture(request)
for invalid in [stream[:-9],stream+stream,stream.replace(b'deepseek-flash',b'other'),
                stream.replace(b'"prompt_tokens":1000',b'"prompt_tokens":8193'),
                stream.replace(b'"completion_tokens":4',b'"completion_tokens":4100'),
                stream.replace(b'"content":',b'"reasoning_content":'), b'data: [DONE]\n']:
    try:
        r['decode'](invalid)
    except (TypeError,ValueError,KeyError):
        continue
    raise AssertionError('invalid stream accepted')

# Exercise the fixed HTTPS boundary without opening a socket.
calls = []
class FakeConnection:
    status = 200
    headers = None
    def __init__(self,host,timeout):
        assert host == 'api.deepseek.com' and timeout <= 180
        self.headers = self
    def get_content_type(self): return 'text/event-stream'
    def request(self,method,path,body,headers):
        assert method == 'POST' and path == '/chat/completions'
        assert headers['Authorization']=='Bearer synthetic-only'
        assert json.loads(body)==request
        calls.append(method)
    def getresponse(self): return self
    def read(self,size): return stream
    def close(self): pass

os.environ['DEEPSEEK_API_KEY']='synthetic-only'
r['http'].client.HTTPSConnection = FakeConnection
root = tmp/'live-simulation'
root.mkdir()
result = slot(root,1,r['post'])
assert result['live'] and result['requests']==1 and result['peak_micro_usd']==305
reject(slot,root,1,r['post'])
reject(slot,root,2,fixture)
assert calls == ['POST']
assert 'synthetic-only' not in (root/'1/result.json').read_text()
for code in (302,429,503):
    FakeConnection.status = code
    failed = tmp/str(code)
    failed.mkdir()
    assert slot(failed,1,r['post'])['status']=='failed'
    reject(slot,failed,2,r['post'])
    assert not (failed/'1/report.md').exists()
assert len(calls)==4

for status, response in [
    ('truncated',stream.replace(b'"stop"',b'"length"')),
    ('empty',stream.replace(b'Offline fixture.',b'')),
    ('tool_markup',stream.replace(b'Offline fixture.',b'<tool_call>')),
    ('tool_request',stream.replace(b'"content":"Offline fixture."',b'"tool_calls":[{"name":"ignored"}]')),
    ('failed',stream[:-9]),
]:
    folder = tmp/status
    folder.mkdir()
    record = slot(folder,1,lambda body: response)
    assert record['status']==status and record['requests']==1,record
    assert not (folder/'1/report.md').exists() and 'ignored' not in str(record)

def timed_out(body):
    raise TimeoutError('private diagnostic')
folder = tmp/'timeout'
folder.mkdir()
assert slot(folder,1,timed_out)['status']=='failed'
assert 'private diagnostic' not in (folder/'1/result.json').read_text()
reject(slot,folder,1,fixture)

if os.getenv('CHECK_PI_OFFLINE')=='yes':
    # Test the actual Pi processes and a simulated parent transport.
    matrix = tmp/'matrix'
    matrix.mkdir()
    reject(slot,matrix,2,fixture)
    records = {}
    def simulated(body):
        assert not body.get('tools') and 'synthetic-only' not in str(body)
        assert str(tmp) not in str(body) and str(Path.home()) not in str(body)
        return fixture(body).replace(b'Offline fixture.', f'Report {len(records)+1}'.encode())
    for i,(arm,variant,parent) in enumerate(r['SLOTS'],1):
        reviewed = records[parent]['response_sha256'] if parent else None
        if parent:
            reject(slot,matrix,i,simulated)
            reject(slot,matrix,i,simulated,records[1]['response_sha256'])
        records[i] = slot(matrix,i,simulated,reviewed)
        assert records[i]['status']=='pending_human_review' and records[i]['requests']==1, records[i]
        assert (matrix/str(i)/'report.md').read_text()==f'Report {i}'
        if parent:
            assert records[i]['parent_sha256']==reviewed
    assert records[3]['body_sha256']==records[5]['body_sha256']!=records[2]['body_sha256']
    # A separate ledger holds an oversized follow-up and a manual exclusion.
    alternate = tmp/'alternate'
    alternate.mkdir()
    for i in range(1,6):
        (alternate/str(i)).mkdir()
        prior = dict(records[i])
        if i==5:
            text='x'*8000
            (alternate/'5/report.md').write_text(text)
            prior['response_sha256']=r['digest'](text)
        (alternate/str(i)/'result.json').write_text(json.dumps(prior))
    large = slot(alternate,6,fixture,r['digest'](text))
    assert large['status']=='withheld' and large['requests']==0
    assert slot(alternate,7,fixture,withhold=True)['requests']==0
    print('PASS simulated eight-slot matrix, parent binding and exclusions')
PY
cleanup_scratch_dir
pass_test "$TEST_NAME"
