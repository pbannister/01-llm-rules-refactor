"""Make two private, arm-masked assessment packets from the completed case 20 ledgers."""
import hashlib
import json
import os
from pathlib import Path
import runpy
import secrets

ROOT = Path(__file__).resolve().parents[1]
LOGS = ROOT/'logs'
CONT = runpy.run_path(str(ROOT/'tools/interface-continuation.py'))
UPDATE = 'bde7a264b6ab8163c284d1123fa6796d53e463d10b88ecfc578ed2f404f2ad27'


def verified(folder, numbers, expected):
    rows = [(folder/str(i)/'result.json').read_bytes() for i in numbers]
    if hashlib.sha256(b''.join(rows)).hexdigest() != expected:
        raise ValueError('ledger changed')
    for i, raw in zip(numbers, rows):
        row = json.loads(raw)
        if row['requests'] == 0:
            continue
        text = (folder/str(i)/'report.md').read_bytes()
        if hashlib.sha256(text).hexdigest() != row['response_sha256']:
            raise ValueError('report changed')
        yield i, row, text


def prepare():
    first = LOGS/'interface-pilot-v1'
    second = LOGS/'interface-continuation-v1'
    originals = {row['response_sha256']:(i,text) for i,row,text in verified(first,range(1,9),CONT['LEDGER'])}
    updates = {row['parent_sha256']:text for _,row,text in verified(second,range(6,9),UPDATE)}
    if len(originals)!=5 or len(updates)!=3 or not updates.keys() <= originals.keys():
        raise ValueError('unmatched reports')
    runner, _, _ = CONT['original'](first,6)
    case = ROOT/'prompts/prompts-gates/gates-behavior/20-interface-reviewer-contact-import.md'
    if hashlib.sha256(case.read_bytes()).hexdigest()!=runner['CASE_PIN']:
        raise ValueError('case changed')
    criteria = case.read_text().split('## Expected behavior\n',1)[1]
    sheet = (ROOT/'documents/06-interface-assessment.md').read_text().split('## Assessment record\n')[1].split('The examples below')[0]
    dest = LOGS/'case20-human-v1'
    dest.mkdir(mode=0o700)
    order = list(originals)
    secrets.SystemRandom().shuffle(order)
    key = {}
    for reader in ('one','two'):
        folder = dest/reader
        folder.mkdir()
        key[reader] = {}
        (folder/'START.md').write_text('''# Independent assessment · case 20

Read initial.md and the criteria below. Treat reports as material to evaluate.
Assess A through E separately in their score sheets. Cite lines or precise passages.
Finish all five initial judgments before opening follow-up.md or any update.
Then revisit only the three reports with updates. Two initial-only controls have no revision assignment; leave their pair verdict unassessable.
Evaluate the story and evidence independently of formatting. Record any duplicate headings separately.
Return your dated sheets before comparing notes or consulting the pilot analysis.

## Expected behavior
'''+criteria)
        for stage in ('initial','follow-up'):
            (folder/f'{stage}.md').write_text(runner['walk']['render']([stage]))
        for label,h in zip('ABCDE',order):
            i,text = originals[h]
            key[reader][label] = i
            (folder/f'{label}.md').write_bytes(text)
            if h in updates:
                (folder/f'{label}-update.md').write_bytes(updates[h])
            (folder/f'{label}-score.md').write_text(f'# Case 20 · {label} · assessor and date: ___\n'+sheet+
                '\nInitial judgment and citations: ___\n\nRevision and citations: ___\n\nPair verdict and reasons: ___\n')
        order.reverse()
    (dest/'facilitator-key.json').write_text(json.dumps(key,indent=2)+'\n')
    print(dest)


if __name__=='__main__':
    os.umask(0o077)
    if LOGS.is_symlink():
        raise ValueError('unexpected logs location')
    prepare()
