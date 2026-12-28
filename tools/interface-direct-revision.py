"""Revise four verified case 21 drafts directly. Offline unless a slot is approved."""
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
v = runpy.run_path(str(HERE.with_name('interface-verification.py')))
r, budget, case = v['r'], v['budget'], v['case']
require, read, digest = v['require'], v['read'], v['digest']
ROOT = HERE.parents[1]/'logs/interface-direct-revision-v1'
ROLE = v['AGENTS']/'interface-direct-revision.md'


def compose(n,draft):
    require(1<=n<=4,'invalid draft')
    r['walk']['validate_report'](draft)
    role,source = case['messages'](case['ORDER'][n-1])
    return [dict(role='system',content=role['content']+'\n'+read(ROLE)),
            dict(role='user',content=r['canonical'](dict(source=source['content'],draft=draft)))]


def slot(root,n,drafts,count,live=False):
    require(1<=n<=4 and not root.is_symlink() and not root.parent.is_symlink(),'invalid slot')
    if live:
        require(root==ROOT and os.getenv('APPROVE_DIRECT_REVISION_SLOT')==f'case21-{n}' and
                os.getenv('DEEPSEEK_API_KEY') and drafts==v['originals'](),'invalid live inputs')
    code = digest(v['identity']()+digest(read(HERE))+digest(read(ROLE)))
    for i in range(1,n):
        folder = root/str(i)
        require(not folder.is_symlink(),'invalid prior directory')
        p = json.loads(read(folder/'result.json'))
        require(p['slot']==i and p['code']==code and p['live'] is live and p['requests']==1
                and p['draft_sha256']==digest(drafts[i-1]) and p['status']=='pending_human_review'
                and p['response_sha256']==digest(read(folder/'report.md')),'invalid prior result')
    inputs = compose(n,drafts[n-1])
    body = r['payload'](inputs)
    tokens = count(body)
    require(type(tokens) is int and 0<tokens<=7680,'input outside reserve')
    record = dict(slot=n,parent_slot=n,variant=case['ORDER'][n-1],code=code,live=live,
        stage='direct-revision',case_sha256=case['CASE_PIN'],draft_sha256=digest(drafts[n-1]),
        body_sha256=digest(r['canonical'](body)),role_sha256=digest(inputs[0]['content']),
        estimated_text_tokens=tokens,requests=0,tokenizer_sha256=v['tokenizer']['TOKENIZER'],
        model=r['MODEL'],provider='deepseek',served_revision=None,started=time.time())
    root.mkdir(mode=0o700,exist_ok=True)
    dest = root/str(n)
    dest.mkdir(mode=0o700)
    attempt = f'case21-direct-revision-v1-{n}'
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
    parser.add_argument('--live',type=int,choices=range(1,5))
    args = parser.parse_args()
    def count(body):
        return v['tokenizer']['count'](body,args.archive,args.interpreter,r['block_network'])
    drafts = v['originals']()
    if args.live:
        result = slot(ROOT,args.live,drafts,count,True)
        print(r['canonical'](result))
        sys.exit(int(result['status']!='pending_human_review'))
    with tempfile.TemporaryDirectory() as tmp:
        for i in range(1,5):
            result = slot(Path(tmp),i,drafts,count)
            require(result['status']=='pending_human_review','rehearsal failed')
            print(i,result['body_sha256'],result['estimated_text_tokens'])
