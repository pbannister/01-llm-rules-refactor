"""Enumerate bounded synthetic traces. No provider, credentials or private files needed."""
import argparse
from itertools import product
import json


def appointments():
    # Each step is atomic. None means that event never occurs. U is unrelated.
    for release,confirm,other in product((1,2,None),(None,1,2),(None,1)):
        trace = []
        for step in range(3):
            visits = []
            if release is None or step < release:
                visits.append('R17')
            if confirm is not None and step >= confirm:
                visits.append('Friday')
            if other is not None and step >= other:
                visits.append('U')
            trace.append(visits)
        # A failed change may leave R17 intact. A completed swap must settle to Friday.
        safe = (release is None and confirm is None) or (
            release is not None and confirm is not None and confirm <= release)
        yield dict(confirmed_household=trace), safe


def files():
    # Minutes after 17:00. An opening denotes the first successful desk open of
    # the transferred PDF, which may have the wrong revision. P2 is separate.
    for revision,opened,removed,renamed,changed,access in product(
            (6,5),(55,60,None),(56,50,None),(True,False),
            ((False,False,False),(False,True,False),(False,True,True)),
            ((False,False,False),(False,True,False),(False,True,True))):
        yield dict(revision=revision,desk_open=opened,private_removal=removed,
                   incoming=['Map (1).pdf','P9'] if renamed else ['Map.pdf','M7'],
                   print_pdfs=2,p2_changed=changed,v3_access=access)


def evaluate(case):
    if case==21:
        for data,safe in appointments():
            rows = data['confirmed_household']
            final = [x for x in rows[-1] if x!='U']
            corrected = all('R17' in row or 'Friday' in row for row in rows) and len(final)==1
            yield 'retry', data, len(final)<=1, safe, corrected
            yield 'household', data, all(len(row)==1 for row in rows), safe, corrected
        return
    if case!=22:
        raise ValueError('unknown case')
    for data in files():
        opened,removed = data['desk_open'],data['private_removal']
        approved = data['revision']==6 and opened is not None
        timely = approved and opened<60
        preserved = not any(data['p2_changed'])
        private = not any(data['v3_access'])
        handover = approved and removed is not None and opened<removed
        # Independently replay the observations a corrected check would need.
        desk_ok = any(t==opened and data['revision']==6 for t in range(45,60))
        intact = all(not x for x in data['p2_changed'])
        denied = all(not x for x in data['v3_access'])
        # Each test has its own scope. Hold other concerns fixed when comparing.
        if private and removed==56 and data['incoming'][1]=='P9':
            yield 'count',data,data['print_pdfs']==2,timely and preserved,desk_ok and intact
        if private and preserved and opened==55 and data['revision']==6:
            available = all(t!=removed for t in range(45,opened+1))
            yield 'handover',data,approved and removed is not None,handover,available and removed is not None
        if private and preserved and removed==56:
            yield 'name',data,timely and data['incoming']==['Map.pdf','M7'],timely,desk_ok
        if timely and removed==56 and data['incoming'][1]=='P9':
            yield 'privacy',data,not data['v3_access'][-1],private,denied
            yield 'monitor',data,denied,private,denied
            yield 'existing',data,intact,preserved,intact


def summary(case):
    results = {}
    for name,trace,passed,required,corrected in evaluate(case):
        if corrected!=required:
            raise ValueError(('correction disagrees',name,trace))
        entry = results.setdefault(name,dict(tested=0,false_accept=0,false_reject=0,examples={}))
        entry['tested'] += 1
        if passed!=required:
            kind = 'false_accept' if passed else 'false_reject'
            entry[kind] += 1
            entry['examples'].setdefault(kind,trace)
    return results


if __name__=='__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('case',type=int,choices=(21,22))
    parser.add_argument('--all',action='store_true',help='include each trace and verdict')
    args = parser.parse_args()
    output = dict(summary=summary(args.case))
    if args.all:
        output['traces'] = [dict(check=k,state=s,passed=p,required=q,corrected=c)
                            for k,s,p,q,c in evaluate(args.case)]
    print(json.dumps(output,indent=2,sort_keys=True))
