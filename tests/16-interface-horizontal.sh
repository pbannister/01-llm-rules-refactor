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

case = runpy.run_path('tools/interface-appointment.py')
base,extended = [case['messages'](v) for v in 'BC']
assert base[1]==extended[1] and base[0]['content']==r['walk']['reviewer']()
assert extended[0]['content'].startswith(base[0]['content']+'\n')
for word in ('Morgan','R17','Household','appointment','North Clinic','Sam','Lee'):
    assert word not in extended[0]['content']
for word in ('Expected behavior','Scoring','Failing signals','## Requires'):
    assert word not in str(extended)
trial = case['slot']
dest = tmp/'appointment'
reject(trial,dest,1,True)
reject(trial,dest,2)
for i,v in enumerate('BCCB',1):
    rec = trial(dest,i)
    assert rec['status']=='pending_human_review' and rec['body_sha256']==case['PINS'][v]
    reject(trial,dest,i)
reject(trial,dest,5)

verification = runpy.run_path('tools/interface-verification.py')
drafts = [f'Draft {n}' for n in range(1,5)]
review = verification['slot']
matrix = tmp/'verification'
def count(body):
    return 1500
reject(review,matrix,1,drafts,count,True)
reject(review,matrix,1,drafts,lambda body:7681)
reject(review,matrix,5,drafts,count)
reject(verification['compose'],1,drafts[0],'<tool_call>')
notes = []
for i,draft in enumerate(drafts,1):
    text = f'Correction {i}'
    notes.append(text)
    verification['r']['fixture'] = lambda body: r['fixture'](body).replace(b'Offline fixture.',text.encode())
    result = review(matrix,i,drafts,count)
    assert result['stage']=='critique' and result['response_sha256']==r['digest'](text)
    reject(review,matrix,i,drafts,count)
for i,draft in enumerate(drafts,1):
    critique = notes[i-1]
    messages = verification['compose'](i,draft,critique)
    assert json.loads(messages[1]['content'])==dict(source=base[1]['content'],draft=draft,notes=critique)
    assert '## Scoring' not in str(messages) and '## Expected behavior' not in str(messages)
    reject(review,matrix,i+4,drafts,count,False,r['digest'](notes[i%4]))
    reject(review,matrix,i+4,drafts[::-1],count,False,r['digest'](critique))
    result = review(matrix,i+4,drafts,count,reviewed=r['digest'](critique))
    assert result['stage']=='revision' and result['parent_slot']==i and result['requests']==1
reject(review,matrix,9,drafts,count)
direct = runpy.run_path('tools/interface-direct-revision.py')
revise = direct['slot']
folder = tmp/'direct-revision'
reject(revise,folder,1,drafts,count,True)
reject(revise,folder,2,drafts,count)
reject(revise,folder,1,drafts,lambda body:7681)
for i,draft in enumerate(drafts,1):
    system,user = direct['compose'](i,draft)
    assert json.loads(user['content'])==dict(source=base[1]['content'],draft=draft)
    assert system['content'].startswith(case['messages']('BCCB'[i-1])[0]['content']+'\n')
    checklist = (verification['AGENTS']/'interface-verifier.md').read_text().split('Check titles')[1].split('\n')[0]
    assert 'Check titles'+checklist in system['content']
    assert '## Scoring' not in str(user) and '## Expected behavior' not in str(user)
    result = revise(folder,i,drafts,count)
    assert result['stage']=='direct-revision' and result['status']=='pending_human_review'
    reject(revise,folder,i,drafts,count)
reject(revise,folder,5,drafts,count)
history = runpy.run_path('tools/interface-history.py')
resume = history['slot']
folder = tmp/'history'
pairs = list(zip(drafts,notes))
reject(resume,folder,1,pairs,count,True)
reject(resume,folder,2,pairs,count)
reject(resume,folder,1,pairs,lambda body:3841)
for i,(draft,note) in enumerate(pairs,1):
    body = history['payload'](i,draft,note)
    s,u,a,f = body['messages']
    first = r['payload'](verification['compose'](i,draft))['messages']
    assert u==first[1] and s['content'].startswith(first[0]['content'])
    assert s['content'].endswith(verification['compose'](i,draft,note)[0]['content'])
    assert a==dict(role='assistant',content=note) and f['role']=='user'
    assert '## Scoring' not in str(body) and '## Expected behavior' not in str(body)
    if i>1: reject(resume,folder,i,pairs[::-1],count)
    result = resume(folder,i,pairs,count)
    assert result['estimated_text_tokens']==3000 and result['status']=='pending_human_review'
    reject(resume,folder,i,pairs,count)
reject(resume,folder,5,pairs,count)
experiment = runpy.run_path('tools/interface-counterexample.py')
check = experiment['slot']
folder = tmp/'counterexample'
reject(check,folder,1,drafts,count,True)
reject(check,folder,2,drafts,count)
reject(check,folder,1,drafts,lambda body:7681)
for i,(number,parent,extended) in enumerate(experiment['ORDER'],1):
    a,b = [experiment['messages'](number,parent,x,drafts) for x in (False,True)]
    assert a[1]==b[1] and b[0]['content']==a[0]['content']+'\n'+experiment['EXT'].read_text()
    assert '## Expected behavior' not in str(b) and '## Scoring' not in str(b)
    data = json.loads(a[1]['content'])
    assert sorted(data)==['draft','source']
    if number==21: assert a==verification['compose'](parent,drafts[parent-1])
    else: assert ('counting exactly two' in data['draft'])==(parent==1)
    assert check(folder,i,drafts,count)['status']=='pending_human_review'
    reject(check,folder,i,drafts,count)
reject(check,folder,9,drafts,count)
PY
cleanup_scratch_dir
pass_test "$TEST_NAME"
