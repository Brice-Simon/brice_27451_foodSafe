
import pandas as pd
from pathlib import Path

BASE = Path(__file__).resolve().parent
RAW = BASE / "data" / "raw"
REPORTS = BASE / "reports"

REPORTS.mkdir(exist_ok=True)

file_path = RAW / "restaurant-and-market-health-violations.csv"

print("Loading violations dataset...")
df = pd.read_csv(file_path, low_memory=False)

print("\n1. INSPECTION RELATIONSHIP")
print("Total records:", len(df))
print("Unique inspections:", df["serial_number"].nunique())
print("Violations per inspection:")
print(df.groupby("serial_number").size().describe())

print("\n2. VIOLATION CODE ANALYSIS")

code_analysis = df.groupby("violation_code").agg(
    descriptions=("violation_description", "nunique"),
    points_values=("points", "nunique"),
    records=("violation_code", "size")
).reset_index()

print("Codes with multiple descriptions:")
print(code_analysis[code_analysis["descriptions"] > 1])

print("\nCodes with multiple point values:")
print(code_analysis[code_analysis["points_values"] > 1])

print("\n3. INSPECTION DATA CONSISTENCY")

inspection_columns = [
    "activity_date", "facility_id", "employee_id",
    "score", "grade", "service_code",
    "service_description", "owner_id"
]

consistency = df.groupby("serial_number")[inspection_columns].nunique()

for column in inspection_columns:
    inconsistent = (consistency[column] > 1).sum()
    print(f"{column}: {inconsistent} inconsistent inspections")

print("\n4. DUPLICATE INSPECTION-VIOLATION PAIRS")

duplicates = df.duplicated(
    subset=["serial_number", "violation_code"],
    keep=False
)

print("Repeated serial_number + violation_code pairs:", duplicates.sum())

print("\n5. SAVING REPORTS")

code_analysis.to_csv(
    REPORTS / "violation_code_analysis.csv",
    index=False
)

consistency.to_csv(
    REPORTS / "inspection_consistency.csv"
)

df[duplicates].to_csv(
    REPORTS / "duplicate_violation_pairs.csv",
    index=False
)

print("\nANALYSIS COMPLETED SUCCESSFULLY.")
print("Reports saved in:", REPORTS)
