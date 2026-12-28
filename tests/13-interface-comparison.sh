#!/bin/sh
set -eu
. "$(dirname "$0")/lib/test_helpers.sh"
setup_scratch_dir
cd "$PROJECT_ROOT"
python3 -IBS - "$DIRECTORY_SCRATCH" <<'PY'
import hashlib
import json
from pathlib import Path
import runpy
import subprocess
import sys

tmp = Path(sys.argv[1])
tool = 'tools/interface-comparison.py'
cmd = [sys.executable, '-IBS', tool, 'pi', 'B', 'fixture']
module = runpy.run_path(tool)
for arm in module['arms']:
    for variant in ('A','B'):
        prepared = module['prepare'](arm, variant, 'fixture', 1)
        assert prepared['status'] == 'prepared' and prepared['request_sha256'] == module['pins'][variant]
record = json.loads(subprocess.check_output(cmd))
assert record == module['prepare']('pi','B','fixture',1)
stop = dict(type='stop')
def text(value):
    return dict(type='text', text=value)
marker = tmp/'must-not-execute'
for events, status in [
    ([], 'missing'), ([stop], 'empty'), ([text('  '),stop], 'empty'),
    ([text('unfinished')], 'incomplete'), ([text('partial'),dict(type='truncated')], 'truncated'),
    ([text('<｜DSML｜'),text(f' calls>touch {marker}'),stop], 'tool_markup'),
    ([text('<tool_call>'),stop], 'tool_markup'),
    ([dict(type='tool_request'),stop], 'tool_request'),
    ([dict(type='tool_request'),dict(type='denied'),text('later text'),stop], 'denied'),
    ([dict(type='error')], 'error'),
]:
    result = module['replay'](record, events)
    assert result['status'] == status and record['status'] == 'prepared'
    assert not marker.exists() and 'later text' not in json.dumps(result)

source, first, report = [tmp/name for name in ('events.json','first.json','report.md')]
source.write_text(json.dumps([text('Private '),text('example.\n'),stop]))
report.write_text('Private example.\n')
first.write_bytes(subprocess.check_output(cmd+['--events',source]))
saved = first.read_bytes()
assert b'Private' not in saved and json.loads(saved)['status'] == 'pending_human_review'
parent = ['--reviewed-parent',first,report]
next_record = json.loads(subprocess.check_output(cmd+parent))
request = subprocess.check_output([sys.executable,'-IBS','tools/interface-walkthrough.py','--variant','B','follow-up',report])
assert next_record['stage'] == 'follow-up' and next_record['request_sha256'] == hashlib.sha256(request).hexdigest()
assert next_record['parent_sha256'] == hashlib.sha256(report.read_bytes()).hexdigest()
assert first.read_bytes() == saved

def reject(argv):
    result = subprocess.run(argv,capture_output=True)
    assert result.returncode and not result.stdout and b'Traceback' not in result.stderr

for changed in (['dsh','B','fixture'], ['pi','A','fixture'], ['pi','B','other'], ['pi','B','fixture','--trial','2']):
    reject(cmd[:3]+changed+parent)
for bad in ([stop,stop], [{'type':'unknown'}], [{'type':'text'}], [{'type':'tool_request','command':'ignored'}], {}):
    source.write_text(json.dumps(bad))
    reject(cmd+['--events',source])
first.write_text(json.dumps(dict(json.loads(saved), status='denied')))
reject(cmd+parent)
first.write_bytes(saved)
report.write_text('Changed.')
reject(cmd+parent)
PY
if [ "${CHECK_PI_OFFLINE:-no}" = yes ]; then
    # Optional Linux probe: disable instruction discovery and check a marker.
    python3 -IBS - "$DIRECTORY_SCRATCH" <<'PY'
import ctypes
import errno
import hashlib
import json
import os
from pathlib import Path
import runpy
import shutil
import subprocess
import sys

if not sys.platform.startswith('linux') or not __debug__:
    sys.exit('Pi probe requires Linux, libseccomp and enabled assertions')
tmp = Path(sys.argv[1])
pi = Path(shutil.which('pi')).resolve()
node = Path(shutil.which('node')).resolve()
package = pi.parents[2]
libs = package/'node_modules/@earendil-works'
for folder in (package, libs/'pi-ai', libs/'pi-agent-core'):
    meta = json.loads((folder/'package.json').read_text())
    print(meta['name'], meta['version'])

# Keep even an unexpected transport from contacting a provider if the mock breaks.
def block_network():
    lib = ctypes.CDLL('libseccomp.so.2')
    lib.seccomp_init.restype = ctypes.c_void_p
    ctx = ctypes.c_void_p(lib.seccomp_init(0x7fff0000))  # SCMP_ACT_ALLOW
    if not ctx:
        raise RuntimeError('seccomp unavailable')
    for name in (b'connect', b'sendto', b'sendmsg', b'sendmmsg', b'io_uring_setup'):
        nr = lib.seccomp_syscall_resolve_name(name)
        if nr < 0 or lib.seccomp_rule_add(ctx, 0x50000 | errno.EPERM, nr, 0):
            raise RuntimeError('cannot restrict networking')
    if lib.seccomp_load(ctx):
        raise RuntimeError('cannot load network restrictions')

mock = tmp/'mock.mjs'
mock.write_text(r'''
import fs from 'node:fs';
let count = 0;
async function offline(url, options) {
    const request = new Request(url, options);
    if (request.url !== 'https://api.deepseek.com/chat/completions') throw Error('unexpected URL');
    const body = await request.json();
    fs.writeFileSync(`${process.env.HOME}/request-${++count}.json`, JSON.stringify(body), {flag:'wx'});
    const event = (delta, finish_reason=null) => 'data: ' + JSON.stringify({
        id:'offline', model:'deepseek-flash', object:'chat.completion.chunk', created:1,
        choices:[{index:0, delta, finish_reason}]
    }) + '\n\n';
    return new Response(event({role:'assistant', content:'Offline fixture.'}) + event({},'stop') +
        'data: [DONE]\n\n', {headers:{'Content-Type':'text/event-stream'}});
}
// Pi installs a global dispatcher during startup. Keep our in-memory fetch.
Object.defineProperty(globalThis,'fetch',{get:()=>offline, set(){}});
''')
layers = tmp/'layers.mjs'
layers.write_text('''
import fs from 'node:fs';
import assert from 'node:assert/strict';
const base = process.argv[2];
const {createModels} = await import(base+'/pi-ai/dist/index.js');
const {deepseekProvider} = await import(base+'/pi-ai/dist/providers/deepseek.js');
const {Agent} = await import(base+'/pi-agent-core/dist/index.js');
const models = createModels();
models.setProvider(deepseekProvider());
const model = models.getModel('deepseek','deepseek-flash');
const inputs = JSON.parse(fs.readFileSync('input.json','utf8'));
const systemPrompt = inputs.length === 2 ? inputs[0].content : '';
const user = inputs.at(-1).content;
const message = {role:'user',content:[{type:'text',text:user}],timestamp:1};
const opts = {fetch:globalThis.fetch,maxTokens:4096,maxRetries:0,apiKey:'synthetic-only'};
const result = await models.completeSimple(model,{systemPrompt,messages:[message]},opts);
assert.equal(result.stopReason,'stop');
assert.equal(result.content[0].text,'Offline fixture.');
const agent = new Agent({initialState:{systemPrompt,model,tools:[],thinkingLevel:'off'},
    streamFn:(m,c,o)=>models.streamSimple(m,c,{...o,...opts})});
await agent.prompt(user);
assert.equal(agent.state.messages.at(-1).content[0].text,'Offline fixture.');
''')
walk = runpy.run_path('tools/interface-walkthrough.py')
baseline = {
    ('A','layers'): '51772446d886d2dc6a6ed0b7395b0b1dc63cb9830500c7e2228d49ab641f1490',
    ('B','layers'): '2d37e7e014f81e1ea4e3a701ed96a1d6f6b0b74fbf0e2bf33ca5035dd2302429',
    ('A','cli'): '47682b3ab04a1c684e43a6c2bce70e2f549cf927c89f1f30e103ffdb47a88290',
    ('B','cli'): 'cb195be33a9ae78a7af0c4122c4dd3e5a217fcc3bb74fe473a00939ae7c13005',
}
for variant in ('A','B'):
    inputs = walk['messages'](variant,'initial')
    for mode in ('layers','cli'):
        home = tmp/(mode+variant)
        work = home/'work'
        work.mkdir(parents=True)
        env = dict(PATH=str(node.parent)+':'+os.defpath, HOME=str(home), TMPDIR=str(home),
                   PI_OFFLINE='1', DEEPSEEK_API_KEY='synthetic-only')
        if mode == 'layers':
            (work/'input.json').write_text(json.dumps(inputs))
            args = [layers,libs]
        else:
            agent = home/'.pi/agent'
            agent.mkdir(parents=True)
            (agent/'settings.json').write_text(json.dumps(dict(
                retry=dict(enabled=False,provider=dict(maxRetries=0)),compaction=dict(enabled=False))))
            (agent/'models.json').write_text(json.dumps({'providers':{'deepseek':{
                'modelOverrides':{'deepseek-flash':{'maxTokens':4096}}}}}))
            (work/'AGENTS.md').write_text('SYNTHETIC-CONTEXT-MARKER')
            args = [pi,'--offline','--no-extensions','--no-mcp','--no-skills','--no-context-files',
                    '--no-session','--no-approve','--no-prompt-templates','--no-themes','--no-tools',
                    '--thinking','off','--provider','deepseek','--model','deepseek-flash','--print']
            if variant == 'B':
                args.extend(['--system-prompt',inputs[0]['content']])
            args.append(inputs[-1]['content'])
        output = subprocess.check_output([node,'--import',mock,*args],cwd=work,env=env,
            stdin=subprocess.DEVNULL,timeout=40,preexec_fn=block_network)
        assert output == (b'Offline fixture.\n' if mode == 'cli' else b'')
        files = sorted(home.glob('request-*.json'))
        assert len(files) == (1 if mode == 'cli' else 2)
        body = json.loads(files[0].read_text())
        assert body == json.loads(files[-1].read_text())
        assert not body.get('tools') and 'SYNTHETIC-CONTEXT-MARKER' not in str(body)
        assert body['max_tokens'] == 4096 and body['thinking']['type'] == 'disabled'
        assert body['model'] == 'deepseek-flash' and body['stream'] is True
        msgs = body['messages']
        assert msgs[-1] == dict(role='user',content=[dict(type='text',text=inputs[-1]['content'])])
        if mode == 'layers':
            assert msgs[:-1] == inputs[:-1]
        else:
            assert len(msgs) == 2 and msgs[0]['role'] == 'system'
            if variant == 'B':
                assert msgs[0]['content'].startswith(inputs[0]['content'])
            msgs[0]['content'] = msgs[0]['content'].replace(str(work),'<WORK>').replace(str(package),'<PACKAGE>')
        normalized = json.dumps(body,ensure_ascii=False,sort_keys=True,separators=(',',':')).encode()
        fingerprint = hashlib.sha256(normalized).hexdigest()
        print(variant, mode, fingerprint)
        assert fingerprint == baseline[variant,mode], 'inspect request drift before adopting a new baseline'
PY
fi
cleanup_scratch_dir
pass_test "$TEST_NAME"
