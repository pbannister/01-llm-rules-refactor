"""Print one stage of the manual contact-import exercise without its answer key."""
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


def continuation(report):
    # A facilitator still checks relevance and confirms the reviewer identity.
    if not report.strip() or re.search(r'<(?:｜|\|)DSML(?:｜|\|)|<tool_call\b', report, re.I):
        raise ValueError('empty report or tool markup; withhold follow-up')
    return 'Your previous report:\n\n' + report + '\n\nFollow-up:\n' + packet('follow-up')


if __name__ == '__main__':
    attach = len(sys.argv) == 3 and sys.argv[1] == 'follow-up'
    if not attach and sys.argv[1:] not in (['initial'], ['follow-up']):
        sys.exit('usage: python3 tools/interface-walkthrough.py initial | follow-up [REPORT]')
    try:
        if attach:
            path = Path(sys.argv[2])
            if path.is_symlink() or not path.is_file():
                raise ValueError('expected a regular report file')
            print(continuation(path.read_bytes().decode('utf-8')))
        else:
            print(packet(sys.argv[1]))
    except (OSError, ValueError) as error:
        sys.exit(f'Cannot isolate exercise: {error}')
