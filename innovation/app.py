import os
from datetime import date, datetime
from decimal import Decimal

from flask import Flask, jsonify, request, send_from_directory
import oracledb

app = Flask(__name__)

def get_connection():
    password = os.getenv("ORACLE_PASSWORD")
    if not password:
        raise RuntimeError("ORACLE_PASSWORD is not set.")
    return oracledb.connect(
        user=os.getenv("ORACLE_USER", "BRICE_ADMIN"),
        password=password,
        dsn=os.getenv("ORACLE_DSN", "localhost:1521/d_27451_brice_foodsafe_db")
    )

def val(v):
    if isinstance(v, (datetime, date)):
        return v.isoformat()
    if isinstance(v, Decimal):
        return float(v)
    return v

def dict_rows(cur):
    cols = [d[0].lower() for d in cur.description]
    return [{k: val(v) for k, v in zip(cols, row)} for row in cur.fetchall()]

def clean_text(value, field, max_len):
    value = (value or "").strip()
    if not value:
        raise ValueError(f"{field} is required.")
    if len(value) > max_len:
        raise ValueError(f"{field} must be {max_len} characters or fewer.")
    return value

@app.get("/")
def index():
    return send_from_directory(os.path.dirname(__file__), "foodsafe_phase7_dashboard.html")

@app.get("/api/health")
def health():
    try:
        with get_connection() as c:
            with c.cursor() as cur:
                cur.execute("SELECT SYS_CONTEXT('USERENV','CON_NAME'), USER FROM DUAL")
                pdb, user = cur.fetchone()
        return jsonify(connected=True, pdb=pdb, username=user)
    except Exception as e:
        return jsonify(connected=False, error=str(e)), 500

@app.get("/api/dashboard")
def dashboard():
    try:
        with get_connection() as c:
            with c.cursor() as cur:
                cur.execute("""SELECT TASK_ID, FAILED_SERIAL_NUMBER, CREATED_DATE, DUE_DATE,
                                      STATUS, ASSIGNED_EMPLOYEE_ID, COMPLETED_SERIAL_NUMBER,
                                      COMPLETED_DATE
                               FROM REINSPECTION_TASK ORDER BY DUE_DATE, TASK_ID""")
                tasks = dict_rows(cur)
                cur.execute("""SELECT A.ALERT_ID, A.TASK_ID, T.FAILED_SERIAL_NUMBER,
                                      T.STATUS AS TASK_STATUS, T.DUE_DATE, A.ALERT_DATE,
                                      A.ALERT_TYPE, A.MESSAGE, A.ALERT_STATUS
                               FROM ALERT A JOIN REINSPECTION_TASK T ON T.TASK_ID=A.TASK_ID
                               ORDER BY A.ALERT_DATE DESC, A.ALERT_ID DESC""")
                alerts = dict_rows(cur)
                cur.execute("""SELECT JOB_NAME, ENABLED, STATE, REPEAT_INTERVAL,
                                      LAST_START_DATE, NEXT_RUN_DATE
                               FROM USER_SCHEDULER_JOBS
                               WHERE JOB_NAME='JOB_PHASE7_REINSPECTION_ALERTS'""")
                jobs = dict_rows(cur)
                cur.execute("SELECT SYS_CONTEXT('USERENV','CON_NAME'), USER FROM DUAL")
                pdb, user = cur.fetchone()
        return jsonify(connected=True, pdb=pdb, username=user, tasks=tasks,
                       alerts=alerts, scheduler=jobs[0] if jobs else None)
    except Exception as e:
        return jsonify(connected=False, error=str(e)), 500

@app.get("/api/scheduler")
def scheduler():
    try:
        with get_connection() as c:
            with c.cursor() as cur:
                cur.execute("""SELECT JOB_NAME, ENABLED, STATE, REPEAT_INTERVAL,
                                      LAST_START_DATE, NEXT_RUN_DATE
                               FROM USER_SCHEDULER_JOBS
                               WHERE JOB_NAME='JOB_PHASE7_REINSPECTION_ALERTS'""")
                jobs = dict_rows(cur)
        return jsonify(found=bool(jobs), job=jobs[0] if jobs else None)
    except Exception as e:
        return jsonify(error=str(e)), 500

@app.post("/api/run-automation")
def run_automation():
    try:
        with get_connection() as c:
            with c.cursor() as cur:
                cur.callproc("PR_PHASE7_GENERATE_ALERTS")
            c.commit()
        return jsonify(success=True, message="PR_PHASE7_GENERATE_ALERTS completed.")
    except Exception as e:
        return jsonify(success=False, error=str(e)), 500

@app.post("/api/tasks")
def create_task():
    try:
        data = request.get_json(force=True) or {}
        serial = clean_text(data.get("serial_number"), "Failed inspection serial number", 20).upper()
        due_text = clean_text(data.get("due_date"), "Due date", 10)
        due_date = date.fromisoformat(due_text)
        employee = (data.get("employee_id") or "").strip().upper()
        if len(employee) > 20:
            raise ValueError("Employee ID must be 20 characters or fewer.")

        with get_connection() as c:
            with c.cursor() as cur:
                cur.execute("SELECT COUNT(*) FROM INSPECTION WHERE SERIAL_NUMBER=:s", {"s": serial})
                if cur.fetchone()[0] == 0:
                    raise ValueError("That serial number does not exist in INSPECTION.")
                cur.execute("SELECT COUNT(*) FROM REINSPECTION_TASK WHERE FAILED_SERIAL_NUMBER=:s", {"s": serial})
                if cur.fetchone()[0] > 0:
                    raise ValueError("A re-inspection task already exists for this failed inspection.")
                task_id_var = cur.var(oracledb.NUMBER)
                cur.execute("""INSERT INTO REINSPECTION_TASK
                               (FAILED_SERIAL_NUMBER, CREATED_DATE, DUE_DATE, STATUS, ASSIGNED_EMPLOYEE_ID)
                               VALUES (:s, TRUNC(SYSDATE), :d, :st, :emp)
                               RETURNING TASK_ID INTO :new_id""",
                            {"s": serial, "d": due_date,
                             "st": "ASSIGNED" if employee else "PENDING",
                             "emp": employee or None,
                             "new_id": task_id_var})
                task_id = int(task_id_var.getvalue()[0])
            c.commit()
        return jsonify(success=True, message="Re-inspection task created.", task_id=task_id), 201
    except ValueError as e:
        return jsonify(success=False, error=str(e)), 400
    except Exception as e:
        return jsonify(success=False, error=str(e)), 500

@app.post("/api/assign-task")
def assign_task():
    try:
        data = request.get_json(force=True) or {}
        task_id = int(data.get("task_id"))
        employee = clean_text(data.get("employee_id"), "Employee ID", 20).upper()
        with get_connection() as c:
            with c.cursor() as cur:
                cur.execute("""UPDATE REINSPECTION_TASK
                               SET ASSIGNED_EMPLOYEE_ID=:emp, STATUS='ASSIGNED'
                               WHERE TASK_ID=:tid AND STATUS IN ('PENDING','ASSIGNED')""",
                            {"emp": employee, "tid": task_id})
                if cur.rowcount == 0:
                    raise ValueError("Task not found or it is already completed/cancelled.")
            c.commit()
        return jsonify(success=True, message=f"Task {task_id} assigned to {employee}.")
    except ValueError as e:
        return jsonify(success=False, error=str(e)), 400
    except Exception as e:
        return jsonify(success=False, error=str(e)), 500

@app.post("/api/complete-task")
def complete_task():
    try:
        data = request.get_json(force=True) or {}
        task_id = int(data.get("task_id"))
        completed_serial = clean_text(data.get("completed_serial_number"),
                                      "Completed inspection serial number", 20).upper()
        with get_connection() as c:
            with c.cursor() as cur:
                cur.execute("SELECT COUNT(*) FROM INSPECTION WHERE SERIAL_NUMBER=:s",
                            {"s": completed_serial})
                if cur.fetchone()[0] == 0:
                    raise ValueError("The completed inspection serial number does not exist in INSPECTION.")
                cur.execute("""UPDATE REINSPECTION_TASK
                               SET STATUS='COMPLETED',
                                   COMPLETED_SERIAL_NUMBER=:serial,
                                   COMPLETED_DATE=SYSDATE
                               WHERE TASK_ID=:tid AND STATUS IN ('PENDING','ASSIGNED')""",
                            {"serial": completed_serial, "tid": task_id})
                if cur.rowcount == 0:
                    raise ValueError("Task not found or it is already completed/cancelled.")
            c.commit()
        return jsonify(success=True, message=f"Task {task_id} marked COMPLETED.")
    except ValueError as e:
        return jsonify(success=False, error=str(e)), 400
    except Exception as e:
        return jsonify(success=False, error=str(e)), 500

if __name__ == "__main__":
    app.run(host="127.0.0.1", port=5000, debug=False)
