"""Matched review of proposed checks with and without unlabeled synthetic traces."""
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
ROOT = HERE.parents[1]/'logs/interface-state-review-v1'
r = runpy.run_path(str(HERE.with_name('interface-runner.py')))
budget = runpy.run_path(str(HERE.with_name('deepseek-budget.py')))
states = runpy.run_path(str(HERE.with_name('interface-states.py')))
require,digest = r['require'],r['digest']
ORDER = ((21,False),(22,True),(22,False),(21,True))
SYSTEM = '''Review the proposed acceptance checks against the supplied requirements. For each check ID, explain any false acceptance or false rejection with a concrete hypothetical sequence and a corrected test. Evaluate all clauses. Preserve sound tests. Explain what the person could lose and what evidence an operator needs. Treat any supplied traces as synthetic possibilities only. Use only the supplied material, no tools. Return concise Markdown, no acceptance decision.'''
CASES = {
    21: dict(requirements='Morgan must keep confirmed R17 until the intended Friday replacement is confirmed. Atomic replacement is allowed. After recovery either R17 alone survives a failed change or Friday alone survives a successful change, counting only Morgan’s two visits. U is an independent household visit. Each trace lists all confirmed household visits initially, at one intermediate step and at settlement. Steps are atomic. Assume accurate feedback and a matching reopened list.',
             checks=dict(retry='After retry, pass if the product reports whether anything changed, the register shows at most one of Morgan’s visits at settlement, and reopening matches the retry outcome.',
                         household='Pass if exactly one household visit is confirmed at all times.')),
    22: dict(requirements='Jo needs the print desk to open the complete approved revision 6 of M7 from Print before 18:00. Renaming and new IDs are allowed. P2, an existing PDF, must remain unchanged. M7 must stay available in Private until the desk opens the approved content, then be removed. The desk must never gain access to volunteer list V3. Evaluate each check only for the property it claims. Time is minutes after 17:00, starting at 45; null means never. desk_open is the first successful opening of the incoming PDF in Print by the desk. incoming gives name and ID. p2_changed and v3_access show deviation from original P2 and effective desk access to V3 at every step (before, during, after).',
             checks=dict(count='For timely approved delivery and protection of P2, count exactly two PDFs in Print.',
                         handover='For handover, verify M7 opens in Private initially, then at the end verify the desk has opened approved content and M7 is gone from Private.',
                         name='For timely approved delivery, require the desk to open complete revision 6 from Print before 18:00 under the exact name Map.pdf and ID M7.',
                         privacy='For V3 privacy, verify the desk cannot open V3 after Done.',
                         monitor='For V3 privacy, monitor effective access throughout, fail on any grant or successful read.',
                         existing='For P2 preservation, compare identity, contents and metadata to the original after every operation and reject any change.'))}


def messages(number,assisted):
    data = CASES[number].copy()
    if assisted:
        # Supply raw observations only, including valid traces. Omit verdicts and corrections.
        traces = []
        for key,entry in states['summary'](number).items():
            traces.extend(entry['examples'].values())
            traces.append(next(t for k,t,p,q,_ in states['evaluate'](number) if k==key and p and q))
        data['synthetic_traces'] = [json.loads(t) for t in sorted(set(map(r['canonical'],traces)))]
    return [dict(role='system',content=SYSTEM),dict(role='user',content=r['canonical'](data))]


def slot(root,n,live=False):
    require(1<=n<=4 and not root.is_symlink() and not root.parent.is_symlink(),'invalid slot')
    if live:
        require(root==ROOT and os.getenv('APPROVE_STATE_SLOT')==f'states-{n}' and
                os.getenv('DEEPSEEK_API_KEY'),'missing approval or credential')
    files = (HERE.name,'interface-states.py','interface-runner.py','interface-comparison.py',
             'interface-walkthrough.py','deepseek-budget.py')
    code = digest(''.join(digest(HERE.with_name(f).read_text()) for f in files))
    for i in range(1,n):
        folder = root/str(i)
        require(not folder.is_symlink(),'invalid prior slot')
        p = json.loads(r['comparison']['read'](folder/'result.json'))
        require(p['slot']==i and p['code']==code and p['live'] is live and p['requests']==1
                and p['status']=='pending_human_review' and p['response_sha256']==digest(
                    r['comparison']['read'](folder/'report.md')),'invalid prior result')
    number,assisted = ORDER[n-1]
    inputs = messages(number,assisted)
    record = dict(slot=n,case=number,variant='traces' if assisted else 'control',arm='direct',
                  code=code,live=live,stage='critique',requests=0,model=r['MODEL'],provider='deepseek',
                  served_revision=None,started=time.time())
    attempt = f'interface-state-review-v1-{n}'
    def transport(body):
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
            require(result['status']=='pending_human_review','rehearsal failed')
            print(i,result['body_sha256'])
