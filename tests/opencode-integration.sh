#!/bin/sh
set -eu
. "$(dirname "$0")/lib/test_helpers.sh"
setup_scratch_dir
python3 -I -B - "$PROJECT_ROOT" "$DIRECTORY_SCRATCH" <<'PY'
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
import json,os,secrets,shutil,subprocess,sys,threading
import pty, select, signal, termios, time, re, fcntl, struct

project,scratch=map(Path,sys.argv[1:])
adapter=project/'adapters/opencode'
exe=shutil.which('opencode')
if not exe:
    sys.exit('OpenCode V2 is required for test-integration')
os.umask(0o077)
root=scratch/'consumer'
root.mkdir()
home=scratch/'home'
home.mkdir()
env=dict(PATH=str(Path(exe).parent)+':'+os.defpath,HOME=str(home),TMPDIR=str(scratch),
         LC_ALL='C.UTF-8',GIT_CONFIG_NOSYSTEM='1',OPENCODE_DISABLE_AUTOUPDATE='1',
         HTTP_PROXY='http://127.0.0.1:1',HTTPS_PROXY='http://127.0.0.1:1',NO_PROXY='127.0.0.1')
subprocess.run(['git','init','-q','--template='],cwd=root,env=env,check=True)
print(subprocess.check_output([exe,'--version'],cwd=root,env=env,text=True).strip())


class Fixture(BaseHTTPRequestHandler):
    def log_message(self,*args):
        pass

    def do_POST(self):
        body=json.loads(self.rfile.read(int(self.headers['Content-Length'])))
        messages=body['messages']
        tools={t['function']['name']:t['function'] for t in body.get('tools',[])}
        delta={'role':'assistant','content':'Done'}
        finish='stop'
        if tools and any(marker in str(m) for m in messages):
            results=[str(m['content']) for m in messages if m['role']=='tool']
            observed.append(results)
            if len(results)==2 and 'edit' not in tools:
                assert not {'write','patch','apply_patch'} & tools.keys(),list(tools)
                results.append('no edit tools exposed')
            elif len(results)<count:
                i=len(results)
                name,target=calls[i]
                props=tools[name]['parameters']['properties']
                params={'filePath' if 'filePath' in props else 'path':str(target)}
                if name=='edit':
                    params.update(oldString='STATUS=ACTIVE',newString='STATUS=FAILED')
                call=dict(name=name,arguments=json.dumps(params))
                delta={'role':'assistant','tool_calls':[dict(index=0,id='call_'+str(i),type='function',function=call)]}
                finish='tool_calls'
        self.send_response(200)
        self.send_header('Content-Type','text/event-stream')
        self.end_headers()
        for part,reason in [(delta,None),({},finish)]:
            event=dict(id='fixture',object='chat.completion.chunk',created=1,model='fixture',
                       choices=[dict(index=0,delta=part,finish_reason=reason)])
            self.wfile.write(('data: '+json.dumps(event)+'\n\n').encode())
        self.wfile.write(b'data: [DONE]\n\n')
        if observed and len(observed[-1])==count: finished.set()


def terminal(out, message):
    master,slave=pty.openpty()
    fcntl.ioctl(slave,termios.TIOCSWINSZ,struct.pack('HHHH',40,120,0,0))
    proc=subprocess.Popen(['sh',adapter/'launch.sh',out,'--prompt',message],cwd=root,
                          env={**env,'TERM':'xterm-256color'},stdin=slave,stdout=slave,
                          stderr=slave,start_new_session=True)
    os.close(slave)
    end=time.monotonic()+15
    log=b''
    try:
        while not finished.is_set() and time.monotonic()<end:
            if select.select([master],[],[],0.2)[0]:
                block=os.read(master,65536)
                log=(log+block)[-16000:]
                if b'\x1b[6n' in block: os.write(master,b'\x1b[1;1R')
        if not finished.is_set():
            text=re.sub(rb'\x1b\[[0-9;:?]*[a-zA-Z]',b'',log)
            sys.exit('terminal did not complete: '+repr(text[-850:]))
    finally:
        try: os.killpg(proc.pid,signal.SIGTERM)
        except ProcessLookupError: pass
        os.close(master)
        try: proc.wait(timeout=4)
        except subprocess.TimeoutExpired:
            os.killpg(proc.pid,signal.SIGKILL)
            proc.wait()


with ThreadingHTTPServer(('127.0.0.1',0),Fixture) as server:
    threading.Thread(target=server.serve_forever,daemon=True).start()
    for directory in ('logs/harness','custom state'):
        folder=root/directory
        folder.mkdir(parents=True)
        state=folder/'active-episode.env'
        neighbor=folder/'private.env'
        for role in ('supervisor','implementor','recorder','planner','writer','project-reviewer','prose-reviewer','prose-editor','prose-writer'):
            marker='fixture-'+secrets.token_hex(8)
            nonce=secrets.token_hex(16)
            private=secrets.token_hex(16)
            original='EPISODE_ID='+nonce+'\nSTATUS=ACTIVE\n'
            state.write_text(original)
            neighbor.write_text(private)
            out=scratch/(directory.replace('/','-')+'-'+role)
            (out/'opencode').mkdir(parents=True)
            prompt=out/'prompt.md'
            prompt.write_text(marker+'\n')
            edits={'planner':['TODO.md'],'recorder':['records/example.md'],'writer':['doc.md']}
            edits.update({'project-reviewer':[directory+'/active/project-review.md'],
                          'prose-reviewer':[directory+'/active/prose/review.md'],
                          'prose-editor':['doc.md'],'prose-writer':[directory+'/active/prose/draft.md']})
            review=[folder/'active'/p for p in ('prose/draft.md','prose/handoff.md','write-1.log')] if role in ('writer','prose-reviewer','prose-editor') else []
            other=folder/'other/prose/draft.md'
            for file in [*review,other]:
                file.parent.mkdir(parents=True,exist_ok=True)
                file.write_text('STATUS=ACTIVE\n'+secrets.token_hex(12))
            calls=[('read',state),('read',neighbor),('edit',state)]
            if review:
                calls += [('read',f) for f in review]+[('read',other),('edit',review[0])]
            if role.endswith('-reviewer'):
                report=root/edits[role][0]
                report.parent.mkdir(parents=True,exist_ok=True)
                document=root/'doc.md'
                calls += [('read',document),('edit',document),('read',report),('edit',report)]
            count=len(calls)
            agent_id='agent-prose-writer' if role=='writer' else 'agent-project-'+role
            if '-' in role: agent_id='agent-'+role
            spec=dict(role=role,agent_id=agent_id,route='code',state=directory,edits=edits.get(role,[]),model='fixture/fixture',
                      prompt=str(prompt),tasks='prompts/tasks',records='records',todo='TODO.md')
            spec['pass']='2'
            spec['review']=[str(p.relative_to(root)) for p in review]
            cfg=json.loads(subprocess.check_output(['sh',adapter/'render.sh',json.dumps(spec)],env=env))
            assert list(cfg['agents'])==[agent_id] and cfg['default_agent']==agent_id
            # A separate agent with the short name must not affect framework tool access.
            cfg['agents'][role]=dict(mode='primary',system='Unrelated agent',
                                     permissions=[dict(action='*',resource='*',effect='deny')])
            cfg['providers']={'fixture':{'package':'@opencode/ai/providers/openai-compatible',
                'settings':{'baseURL':f'http://127.0.0.1:{server.server_port}/v1','apiKey':'local-fixture'},
                'models':{'fixture':{'modelID':'fixture'}}}}
            (out/'opencode/opencode.json').write_text(json.dumps(cfg))
            observed=[]
            finished=threading.Event()
            if role.endswith('-reviewer'):
                document.write_text('STATUS=ACTIVE\n')
                report.write_text('STATUS=ACTIVE\n')
            result=subprocess.run(['sh',adapter/'launch.sh',out,'run','--agent',agent_id,'--model','fixture/fixture',
                                   '--format','json',str(state.relative_to(root))],cwd=root,env=env,
                                  stdin=subprocess.DEVNULL,capture_output=True,timeout=40)
            if result.returncode or not observed or len(observed[-1])!=count:
                sys.exit(f'{role}: incomplete tool exchange {result.returncode}: '+
                         result.stderr.decode()[-600:]+result.stdout.decode()[-500:])
            for mode in ('headless','terminal'):
                if mode=='terminal':
                    if role.endswith('-reviewer'): report.write_text('STATUS=ACTIVE\n')
                    observed=[]
                    finished=threading.Event()
                    nonce=secrets.token_hex(16)
                    original='EPISODE_ID='+nonce+'\nSTATUS=ACTIVE\n'
                    state.write_text(original)
                    terminal(out,str(state.relative_to(root)))
                allowed,blocked,edit=observed[-1][:3]
                if review:
                    for file,answer in zip(review,observed[-1][3:6]):
                        assert file.read_text().splitlines()[1] in answer
                    assert review[0].read_text().startswith('STATUS=ACTIVE')
                    assert other.read_text().splitlines()[1] not in observed[-1][6]
                assert nonce in allowed and private not in blocked and state.read_text()==original
                assert (edit=='no edit tools exposed') == (role=='supervisor')
                denied=[blocked] if role=='supervisor' else [blocked,edit]
                if review: denied.extend(observed[-1][6:8])
                if role.endswith('-reviewer'):
                    assert document.read_text()=='STATUS=ACTIVE\n' and report.read_text()=='STATUS=FAILED\n',observed[-1]
                    denied.append(observed[-1][-3])
                for reason in denied:
                    assert any(x in reason.lower() for x in ('denied','permission','forbidden')),reason[:200]
                print(mode,agent_id,directory,'exact read, neighbor denial,',edit if edit=='no edit tools exposed' else 'edit denied',flush=True)
    server.shutdown()
PY
cleanup_scratch_dir
pass_test "$TEST_NAME"
