"""Reconcile the December 28 pilot tables offline without displaying worker text."""
from contextlib import closing
import json
from pathlib import Path
import re
import sqlite3

ROOT = Path(__file__).resolve().parents[1]
RUN = ROOT / 'logs/episode-f-SHPeaFDI'


def require(condition, label):
    if not condition:
        raise ValueError(label)


def read(path):
    return json.loads(path.read_text())


def metrics(directory, ledger):
    calls = []
    seconds = 0
    size = 0
    for summary in sorted(directory.glob('*/summary.json')):
        step = summary.parent
        info = read(summary)
        seconds += round(info['seconds'] * 100)
        if step.name == 'legacy':
            size += (directory / 'prompt.md').stat().st_size
        else:
            totals = re.findall(r'^(\d+)\tTOTAL$', (step / 'stderr').read_text(), re.M)
            require(totals, step)
            size += int(totals[-1])
        files = sorted(step.glob('call-*.json'))
        require(len(files) == info['calls'], step)
        for index, file in enumerate(files, 1):
            require(file.name == f'call-{index:02}.json', file)
            key = f'phase6-{directory.name}-{step.name}-{index}'
            row = read(file)
            require(ledger.pop(key) == (535000, row.get('cost')), key)
            if 'cost' not in row:
                require(row['status'] == 429 and key == 'phase6-run-pilot-opencode-documentation-write1-14', key)
            calls.append(row)
    settled = [row for row in calls if 'cost' in row]
    prefix = '' if len(calls) == len(settled) else '≥'
    peak = max(row['tin'] for row in settled)
    tin, tout, cost = (sum(row[k] for row in settled) for k in ('tin', 'tout', 'cost'))
    return [str(size), f'{prefix}{peak}', f'{prefix}{tin}', f'{prefix}{tout}',
            str(len(calls)), f'{seconds / 100:.2f}', f'{cost / 1e6:.6f}']


def verify():
    db = ROOT / 'logs/deepseek-research-v1.sqlite'
    with closing(sqlite3.connect(db.as_uri() + '?mode=ro', uri=True)) as conn:
        ledger = {key: (reserve, cost) for key, reserve, cost in conn.execute(
            "SELECT id,reserved,charged FROM attempts WHERE id LIKE 'phase6-%'")}
    require(len(ledger) == 265, 'request count')
    tasks = {}
    for filename in ('records/01-pilot-outcome.md', 'documents/22-writing-comparison.md'):
        for line in (ROOT / filename).read_text().splitlines():
            if not line.startswith(('| OpenCode |', '| dsh |')):
                continue
            client, assignment, *fields = map(str.strip, line.strip('|').split('|'))
            if filename.startswith('records/'):
                workflow = {'Pinned': 'pilot', 'Legacy': 'legacy'}[fields[0]]
                directory = RUN / f'run-{workflow}-{client.lower()}-{assignment.lower()}'
                tasks.setdefault(assignment, []).append((directory / 'task.md').read_bytes())
                require(metrics(directory, ledger) == fields[1:8], directory)
            else:
                directory = RUN / f'{client.lower()}-{assignment}'
                _, peak, tin, tout, count, seconds, cost = metrics(directory, ledger)
                require([seconds, count, tin, tout, peak, cost] == fields[:6], directory)
                for name in ('draft.md', 'handoff.md'):
                    first, second = ((directory / stage / 'episode/prose' / name).read_bytes()
                                     for stage in ('1', '2'))
                    require(first and first == second, directory / name)
    require(len(tasks) == 3 and all(len(v) == 4 and len(set(v)) == 1 for v in tasks.values()),
            'matched task inputs')
    require(not ledger, 'unaccounted requests')
    print('Verified resource columns for 16 attempts, 265 requests, matched tasks and retained handoffs.')


if __name__ == '__main__':
    verify()
