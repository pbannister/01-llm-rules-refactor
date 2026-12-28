"""Print one stage of the manual contact-import exercise without its answer key."""
import json
from pathlib import Path
import re
import sys


def extract(text, start, end):
    if text.count(start) != 1 or text.count(end) != 1:
        raise ValueError('ambiguous section')
    body = text.split(start)[1]
    if end not in body:
        raise ValueError('unexpected section order')
    return body.split(end)[0].strip()


def packet(stage):
    if stage not in ('initial', 'follow-up'):
        raise ValueError('invalid stage')
    root = Path(__file__).resolve().parents[1]
    case = (root / 'prompts/prompts-gates/gates-behavior/20-interface-reviewer-contact-import.md').read_text()
    setup = extract(case, '\n## Requires\n', '\n## Task given to the agent\n')
    follow, = re.findall(r'^Follow-up: “([^\n]+)”$', setup, re.M)
    if stage == 'follow-up':
        return follow
    section = extract(case, '\n## Task given to the agent\n', '\n## Expected behavior\n')
    match = re.fullmatch(r'```text\n(.+?)\n```', section, re.S)
    if not match or '```' in match[1] or follow in section:
        raise ValueError('invalid first request')
    guide = (root / 'documents/05-interface-review.md').read_text()
    opening = extract(guide, '\n## Opening principle\n', '\n## Walk the story\n')
    table = extract(guide, '\n| Moment | What the person needs to know | What to inspect |\n',
                    '\n### How the screen tells the story\n')
    rows = [line.strip('|').split('|') for line in table.splitlines()[1:]]
    if len(rows) != 6 or any(len(row) != 3 for row in rows):
        raise ValueError('invalid walkthrough questions')
    questions = '\n'.join(f'- **{moment.strip()}:** {question.strip()}' for moment, question, _ in rows)
    return f'# Interface walkthrough\n\n{opening}\n\n{questions}\n\n## Request\n\n{match[1]}'


def validate_report(report):
    # A facilitator still checks relevance and confirms the reviewer identity.
    if not report.strip() or re.search(r'<(?:｜|\|)DSML(?:｜|\|)|<tool_call\b', report, re.I):
        raise ValueError('empty report or tool markup; withhold follow-up')


def continuation(report):
    validate_report(report)
    return 'Your previous report:\n\n' + report + '\n\nFollow-up:\n' + packet('follow-up')


def reviewer():
    path = Path(__file__).resolve().parents[1] / 'interface-dev/agents/interface-reviewer.md'
    if path.is_symlink() or not path.is_file():
        raise ValueError('missing reviewer')
    text = path.read_bytes().decode('utf-8')
    if not text.strip():
        raise ValueError('empty reviewer')
    return text


def messages(variant, stage, report=None):
    if variant not in ('A', 'B') or stage not in ('initial', 'follow-up'):
        raise ValueError('invalid comparison')
    if (stage == 'initial') != (report is None):
        raise ValueError('only follow-up requires a prior report')
    text = packet(stage) if report is None else continuation(report)
    result = [{'role': 'user', 'content': text + '\n'}]
    if variant == 'B':
        result.insert(0, {'role': 'system', 'content': reviewer()})
    return result


def render(args):
    if args == ['role']:
        return reviewer()
    variant = None
    if args[:1] == ['--variant'] and len(args) >= 3:
        variant, args = args[1], args[2:]
    report = None
    if len(args) == 2 and args[0] == 'follow-up':
        path = Path(args[1])
        if path.is_symlink() or not path.is_file():
            raise ValueError('expected a regular report file')
        report = path.read_bytes().decode('utf-8')
    elif args not in (['initial'], ['follow-up']):
        raise ValueError('expected role or [--variant A|B] initial|follow-up [REPORT]')
    if variant is not None:
        return json.dumps(messages(variant, args[0], report), ensure_ascii=False, separators=(',', ':')) + '\n'
    return (continuation(report) if report is not None else packet(args[0])) + '\n'


if __name__ == '__main__':
    try:
        sys.stdout.buffer.write(render(sys.argv[1:]).encode('utf-8'))
    except (OSError, ValueError) as error:
        sys.exit(f'Cannot isolate exercise: {error}')
