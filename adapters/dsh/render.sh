#!/bin/sh
set -eu
exec python3 -I -B -S -X utf8 - "$1" "$0" <<'PY'
import json,sys
from pathlib import Path
s=json.loads(sys.argv[1])
provider,model=s['model'].split('/',1)
text=Path(s['prompt']).read_bytes().decode('utf-8')
if '{{' in text:
    sys.exit('unsupported persona interpolation')
persona=dict(id='persona',name='@deepseek-ai/dsh-persona',
             config=dict(prefix=text,complete=True,includeRuntimeContext=False))
patch=[dict(id='agent-default-model',config=dict(provider=provider,model=model)),
       dict(id='agent-instructions',config=dict(maxBytes=0))]
if provider=='beast':
    compat=dict(supportsDeveloperRole=False,maxTokensField='max_tokens')
    local=dict(compat=compat,reasoning='off')
    patch.append(dict(id='llm-pi-ai',config=dict(providers=dict(beast=local))))
if s['mode']=='interactive':
    persona=dict(id='preset-'+s['agent_id'],name='@deepseek-ai/dsh-agent-preset',
                 config=dict(id=s['agent_id'],plugins=[persona,dict(id='tool-fs',name='@deepseek-ai/dsh-tool-fs')]))
patch.append(dict(insert=[persona]))
policy={key:s[key] for key in ('root','state','edits','review','role','route','tasks','records','todo')}
plugin=Path(sys.argv[2]).resolve().with_name('permissions.mjs')
patch.append(dict(insert=[dict(id='episode-permissions',name=str(plugin),config=policy)]))
# JSON flow syntax is valid YAML and keeps the entire prompt a quoted scalar.
print(json.dumps(patch,ensure_ascii=False,indent=2))
PY
