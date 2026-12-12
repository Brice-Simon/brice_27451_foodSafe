
/*
============================================================
Student Name : Bizaba Loic
Student ID   : [INSERT STUDENT ID]
Group        : [INSERT GROUP]
Project      : FoodSafe Inspect
Phase        : V - PL/SQL Development
Script       : 02_test_procedures.sql
Description  : Integrated testing of four stored procedures.
============================================================
*/

SET SERVEROUTPUT ON;
SET LINESIZE 180;
SET VERIFY OFF;

VARIABLE V_TASK_ID NUMBER;
VARIABLE V_ALERT_ID NUMBER;

PROMPT ==========================================
PROMPT TEST 1: CREATE REINSPECTION TASK
PROMPT ==========================================

BEGIN
    PR_CREATE_REINSPECTION(
        P_FAILED_SERIAL => 'DACLR09EL',
        P_DUE_DATE => TRUNC(SYSDATE) + 30,
        P_TASK_ID => :V_TASK_ID
    );

    DBMS_OUTPUT.PUT_LINE('Generated Task ID: ' || :V_TASK_ID);
END;
/

PROMPT ==========================================
PROMPT TEST 2: ASSIGN REINSPECTION TASK
PROMPT ==========================================

BEGIN
    PR_ASSIGN_REINSPECTION(
        P_TASK_ID => :V_TASK_ID,
        P_EMPLOYEE_ID => 'EE0000006'
    );
END;
/

PROMPT ==========================================
PROMPT TEST 3: COMPLETE REINSPECTION TASK
PROMPT ==========================================

BEGIN
    PR_COMPLETE_REINSPECTION(
        P_TASK_ID => :V_TASK_ID,
        P_COMPLETED_SERIAL => 'DA5Y2L64H'
    );
END;
/

PROMPT ==========================================
PROMPT TEST 4: GENERATE ALERT
PROMPT ==========================================

BEGIN
    PR_GENERATE_ALERT(
        P_TASK_ID => :V_TASK_ID,
        P_ALERT_TYPE => 'TASK_CREATED',
        P_MESSAGE => 'Reinspection task created for DACLR09EL.',
        P_ALERT_ID => :V_ALERT_ID
    );

    DBMS_OUTPUT.PUT_LINE('Generated Alert ID: ' || :V_ALERT_ID);
END;
/

PROMPT ==========================================
PROMPT TEST 5: VERIFY TASK BEFORE ROLLBACK
PROMPT ==========================================

SELECT
    TASK_ID,
    FAILED_SERIAL_NUMBER,
    STATUS,
    ASSIGNED_EMPLOYEE_ID,
    COMPLETED_SERIAL_NUMBER,
    COMPLETED_DATE
FROM REINSPECTION_TASK
WHERE TASK_ID = :V_TASK_ID;

PROMPT ==========================================
PROMPT TEST 6: VERIFY ALERT BEFORE ROLLBACK
PROMPT ==========================================

SELECT
    ALERT_ID,
    TASK_ID,
    ALERT_TYPE,
    ALERT_STATUS,
    MESSAGE
FROM ALERT
WHERE ALERT_ID = :V_ALERT_ID;

PROMPT ==========================================
PROMPT TEST 7: ROLLBACK
PROMPT ==========================================

ROLLBACK;

PROMPT ==========================================
PROMPT TEST 8: VERIFY ROLLBACK
PROMPT ==========================================

SELECT COUNT(*) AS REMAINING_TEST_TASKS
FROM REINSPECTION_TASK
WHERE FAILED_SERIAL_NUMBER = 'DACLR09EL';

SELECT COUNT(*) AS REMAINING_TEST_ALERTS
FROM ALERT
WHERE MESSAGE = 'Reinspection task created for DACLR09EL.';

PROMPT ==========================================
PROMPT END OF PROCEDURE TESTING
PROMPT ==========================================
