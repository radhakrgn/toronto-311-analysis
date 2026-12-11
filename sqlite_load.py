"""Load the City of Toronto 311 service request CSVs into a SQLite database.

Usage:
    python sqlite_load.py sr2025.csv sr2025
    python sqlite_load.py sr2026.csv sr2026

The 311 CSVs include a header row and are UTF-8 encoded. Column names are kept
as published, including spaces, so queries must quote them.
"""

import csv
import sqlite3
import sys

DB_PATH = "toronto311.db"


def load(csv_path, table_name, db_path=DB_PATH):
    con = sqlite3.connect(db_path)
    cur = con.cursor()

    with open(csv_path, newline="", encoding="utf-8-sig") as f:
        reader = csv.reader(f)
        header = next(reader)
        columns = ", ".join(f'"{c}"' for c in header)
        cur.execute(f'DROP TABLE IF EXISTS "{table_name}"')
        cur.execute(f'CREATE TABLE "{table_name}" ({columns})')

        placeholders = ", ".join("?" * len(header))
        cur.executemany(
            f'INSERT INTO "{table_name}" VALUES ({placeholders})', reader
        )

    con.commit()
    row_count = cur.execute(f'SELECT COUNT(*) FROM "{table_name}"').fetchone()[0]
    print(f"{table_name}: {len(header)} columns, {row_count:,} rows")
    print("columns:", header)
    con.close()


if __name__ == "__main__":
    if len(sys.argv) != 3:
        print(__doc__)
        sys.exit(1)
    load(sys.argv[1], sys.argv[2])
