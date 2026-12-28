#!/bin/sh
set -eu
. "$(dirname "$0")/lib/test_helpers.sh"
cd "$PROJECT_ROOT"
python3 -IBS - <<'PY'
from pathlib import Path
import re
import subprocess

draft = Path('interface-dev')
modules = sorted((draft/'guidance').glob('*.md'))
assert [f.name[:3] for f in modules] == [f'{n:02}-' for n in range(9)]
index = (draft/'README.md').read_text()
report = draft/'checklist/interface-review.md'
assert f'({report.relative_to(draft)})' in index
def sections(text):
    parts = re.split(r'^## (.+)$', text, flags=re.M)
    assert parts[1::2] == ['Evidence', 'Findings'] and all(p.strip() for p in parts[2::2])
    assert '### Next observation' in parts[4]
    return parts[2], parts[4]
sections(report.read_text())
assessment = Path('documents/06-interface-assessment.md').read_text()
_, original, revised = re.split(r'(?=^## Round [12] · )', assessment, flags=re.M)
for round_text in (original, revised):
    evidence, findings = sections(re.sub(r'^#', '', round_text, flags=re.M))
    assert set(re.findall(r'\bF\d+\b', findings)) == {'F1', 'F2'}
    assert set(re.findall(r'\bE\d+\b', findings)) <= set(re.findall(r'\bE\d+\b', evidence))
assert 'E3' not in original and 'E4' not in original
assert 'E3' in revised and 'E4' in revised
for f in [*modules, draft/'checklist/interface-checklist.md', draft/'references/sources.md', draft/'references/foundations.md']:
    assert f'({f.relative_to(draft)})' in index and f.is_file(), f
for f in draft.rglob('*.md'):
    text = f.read_text()
    assert text.startswith('# ') and not f.is_symlink(), f
    for link in re.findall(r'\]\(([^)]+)\)', text):
        if link.startswith('https://'):
            continue
        path, _, anchor = link.partition('#')
        target = (f.parent/path).resolve()
        assert target.is_relative_to(draft.resolve()) and target.is_file(), (f, link)
        if anchor:
            headings = re.findall(r'^#+ (.*)$', target.read_text(), re.M)
            assert anchor in [h.lower().replace(' ', '-') for h in headings], (f, anchor)
    assert '## Failing signals' not in text and '## Scoring' not in text
assert not any(line.startswith(('interface-dev/', 'prompts/prompts-gates/', 'documents/'))
               for line in Path('MANIFEST').read_text().splitlines())

cmd = ['python3','-IBS','tools/interface-walkthrough.py']
first, second = [subprocess.check_output(cmd+[stage], text=True) for stage in ('initial','follow-up')]
case = Path('prompts/prompts-gates/gates-behavior/20-interface-reviewer-contact-import.md').read_text()
assert first.endswith(case.split('```text\n')[1].split('```')[0])
assert first.count('- **') == 6 and 'A new trace' not in first and 'duplicate skipped' not in first
assert second.strip() == case.split('Follow-up: “')[1].split('”\n')[0]
for output in (first,second):
    assert 'Assessment record' not in output and 'F1' not in output and 'F2' not in output
    for forbidden in ('Expected behavior','Failing signals','Scoring','Worked walkthrough','Smallest change to test','## Requires'):
        assert forbidden not in output
invalid = subprocess.run(cmd+['all'], capture_output=True)
assert invalid.returncode and not invalid.stdout
import runpy
continuation = runpy.run_path(cmd[-1])['continuation']
for bad in (' ', '<｜DSML｜ calls>','<tool_call>example</tool_call>'):
    try:
        continuation(bad)
    except ValueError:
        continue
    raise AssertionError('invalid report accepted')
assert continuation('Review A\n')+'\n' == 'Your previous report:\n\nReview A\n\n\nFollow-up:\n'+second
invalid = subprocess.run(cmd+['follow-up','interface-dev'], capture_output=True)
assert invalid.returncode and not invalid.stdout
PY
pass_test "$TEST_NAME"
