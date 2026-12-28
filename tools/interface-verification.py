"""Isolated case 21 critiques, then independently assembled revisions. Offline by default."""
import argparse
import hashlib
import json
import os
from pathlib import Path
import runpy
import signal
import sys
import tempfile
import time

TOOLS = Path(__file__).resolve().parent
AGENTS = TOOLS.parent/'interface-dev/agents'
ROOT = TOOLS.parent/'logs/interface-verification-v1'
SOURCE = '10ef96db6b700a1c6de3501fc4ab5f8935ad1c0795a14cb73a10dac5afdcc179'
case = runpy.run_path(str(TOOLS/'interface-appointment.py'))
tokenizer = runpy.run_path(str(TOOLS/'interface-continuation.py'))
r, budget = case['r'], case['budget']
read, require, digest = case['read'], case['require'], r['digest']


def originals():
    root = case['ROOT']
    require(not root.is_symlink() and not root.parent.is_symlink(),'invalid source')
    rows = [read(root/str(i)/'result.json') for i in range(1,5)]
    require(digest(''.join(rows))==SOURCE,'original records changed')
    reports = []
    for i,row in enumerate(rows,1):
        record = json.loads(row)
        draft = read(root/str(i)/'report.md')
        require(record['status']=='pending_human_review' and record['response_sha256']==digest(draft)
                and record['body_sha256']==case['PINS'][case['ORDER'][i-1]],'invalid draft')
        reports.append(draft)
    return reports


def compose(parent,draft,notes=None):
    r['walk']['validate_report'](draft)
    role,source = case['messages'](case['ORDER'][parent-1])
    data = dict(source=source['content'],draft=draft)
    if notes is None:
        system = read(AGENTS/'interface-verifier.md')
    else:
        r['walk']['validate_report'](notes)
        system = role['content']+'\n'+read(AGENTS/'interface-revision.md')
        data['notes'] = notes
    return [dict(role='system',content=system),dict(role='user',content=r['canonical'](data))]


def identity():
    files = [TOOLS/name for name in ('interface-verification.py','interface-appointment.py',
             'interface-continuation.py','interface-comparison.py','interface-walkthrough.py',
             'interface-runner.py','isolated-process.py','deepseek-budget.py')]
    files += [AGENTS/'interface-verifier.md',AGENTS/'interface-revision.md']
    return hashlib.sha256(b''.join(hashlib.sha256(f.read_bytes()).digest() for f in files)).hexdigest()


def slot(root,n,drafts,count,live=False,reviewed=None):
    require(1<=n<=8 and not root.is_symlink() and not root.parent.is_symlink(),'invalid slot')
    if live:
        require(root==ROOT and os.getenv('APPROVE_VERIFICATION_SLOT')==f'case21-{n}' and
                os.getenv('DEEPSEEK_API_KEY') and drafts==originals(),'invalid live inputs')
    code = identity()
    previous = []
    for i in range(1,n):
        folder = root/str(i)
        require(not folder.is_symlink(),'invalid folder')
        p = json.loads(read(folder/'result.json'))
        require(p['slot']==i and p['code']==code and p['live'] is live and p['requests']==1
                and p['status']=='pending_human_review' and 0<=p['peak_micro_usd']<=7373,
                'prior attempt not eligible')
        previous.append(p)
    parent = (n-1)%4+1
    draft = drafts[parent-1]
    notes = None
    if n>4:
        prior = previous[parent-1]
        notes = read(root/str(parent)/'report.md')
        require(prior['draft_sha256']==digest(draft) and prior['stage']=='critique' and
                digest(notes)==prior['response_sha256']==reviewed,'wrong or unreviewed critique')
    else:
        require(reviewed is None,'unexpected critique')
    inputs = compose(parent,draft,notes)
    body = r['payload'](inputs)
    tokens = count(body)
    require(type(tokens) is int and 0<tokens<=8192-512,'input outside reserve')
    record = dict(slot=n,parent_slot=parent,variant=case['ORDER'][parent-1],code=code,live=live,
        stage='critique' if notes is None else 'revision',case_sha256=case['CASE_PIN'],
        draft_sha256=digest(draft),notes_sha256=reviewed,body_sha256=digest(r['canonical'](body)),
        role_sha256=digest(inputs[0]['content']),estimated_text_tokens=tokens,requests=0,
        tokenizer_sha256=tokenizer['TOKENIZER'],model=r['MODEL'],provider='deepseek',
        served_revision=None,started=time.time())
    root.mkdir(mode=0o700,exist_ok=True)
    dest = root/str(n)
    dest.mkdir(mode=0o700)
    attempt = f'case21-verification-v1-{n}'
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
    parser.add_argument('--reviewed-sha256')
    args = parser.parse_args()
    def count(body):
        return tokenizer['count'](body,args.archive,args.interpreter,r['block_network'])
    drafts = originals()
    if args.live:
        result = slot(ROOT,args.live,drafts,count,True,args.reviewed_sha256)
        print(r['canonical'](result))
        sys.exit(int(result['status']!='pending_human_review'))
    with tempfile.TemporaryDirectory() as tmp:
        for n in range(1,9):
            result = slot(Path(tmp),n,drafts,count,reviewed=digest('Offline fixture.') if n>4 else None)
            require(result['status']=='pending_human_review','rehearsal failed')
            print(n,result['stage'],result['estimated_text_tokens'])
