#!/usr/bin/env python3
"""Build the practice database and verify every query runs and returns rows.

Stdlib only (sqlite3). Usage:
    python3 run_queries.py            # verify all queries, print summary
    python3 run_queries.py --show Q24 # also print rows for one query
"""
import argparse
import re
import sqlite3
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent
QUERY_MARKER = re.compile(r"^--\s*(Q\d+):\s*(.*)$")


def build_db() -> sqlite3.Connection:
    conn = sqlite3.connect(":memory:")
    conn.execute("PRAGMA foreign_keys = ON")
    conn.executescript((ROOT / "schema.sql").read_text())
    conn.executescript((ROOT / "seed.sql").read_text())
    return conn


def load_queries():
    """Yield (query_id, question, sql, filename) from queries/*.sql in order."""
    for path in sorted((ROOT / "queries").glob("*.sql")):
        current_id, question, buffer = None, "", []
        for line in path.read_text().splitlines():
            match = QUERY_MARKER.match(line)
            if match:
                if current_id:
                    yield current_id, question, "\n".join(buffer).strip(), path.name
                current_id, question, buffer = match.group(1), match.group(2), []
            elif current_id:
                buffer.append(line)
        if current_id:
            yield current_id, question, "\n".join(buffer).strip(), path.name


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--show", metavar="QID", help="print rows for this query id, e.g. Q24")
    args = parser.parse_args()

    conn = build_db()
    queries = list(load_queries())
    failures = []
    for qid, question, sql, filename in queries:
        try:
            rows = conn.execute(sql).fetchall()
        except sqlite3.Error as exc:
            failures.append((qid, filename, f"SQL error: {exc}"))
            print(f"FAIL {qid} ({filename}): {exc}")
            continue
        if not rows:
            failures.append((qid, filename, "returned 0 rows"))
            print(f"FAIL {qid} ({filename}): returned 0 rows")
            continue
        print(f"OK   {qid} ({filename}): {len(rows)} row(s) - {question}")
        if args.show and args.show.upper() == qid:
            for row in rows:
                print("     ", row)

    print(f"\n{len(queries) - len(failures)}/{len(queries)} queries passed "
          f"(ran without error and returned rows).")
    return 1 if failures else 0


if __name__ == "__main__":
    sys.exit(main())
