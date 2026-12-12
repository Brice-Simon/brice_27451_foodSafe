"""Load the two original FoodSafe CSV datasets into Oracle staging tables.

Student: Nsabimana Simon Brice | ID: 27451 | Thursday Group D
Project: FoodSafe Inspect | Course: INSY 8311 Database Development with PL/SQL

Run from Windows PowerShell with:  py load_foodsafe_staging.py
The script prompts for the BRICE_ADMIN password and validates the PDB/schema.
It preserves source text (including whitespace) and does not modify the CSV files.
"""

from __future__ import annotations

import csv
import getpass
import sys
from pathlib import Path
from typing import Iterable

try:
    import oracledb
except ImportError:
    print("Missing Python package: oracledb")
    print("Install it in PowerShell with: py -m pip install oracledb")
    raise SystemExit(1)

DATA_DIR = Path(r"D:\Brice\PL\brice_27451_foodSafe\FoodSafe_Phase_II\data\raw")
EXPECTED_CONTAINER = "D_27451_BRICE_FOODSAFE_DB"
EXPECTED_USER = "BRICE_ADMIN"
BATCH_SIZE = 1000

DATASETS = [
    (
        "STG_INSPECTIONS",
        DATA_DIR / "restaurant-and-market-health-inspections.csv",
        [
            "SERIAL_NUMBER", "ACTIVITY_DATE", "FACILITY_NAME", "SCORE", "GRADE",
            "SERVICE_CODE", "SERVICE_DESCRIPTION", "EMPLOYEE_ID", "FACILITY_ADDRESS",
            "FACILITY_CITY", "FACILITY_ID", "FACILITY_STATE", "FACILITY_ZIP",
            "OWNER_ID", "OWNER_NAME", "PE_DESCRIPTION", "PROGRAM_ELEMENT_PE",
            "PROGRAM_NAME", "PROGRAM_STATUS", "RECORD_ID",
        ],
        67573,
    ),
    (
        "STG_VIOLATIONS",
        DATA_DIR / "restaurant-and-market-health-violations.csv",
        [
            "SERIAL_NUMBER", "ACTIVITY_DATE", "FACILITY_NAME", "VIOLATION_CODE",
            "VIOLATION_DESCRIPTION", "VIOLATION_STATUS", "POINTS", "GRADE",
            "FACILITY_ADDRESS", "FACILITY_CITY", "FACILITY_ID", "FACILITY_STATE",
            "FACILITY_ZIP", "EMPLOYEE_ID", "OWNER_ID", "OWNER_NAME", "PE_DESCRIPTION",
            "PROGRAM_ELEMENT_PE", "PROGRAM_NAME", "PROGRAM_STATUS", "RECORD_ID",
            "SCORE", "SERVICE_CODE", "SERVICE_DESCRIPTION", "ROW_ID",
        ],
        313675,
    ),
]


def read_batch(reader: csv.DictReader, columns: list[str], size: int) -> list[tuple[str | None, ...]]:
    batch: list[tuple[str | None, ...]] = []
    for row in reader:
        # Preserve the source text; Oracle treats a zero-length string as NULL.
        values = tuple(row.get(col.lower()) for col in columns)
        if any(value is None for value in values):
            raise ValueError("A CSV record has fewer fields than its header.")
        batch.append(values)
        if len(batch) >= size:
            break
    return batch


def count_rows(cursor, table_name: str) -> int:
    cursor.execute(f"SELECT COUNT(*) FROM {table_name}")
    return int(cursor.fetchone()[0])


def load_dataset(cursor, table_name: str, file_path: Path, columns: list[str], expected_rows: int) -> int:
    if not file_path.is_file():
        raise FileNotFoundError(f"CSV not found: {file_path}")

    placeholders = ", ".join(f":{i}" for i in range(1, len(columns) + 1))
    col_list = ", ".join(columns)
    insert_sql = f"INSERT INTO {table_name} ({col_list}) VALUES ({placeholders})"

    inserted = 0
    with file_path.open("r", encoding="utf-8-sig", newline="") as source:
        reader = csv.DictReader(source)
        actual_headers = [h.strip().upper() if h else "" for h in (reader.fieldnames or [])]
        if actual_headers != columns:
            raise ValueError(
                f"Header mismatch for {file_path.name}.\n"
                f"Expected ({len(columns)}): {columns}\n"
                f"Found ({len(actual_headers)}): {actual_headers}"
            )

        while True:
            batch = read_batch(reader, columns, BATCH_SIZE)
            if not batch:
                break
            cursor.executemany(insert_sql, batch)
            inserted += len(batch)
            if inserted % 10000 == 0 or inserted == expected_rows:
                print(f"  {table_name}: inserted {inserted:,} rows...")

    if inserted != expected_rows:
        raise ValueError(
            f"Unexpected row count for {file_path.name}: "
            f"read {inserted:,}; expected {expected_rows:,}."
        )
    return inserted


def main() -> int:
    print("FoodSafe Inspect — CSV staging loader")
    print(f"Source folder: {DATA_DIR}")
    for _, path, _, _ in DATASETS:
        if not path.is_file():
            print(f"ERROR: Cannot find source file: {path}")
            return 1

    password = getpass.getpass("Enter BRICE_ADMIN password (input hidden): ")
    try:
        connection = oracledb.connect(
            user=EXPECTED_USER,
            password=password,
            dsn="localhost:1521/d_27451_brice_foodsafe_db",
        )
    except Exception as exc:
        print(f"Oracle connection failed: {exc}")
        return 1

    try:
        connection.autocommit = False
        with connection.cursor() as cursor:
            cursor.execute(
                "SELECT SYS_CONTEXT('USERENV','CON_NAME'), "
                "SYS_CONTEXT('USERENV','SESSION_USER') FROM DUAL"
            )
            container_name, session_user = cursor.fetchone()
            print(f"Connected container: {container_name}")
            print(f"Connected user:      {session_user}")
            if container_name != EXPECTED_CONTAINER or session_user != EXPECTED_USER:
                raise RuntimeError("Wrong Oracle container or user. No data was loaded.")

            for table_name, _, columns, _ in DATASETS:
                cursor.execute(
                    "SELECT COUNT(*) FROM USER_TABLES WHERE TABLE_NAME = :table_name",
                    table_name=table_name,
                )
                if cursor.fetchone()[0] != 1:
                    raise RuntimeError(f"Required staging table {table_name} does not exist.")
                cursor.execute(
                    "SELECT COLUMN_NAME FROM USER_TAB_COLUMNS "
                    "WHERE TABLE_NAME = :table_name ORDER BY COLUMN_ID",
                    table_name=table_name,
                )
                actual_columns = [row[0] for row in cursor.fetchall()]
                if actual_columns != columns:
                    raise RuntimeError(
                        f"Column mismatch in {table_name}.\n"
                        f"Expected: {columns}\nFound:    {actual_columns}"
                    )
                existing = count_rows(cursor, table_name)
                if existing != 0:
                    raise RuntimeError(
                        f"{table_name} already contains {existing:,} rows. "
                        "To prevent duplicate imports, this script stopped without loading. "
                        "Do not truncate the table unless the previous load is confirmed disposable."
                    )

            total = 0
            for table_name, path, columns, expected_rows in DATASETS:
                print(f"\nLoading {path.name} into {table_name}...")
                total += load_dataset(cursor, table_name, path, columns, expected_rows)

            # Verify both target counts before committing the transaction.
            for table_name, _, _, expected_rows in DATASETS:
                actual = count_rows(cursor, table_name)
                print(f"{table_name}: {actual:,} rows staged (expected {expected_rows:,})")
                if actual != expected_rows:
                    raise RuntimeError(f"Pre-commit row-count verification failed for {table_name}.")

            connection.commit()
            print("\nCommitted successfully.")
            print(f"TOTAL: {total:,} source records loaded and verified.")
            return 0
    except Exception as exc:
        try:
            connection.rollback()
            print("\nAny uncommitted changes were rolled back.")
        except Exception:
            pass
        print(f"ERROR: {exc}")
        return 1
    finally:
        connection.close()


if __name__ == "__main__":
    raise SystemExit(main())
