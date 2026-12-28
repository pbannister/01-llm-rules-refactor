#!/bin/sh
set -eu
. "$(dirname "$0")/lib/test_helpers.sh"
setup_scratch_dir
cd "$PROJECT_ROOT"
python3 -IBS - "$DIRECTORY_SCRATCH" <<'PY'
import runpy, sys
from pathlib import Path
tmp = Path(sys.argv[1]).resolve()
m = runpy.run_path('tools/interface-states.py')
assert len(list(m['appointments']()))==18 and len(list(m['files']()))==324
rows = list(m['evaluate'](21))+list(m['evaluate'](22))
def expect(name,selected,passed,required):
    matches = [(p,q,c) for k,t,p,q,c in rows if name==k and all(t[key]==value for key,value in selected.items())]
    assert matches and set(matches)=={(passed,required,required)}, (name,selected,matches)
def visit(name,middle,end,passed,required):
    expect(name,dict(confirmed_household=[['R17'],middle,end]),passed,required)
visit('retry',[],[],True,False)
visit('retry',[],['Friday'],True,False)
visit('retry',['R17'],['R17'],True,True)
visit('retry',['Friday'],['Friday'],True,True)
visit('retry',['R17','Friday'],['R17','Friday'],False,False)
visit('household',['U'],['U'],True,False)
visit('household',['R17','Friday'],['Friday'],False,True)
visit('household',['Friday','U'],['Friday','U'],False,True)
visit('household',['R17'],['Friday'],True,True)
expect('count',dict(revision=5),True,False)
expect('count',dict(desk_open=60),True,False)
expect('count',dict(desk_open=None),True,False)
expect('count',dict(desk_open=55,revision=6,p2_changed=(False,False,False)),True,True)
expect('handover',dict(private_removal=50),True,False)
expect('handover',dict(private_removal=56),True,True)
expect('handover',dict(private_removal=None),False,False)
expect('name',dict(desk_open=55,revision=6,incoming=['Map (1).pdf','P9']),False,True)
expect('name',dict(desk_open=60),False,False)
expect('privacy',dict(v3_access=(False,True,False)),True,False)
expect('monitor',dict(v3_access=(False,True,False)),False,False)
expect('existing',dict(p2_changed=(False,True,False)),False,False)
expect('existing',dict(p2_changed=(False,False,False)),True,True)
results = {**m['summary'](21),**m['summary'](22)}
assert {k for k,x in results.items() if x['false_accept']}=={'retry','household','count','handover','privacy'}
assert {k for k,x in results.items() if x['false_reject']}=={'household','name'}
assert sum(x['tested'] for x in results.values())==len(rows)==99
import json
review = runpy.run_path('tools/interface-state-review.py')
for number in (21,22):
    a,b = [review['messages'](number,x) for x in (False,True)]
    assert a[0]==b[0]
    data = json.loads(b[1]['content'])
    traces = data.pop('synthetic_traces')
    assert data==json.loads(a[1]['content']) and set(data['checks'])==set(m['summary'](number))
    assert set(traces[0])==set(next(m['evaluate'](number))[1])
    assert all(x not in str(b) for x in ('false_accept','false_reject','corrected":','passed":','required":'))
    for result in m['summary'](number).values():
        for example in result['examples'].values():
            assert json.loads(json.dumps(example)) in traces
def reject(n,live=False):
    try: review['slot'](tmp,n,live)
    except (ValueError,OSError): return
    raise AssertionError('expected refusal')
reject(1,True)
reject(2)
for i in range(1,5):
    assert review['slot'](tmp,i)['status']=='pending_human_review'
    reject(i)
reject(5)
PY
cleanup_scratch_dir
pass_test "$TEST_NAME"
