"""Capture the four approved case 20 message sequences offline, then run one pinned slot."""
import argparse
import hashlib
import json
import os
from pathlib import Path
import runpy
import signal
import sys
import time

TOOLS = Path(__file__).resolve().parent
ROOT = TOOLS.parent/'logs/interface-horizontal-v1'
local = runpy.run_path(str(TOOLS/'interface-local.py'))
r = local['r']
budget = runpy.run_path(str(TOOLS/'deepseek-budget.py'))
require = r['require']
PINS = dict(local['CONTROL_PINS'],direct='2d37e7e014f81e1ea4e3a701ed96a1d6f6b0b74fbf0e2bf33ca5035dd2302429')
ORDER = ('direct','opencode','dsh','aider','aider','dsh','opencode','direct')
MAXIMUM = 7373


def identity():
    files = ('interface-horizontal.py','interface-local.py','deepseek-budget.py','interface-runner.py',
             'interface-comparison.py','interface-walkthrough.py')
    return hashlib.sha256(b''.join(hashlib.sha256((TOOLS/name).read_bytes()).digest() for name in files)).hexdigest()


def capture():
    require(not ROOT.parent.is_symlink() and not ROOT.exists(),'existing or invalid ledger')
    baseline = json.loads((TOOLS.parent/'tests/fixtures/interface-local-v1.json').read_text())
    bodies = {'direct':r['canonical'](r['payload'](r['walk']['messages']('B','initial')))}
    clients = {}
    for arm in ORDER[1:4]:
        captures = []
        client = local['probe'](arm,True,captures)
        require(all(client[k]==baseline[arm][k] for k in ('version','launcher_sha256')),'client changed')
        bodies[arm], = captures
        clients[arm] = client
    require({k:r['digest'](v) for k,v in bodies.items()}==PINS,'changed comparison body')
    ROOT.mkdir(mode=0o700)
    for arm,body in bodies.items():
        (ROOT/(arm+'.json')).write_text(body)
    (ROOT/'capture.json').write_text(r['canonical'](dict(clients=clients,code=identity(),pins=PINS)))


def slot(root,n,live=False):
    require(1<=n<=8 and not root.is_symlink() and not root.parent.is_symlink(),'invalid slot')
    if live:
        require(root==ROOT and os.getenv('APPROVE_HORIZONTAL_SLOT')==f'case20-{n}' and
                os.getenv('DEEPSEEK_API_KEY'),'missing live configuration')
    read = r['comparison']['read']
    meta = json.loads(read(root/'capture.json'))
    require(meta['code']==identity() and meta['pins']==PINS,'capture changed')
    case = TOOLS.parent/'prompts/prompts-gates/gates-behavior/20-interface-reviewer-contact-import.md'
    require(hashlib.sha256(case.read_bytes()).hexdigest()==r['CASE_PIN'],'case changed')
    arm = ORDER[n-1]
    for name,pin in PINS.items():
        raw = read(root/(name+'.json'))
        require(r['digest'](raw)==pin and raw==r['canonical'](json.loads(raw)) and len(raw.encode())<=7680,
                'unapproved body')
        if name==arm:
            body = json.loads(raw)
    spent = 0
    for i in range(1,n):
        folder = root/str(i)
        require(not folder.is_symlink(),'invalid history')
        p = json.loads(read(folder/'result.json'))
        require(p['slot']==i and p['live'] is live and p['code']==meta['code'] and p['requests']==1
                and p['body_sha256']==PINS[ORDER[i-1]] and 0<=p['peak_micro_usd']<=MAXIMUM
                and p['status'] in ('pending_human_review','empty','tool_markup','tool_request','truncated'),
                'incomplete prior attempt')
        spent += p['peak_micro_usd']
    require(spent+(9-n)*MAXIMUM<=60000,'experiment budget exceeded')
    version = 'http-v1' if arm=='direct' else meta['clients'][arm]['version']
    record = r['comparison']['prepare'](arm,'B',version,1+ORDER[:n].count(arm))
    record.update(slot=n,live=live,model=r['MODEL'],provider='deepseek',transport='direct',served_revision=None,
                  code=meta['code'],body_sha256=PINS[arm],case_sha256=r['CASE_PIN'],requests=0,started=time.time())
    dest = root/str(n)
    dest.mkdir(mode=0o700)
    attempt = f'case20-horizontal-v1-{n}'
    start = time.monotonic()
    signal.signal(signal.SIGALRM,r['timeout'])
    signal.alarm(180)
    try:
        if live:
            budget['reserve'](budget['DB'],attempt,MAXIMUM)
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
    parser.add_argument('--live',type=int,choices=range(1,9))
    args = parser.parse_args()
    if args.live:
        result = slot(ROOT,args.live,True)
        print(r['canonical'](result))
        sys.exit(int(result['status']!='pending_human_review'))
    capture()
    print('Verified four offline captures; no dispatch')
