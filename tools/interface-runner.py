"""One frozen case 20 slot. Offline unless explicitly approved for this slot."""
import argparse
import hashlib
import http.client
import json
import os
from pathlib import Path
import runpy
import shutil
import signal
import subprocess
import sys
import tempfile
import time


TOOLS = Path(__file__).resolve().parent
comparison = runpy.run_path(str(TOOLS/'interface-comparison.py'))
walk = comparison['walk']
require = comparison['require']
digest = comparison['digest']
block_network = runpy.run_path(str(TOOLS/'isolated-process.py'))['block_network']
SLOTS = [('direct','A',0), ('pi','B',0), ('pi-ai','B',0), ('pi','A',0), ('direct','B',0),
         ('direct','B',5), ('pi-ai','B',3), ('pi','B',2)]
CLI_PINS = {'A':'47682b3ab04a1c684e43a6c2bce70e2f549cf927c89f1f30e103ffdb47a88290',
            'B':'cb195be33a9ae78a7af0c4122c4dd3e5a217fcc3bb74fe473a00939ae7c13005'}
MODEL = 'deepseek-flash'
LIMIT = 4096
MAX_STREAM = 4 * 1024 * 1024
CASE_PIN = 'b2a3015948cb252ce03e40783026572cfd0a8a51fee1f8f6d3550f60955fbffa'
PI_BUNDLE = 'd2c2c7b5e1478065eaa8a8f41fa73bca206a761b1c1f6149095ed5b6d3f59f5c'


class InputTooLarge(ValueError):
    pass


def canonical(value):
    return json.dumps(value, ensure_ascii=False, sort_keys=True, separators=(',', ':'), allow_nan=False)


def payload(inputs):
    user = dict(role='user', content=[dict(type='text', text=inputs[-1]['content'])])
    return dict(model=MODEL, messages=[*inputs[:-1], user], stream=True,
                stream_options=dict(include_usage=True), max_tokens=LIMIT, thinking=dict(type='disabled'))


def verify_body(body, inputs, arm, variant, work=None, package=None):
    expected = payload(inputs)
    if arm == 'pi':
        system = body['messages'][0]['content']
        # Check all CLI additions against the offline baseline even on round two.
        clean = system.replace(str(work), '<WORK>').replace(str(package), '<PACKAGE>')
        baseline = payload(walk['messages'](variant, 'initial'))
        baseline['messages'] = [dict(role='system',content=clean), baseline['messages'][-1]]
        require(digest(canonical(baseline)) == CLI_PINS[variant], 'CLI instructions changed')
        expected['messages'] = [dict(role='system',content=system), expected['messages'][-1]]
    require(canonical(body) == canonical(expected), 'unexpected request body')
    if arm == 'pi':
        # Do not send local installation paths or random working directories.
        body['messages'][0]['content'] = clean.replace('<WORK>', '/work').replace('<PACKAGE>', '/pi')
    # Conservative byte allowance for text plus a reserve for message framing.
    if len(canonical(body).encode()) > 7680:
        raise InputTooLarge('input exceeds byte budget')
    return body


def post(body):
    connection = http.client.HTTPSConnection('api.deepseek.com', timeout=170)
    try:
        connection.request('POST', '/chat/completions', canonical(body).encode(), headers={
            'Authorization':'Bearer '+os.environ['DEEPSEEK_API_KEY'], 'Content-Type':'application/json',
            'Accept':'text/event-stream'})
        response = connection.getresponse()
        require(response.status == 200 and response.headers.get_content_type() == 'text/event-stream',
                'unexpected HTTP response')
        return response.read(MAX_STREAM+1)
    finally:
        connection.close()


def decode(stream):
    """Extract visible text and counters only. Never log raw chunks or tool arguments."""
    require(len(stream) <= MAX_STREAM, 'oversized response')
    parts = []
    finish = usage = request_id = None
    done = tool = False
    for line in stream.decode('utf-8').split('\n'):
        line = line.strip()
        if not line or line.startswith(':'):
            continue
        require(not done and line.startswith('data:'), 'invalid stream')
        data = line[5:].strip()
        if data == '[DONE]':
            done = True
            continue
        chunk = json.loads(data)
        require(chunk.get('model') == MODEL and 'error' not in chunk, 'unexpected response model or error')
        if request_id is None:
            request_id = chunk['id']
        require(isinstance(request_id,str) and request_id and chunk['id'] == request_id, 'mixed responses')
        if chunk.get('usage') is not None:
            require(usage is None, 'duplicate usage')
            usage = chunk['usage']
        choices = chunk['choices']
        if choices == []:
            continue
        require(len(choices) == 1 and choices[0]['index'] == 0 and finish is None, 'unexpected choice')
        delta = choices[0]['delta']
        require(set(delta) <= {'content','role','reasoning_content','refusal','tool_calls','function_call'} and
                delta.get('role','assistant') == 'assistant' and not delta.get('reasoning_content') and
                not delta.get('refusal'), 'unexpected content')
        tool |= bool(delta.get('tool_calls') or delta.get('function_call'))
        if delta.get('content') is not None:
            require(isinstance(delta['content'], str), 'non-text response')
            parts.append(delta['content'])
        finish = choices[0].get('finish_reason')
    require(done and finish in ('stop','length','tool_calls','function_call'), 'unfinished response')
    require(isinstance(usage,dict), 'missing usage')
    counts = {key:usage[key] for key in ('prompt_tokens','completion_tokens')}
    require(all(type(n) is int and n >= 0 for n in counts.values()) and
            counts['prompt_tokens'] <= 8192 and counts['completion_tokens'] <= LIMIT, 'usage outside budget')
    events = [dict(type='text',text=''.join(parts))]
    if tool or finish in ('tool_calls','function_call'):
        events.append(dict(type='tool_request'))
    events.append(dict(type='truncated' if finish == 'length' else 'stop'))
    return events, dict(counts, provider_id_sha256=digest(request_id), finish_reason=finish)


def fixture(body):
    chunk = dict(id='offline', model=MODEL, object='chat.completion.chunk', created=1)
    text = dict(index=0,delta=dict(role='assistant',content='Offline fixture.'),finish_reason=None)
    end = dict(index=0,delta={},finish_reason='stop')
    rows = [dict(chunk,choices=[text]),dict(chunk,choices=[end]),
            dict(chunk,choices=[],usage=dict(prompt_tokens=1000,completion_tokens=4,total_tokens=1004))]
    return (''.join('data: '+canonical(row)+'\n\n' for row in rows)+'data: [DONE]\n\n').encode()


def pi_args(home, arm, inputs):
    node = Path(shutil.which('node')).resolve()
    pi = Path(shutil.which('pi')).resolve()
    package = pi.parents[2]
    libs = package/'node_modules/@earendil-works'
    for folder in (package, libs/'pi-ai'):
        require(json.loads((folder/'package.json').read_text())['version']=='1.12.0', 'Pi version changed')
    bundle = hashlib.sha256()
    for file in sorted((package/'dist/bundle').rglob('*.js')):
        bundle.update(file.relative_to(package).as_posix().encode()+b'\0'+hashlib.sha256(file.read_bytes()).digest())
    require(bundle.hexdigest() == PI_BUNDLE, 'Pi bundle changed')
    env = dict(PATH=str(node.parent)+':'+os.defpath, HOME=str(home), TMPDIR=str(home),
               PI_OFFLINE='1', DEEPSEEK_API_KEY='synthetic-only', TRIAL_ARM=arm, TRIAL_LIBS=str(libs))
    bridge = TOOLS/'interface-pi.mjs'
    if arm == 'pi-ai':
        (home/'work/input.json').write_text(canonical(inputs))
        return [node,bridge], env, package
    agent = home/'.pi/agent'
    agent.mkdir(parents=True)
    (agent/'settings.json').write_text(canonical(dict(
        retry=dict(enabled=False,provider=dict(maxRetries=0)),compaction=dict(enabled=False))))
    (agent/'models.json').write_text(canonical({'providers':{'deepseek':{
        'modelOverrides':{MODEL:{'maxTokens':LIMIT}}}}}))
    args = [node,'--import',bridge,pi,'--offline','--no-extensions','--no-mcp','--no-skills',
            '--no-context-files','--no-session','--no-approve','--no-prompt-templates','--no-themes',
            '--no-tools','--thinking','off','--provider','deepseek','--model',MODEL,'--print']
    if len(inputs)==2:
        args.extend(['--system-prompt',inputs[0]['content']])
    args.append(inputs[-1]['content'])
    return args, env, package


def pi_exchange(arm, inputs, exchange):
    with tempfile.TemporaryDirectory(prefix='interface-') as folder:
        home = Path(folder).resolve()
        work = home/'work'
        work.mkdir()
        args,env,package = pi_args(home, arm, inputs)
        reader, sender = os.pipe()
        receiver, writer = os.pipe()
        env.update(TRIAL_OUT=str(sender),TRIAL_IN=str(receiver))
        with os.fdopen(reader,'rb') as request, os.fdopen(writer,'wb') as response:
            try:
                child = subprocess.Popen(args,env=env,cwd=work,stdin=subprocess.DEVNULL,
                    stdout=subprocess.PIPE,stderr=subprocess.DEVNULL,pass_fds=(sender,receiver),
                    preexec_fn=block_network,start_new_session=True)
            finally:
                os.close(sender)
                os.close(receiver)
            try:
                data = request.readline(65537)
                require(0 < len(data) <= 65536 and data.endswith(b'\n'), 'missing Pi request')
                stream, result, text = exchange(json.loads(data), work, package)
                if result['status'] != 'pending_human_review':
                    return result, text
                response.write(stream)
                response.close()
                output, _ = child.communicate()
                require(child.returncode == 0 and output.decode().strip() == text.strip(), 'Pi output mismatch')
                return result, text
            finally:
                if child.poll() is None:
                    os.killpg(child.pid, signal.SIGKILL)
                    child.wait()
                child.stdout.close()


def execute(record, inputs, transport):
    arm = record['arm']

    def exchange(body, work=None, package=None):
        require(record['requests'] == 0, 'second request refused')
        record['rendered_sha256'] = digest(canonical(body))
        body = verify_body(body, inputs, arm, record['variant'], work, package)
        record['body_sha256'] = digest(canonical(body))
        record['requests'] = 1
        stream = transport(body)
        events, counts = decode(stream)
        record.update(counts)
        record['peak_micro_usd'] = (counts['prompt_tokens']*3 + counts['completion_tokens']*12 + 9)//10
        result = comparison['replay'](record, events)
        return stream, result, events[0]['text']

    if arm == 'direct':
        return exchange(payload(inputs))[1:]
    return pi_exchange(arm, inputs, exchange)


def load_result(root, number):
    folder = root/str(number)
    require(not folder.is_symlink(), 'invalid slot')
    result = json.loads(comparison['read'](folder/'result.json'))
    arm,variant,parent = SLOTS[number-1]
    require(result['slot'] == number and result['arm'] == arm and result['variant'] == variant
            and result['stage'] == ('initial' if not parent else 'follow-up')
            and result['status'] in ('pending_human_review','empty','truncated','tool_markup',
                                     'tool_request','withheld'), 'incomplete or failed prior slot')
    return result


def timeout(signum, frame):
    raise TimeoutError('slot timeout')


def slot(root, number, transport, reviewed=None, withhold=False):
    require(1 <= number <= len(SLOTS), 'invalid slot')
    arm,variant,parent = SLOTS[number-1]
    revision = 'http-v1' if arm=='direct' else '1.12.0'
    live = transport is post
    case = TOOLS.parent/'prompts/prompts-gates/gates-behavior/20-interface-reviewer-contact-import.md'
    require(hashlib.sha256(case.read_bytes()).hexdigest() == CASE_PIN, 'case changed')
    runner = hashlib.sha256()
    for name in ('interface-runner.py','interface-pi.mjs','interface-comparison.py',
                 'interface-walkthrough.py','isolated-process.py'):
        runner.update(hashlib.sha256((TOOLS/name).read_bytes()).digest())
    previous = [load_result(root,i) for i in range(1,number)]
    require(all(item['live'] is live for item in previous), 'mixed execution modes')
    require(all(item['runner_sha256']==runner.hexdigest() for item in previous), 'runner changed')
    require(sum(item.get('peak_micro_usd',0) for item in previous)+7373 <= 60000, 'budget exhausted')
    text = None
    if parent:
        prior = previous[parent-1]
        if not withhold:
            require(prior['status']=='pending_human_review' and prior['version']==revision and
                    prior['request_sha256']==comparison['pins'][variant], 'ineligible initial report')
            text = comparison['read'](root/str(parent)/'report.md')
            require(reviewed == prior['response_sha256'] == digest(text), 'reviewed digest required')
    else:
        require(not withhold and reviewed is None, 'initial slot takes no parent')
    record = comparison['prepare'](arm,variant,revision,1,text)
    record.update(slot=number, live=live, requests=0, model=MODEL, started=time.time(),
                  runner_sha256=runner.hexdigest(),case_sha256=CASE_PIN,provider='deepseek',
                  python=sys.version.split()[0],served_revision=None)
    if arm!='direct':
        record['pi_bundle_sha256']=PI_BUNDLE
    dest = root/str(number)
    dest.mkdir(mode=0o700)  # Exclusive reservation survives crashes and timeouts.
    if withhold:
        record.update(status='withheld',stage='follow-up',parent_slot=parent,reason='operator')
        del record['request_sha256']
    else:
        start = time.monotonic()
        signal.signal(signal.SIGALRM,timeout)
        signal.alarm(180)
        try:
            inputs = walk['messages'](variant,record['stage'],text)
            require(digest(comparison['encode'](inputs)) == record['request_sha256'], 'changed inputs')
            if len(canonical(payload(inputs)).encode()) > 7680:
                raise InputTooLarge()
            record, output = execute(record,inputs,transport)
            if record['status']=='pending_human_review':
                (dest/'report.md').write_bytes(output.encode())
        except InputTooLarge:
            record.update(status='withheld' if parent else 'failed', reason='input_byte_limit')
        except Exception as error:
            # Never persist provider errors, headers, raw streams, reasoning or tool arguments.
            record.update(status='failed',error=type(error).__name__)
        finally:
            signal.alarm(0)
            record['seconds'] = round(time.monotonic()-start,3)
    (dest/'result.json').write_text(canonical(record)+'\n')
    return record


def main():
    parser = argparse.ArgumentParser(description=__doc__,allow_abbrev=False)
    parser.add_argument('number',type=int,choices=range(1,9))
    parser.add_argument('--live',action='store_true')
    action = parser.add_mutually_exclusive_group()
    action.add_argument('--reviewed-sha256')
    action.add_argument('--withhold', action='store_true')
    args = parser.parse_args()
    os.umask(0o077)
    if args.live:
        require(os.getenv('APPROVE_INTERFACE_SLOT') == f'case20-{args.number}' and
                os.getenv('DEEPSEEK_API_KEY'), 'missing per-slot approval or provider configuration')
    logs = TOOLS.parent/'logs'
    root = logs/('interface-pilot-v1' if args.live else 'interface-rehearsal-v1')
    require(not logs.is_symlink() and not root.is_symlink(), 'invalid evidence location')
    root.mkdir(mode=0o700,parents=True,exist_ok=True)
    record = slot(root,args.number,post if args.live else fixture,args.reviewed_sha256,args.withhold)
    print(canonical(record))
    return int(record['status'] not in ('pending_human_review','withheld'))


if __name__=='__main__':
    try:
        sys.exit(main())
    except (OSError,ValueError,KeyError,TypeError,IndexError) as error:
        sys.exit(f'No dispatch: check approval, prior results and slot identity ({type(error).__name__})')
