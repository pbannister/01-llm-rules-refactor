#!/bin/sh
set -eu
exec python3 -I -B -S -X utf8 - "$1" <<'PY'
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
    local=dict(compat=compat,modelOverrides={model:dict(reasoningEfforts=False)})
    patch.append(dict(id='llm-pi-ai',config=dict(providers=dict(beast=local))))
if s['mode']=='interactive':
    persona=dict(id='preset-'+s['role'],name='@deepseek-ai/dsh-agent-preset',
                 config=dict(id=s['role'],plugins=[persona]))
patch.append(dict(insert=[persona]))
# JSON flow syntax is valid YAML and keeps the entire prompt a quoted scalar.
print(json.dumps(patch,ensure_ascii=False,indent=2))
PY
