
import pandas as pd
from pathlib import Path
import hashlib

# FoodSafe Phase II project directory
BASE_DIR = Path(__file__).resolve().parent
RAW_DIR = BASE_DIR / "data" / "raw"
REPORT_DIR = BASE_DIR / "reports"

REPORT_DIR.mkdir(exist_ok=True)

FILES = [
    "restaurant-and-market-health-inspections.csv",
    "restaurant-and-market-health-violations.csv"
]

def profile_dataset(filename):
    file_path = RAW_DIR / filename

    print("\n" + "=" * 65)
    print("ANALYSING:", filename)
    print("=" * 65)

    if not file_path.exists():
        print("ERROR: File not found:", file_path)
        return

    total_rows = 0
    missing_counts = {}
    unique_values = {}
    duplicate_hashes = set()
    sample_rows = []
    columns = None

    # Read large files in manageable chunks
    for chunk in pd.read_csv(
        file_path,
        chunksize=20000,
        encoding="utf-8-sig",
        on_bad_lines="warn"
    ):
        total_rows += len(chunk)

        if columns is None:
            columns = list(chunk.columns)
            missing_counts = {c: 0 for c in columns}
            unique_values = {c: set() for c in columns}

        # Missing values
        for col in columns:
            missing_counts[col] += int(chunk[col].isna().sum())

            values = chunk[col].dropna().astype(str).unique()
            unique_values[col].update(values)

        # Detect duplicate complete records
        hashes = pd.util.hash_pandas_object(
            chunk, index=False
        )
        duplicate_hashes.update(hashes.astype("uint64").tolist())

        # Keep first five sample records
        if len(sample_rows) < 5:
            remaining = 5 - len(sample_rows)
            sample_rows.extend(
                chunk.head(remaining).to_dict("records")
            )

    duplicate_count = total_rows - len(duplicate_hashes)

    # Dataset summary
    summary = {
        "Dataset": filename,
        "Total records": total_rows,
        "Total columns": len(columns),
        "Duplicate records": duplicate_count
    }

    print("\nDATASET SUMMARY")
    for key, value in summary.items():
        print(f"{key}: {value:,}" if isinstance(value, int)
              else f"{key}: {value}")

    # Save missing values and unique counts
    details = []

    for col in columns:
        details.append({
            "Column": col,
            "Missing values": missing_counts[col],
            "Unique values": len(unique_values[col]),
            "Data type": "See CSV source"
        })

    pd.DataFrame(details).to_csv(
        REPORT_DIR / f"{file_path.stem}_column_profile.csv",
        index=False
    )

    # Save sample records
    pd.DataFrame(sample_rows).to_csv(
        REPORT_DIR / f"{file_path.stem}_sample.csv",
        index=False
    )

    # Save summary
    with open(
        REPORT_DIR / "dataset_summary.txt",
        "a",
        encoding="utf-8"
    ) as report:
        report.write("\n" + "=" * 65 + "\n")
        for key, value in summary.items():
            report.write(f"{key}: {value}\n")

    print("\nCOLUMN PROFILE")
    for item in details:
        print(
            f"{item['Column']}: "
            f"Missing={item['Missing values']:,}, "
            f"Unique={item['Unique values']:,}"
        )

    print("\nReports saved successfully.")


# Start profiling
summary_file = REPORT_DIR / "dataset_summary.txt"

if summary_file.exists():
    summary_file.unlink()

for filename in FILES:
    profile_dataset(filename)

print("\n" + "=" * 65)
print("PHASE II DATA PROFILING COMPLETED")
print("Reports folder:", REPORT_DIR)
print("=" * 65)
