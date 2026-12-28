#!/bin/sh
set -eu
. "$(dirname "$0")/lib/test_helpers.sh"
setup_scratch_dir
python3 -I -B - "$PROJECT_ROOT" "$DIRECTORY_SCRATCH" <<'PY'
import json, os, secrets, shutil, subprocess, sys, threading
import urllib.request, re, signal
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path

project, scratch = map(Path, sys.argv[1:])
adapter = project/'adapters/dsh'
os.umask(0o077)
home = scratch/'home'
home.mkdir()
root = scratch/'consumer'
root.mkdir()
# Resolve the selected installation before isolating HOME (including nvm wrappers).
binary = shutil.which('dsh')
if not binary:
    sys.exit('dsh required for native integration')
path = os.environ['PATH']
if Path(binary).read_bytes().startswith(b'#!/bin/sh'):
    match = re.search(rb'NODE_BIN="\$HOME/(\.nvm/versions/node/v[0-9.]+/bin)"', Path(binary).read_bytes())
    if match:
        path = str(Path.home()/match[1].decode())+':'+path
env = dict(PATH=path, HOME=str(home), DSH_HOME=str(home/'.dsh'), TMPDIR=str(scratch),
           FIXTURE_KEY='local', HTTP_PROXY='http://127.0.0.1:1', HTTPS_PROXY='http://127.0.0.1:1', NO_PROXY='127.0.0.1')
def execute(*cmd):
    p = subprocess.run(cmd, cwd=root, env=env, capture_output=True, stdin=subprocess.DEVNULL, timeout=35, text=True)
    if p.returncode:
        sys.exit(p.stderr[:1400]+p.stdout[-400:])
    return p.stdout

print(execute('dsh','--version').strip(), flush=True)
execute('git','init','-q','--template=')

class Provider(BaseHTTPRequestHandler):
    def log_message(self, *args): pass
    def do_POST(self):
        data=json.loads(self.rfile.read(int(self.headers['Content-Length'])))
        messages=data['messages']
        results=[str(m['content']) for m in messages if m['role']=='tool']
        delta={'role':'assistant','content':'done'}
        finish='stop'
        if marker in str(messages) and data.get('tools'):
            observed.append(results)
            i=len(results)
            if i<count:
                params={'file_path':str(neighbor if i==1 else state)}
                if i>=4: params['file_path']=str((review+[other]+review)[i-4])
                if i in (2,8): params.update(old_string='STATUS=ACTIVE',new_string='STATUS=FAILED')
                if i==3: params=dict(file_path=str(output),content='fixture')
                if role.endswith('-reviewer') and i==count-1:
                    params=dict(file_path=str(document),content='forbidden')
                function=dict(name={2:'edit',3:'write',8:'edit'}.get(i,'read'),arguments=json.dumps(params))
                if role.endswith('-reviewer') and i==count-1: function['name']='write'
                delta={'role':'assistant','tool_calls':[dict(index=0,id='call_'+str(i),type='function',function=function)]}
                finish='tool_calls'
        self.send_response(200)
        self.send_header('Content-Type','text/event-stream')
        self.end_headers()
        for part,reason in [(delta,None),({},finish)]:
            event=dict(id='fixture',object='chat.completion.chunk',created=1,model='fixture',
                       choices=[dict(index=0,delta=part,finish_reason=reason)])
            self.wfile.write(('data: '+json.dumps(event)+'\n\n').encode())
        self.wfile.write(b'data: [DONE]\n\n')
        if observed and len(observed[-1])==count: done.set()

def web(cmd):
    p=subprocess.Popen([*cmd,'--no-open','--host','127.0.0.1','--port','0'],cwd=root,env=env,
                       stdin=subprocess.DEVNULL,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,text=True)
    try:
        signal.alarm(30)
        for line in p.stdout:
            match=re.search(r'http://127\.0\.0\.1:(\d+)/[^\s\x1b]*',line)
            if match: break
        else: raise RuntimeError('web profile exited early')
        origin='http://127.0.0.1:'+match[1]
        client=urllib.request.build_opener(urllib.request.ProxyHandler({}),urllib.request.HTTPCookieProcessor())
        with client.open(match[0],timeout=8) as page: page.read()
        def rpc(method,**request):
            body=dict(type='client-request',rpcId=secrets.token_hex(12),method=method,payload=dict(args=dict(request=request)))
            req=urllib.request.Request(origin+'/api/'+method,json.dumps(body).encode(),{'Content-Type':'application/json','Origin':origin})
            with client.open(req,timeout=8) as response: result=json.load(response)['result']
            assert result['ok'],result
            return result.get('value')
        sid=rpc('session/create',cwd=str(root),agentPreset=spec['agent_id'])['sessionId']
        rpc('session/selectModel',sessionId=sid,provider='beast',model='fixture')
        rpc('session/prompt',sessionId=sid,requestId=secrets.token_hex(12),mode='queue',
            content=[dict(type='text',text=str(state.relative_to(root)))])
        assert done.wait(15),observed
    finally:
        signal.alarm(0)
        p.terminate()
        try: p.wait(timeout=4)
        except subprocess.TimeoutExpired:
            p.kill()
            p.wait()

def deadline(*args): raise TimeoutError('web session timed out')
signal.signal(signal.SIGALRM,deadline)

with ThreadingHTTPServer(('127.0.0.1',0),Provider) as server:
    threading.Thread(target=server.serve_forever,daemon=True).start()
    provider=dict(api='openai-completions',apiKeyEnv='FIXTURE_KEY',baseURL=f'http://127.0.0.1:{server.server_port}/v1',
                  models=[dict(id='fixture',contextWindow=65536,maxTokens=4096)])
    for directory in ('logs/harness','custom state'):
        folder=root/directory
        folder.mkdir(parents=True)
        state=folder/'active-episode.env'
        neighbor=folder/'private.env'
        for role in ('supervisor','planner','implementor','writer','recorder','project-reviewer','prose-reviewer','prose-editor','prose-writer'):
            nonce,private,marker=[secrets.token_hex(12) for _ in range(3)]
            original='EPISODE_ID='+nonce+'\nSTATUS=ACTIVE\n'
            state.write_text(original)
            neighbor.write_text(private)
            prompt=scratch/'prompt.md'
            prompt.write_text(marker)
            patch=scratch/'role.patch.yml'
            target={'planner':'prompts/tasks/task.md','writer':'doc.md','recorder':'records/outcome.md'}.get(role,'product')
            target={'project-reviewer':directory+'/active/project-review.md',
                    'prose-reviewer':directory+'/active/prose/review.md',
                    'prose-editor':'doc.md','prose-writer':directory+'/active/prose/draft.md'}.get(role,target)
            output=root/target
            output.parent.mkdir(exist_ok=True,parents=True)
            review=[folder/'active'/p for p in ('prose/draft.md','prose/handoff.md','write-1.log')] if role in ('writer','prose-reviewer','prose-editor') else []
            other=folder/'other/prose/draft.md'
            for file in [*review,other]:
                file.parent.mkdir(parents=True,exist_ok=True)
                file.write_text('STATUS=ACTIVE\n'+secrets.token_hex(12))
            count=9 if review else 4
            if role.endswith('-reviewer'):
                document=root/'doc.md'
                document.write_text('original')
                count+=1
            agent_id='agent-prose-writer' if role=='writer' else 'agent-project-'+role
            if '-' in role: agent_id='agent-'+role
            spec=dict(role=role,agent_id=agent_id,root=str(root),state=directory,
                      route='code',model='beast/fixture',prompt=str(prompt),
                      tasks='prompts/tasks',records='records',todo='TODO.md',edits=[] if role=='supervisor' else [target])
            spec['review']=[str(p.relative_to(root)) for p in review]
            for profile in ('web','headless'):
                spec['mode']='interactive' if profile=='web' else 'headless'
                rows=json.loads(execute('sh',adapter/'render.sh',json.dumps(spec)))
                rows[2]['config']['providers']['beast'].update(provider)
                patch.write_text(json.dumps(rows))
                cmd=['sh',adapter/'launch.sh','--profile',profile,'--patch',patch]
                observed=[]
                output.unlink(missing_ok=True)
                done=threading.Event()
                if profile=='web': web(cmd)
                else: execute(*cmd,str(state.relative_to(root)))
                assert observed and len(observed[-1])==count,observed
                allowed,blocked,edit,write=observed[-1][:4]
                if role.endswith('-reviewer'):
                    assert document.read_text()=='original' and 'Episode permission denied' in observed[-1][-1]
                if review:
                    for file,answer in zip(review,observed[-1][4:7]):
                        assert file.read_text().splitlines()[1] in answer
                    assert review[0].read_text().startswith('STATUS=ACTIVE')
                    assert other.read_text().splitlines()[1] not in observed[-1][7]
                    assert all('Episode permission denied' in x for x in observed[-1][7:])
                if role=='supervisor': assert 'Episode permission denied' in write and not output.exists()
                else: assert output.exists() and output.read_text()=='fixture',write
                assert nonce in allowed and private not in blocked and state.read_text()==original,observed[-1]
                assert all('Episode permission denied' in x for x in (blocked,edit)),observed[-1]
                print(profile,role,directory,'state read and denials verified',flush=True)
    server.shutdown()
PY
cleanup_scratch_dir
pass_test "$TEST_NAME"
