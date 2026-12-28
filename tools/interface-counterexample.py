"""Compare verifier prompts on retained and authored drafts. Offline by default."""
import argparse
import json
import os
from pathlib import Path
import runpy
import signal
import sys
import tempfile
import time

HERE = Path(__file__).resolve()
h = runpy.run_path(str(HERE.with_name('interface-history.py')))
v,r,budget = h['v'],h['r'],h['budget']
require,read,digest = h['require'],h['read'],h['digest']
ROOT = HERE.parents[1]/'logs/interface-counterexample-v1'
CASE = HERE.parents[1]/'prompts/prompts-gates/gates-behavior/22-interface-verifier-transfer.md'
EXT = v['AGENTS']/'interface-counterexamples.md'
ORDER = ((22,1,False),(22,1,True),(22,2,True),(22,2,False),
         (21,1,True),(21,2,True),(21,3,True),(21,4,True))


def messages(number,parent,extended,drafts):
    if number==21:
        inputs = v['compose'](parent,drafts[parent-1])
    else:
        case = read(CASE)
        require(digest(case)=='77dd0828ad8bb0820acb80f449ea561e31a9830093fc1c39b096dc043b32e6d2','case changed')
        fields = [s.split('```')[0] for s in case.split('```text\n')[1:]]
        inputs = [dict(role='system',content=read(v['AGENTS']/'interface-verifier.md')),
                  dict(role='user',content=r['canonical'](dict(source=fields[0],draft=fields[parent])))]
    if extended:
        extra = read(EXT)
        require(digest(extra)=='cdc2afe0f0726d72064d1016ba29f0b075e45d4c4f7ec6785d0e0b8f6dc96a1c','extension changed')
        inputs[0]['content'] += '\n'+extra
    return inputs


def slot(root,n,drafts,count,live=False):
    require(1<=n<=len(ORDER) and not root.is_symlink() and not root.parent.is_symlink(),'invalid slot')
    if live:
        require(root==ROOT and os.getenv('APPROVE_COUNTEREXAMPLE_SLOT')==f'check-{n}' and
                os.getenv('DEEPSEEK_API_KEY') and drafts==[d for d,_ in h['parents']()],'invalid live inputs')
    code = digest(v['identity']()+digest(read(HERE))+digest(read(HERE.with_name('interface-history.py'))))
    for i in range(1,n):
        folder = root/str(i)
        require(not folder.is_symlink(),'invalid prior slot')
        p = json.loads(read(folder/'result.json'))
        prior = r['payload'](messages(*ORDER[i-1],drafts))
        require(p['slot']==i and p['code']==code and p['live'] is live and p['requests']==1
                and p['body_sha256']==digest(r['canonical'](prior)) and p['status']=='pending_human_review'
                and p['response_sha256']==digest(read(folder/'report.md')),'invalid prior result')
    number,parent,extended = ORDER[n-1]
    inputs = messages(number,parent,extended,drafts)
    body = r['payload'](inputs)
    tokens = count(body)
    require(type(tokens) is int and 0<tokens<=7680,'input outside reserve')
    record = dict(slot=n,case=number,parent_slot=parent,extended=extended,code=code,live=live,
        stage='critique',input_sha256=digest(inputs[1]['content']),role_sha256=digest(inputs[0]['content']),
        body_sha256=digest(r['canonical'](body)),estimated_text_tokens=tokens,requests=0,
        tokenizer_sha256=v['tokenizer']['TOKENIZER'],model=r['MODEL'],provider='deepseek',
        served_revision=None,started=time.time())
    root.mkdir(mode=0o700,exist_ok=True)
    dest = root/str(n)
    dest.mkdir(mode=0o700)
    attempt = f'interface-counterexample-v1-{n}'
    start = time.monotonic()
    signal.signal(signal.SIGALRM,r['timeout'])
    signal.alarm(180)
    try:
        if live:
            budget['reserve'](budget['DB'],attempt,7373)
        record['requests'] = 1
        events,counts = r['decode']((r['post'] if live else r['fixture'])(body))
        cost = (counts['prompt_tokens']*3+counts['completion_tokens']*12+9)//10
        record.update(counts,peak_micro_usd=cost)
        record = r['comparison']['replay'](record,events)
        if record['status']=='pending_human_review':
            (dest/'report.md').write_bytes(events[0]['text'].encode())
        if live:
            budget['settle'](budget['DB'],attempt,cost)
    except Exception as error:
        record.update(status='failed',error=type(error).__name__)
    finally:
        signal.alarm(0)
    record['seconds'] = round(time.monotonic()-start,3)
    (dest/'result.json').write_text(r['canonical'](record)+'\n')
    return record


if __name__=='__main__':
    os.umask(0o077)
    parser = argparse.ArgumentParser(description=__doc__,allow_abbrev=False)
    parser.add_argument('archive',type=Path)
    parser.add_argument('interpreter',type=Path)
    parser.add_argument('--live',type=int,choices=range(1,9))
    args = parser.parse_args()
    def count(body):
        return v['tokenizer']['count'](body,args.archive,args.interpreter,r['block_network'])
    drafts = [d for d,_ in h['parents']()]
    if args.live:
        result = slot(ROOT,args.live,drafts,count,True)
        print(r['canonical'](result))
        sys.exit(int(result['status']!='pending_human_review'))
    with tempfile.TemporaryDirectory() as tmp:
        for i in range(1,9):
            result = slot(Path(tmp),i,drafts,count)
            require(result['status']=='pending_human_review','rehearsal failed')
            print(i,result['input_sha256'][:16],result['estimated_text_tokens'])
