"""Bind an independent review to one verified handoff or work commit."""
import hashlib
import json
import os
import re
import stat
import subprocess
import sys
from pathlib import Path


class ReviewFormatError(ValueError):
    pass


def require(ok):
    if not ok:
        raise ValueError('invalid or stale review evidence')


def read(path):
    info = path.lstat()
    require(stat.S_ISREG(info.st_mode) and info.st_nlink == 1 and info.st_size)
    return path.read_bytes()


def check_handoff(path, baseline):
    lines = read(path).decode('utf-8').splitlines()
    require(lines[0] == 'WRITE_BASE=' + baseline)
    require(not any(line.lstrip().startswith('WRITE_BASE=') for line in lines[1:]))
    require(any(line.strip() for line in lines[1:]))


def evidence(directory, state, pending=False, expected=None):
    episode = directory / state['EPISODE_ID']
    require(episode.resolve() == episode and episode.is_dir())
    task = state['ACTIVE_TASK_FILE']
    inputs = [state['EPISODE_ID'], state['EPISODE_TYPE'], state['BASE_COMMIT'], task]
    if state['PHASE'] == 'write':
        require(state['WRITE_MODE'] == 'split' and state['WRITE_PASS'] == '2')
        prose = episode / 'prose'
        require(prose.resolve() == prose and prose.is_dir())
        report = prose / 'review.md'
        files = [prose / 'draft.md', prose / 'handoff.md', Path(task)]
        read(files[0])
        check_handoff(files[1], state['WRITE_BASE'])
        read(files[2])
        hashes = subprocess.check_output(['git','hash-object','--',*files], stdin=subprocess.DEVNULL)
        header = ':'.join(state[key] for key in ('EPISODE_ID','EPISODE_TYPE','WRITE_BASE','TARGET_FILE'))
        receipt = read(episode / 'write-1.log')
        require(receipt == header.encode() + b'\n' + hashes)
        inputs.append(receipt.decode())
    else:
        require(state['PHASE'] == 'record' and state['RECORD_TYPE'] == 'outcome')
        report = episode / 'project-review.md'
        inputs.append(state['WORK_COMMIT'])
    def digest():
        return hashlib.sha256(json.dumps(inputs).encode()).hexdigest()
    if expected is not None:
        require(digest() == expected)
    if pending:
        require(not os.path.lexists(report))
    else:
        text = read(report).decode('utf-8')
        sections = re.split(r'^## (.+)$', text, flags=re.M)
        if sections[1::2] != ['Evidence','Findings'] or not all(x.strip() for x in sections[2::2]):
            raise ReviewFormatError('expected exactly two nonempty sections: ## Evidence then ## Findings; use ### for subdivisions')
        if state['PHASE'] == 'record':
            if state['WORK_COMMIT'] not in sections[2]:
                raise ReviewFormatError('include the full WORK_COMMIT in ## Evidence')
        inputs.append(text)
    return digest()


if __name__ == '__main__':
    try:
        if len(sys.argv) == 4 and sys.argv[1] == '--handoff':
            check_handoff(Path(sys.argv[2]), sys.argv[3])
            sys.exit(0)
        folder = Path.cwd() / sys.argv[1]
        state = dict(line.split('=',1) for line in sys.argv[2].splitlines())
        require(evidence(folder, state) == state['REVIEW_DIGEST'])
    except (OSError, KeyError, ValueError, RuntimeError, subprocess.CalledProcessError):
        sys.exit('review: missing or stale evidence')
