"""Read literal user model preferences without starting a harness or loading plugins."""
import json
import os
from pathlib import Path
import re
import stat


def read_config(path):
    if not path.is_absolute():
        raise ValueError
    try:
        info = path.lstat()
    except FileNotFoundError:
        return None
    if not stat.S_ISREG(info.st_mode) or info.st_size > 4 * 1024 * 1024:
        raise ValueError
    return path.read_text(encoding='utf-8-sig')


def unique(pairs):
    result = {}
    for key, value in pairs:
        if key in result:
            raise ValueError
        result[key] = value
    return result


def invalid(_):
    raise ValueError


def json_config(text, comments=False):
    if comments:
        # Consume quoted strings as whole tokens in both passes, including escaped quotes.
        string = r'"(?:[^"\\]|\\.)*"'
        text = re.sub(string + r'|//[^\r\n]*|/\*.*?\*/',
                      lambda m: ' ' if m[0].startswith('/') else m[0], text, flags=re.S)
        text = re.sub(string + r'|,(?=\s*[\]}])',
                      lambda m: '' if m[0] == ',' else m[0], text)
    return json.loads(text, object_pairs_hook=unique, parse_constant=invalid)


def opencode_model(agent_id):
    base = Path(os.environ.get('XDG_CONFIG_HOME') or Path.home()/'.config')/'opencode'
    configs = []
    for suffix in ('json', 'jsonc'):
        text = read_config(base/('opencode.'+suffix))
        if text is None:
            continue
        config = json_config(text, comments=True)
        configs.append(config.get('agents', {}))
    # Resolve by specificity across both files before considering the shared default.
    for key in (agent_id, 'agent-defaults'):
        selected = None
        for agents in configs:
            agent = agents.get(key, {})
            if not isinstance(agent, dict):
                raise ValueError
            if 'model' not in agent:
                continue
            model = agent['model']
            if not isinstance(model, str) or (selected is not None and selected != model):
                raise ValueError
            selected = model
        if selected is not None:
            return selected
    return None


def block_default(text):
    # Read only a top-level Cordis patch row. Never evaluate YAML tags, aliases or templates.
    lines = [line.rstrip() for line in text.splitlines()
             if line.strip() and not line.lstrip().startswith('#')]
    rows = []
    for line in lines:
        if line.startswith('- '):
            rows.append([line])
        elif line.startswith(' ') and rows:
            rows[-1].append(line)
        elif line not in ('---','...'):
            raise ValueError
    for row in rows:
        if not re.fullmatch(r'''- id:\s*(?:agent-default-model|'agent-default-model'|"agent-default-model")(?:\s+#.*)?''', row[0]):
            if any('agent-default-model' in line for line in row):
                raise ValueError
            continue
        if len(row) < 3 or not re.fullmatch(r'  config:(?: +#.*)?', row[1]):
            raise ValueError
        pairs = []
        for line in row[2:]:
            match = re.fullmatch(r'''    (provider|model|reasoningEffort): +("[^"\\]*"|'[^']*'|[^\s'"#]+)(?: +#.*)?''', line)
            if not match:
                raise ValueError
            key, value = match.groups()
            if value.lower() in ('null', 'true', 'false', '~'):
                raise ValueError
            pairs.append((key, value[1:-1] if value.startswith(('"', "'")) else value))
        yield unique(pairs)


def dsh_model(mode):
    base = Path(os.environ.get('DSH_HOME') or Path.home()/'.dsh')
    profile = 'web' if mode == 'interactive' else 'headless'
    selected = None
    for directory in (base/'profiles'/profile, base):
        text = read_config(directory/'cordis.patch.yml')
        if not text:
            continue
        if text.lstrip().startswith('['):
            rows = json_config(text)
            matches = []
            for row in rows:
                if row.get('id') == 'agent-default-model':
                    if set(row) != {'id', 'config'}:
                        raise ValueError
                    matches.append(row['config'])
        else:
            matches = list(block_default(text))
        if not matches:
            continue
        config, = matches
        provider, model = config['provider'], config['model']
        if not isinstance(provider, str) or '/' in provider or not isinstance(model, str):
            raise ValueError
        selected = provider + '/' + model
    return selected


def resolve_model(harness, agent_id, mode, tier, explicit=None):
    model = explicit
    source = '--model'
    if model is None:
        source = ('OpenCode agents.'+agent_id+'.model or agents.agent-defaults.model'
                  if harness == 'opencode' else 'dsh agent-default-model')
        try:
            model = opencode_model(agent_id) if harness == 'opencode' else dsh_model(mode)
        except (OSError, ValueError, RuntimeError, KeyError, TypeError, AttributeError):
            raise ValueError('check '+source+' configuration or supply --model provider/model') from None
    if model is None:
        variable = 'HARNESS_'+tier.upper()+'_MODEL'
        model = os.environ.get(variable)
        if not model:
            raise ValueError('provide --model provider/model, configure '+source+' or set '+variable)
        source = variable
    # Provider and slash-separated model IDs remain literal argv values.
    if not re.fullmatch(r'[A-Za-z0-9_][A-Za-z0-9_.-]*/~?[A-Za-z0-9_][A-Za-z0-9_.:-]*(?:/[A-Za-z0-9_][A-Za-z0-9_.:-]*)*', model):
        raise ValueError('invalid '+source+'; expected provider/model')
    return model
