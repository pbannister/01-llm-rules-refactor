"""Case 21: reconstruct each critique conversation and request one revision."""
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
ROOT = HERE.parents[1]/'logs/interface-history-v1'
PIN = 'fd1cf48b2ac80eff98aaf3bb458f633bacdd7efdbaa6c938a1a5f25ea9f8aa88'
SCOPE = ('\nThe editorial notes format, word limit and prohibition on rewriting apply only '
         'to the first response. For the second response follow the revision assignment '
         'below. The draft and source are in the first user message. The preceding '
         'assistant message supplies the fallible editorial notes.\n\n')


def parents():
    root = v['ROOT']
    require(not root.is_symlink() and not any((root/str(i)).is_symlink() for i in range(1,9)),
            'invalid history directory')
    rows = [read(root/str(i)/'result.json') for i in range(1,9)]
    require(digest(''.join(rows))==PIN,'changed verification ledger')
    pairs = []
    for i,draft in enumerate(v['originals'](),1):
        p = json.loads(rows[i-1])
        notes = read(root/str(i)/'report.md')
        original = r['payload'](v['compose'](i,draft))
        require(p['body_sha256']==digest(r['canonical'](original)) and p['stage']=='critique'
                and p['parent_slot']==i and p['response_sha256']==digest(notes),'changed critique')
        pairs.append((draft,notes))
    return pairs


def payload(n,draft,notes):
    require(1<=n<=4,'invalid parent')
    body = r['payload'](v['compose'](n,draft))
    revision = v['compose'](n,draft,notes)[0]['content']
    body['messages'][0]['content'] += SCOPE+revision
    body['messages'].extend([dict(role='assistant',content=notes),
        dict(role='user',content='Now complete the revision assignment. Return only the replacement report.')])
    return body


def estimate(body,count):
    # The pinned counter accepts two text fields. Count the second pair separately.
    system,user,assistant,follow = body['messages']
    return count(dict(messages=[system,user])) + count(r['payload']([assistant,follow]))


def slot(root,n,pairs,count,live=False):
    require(1<=n<=4 and not root.is_symlink() and not root.parent.is_symlink(),'invalid slot')
    if live:
        require(root==ROOT and os.getenv('APPROVE_HISTORY_SLOT')==f'case21-{n}' and
                os.getenv('DEEPSEEK_API_KEY') and pairs==parents(),'invalid live inputs')
    code = digest(v['identity']()+digest(read(HERE)))
    for i in range(1,n):
        folder = root/str(i)
        require(not folder.is_symlink(),'invalid prior slot')
        p = json.loads(read(folder/'result.json'))
        require(p['slot']==i and p['code']==code and p['live'] is live and p['requests']==1
                and p['body_sha256']==digest(r['canonical'](payload(i,*pairs[i-1])))
                and p['status']=='pending_human_review' and p['response_sha256']==digest(read(folder/'report.md')),
                'invalid prior result')
    draft,notes = pairs[n-1]
    body = payload(n,draft,notes)
    tokens = estimate(body,count)
    require(type(tokens) is int and 0<tokens<=7680,'input outside reserve')
    record = dict(slot=n,parent_slot=n,variant=case['ORDER'][n-1],code=code,live=live,
        stage='history',case_sha256=case['CASE_PIN'],draft_sha256=digest(draft),notes_sha256=digest(notes),
        body_sha256=digest(r['canonical'](body)),estimated_text_tokens=tokens,requests=0,
        tokenizer_sha256=v['tokenizer']['TOKENIZER'],model=r['MODEL'],provider='deepseek',
        served_revision=None,started=time.time())
    root.mkdir(mode=0o700,exist_ok=True)
    dest = root/str(n)
    dest.mkdir(mode=0o700)
    attempt = f'case21-history-v1-{n}'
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
    pairs = parents()
    if args.live:
        result = slot(ROOT,args.live,pairs,count,True)
        print(r['canonical'](result))
        sys.exit(int(result['status']!='pending_human_review'))
    with tempfile.TemporaryDirectory() as tmp:
        for i in range(1,5):
            result = slot(Path(tmp),i,pairs,count)
            require(result['status']=='pending_human_review','rehearsal failed')
            print(i,result['body_sha256'],result['estimated_text_tokens'])
