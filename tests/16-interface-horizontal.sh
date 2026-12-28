#!/bin/sh
set -eu
. "$(dirname "$0")/lib/test_helpers.sh"
setup_scratch_dir
cd "$PROJECT_ROOT"
python3 -IBS - "$DIRECTORY_SCRATCH" <<'PY'
import json, os, runpy, sqlite3, sys
from pathlib import Path
from contextlib import closing
tmp = Path(sys.argv[1]).resolve()
m = runpy.run_path('tools/interface-horizontal.py')
b = m['budget']
db = tmp/'budget.sqlite'
def reject(fn,*args):
    try: fn(*args)
    except (ValueError,OSError,sqlite3.IntegrityError): return
    raise AssertionError('expected refusal')
def used():
    with closing(b['connect'](db)) as conn: return b['total'](conn)
reject(b['connect'],db)
b['initialize'](db)
reject(b['initialize'],db)
b['reserve'](db,'a',b['LIMIT'])
reject(b['reserve'],db,'b',1)
reject(b['settle'],db,'a',b['LIMIT']+1)
assert used()==b['LIMIT']
b['settle'](db,'a',0)
reject(b['settle'],db,'a',0)
reject(b['reserve'],db,'a',1)
assert used()==0

# Synthetic inputs and a fake transport, with all state restricted to scratch.
slot = m['slot']
root = tmp/'matrix'
root.mkdir()
r = m['r']
b['DB'] = db
slot.__globals__['ROOT'] = root
body = r['canonical'](r['payload'](r['walk']['messages']('B','initial')))
for arm in m['PINS']:
    (root/(arm+'.json')).write_text(body)
    m['PINS'][arm] = r['digest'](body)
meta = dict(pins=m['PINS'],code=m['identity'](),clients={a:dict(version='test') for a in m['PINS']})
(root/'capture.json').write_text(json.dumps(meta))
calls = []
def fake(payload):
    calls.append(used())
    return r['fixture'](payload)
r['post'] = fake
os.environ.update(DEEPSEEK_API_KEY='synthetic-only',APPROVE_HORIZONTAL_SLOT='invalid')
reject(slot,root,1,True)
reject(slot,root,2)
(root/'aider.json').write_text(body+' ')
reject(slot,root,1)
(root/'aider.json').write_text(body)
for n,arm in enumerate(m['ORDER'],1):
    os.environ['APPROVE_HORIZONTAL_SLOT']=f'case20-{n}'
    result = slot(root,n,True)
    assert result['arm']==arm and result['status']=='pending_human_review'
    assert calls[-1]==(n-1)*305+7373 and used()==n*305
    reject(slot,root,n,True)
assert len(calls)==8
reject(slot,root,9)
PY
cleanup_scratch_dir
pass_test "$TEST_NAME"
