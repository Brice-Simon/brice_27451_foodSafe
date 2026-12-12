-- Student: Nsabimana Simon Brice
-- Student ID: 27451
-- Group: Thursday Group D
-- Project: FoodSafe Inspect

-- Demonstrate rejected PK, FK, NOT NULL, UNIQUE and CHECK operations.
-- DEFAULT is demonstrated as a value supplied when omitted (not as rejection).
-- Test data is rolled back at the end.

SET SERVEROUTPUT ON
WHENEVER SQLERROR EXIT SQL.SQLCODE

DECLARE
    l_serial INSPECTION.SERIAL_NUMBER%TYPE;
    l_owner INSPECTION.OWNER_ID%TYPE;
    l_employee INSPECTION.EMPLOYEE_ID%TYPE;
    l_service INSPECTION.SERVICE_CODE%TYPE;
    l_code VIOLATION_TYPE.VIOLATION_CODE%TYPE;
    l_task_id REINSPECTION_TASK.TASK_ID%TYPE;
    l_alert_status ALERT.ALERT_STATUS%TYPE;
BEGIN
    SAVEPOINT PHASE4_TEST_START;

    SELECT SERIAL_NUMBER, OWNER_ID, EMPLOYEE_ID, SERVICE_CODE
    INTO l_serial, l_owner, l_employee, l_service
    FROM INSPECTION I
    WHERE NOT EXISTS (
        SELECT 1 FROM REINSPECTION_TASK T
        WHERE T.FAILED_SERIAL_NUMBER = I.SERIAL_NUMBER
    )
      AND ROWNUM = 1;

    SELECT VIOLATION_CODE INTO l_code
    FROM VIOLATION_TYPE
    WHERE ROWNUM = 1;

    -- PRIMARY KEY: duplicate an existing inspection row.
    BEGIN
        INSERT INTO INSPECTION
        SELECT * FROM INSPECTION WHERE SERIAL_NUMBER = l_serial;
        DBMS_OUTPUT.PUT_LINE('PK TEST FAILED: duplicate was accepted.');
    EXCEPTION
        WHEN DUP_VAL_ON_INDEX THEN
            DBMS_OUTPUT.PUT_LINE('PK TEST PASSED: ' || SQLERRM);
    END;

    -- FOREIGN KEY: serial number does not exist.
    BEGIN
        INSERT INTO INSPECTION_VIOLATION
            (ROW_ID, SERIAL_NUMBER, VIOLATION_CODE, POINTS, VIOLATION_STATUS)
        VALUES ('TEST_FK_ROW', 'NO_SUCH_INSPECTION', l_code, 1, 'OUT OF COMPLIANCE');
        DBMS_OUTPUT.PUT_LINE('FK TEST FAILED: invalid parent was accepted.');
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE = -2291 THEN
                DBMS_OUTPUT.PUT_LINE('FK TEST PASSED: ' || SQLERRM);
            ELSE
                RAISE;
            END IF;
    END;

    -- NOT NULL: required FACILITY_ID omitted as NULL.
    BEGIN
        INSERT INTO INSPECTION
            (SERIAL_NUMBER, ACTIVITY_DATE, FACILITY_ID, OWNER_ID, EMPLOYEE_ID,
             SERVICE_CODE, SCORE)
        VALUES ('TEST_NOT_NULL', SYSDATE, NULL, l_owner, l_employee, l_service, 90);
        DBMS_OUTPUT.PUT_LINE('NOT NULL TEST FAILED: NULL was accepted.');
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE = -1400 THEN
                DBMS_OUTPUT.PUT_LINE('NOT NULL TEST PASSED: ' || SQLERRM);
            ELSE
                RAISE;
            END IF;
    END;

    -- UNIQUE: first task succeeds; second task repeats the same failed inspection.
    INSERT INTO REINSPECTION_TASK
        (FAILED_SERIAL_NUMBER, CREATED_DATE, DUE_DATE, STATUS)
    VALUES (l_serial, TRUNC(SYSDATE), TRUNC(SYSDATE)+7, 'PENDING');

    BEGIN
        INSERT INTO REINSPECTION_TASK
            (FAILED_SERIAL_NUMBER, CREATED_DATE, DUE_DATE, STATUS)
        VALUES (l_serial, TRUNC(SYSDATE), TRUNC(SYSDATE)+7, 'PENDING');
        DBMS_OUTPUT.PUT_LINE('UNIQUE TEST FAILED: duplicate task source was accepted.');
    EXCEPTION
        WHEN DUP_VAL_ON_INDEX THEN
            DBMS_OUTPUT.PUT_LINE('UNIQUE TEST PASSED: ' || SQLERRM);
    END;

    -- CHECK: negative violation points are prohibited.
    BEGIN
        INSERT INTO INSPECTION_VIOLATION
            (ROW_ID, SERIAL_NUMBER, VIOLATION_CODE, POINTS, VIOLATION_STATUS)
        VALUES ('TEST_CHECK_ROW', l_serial, l_code, -1, 'OUT OF COMPLIANCE');
        DBMS_OUTPUT.PUT_LINE('CHECK TEST FAILED: negative points were accepted.');
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE = -2290 THEN
                DBMS_OUTPUT.PUT_LINE('CHECK TEST PASSED: ' || SQLERRM);
            ELSE
                RAISE;
            END IF;
    END;

    -- DEFAULT: omit ALERT_STATUS and confirm Oracle supplies PENDING.
    SELECT TASK_ID INTO l_task_id
    FROM REINSPECTION_TASK
    WHERE FAILED_SERIAL_NUMBER = l_serial;

    INSERT INTO ALERT (TASK_ID, ALERT_TYPE, MESSAGE)
    VALUES (l_task_id, 'TASK_CREATED', 'Phase IV default test');

    SELECT ALERT_STATUS INTO l_alert_status
    FROM ALERT
    WHERE TASK_ID = l_task_id
      AND MESSAGE = 'Phase IV default test';

    IF l_alert_status = 'PENDING' THEN
        DBMS_OUTPUT.PUT_LINE('DEFAULT TEST PASSED: ALERT_STATUS defaulted to PENDING.');
    ELSE
        DBMS_OUTPUT.PUT_LINE('DEFAULT TEST FAILED: unexpected value ' || l_alert_status);
    END IF;

    ROLLBACK TO PHASE4_TEST_START;
    DBMS_OUTPUT.PUT_LINE('All test data rolled back.');
END;
/
