# Run from the extracted phase7_dashboard folder in PowerShell.
if (-not (Test-Path ".venv")) { py -m venv .venv }
& .\.venv\Scripts\Activate.ps1
py -m pip install -r requirements.txt
$env:ORACLE_USER = "BRICE_ADMIN"
$env:ORACLE_PASSWORD = Read-Host "Enter BRICE_ADMIN password"
$env:ORACLE_DSN = "localhost:1521/d_27451_brice_foodsafe_db"
py app.py
