"""Optional Linux probe: trusted CLIs, synthetic keys, local provider only."""
import ctypes as c
import hashlib
import http.server
import json
import os
from pathlib import Path
import platform
import re
import runpy
import secrets
import shutil
import signal
import socket
import subprocess
import sys
import tempfile
import time

TOOLS = Path(__file__).resolve().parent
r = runpy.run_path(str(TOOLS/'interface-runner.py'))
model = r['MODEL']
CONTROL_PINS = {
    'opencode':'e54ccf3093a13764ada7218684b49f1d3a7675f2f17d0d2c6d5d7209ddffde66',
    'dsh':'d24ca62103188b542fe4bcd775aba3ea54850ee78ad56b85190c85bda4b5b8d2',
    'aider':'0d2faf0233a7648f861a9b1015dd1ae11fb4373020018688e52b51fde1f06aa0',
}
packet = r['walk']['render'](['initial'])
if r['digest'](packet)!='6dea3e6dc008d7d3c85f2fe44964d7c8378431c373a12e9de16efc3895e6d2bc':
    raise ValueError('pilot packet changed')


def project(arm,body,home,protocol):
    """Isolate message differences for offline comparison. No HTTP transport."""
    require = r['require']
    target = r['walk']['messages']('B','initial')
    require(r['digest'](r['comparison']['encode'](target))==r['comparison']['pins']['B'],'changed B')
    role = target[0]['content']
    expected = dict(model=model,stream=True,thinking={'type':'disabled'},max_tokens=4096)
    if arm=='opencode':
        expected['max_completion_tokens'] = expected.pop('max_tokens')
        expected['stream_options'] = {'include_usage':True}
    if arm=='dsh':
        expected['tools'] = []
        require(protocol=='messages' and set(body)==set(expected)|{'messages','system','dsh_plugin_packages'},
                'unexpected Messages fields')
        messages = [dict(role='system',content=body['system']),*body['messages']]
    else:
        require(arm in ('aider','opencode') and protocol=='chat' and set(body)==set(expected)|{'messages'},
                'unexpected chat fields')
        messages = body['messages']
    require(r['canonical']({k:body[k] for k in expected})==r['canonical'](expected),'changed controls')
    roles = ['system','user','assistant','user'] if arm=='aider' else ['system','user']
    require([m['role'] for m in messages]==roles and all(set(m)=={'role','content'} for m in messages),
            'unexpected message sequence')
    system = messages[0]['content']
    last = messages[-1]['content']
    if arm=='dsh':
        require(system==role.rstrip('\n') and isinstance(last,list) and len(last)==2 and
                all(set(part)=={'type','text'} and part['type']=='text' for part in last) and
                last[0]['text']==packet,'changed dsh text')
        parts = [p['text'] for p in last]
    else:
        require(system.startswith(role) and last==packet+('\n\n' if arm=='aider' else ''),'changed chat text')
        parts = [last]
    def clean(text):
        text = text.replace(str(home),'/sandbox')
        if arm=='opencode':
            text = re.sub(r"(?m)^Today's date: [A-Za-z]{3} [A-Za-z]{3} +\d\d? \d{4}$",
                          "Today's date: Mon Dec 28 2026",text)
        return text
    projected = r['payload'](target)
    projected['messages'] = [dict(role=m['role'],content=clean(m['content'])) for m in messages[:-1]]
    projected['messages'].append(dict(role='user',content=[dict(type='text',text=clean(t)) for t in parts]))
    encoded = r['canonical'](projected)
    require(len(encoded.encode())<=7680 and str(home) not in encoded,'invalid projection')
    require(r['digest'](encoded)==CONTROL_PINS[arm],'unreviewed message change')
    return projected


def describe(body,home,protocol,controlled=False,captures=None):
    messages = list(body['messages'])
    if 'system' in body:
        messages.insert(0,dict(role='system',content=body['system']))
    def content(m):
        parts = m['content']
        return parts if isinstance(parts,str) else ''.join(p.get('text','') for p in parts)
    system = ''.join(content(m) for m in messages if m['role']=='system')
    user = content(messages[-1])
    kind = 'title' if system.startswith(('You name conversations','Create a concise title')) else 'review'
    tools = body.get('tools',[])
    def normalized(text):
        return re.sub(r'\b\d{4}-\d{2}-\d{2}\b','<DATE>',text.replace(str(home),'<HOME>'))
    details = {}
    if controlled:
        target = r['walk']['messages']('B','initial')
        projected = r['canonical'](project(controlled,body,home,protocol))
        if captures is not None:
            captures.append(projected)
        details = dict(role_exact=system==target[0]['content'],role_present=target[0]['content'].strip() in system,
                       projected_sha256=r['digest'](projected),projected_bytes=len(projected.encode()),
                       user_exact=user==packet,system_extra=len(system)-len(target[0]['content']),
                       direct_body=r['canonical'](body)==r['canonical'](r['payload'](target)),
                       home_present=str(home) in r['canonical'](body))
    return dict(**details,kind=kind,protocol=protocol,model=body.get('model'),fields=sorted(body),
                roles=[m['role'] for m in messages],system_sha256=r['digest'](normalized(system)),
                messages_sha256=r['digest'](normalized(r['canonical'](messages))),
                tools=len(tools),tools_sha256=r['digest'](r['canonical'](tools).replace(str(home),'<HOME>')),
                packet_present=packet.strip() in user,extra_characters=len(user)-len(packet) if user.startswith(packet) else None,
                limit=body.get('max_tokens',body.get('max_completion_tokens')),temperature=body.get('temperature'),
                stream=body.get('stream'),thinking=body.get('thinking',{}).get('type'))


def restrict(*ports):
    # Landlock ABI 4+: allow TCP connects only to the temporary fixture port.
    # Block datagram/raw sockets and families above AF_INET; no UDP name lookups.
    libc = c.CDLL(None)
    if platform.machine()!='x86_64' or libc.syscall(444,0,0,1)<4 or libc.prctl(38,1,0,0,0):
        raise RuntimeError('requires Linux x86_64 with Landlock networking')
    rules = (c.c_uint64*2)(0,2)
    fd = libc.syscall(444,c.byref(rules),16,0)
    for port in ports:
        entry = (c.c_uint64*2)(2,port)
        if fd<0 or libc.syscall(445,fd,2,c.byref(entry),0):
            raise RuntimeError('cannot register fixture port')
    if libc.syscall(446,fd,0):
        raise RuntimeError('cannot restrict TCP')
    os.close(fd)
    lib = c.CDLL('libseccomp.so.2')
    lib.seccomp_init.restype = c.c_void_p
    ctx = c.c_void_p(lib.seccomp_init(0x7fff0000))
    if not ctx:
        raise RuntimeError('seccomp unavailable')
    class Compare(c.Structure):
        _fields_ = [('arg',c.c_uint),('op',c.c_int),('a',c.c_uint64),('b',c.c_uint64)]
    for name,cond in [(b'io_uring_setup',None),(b'socket',Compare(0,6,2,0)),
                      (b'socket',Compare(1,7,15,2)),(b'socket',Compare(1,7,15,3))]:
        nr = lib.seccomp_syscall_resolve_name(name)
        if nr<0 or lib.seccomp_rule_add_array(ctx,0x50001,nr,int(cond is not None),c.byref(cond) if cond else None):
            raise RuntimeError('cannot restrict sockets')
    if lib.seccomp_load(ctx):
        raise RuntimeError('cannot apply seccomp')


class Handler(http.server.BaseHTTPRequestHandler):
    timeout = 5
    def log_message(self,*args):
        pass

    def do_GET(self):
        self.server.unexpected = True
        self.send_error(404)

    def do_POST(self):
        size = int(self.headers.get('Content-Length','0'))
        if not 0<size<=2**20 or len(self.server.calls)>=8 or not self.path.endswith(('/chat/completions','/messages')):
            self.server.unexpected = True
            self.send_error(400)
            return
        try:
            body = json.loads(self.rfile.read(size))
            protocol = 'messages' if self.path.endswith('/messages') else 'chat'
            info = describe(body,self.server.home,protocol,self.server.controlled,self.server.captures)
        except (ValueError,TypeError,KeyError,IndexError,AttributeError):
            self.server.unexpected = True
            self.send_error(400)
            return
        self.server.calls.append(info)
        data = r['fixture'](body)
        if self.path.endswith('/messages'):
            usage = dict(input_tokens=1000,output_tokens=4)
            events = [dict(type='message_start',message=dict(id='msg_fixture',type='message',role='assistant',
                       model=model,content=[],stop_reason=None,usage=usage)),
                      dict(type='content_block_start',index=0,content_block=dict(type='text',text='')),
                      dict(type='content_block_delta',index=0,delta=dict(type='text_delta',text='Offline fixture.')),
                      dict(type='content_block_stop',index=0),
                      dict(type='message_delta',delta=dict(stop_reason='end_turn',stop_sequence=None),usage=usage),
                      dict(type='message_stop')]
            data = ''.join('event: '+e['type']+'\ndata: '+json.dumps(e)+'\n\n' for e in events).encode()
        if info['kind']=='title':
            data = data.replace(b'Offline fixture.',b'Synthetic title')
        self.send_response(200)
        self.send_header('Content-Type','text/event-stream')
        self.send_header('Content-Length',str(len(data)))
        self.end_headers()
        self.wfile.write(data)


def command(arm,home,url,controlled=False):
    exe = Path(shutil.which(arm)).absolute()
    if arm=='dsh' and exe.stat().st_size<4096 and b'.nvm/versions/node/v26.13.1/bin' in exe.read_bytes():
        exe = Path.home()/'.nvm/versions/node/v26.13.1/bin/dsh'
    env = dict(HOME=str(home),TMPDIR=str(home),PATH=str(exe.parent)+':'+os.defpath,
               DEEPSEEK_API_KEY='synthetic-only',DEEPSEEK_BASE_URL=url,
               LITELLM_LOCAL_MODEL_COST_MAP='True',DSH_HOME=str(home/'dsh'))
    if controlled:
        role = r['walk']['reviewer']()
    if arm=='opencode':
        env['OPENCODE_PASSWORD'] = secrets.token_urlsafe(32)
        provider = dict(env=['DEEPSEEK_API_KEY'],package='@opencode/ai/providers/openai-compatible',
                        settings=dict(baseURL=url),models={model:{}})
        cfg = dict(providers=dict(fixture=provider),model='fixture/'+model,permissions={'*':'deny'})
        if controlled:
            provider['models'][model] = dict(limit=dict(context=65536,output=4096),
                capabilities=dict(tools=False),body=dict(thinking=dict(type='disabled')))
            cfg.update(default_agent='reader',agents=dict(title=dict(disabled=True),
                reader=dict(mode='primary',system=role,permissions=[dict(action='*',resource='*',effect='deny')])))
        (home/'work/opencode.json').write_text(json.dumps(cfg))
        args = ['--standalone','run','--model','fixture/'+model,packet]
    elif arm=='dsh':
        patch = [dict(id='agent-default-model',config=dict(provider='deepseek-official',model=model))]
        if controlled:
            disabled = ('session-title-llm tool-plugin-manager tool-bash tool-pwsh tool-jobs tool-fs '
                        'tool-fs-search tool-skill tool-subagent-control tool-subagent-list-agents '
                        'tool-subagent tool-subagent-fork tool-workflow tool-todo tool-goal tool-web').split()
            patch.extend(dict(id=name,disabled=True) for name in disabled)
            patch.extend([dict(id='llm-deepseek',config=dict(maxTokens=4096,thinking='disabled')),
                          dict(id='agent-instructions',config=dict(maxBytes=0)),
                          dict(insert=[dict(id='persona',name='@deepseek-ai/dsh-persona',
                               config=dict(prefix=role,complete=True,includeRuntimeContext=False))])])
        (home/'patch.yml').write_text(json.dumps(patch))
        args = ['headless','--patch',str(home/'patch.yml'),packet]
    else:
        env['DEEPSEEK_API_BASE'] = url
        args = ['--model','deepseek/'+model,'--openai-api-base',url,'--chat-mode','ask','--no-git',
                '--no-auto-commits','--no-check-update','--no-show-release-notes','--no-analytics',
                '--no-detect-urls','--no-suggest-shell-commands','--no-auto-test','--no-auto-lint',
                '--no-pretty','--no-show-model-warnings','--dry-run','--map-tokens','0','--message',packet]
        if controlled:
            settings = [dict(name='deepseek/'+model,system_prompt_prefix=role,use_temperature=False,
                             extra_params=dict(max_tokens=4096,extra_body=dict(thinking=dict(type='disabled'))))]
            path = home/'settings.yml'
            path.write_text(json.dumps(settings))
            args.extend(['--model-settings-file',str(path)])
    return exe,args,env


def probe(arm,controlled=False,captures=None):
    with tempfile.TemporaryDirectory() as tmp, http.server.HTTPServer(('127.0.0.1',0),Handler) as server:
        home = Path(tmp).resolve()
        if home.is_relative_to(TOOLS.parent):
            raise RuntimeError('use a temporary directory outside this checkout')
        work = home/'work'
        work.mkdir()
        server.calls = []
        server.controlled = arm if controlled else False
        server.captures = captures
        server.home = home
        server.unexpected = False
        server.timeout = 0.1
        port = server.server_port
        exe,args,env = command(arm,home,f'http://127.0.0.1:{port}/v1',controlled)
        ports = [port]
        def guard():
            restrict(*ports)
        opts = dict(env=env,cwd=work,stdin=subprocess.DEVNULL,preexec_fn=guard,start_new_session=True)
        version = subprocess.check_output([exe,'--version'],**opts,stderr=subprocess.DEVNULL,timeout=15).decode().strip()
        with (home/'output').open('wb') as out, (home/'errors').open('wb') as err:
            service = proc = None
            try:
                if arm=='opencode':
                    with socket.socket() as sock:
                        sock.bind(('127.0.0.1',0))
                        ports.append(sock.getsockname()[1])
                    service = subprocess.Popen([exe,'serve','--hostname','127.0.0.1','--port',str(ports[1])],
                                               **opts,stdout=err,stderr=err)
                    deadline = time.monotonic()+12
                    while service.poll() is None and time.monotonic()<deadline:
                        with socket.socket() as sock:
                            if sock.connect_ex(('127.0.0.1',ports[1]))==0:
                                break
                        time.sleep(.1)
                    else:
                        raise RuntimeError('private OpenCode server unavailable')
                    args[:1] = ['--server',f'http://127.0.0.1:{ports[1]}']
                proc = subprocess.Popen([exe,*args],**opts,stdout=out,stderr=err)
                end = time.monotonic()+35
                while proc.poll() is None and time.monotonic()<end:
                    server.handle_request()
            finally:
                for child in (proc,service):
                    if child and child.poll() is None:
                        os.killpg(child.pid,signal.SIGKILL)
                        child.wait()
        output = (home/'output').read_bytes()
        calls = sorted(server.calls,key=lambda x:x['kind'])
        if (proc.returncode or server.unexpected or b'Offline fixture.' not in output or
                (controlled and len(calls)!=1) or
                b'Synthetic title' in output or not calls or calls[0]['kind']!='review' or
                not calls[0]['packet_present'] or any(x['model']!=model for x in calls)):
            raise RuntimeError(f'{arm}: failed synthetic run (exit {proc.returncode}, {len(calls)} requests)')
        return dict(version=version,launcher_sha256=hashlib.sha256(exe.read_bytes()).hexdigest(),
                    requests=calls,review_marker_in_stdout=True,title_marker_in_stdout=False)


if __name__=='__main__':
    controlled = sys.argv[1:2]==['--controlled']
    arms = sys.argv[2:] if controlled else sys.argv[1:]
    for arm in arms or ('opencode','dsh','aider'):
        if arm not in ('opencode','dsh','aider'):
            sys.exit('unknown arm')
        print(r['canonical']({arm:probe(arm,controlled)}),flush=True)
