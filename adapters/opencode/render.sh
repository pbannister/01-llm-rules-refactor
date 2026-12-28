#!/bin/sh
set -eu
exec python3 -I -B -S -X utf8 - "$1" <<'PY'
import json,sys
s=json.loads(sys.argv[1])
role=s['role']
agent_id=s['agent_id']
state=s['state']
rules=[]
def rule(action,resource,effect):
    rules.append(dict(action=action,resource=resource,effect=effect))

rule('*','*','deny')
rule('read','*','allow')
rule('read','*.env','deny')
rule('read','*.env.*','deny')
rule('read',state+'/*','deny')
rule('read',state+'/active-episode.env','allow')
for path in s['review']:
    rule('read',path,'allow')
if role=='implementor':
    rule('edit','*','allow')
    for prefix in (s['tasks'],s['records']):
        rule('edit',prefix+'/*','deny')
    for cmd in ('git status --short','git diff','git diff --cached'):
        rule('shell',cmd,'allow')
for path in s['edits']:
    rule('edit',path,'allow')
    rule('read',path,'allow')
for pattern in ('.git/*','skills.in/*','*.env','*.env.*','AGENTS.md',state+'/active-episode.env'):
    rule('edit',pattern,'deny')
if role not in ('project-reviewer','prose-reviewer','prose-writer') and (role!='writer' or s['pass']!='1'):
    rule('edit',state+'/*','deny')
if role=='implementor' and s['route']=='mixed':
    rule('edit',s['todo'],'deny')
agent=dict(mode='primary',description='Verified '+role,model=s['model'],
           system='{file:'+s['prompt']+'}',permissions=rules)
print(json.dumps(dict(default_agent=agent_id,model=s['model'],agents={agent_id:agent}),indent=2))
PY
