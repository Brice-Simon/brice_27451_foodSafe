FOODSAFE INSPECT — PHASE VII LIVE DASHBOARD
============================================

WHAT THIS DOES
- Runs a local Python web server on http://127.0.0.1:5000
- Connects to Oracle using python-oracledb Thin mode.
- Reads REINSPECTION_TASK, ALERT and USER_SCHEDULER_JOBS.
- Does not write to or modify your database.
- Does not run the scheduler job manually; it only displays scheduler status.
- Keep this local. Do not expose the development server to the internet.

REQUIREMENTS
- Windows 10/11
- Python 3.10 or newer
- Oracle database running and reachable at localhost:1521
- Your existing FoodSafe PDB service: d_27451_brice_foodsafe_db

SETUP IN POWERSHELL
1. Extract this ZIP to:
   D:\Brice\PL\brice_27451_foodSafe\phase7_dashboard

2. Open PowerShell in that folder. Example:
   cd D:\Brice\PL\brice_27451_foodSafe\phase7_dashboard

3. Create a virtual environment:
   py -m venv .venv

4. Activate it:
   .\.venv\Scripts\Activate.ps1

   If PowerShell blocks activation, run this once in that PowerShell window:
   Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
   Then activate again.

5. Install dependencies:
   py -m pip install --upgrade pip
   py -m pip install -r requirements.txt

6. Set Oracle connection variables for this PowerShell window:
   $env:ORACLE_USER = "BRICE_ADMIN"
   $env:ORACLE_PASSWORD = Read-Host "Enter BRICE_ADMIN password"
   $env:ORACLE_DSN = "localhost:1521/d_27451_brice_foodsafe_db"

7. Start the dashboard:
   py app.py

8. Open this address in Chrome:
   http://127.0.0.1:5000

9. Keep the PowerShell window open while using the dashboard.
   To stop the server, press Ctrl+C in PowerShell.

TROUBLESHOOTING
- ORA-12514 / ORA-12541: check Oracle listener and service name.
- ORA-01017: username/password incorrect.
- ORA-00942: the account cannot see one of the required tables/views. Use BRICE_ADMIN as configured.
- If `py` is not recognized, install Python and select "Add Python to PATH".

SECURITY
- Do not put your Oracle password in app.py or commit it to GitHub.
- The password is entered at runtime and held only in the current PowerShell session.
- The app binds to 127.0.0.1 only and is intended for local academic demonstration.
