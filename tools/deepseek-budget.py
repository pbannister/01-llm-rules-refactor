"""Local cumulative research allowance. All amounts are integer micro-US dollars."""
from contextlib import closing
import os
from pathlib import Path
import sqlite3

DB = Path(__file__).resolve().parents[1]/'logs/deepseek-research-v1.sqlite'
LIMIT = 10_000_000


def initialize(path):
    if path.parent.is_symlink():
        raise ValueError('unexpected ledger directory')
    os.close(os.open(path,os.O_CREAT|os.O_EXCL|os.O_WRONLY,0o600))
    with closing(sqlite3.connect(path)) as db, db:
        db.execute('''CREATE TABLE attempts (
            id TEXT PRIMARY KEY, reserved INTEGER NOT NULL CHECK(reserved>0),
            charged INTEGER CHECK(charged BETWEEN 0 AND reserved),
            created TEXT DEFAULT CURRENT_TIMESTAMP)''')


def connect(path):
    if path.is_symlink() or not path.is_file():
        raise ValueError('missing research ledger; do not reset the allowance')
    return sqlite3.connect(path.as_uri()+'?mode=rw',uri=True)


def total(db):
    return db.execute('SELECT COALESCE(SUM(COALESCE(charged,reserved)),0) FROM attempts').fetchone()[0]


def reserve(path,attempt,maximum):
    if type(maximum) is not int or maximum<=0:
        raise ValueError('invalid reservation')
    with closing(connect(path)) as db, db:
        db.execute('BEGIN IMMEDIATE')
        if total(db)+maximum>LIMIT:
            raise ValueError('research allowance exhausted; approval required')
        db.execute('INSERT INTO attempts(id,reserved) VALUES(?,?)',(attempt,maximum))


def settle(path,attempt,amount):
    if type(amount) is not int or amount<0:
        raise ValueError('invalid charge')
    with closing(connect(path)) as db, db:
        changed = db.execute('UPDATE attempts SET charged=? WHERE id=? AND charged IS NULL',
                             (amount,attempt)).rowcount
        if changed!=1:
            raise ValueError('no open reservation')


if __name__=='__main__':
    with closing(connect(DB)) as db:
        used = total(db)
        pending = db.execute('SELECT COUNT(*) FROM attempts WHERE charged IS NULL').fetchone()[0]
        print(f'Committed USD {used/1e6:.6f}; available USD {(LIMIT-used)/1e6:.6f}; pending {pending}')
