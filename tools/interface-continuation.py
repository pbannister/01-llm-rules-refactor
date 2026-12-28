"""One-time continuation of the three withheld case 20 follow-ups only."""
import argparse
import hashlib
import json
import os
from pathlib import Path
import runpy
import signal
import subprocess
import sys
import time
import zipfile


TOOLS = Path(__file__).resolve().parent
LEDGER = '4e3fa850e7073886a31d7806d517f19d95afea3fc4cd0aba7ce9eb3cbd8c1ae2'
RUNNER = '3aa589a309f98fc496c6e9413e3608a888b56440f3803a8520f0633db93853b0'
TOKENIZER = '89085f12ef79460ac5f66d1119325ddfc694b4ab209d80bbd81d35f081dc9614'
PINS = {
    6: ('8101f46615bcb12f0ce91ecd9eb1f01e80bfdd4e4fe82ee1c455ea896165bf70',1479),
    7: ('fd2cf00d357d737d3c707076bc21965f94e36122b4dc88aca2e1e8f7915d6ad5',1892),
    8: ('728c3ab47906863a8883ebfef0c4e4301e3482700d26b697f3cb12a80728847c',1904),
}


def check(condition):
    if not condition:
        raise ValueError('continuation prerequisite failed')


def original(root, number):
    check(number in PINS and not root.is_symlink())
    code = hashlib.sha256()
    for name in ('interface-runner.py','interface-pi.mjs','interface-comparison.py',
                 'interface-walkthrough.py','isolated-process.py'):
        code.update(hashlib.sha256((TOOLS/name).read_bytes()).digest())
    check(code.hexdigest() == RUNNER)
    runner = runpy.run_path(str(TOOLS/'interface-runner.py'))
    records = [(root/str(i)/'result.json').read_bytes() for i in range(1,9)]
    check(hashlib.sha256(b''.join(records)).hexdigest() == LEDGER)
    prior = json.loads(records[number-1])
    arm,variant,parent = runner['SLOTS'][number-1]
    check(prior['reason']=='input_byte_limit' and prior['requests']==0 and prior['arm']==arm)
    report = runner['comparison']['read'](root/str(parent)/'report.md')
    check(runner['digest'](report)==prior['parent_sha256']==json.loads(records[parent-1])['response_sha256'])
    messages = runner['walk']['messages'](variant,'follow-up',report)
    check(runner['digest'](runner['comparison']['encode'](messages))==prior['request_sha256'])
    check(sum(json.loads(row).get('peak_micro_usd',0) for row in records)+3*7373 <= 60000)
    return runner, prior, messages


def count(body, archive, interpreter, guard):
    # Read only pinned tokenizer data. Never import code from the downloaded archive.
    with zipfile.ZipFile(archive) as source:
        name = 'deepseek_v4_tokenizer/tokenizer.json'
        check(source.getinfo(name).file_size == 6367096)
        data = source.read(name)
    check(hashlib.sha256(data).hexdigest()==TOKENIZER)
    texts = [body['messages'][0]['content'],body['messages'][1]['content'][0]['text']]
    program = '''
import json, sys, tokenizers
if tokenizers.__version__ != '0.22.2': sys.exit(1)
model = tokenizers.Tokenizer.from_str(sys.stdin.buffer.read(6367096).decode())
print(sum(len(model.encode(t, add_special_tokens=False)) for t in json.load(sys.stdin.buffer)))
'''
    return int(subprocess.check_output([interpreter,'-IB','-c',program],env={'TOKENIZERS_PARALLELISM':'false'},
        input=data+json.dumps(texts).encode(),stderr=subprocess.DEVNULL,timeout=15,preexec_fn=guard))


def admit(number, fingerprint, tokens):
    check(number in PINS and (fingerprint,tokens)==PINS[number] and 0 < tokens <= 8192-512)


def run(args):
    n = args.number
    logs = TOOLS.parent/'logs'
    root = logs/'interface-continuation-v1'
    check(not logs.is_symlink() and not root.is_symlink())
    r,prior,inputs = original(logs/'interface-pilot-v1', n)
    record = {k:prior[k] for k in ('slot','arm','variant','stage','model','provider','version',
              'case_sha256','parent_sha256','request_sha256','served_revision','runner_sha256')}
    record.update(live=args.live,requests=0,tokenizer_sha256=TOKENIZER,framing_reserve=512,
                  continuation_sha256=hashlib.sha256(Path(__file__).read_bytes()).hexdigest())
    if args.live:
        check(os.getenv('APPROVE_INTERFACE_CONTINUATION')==f'case20-{n}' and os.getenv('DEEPSEEK_API_KEY'))
        root.mkdir(mode=0o700,exist_ok=True)
        for i in range(6,n):
            p = json.loads(r['comparison']['read'](root/str(i)/'result.json'))
            check(p['live'] and p['slot']==i and p['requests']==1 and p['body_sha256']==PINS[i][0]
                  and p['continuation_sha256']==record['continuation_sha256'] and p['status']!='failed')
        dest = root/str(n)
        dest.mkdir(mode=0o700)

    def exchange(body,work=None,package=None):
        check(record['requests']==0)
        record['rendered_sha256'] = r['digest'](r['canonical'](body))
        if work is not None and prior['arm']=='pi':
            msg = body['messages'][0]
            msg['content'] = msg['content'].replace(str(work),'/work').replace(str(package),'/pi')
        fingerprint = r['digest'](r['canonical'](body))
        check(fingerprint==PINS[n][0])
        tokens = count(body,args.archive,args.interpreter,r['block_network'])
        admit(n,fingerprint,tokens)
        record.update(requests=1,body_sha256=fingerprint,estimated_text_tokens=tokens)
        stream = (r['post'] if args.live else r['fixture'])(body)
        events,counts = r['decode'](stream)
        record.update(counts)
        record['peak_micro_usd'] = (counts['prompt_tokens']*3+counts['completion_tokens']*12+9)//10
        return stream,r['comparison']['replay'](record,events),events[0]['text']

    signal.signal(signal.SIGALRM,r['timeout'])
    record['started'] = time.time()
    start = time.monotonic()
    signal.alarm(180)
    try:
        if prior['arm']=='direct':
            _,record,text = exchange(r['payload'](inputs))
        else:
            record,text = r['pi_exchange'](prior['arm'],inputs,exchange)
        if args.live and record['status']=='pending_human_review':
            (dest/'report.md').write_bytes(text.encode())
    except Exception as error:
        record.update(status='failed',error=type(error).__name__)
    finally:
        signal.alarm(0)
    record['seconds'] = round(time.monotonic()-start,3)
    if args.live:
        (dest/'result.json').write_text(r['canonical'](record)+'\n')
    print(r['canonical'](record))
    return int(record['status']!='pending_human_review')


if __name__=='__main__':
    os.umask(0o077)
    parser = argparse.ArgumentParser(description=__doc__,allow_abbrev=False)
    parser.add_argument('number',type=int,choices=PINS)
    parser.add_argument('archive',type=Path)
    parser.add_argument('interpreter',type=Path)
    parser.add_argument('--live',action='store_true')
    try:
        sys.exit(run(parser.parse_args()))
    except (OSError,ValueError,KeyError,TypeError) as error:
        sys.exit(f'No dispatch: check approval, pins and prior slots ({type(error).__name__})')
