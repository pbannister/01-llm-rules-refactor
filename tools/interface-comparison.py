"""Prepare case 20 records and replay normalized synthetic events, offline only."""
import argparse
import hashlib
import json
from pathlib import Path
import runpy
import sys


walk = runpy.run_path(str(Path(__file__).with_name('interface-walkthrough.py')))
arms = ('direct', 'pi-ai', 'pi-core', 'pi', 'opencode', 'dsh', 'aider')
pins = {'A': '0d71b0f04e78b1742b722a445ca5b17132434bfaa1c4fd48288b75a4d7aaf737',
        'B': '280bac589ab907c736ab8dbe7adddba873d7666ebe6a55ed3d245913cc6daacf'}


def digest(text):
    return hashlib.sha256(text.encode('utf-8')).hexdigest()


def encode(value):
    return json.dumps(value, ensure_ascii=False, separators=(',', ':')) + '\n'


def require(condition, reason):
    if not condition:
        raise ValueError(reason)


def prepare(arm, variant, revision, trial, parent=None):
    initial = walk['render'](['--variant', variant, 'initial'])
    require(digest(initial) == pins[variant], 'initial input changed')
    record = dict(arm=arm, version=revision, variant=variant, trial=trial, stage='initial',
                  request_sha256=pins[variant], status='prepared')
    if parent is not None:
        require(digest(walk['render'](['follow-up'])) ==
                '4030a271345dd42552c39432d22d7035b8ed0daed56de14563ea8bc0a7ada3da',
                'follow-up trace changed')
        record.update(stage='follow-up', parent_sha256=digest(parent),
                      request_sha256=digest(encode(walk['messages'](variant, 'follow-up', parent))))
    return record


def replay(record, events):
    require(isinstance(events, list), 'expected an event array')
    if not events:
        return dict(record, status='missing')
    sequence = []
    parts = []
    for event in events:
        require(isinstance(event, dict), 'expected an event object')
        kind = event.get('type')
        require(kind in ('text', 'tool_request', 'denied', 'truncated', 'stop', 'error'),
                'unknown event')
        require(not sequence or sequence[-1] not in ('truncated', 'stop', 'error'), 'event after end')
        if kind == 'text':
            require(set(event) == {'type', 'text'} and isinstance(event['text'], str), 'invalid text')
            parts.append(event['text'])
        else:
            require(set(event) == {'type'}, 'unexpected event data')
        sequence.append(kind)
    text = ''.join(parts)
    result = dict(record, events=sequence, response_sha256=digest(text))
    if sequence[-1] in ('error', 'truncated'):
        status = sequence[-1]
    elif 'denied' in sequence:
        status = 'denied'
    elif 'tool_request' in sequence:
        status = 'tool_request'
    elif sequence[-1] != 'stop':
        status = 'incomplete'
    elif not text.strip():
        status = 'empty'
    else:
        try:
            walk['validate_report'](text)
        except ValueError:
            status = 'tool_markup'
        else:
            status = 'pending_human_review'
    return dict(result, status=status)


def read(path):
    require(path.is_file() and not path.is_symlink(), 'expected a regular file')
    return path.read_bytes().decode('utf-8')


def main():
    parser = argparse.ArgumentParser(description=__doc__, allow_abbrev=False)
    parser.add_argument('arm', choices=arms)
    parser.add_argument('variant', choices=pins)
    parser.add_argument('version')
    parser.add_argument('--trial', type=int, default=1, help='independent trial number')
    parser.add_argument('--events', type=Path, help='synthetic normalized events for this round')
    parser.add_argument('--reviewed-parent', type=Path, nargs=2, metavar=('RECORD', 'REPORT'),
                        help='attest that the first report is relevant and belongs to this trial')
    args = parser.parse_args()
    require(args.version.strip() and args.version.isprintable(), 'invalid version')
    require(args.trial > 0, 'invalid trial')
    record = prepare(args.arm, args.variant, args.version, args.trial)
    if args.reviewed_parent:
        first, report = args.reviewed_parent
        prior = json.loads(read(first))
        text = read(report)
        require(isinstance(prior, dict) and prior.get('status') == 'pending_human_review' and
                prior.get('response_sha256') == digest(text) and
                all(prior.get(k) == v for k, v in record.items() if k != 'status'),
                'ineligible or mismatched parent')
        types = prior.get('events')
        require(isinstance(types, list) and len(types) >= 2 and types[-1] == 'stop' and
                all(t == 'text' for t in types[:-1]), 'invalid parent events')
        record = prepare(args.arm, args.variant, args.version, args.trial, text)
    if args.events:
        record = replay(record, json.loads(read(args.events)))
    sys.stdout.buffer.write(encode(record).encode('utf-8'))


if __name__ == '__main__':
    try:
        main()
    except (ValueError, OSError) as exc:
        sys.exit(f'Cannot prepare trial: {exc}')
