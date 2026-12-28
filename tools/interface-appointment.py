"""Case 21: four independent direct reviews. Default to offline rehearsal."""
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
ROOT = TOOLS.parent/'logs/interface-appointment-v1'
CASE = TOOLS.parent/'prompts/prompts-gates/gates-behavior/21-interface-reviewer-appointment.md'
EXTENSION = TOOLS.parent/'interface-dev/agents/interface-reviewer-extension.md'
CASE_PIN = 'd96e42ded626b1915c020ef446049c63499a2df5ab3c05112d8f838bc5b13609'
PINS = {'B':'5e5d1878d45436065a13434f148279bef868088f1c43996706b8b7df03bd9be2',
        'C':'11ba5b1190fc28089ef4ce0293d1d6b7e284a7b0421f8bc15d4b01be9eb1d90d'}
ORDER = 'BCCB'
r = runpy.run_path(str(TOOLS/'interface-runner.py'))
budget = runpy.run_path(str(TOOLS/'deepseek-budget.py'))
require, read = r['require'], r['comparison']['read']


def messages(variant):
    case = read(CASE)
    require(r['digest'](case)==CASE_PIN and variant in PINS,'unverified exercise')
    user = case.split('```text\n')[1].split('```')[0]
    role = r['walk']['reviewer']()
    if variant=='C':
        role += '\n'+read(EXTENSION)
    inputs = [dict(role='system',content=role),dict(role='user',content=user)]
    require(r['digest'](r['canonical'](r['payload'](inputs)))==PINS[variant],'changed messages')
    return inputs


def slot(root,n,live=False):
    require(1<=n<=4 and not root.is_symlink() and not root.parent.is_symlink(),'invalid slot')
    if live:
        require(root==ROOT and os.getenv('APPROVE_APPOINTMENT_SLOT')==f'case21-{n}' and
                os.getenv('DEEPSEEK_API_KEY'),'missing approval or credential')
    files = ('interface-appointment.py','deepseek-budget.py','interface-runner.py',
             'interface-walkthrough.py','interface-comparison.py')
    code = hashlib.sha256(b''.join(hashlib.sha256((TOOLS/f).read_bytes()).digest() for f in files)).hexdigest()
    for i in range(1,n):
        folder = root/str(i)
        require(not folder.is_symlink(),'invalid prior slot')
        prior = json.loads(read(folder/'result.json'))
        require(prior['slot']==i and prior['code']==code and prior['live'] is live and prior['requests']==1
                and prior['body_sha256']==PINS[ORDER[i-1]] and 0<=prior['peak_micro_usd']<=7373
                and prior['status'] in ('pending_human_review','empty','tool_request','tool_markup','truncated'),
                'invalid prior attempt')
    variant = ORDER[n-1]
    inputs = {v:messages(v) for v in PINS}[variant]
    record = dict(arm='direct',variant=variant,slot=n,trial=ORDER[:n].count(variant)+1,stage='initial',
                  case_sha256=CASE_PIN,code=code,live=live,requests=0,model=r['MODEL'],provider='deepseek',
                  served_revision=None,started=time.time(),role_sha256=r['digest'](inputs[0]['content']),
                  request_sha256=r['digest'](r['comparison']['encode'](inputs)))
    attempt = f'case21-appointment-v1-{n}'
    def transport(body):
        require(record['body_sha256']==PINS[variant],'unapproved request')
        if live:
            budget['reserve'](budget['DB'],attempt,7373)
        return (r['post'] if live else r['fixture'])(body)

    root.mkdir(mode=0o700,exist_ok=True)
    dest = root/str(n)
    dest.mkdir(mode=0o700)
    start = time.monotonic()
    signal.signal(signal.SIGALRM,r['timeout'])
    signal.alarm(180)
    try:
        record,text = r['execute'](record,inputs,transport)
        if record['status']=='pending_human_review':
            (dest/'report.md').write_bytes(text.encode())
        if live:
            budget['settle'](budget['DB'],attempt,record['peak_micro_usd'])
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
    parser.add_argument('--live',type=int,choices=range(1,5))
    args = parser.parse_args()
    if args.live:
        result = slot(ROOT,args.live,True)
        print(r['canonical'](result))
        sys.exit(int(result['status']!='pending_human_review'))
    with tempfile.TemporaryDirectory() as tmp:
        for i in range(1,5):
            result = slot(Path(tmp),i)
            require(result['status']=='pending_human_review','simulation failed')
            print(i,result['variant'],result['body_sha256'])
