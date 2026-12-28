"""Case 20 direct repeatability control. Offline by default, one reserved slot per call."""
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
LOGS = TOOLS.parent/'logs'
ORDER = 'ABBA'
PINS = {'A':'51772446d886d2dc6a6ed0b7395b0b1dc63cb9830500c7e2228d49ab641f1490',
        'B':'2d37e7e014f81e1ea4e3a701ed96a1d6f6b0b74fbf0e2bf33ca5035dd2302429'}
control = runpy.run_path(str(TOOLS/'interface-continuation.py'))
require = runpy.run_path(str(TOOLS/'interface-comparison.py'))['require']


def slot(r, root, n, live=False):
    require(1 <= n <= 4 and not root.is_symlink(), 'invalid slot or root')
    if live:
        require(root==LOGS/'interface-repeat-v1' and not LOGS.is_symlink() and
                os.getenv('APPROVE_INTERFACE_REPEAT')==f'case20-{n}' and os.getenv('DEEPSEEK_API_KEY'),
                'missing approval or provider configuration')
    code = hashlib.sha256(Path(__file__).read_bytes()).hexdigest()
    case = TOOLS.parent/'prompts/prompts-gates/gates-behavior/20-interface-reviewer-contact-import.md'
    require(hashlib.sha256(case.read_bytes()).hexdigest()==r['CASE_PIN'], 'case changed')
    spent = 0
    for i in range(1,n):
        folder = root/str(i)
        require(not folder.is_symlink(), 'invalid prior folder')
        p = json.loads(r['comparison']['read'](folder/'result.json'))
        require(p['slot']==i and p['variant']==ORDER[i-1] and p['live'] is live and p['requests']==1
                and p['repeat_sha256']==code and p['body_sha256']==PINS[ORDER[i-1]]
                and p['status'] in ('pending_human_review','empty','truncated','tool_markup','tool_request')
                and 0<=p['peak_micro_usd']<=7373, 'invalid prior attempt')
        spent += p['peak_micro_usd']
    require(spent+(5-n)*7373<=30000, 'budget exhausted')
    variant = ORDER[n-1]
    inputs = r['walk']['messages'](variant,'initial')
    record = r['comparison']['prepare']('direct',variant,'http-v1',1+ORDER[:n].count(variant))
    record.update(slot=n,live=live,requests=0,provider='deepseek',model=r['MODEL'],served_revision=None,
                  repeat_sha256=code,runner_sha256=control['RUNNER'],case_sha256=r['CASE_PIN'],
                  python=sys.version.split()[0],started=time.time())
    def transport(body):
        require(record['body_sha256']==PINS[variant], 'unexpected outgoing body')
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
    runner,_,_ = control['original'](LOGS/'interface-pilot-v1',6)
    if args.live:
        result = slot(runner,LOGS/'interface-repeat-v1',args.live,True)
        print(runner['canonical'](result))
        sys.exit(int(result['status']!='pending_human_review'))
    with tempfile.TemporaryDirectory() as folder:
        for i in range(1,5):
            result = slot(runner,Path(folder),i)
            require(result['status']=='pending_human_review','simulation failed')
            print(i,result['variant'],result['body_sha256'])
