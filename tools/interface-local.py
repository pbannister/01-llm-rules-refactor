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
packet = r['walk']['render'](['initial'])
if r['digest'](packet)!='6dea3e6dc008d7d3c85f2fe44964d7c8378431c373a12e9de16efc3895e6d2bc':
    raise ValueError('pilot packet changed')


def describe(body,home,protocol):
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
    return dict(kind=kind,protocol=protocol,model=body.get('model'),fields=sorted(body),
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
        body = json.loads(self.rfile.read(size))
        info = describe(body,self.server.home,'messages' if self.path.endswith('/messages') else 'chat')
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


def command(arm,home,url):
    exe = Path(shutil.which(arm)).absolute()
    if arm=='dsh' and exe.stat().st_size<4096 and b'.nvm/versions/node/v26.13.1/bin' in exe.read_bytes():
        exe = Path.home()/'.nvm/versions/node/v26.13.1/bin/dsh'
    env = dict(HOME=str(home),TMPDIR=str(home),PATH=str(exe.parent)+':'+os.defpath,
               DEEPSEEK_API_KEY='synthetic-only',DEEPSEEK_BASE_URL=url,
               LITELLM_LOCAL_MODEL_COST_MAP='True',DSH_HOME=str(home/'dsh'))
    if arm=='opencode':
        env['OPENCODE_PASSWORD'] = secrets.token_urlsafe(32)
        provider = dict(env=['DEEPSEEK_API_KEY'],package='@opencode/ai/providers/openai-compatible',
                        settings=dict(baseURL=url),models={model:{}})
        cfg = dict(providers=dict(fixture=provider),model='fixture/'+model,permissions={'*':'deny'})
        (home/'work/opencode.json').write_text(json.dumps(cfg))
        args = ['--standalone','run','--model','fixture/'+model,packet]
    elif arm=='dsh':
        patch = [dict(id='agent-default-model',config=dict(provider='deepseek-official',model=model))]
        (home/'patch.yml').write_text(json.dumps(patch))
        args = ['headless','--patch',str(home/'patch.yml'),packet]
    else:
        env['DEEPSEEK_API_BASE'] = url
        args = ['--model','deepseek/'+model,'--openai-api-base',url,'--chat-mode','ask','--no-git',
                '--no-auto-commits','--no-check-update','--no-show-release-notes','--no-analytics',
                '--no-detect-urls','--no-suggest-shell-commands','--no-auto-test','--no-auto-lint',
                '--no-pretty','--no-show-model-warnings','--dry-run','--map-tokens','0','--message',packet]
    return exe,args,env


def probe(arm):
    with tempfile.TemporaryDirectory() as tmp, http.server.HTTPServer(('127.0.0.1',0),Handler) as server:
        home = Path(tmp).resolve()
        if home.is_relative_to(TOOLS.parent):
            raise RuntimeError('use a temporary directory outside this checkout')
        work = home/'work'
        work.mkdir()
        server.calls = []
        server.home = home
        server.unexpected = False
        server.timeout = 0.1
        port = server.server_port
        exe,args,env = command(arm,home,f'http://127.0.0.1:{port}/v1')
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
                b'Synthetic title' in output or not calls or calls[0]['kind']!='review' or
                not calls[0]['packet_present'] or any(x['model']!=model for x in calls)):
            raise RuntimeError(f'{arm}: failed synthetic run (exit {proc.returncode}, {len(calls)} requests)')
        return dict(version=version,launcher_sha256=hashlib.sha256(exe.read_bytes()).hexdigest(),
                    requests=calls,review_marker_in_stdout=True,title_marker_in_stdout=False)


if __name__=='__main__':
    for arm in sys.argv[1:] or ('opencode','dsh','aider'):
        if arm not in ('opencode','dsh','aider'):
            sys.exit('unknown arm')
        print(r['canonical']({arm:probe(arm)}),flush=True)
