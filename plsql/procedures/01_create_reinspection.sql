
/*
============================================================
Student Name : Nsabimana Simon Brice
Student ID   : 27451
Group        : Thursday Group D
Project      : FoodSafe Inspect
Course       : INSY 8311 - Database Development with PL/SQL
Phase        : V - PL/SQL Development
Script       : 01_create_reinspection.sql
Description  : Creates a reinspection task for an eligible
               failed food safety inspection.
============================================================
*/

CREATE OR REPLACE PROCEDURE PR_CREATE_REINSPECTION (
    P_FAILED_SERIAL  IN INSPECTION.SERIAL_NUMBER%TYPE,
    P_DUE_DATE       IN REINSPECTION_TASK.DUE_DATE%TYPE,
    P_TASK_ID        OUT REINSPECTION_TASK.TASK_ID%TYPE,
    P_ELIGIBLE_GRADE IN INSPECTION.GRADE%TYPE DEFAULT 'C'
)
IS
    V_GRADE INSPECTION.GRADE%TYPE;
    V_CREATED_DATE REINSPECTION_TASK.CREATED_DATE%TYPE := SYSDATE;

    E_INVALID_GRADE EXCEPTION;
    E_INVALID_DUE_DATE EXCEPTION;
BEGIN
    P_TASK_ID := NULL;

    -- Validate inspection serial number
    IF P_FAILED_SERIAL IS NULL THEN
        RAISE_APPLICATION_ERROR(
            -20001,
            'Inspection serial number is required.'
        );
    END IF;

    -- Validate due date
    IF P_DUE_DATE IS NULL
       OR TRUNC(P_DUE_DATE) < TRUNC(V_CREATED_DATE) THEN
        RAISE E_INVALID_DUE_DATE;
    END IF;

    -- Retrieve the inspection grade
    SELECT GRADE
    INTO V_GRADE
    FROM INSPECTION
    WHERE SERIAL_NUMBER = P_FAILED_SERIAL;

    -- Validate eligibility
    IF P_ELIGIBLE_GRADE NOT IN ('A', 'B', 'C') THEN
        RAISE_APPLICATION_ERROR(
            -20006,
            'Invalid eligibility grade. Use A, B, or C.'
        );
    END IF;

    IF V_GRADE IS NULL OR V_GRADE <> P_ELIGIBLE_GRADE THEN
        RAISE E_INVALID_GRADE;
    END IF;

    -- Create the reinspection task
    INSERT INTO REINSPECTION_TASK (
        FAILED_SERIAL_NUMBER,
        CREATED_DATE,
        DUE_DATE,
        STATUS
    )
    VALUES (
        P_FAILED_SERIAL,
        V_CREATED_DATE,
        P_DUE_DATE,
        'PENDING'
    )
    RETURNING TASK_ID INTO P_TASK_ID;

    DBMS_OUTPUT.PUT_LINE(
        'Reinspection task created successfully. Task ID: '
        || P_TASK_ID
    );

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(
            -20002,
            'The specified inspection does not exist.'
        );

    WHEN DUP_VAL_ON_INDEX THEN
        RAISE_APPLICATION_ERROR(
            -20003,
            'A reinspection task already exists for this inspection.'
        );

    WHEN E_INVALID_GRADE THEN
        RAISE_APPLICATION_ERROR(
            -20004,
            'Inspection does not meet the reinspection eligibility grade.'
        );

    WHEN E_INVALID_DUE_DATE THEN
        RAISE_APPLICATION_ERROR(
            -20005,
            'Due date cannot be earlier than the task creation date.'
        );

    WHEN OTHERS THEN
        RAISE;
END PR_CREATE_REINSPECTION;
/

-- Display compilation errors, if any
SHOW ERRORS PROCEDURE PR_CREATE_REINSPECTION;

-- Verify compilation status
SELECT
    OBJECT_NAME,
    OBJECT_TYPE,
    STATUS
FROM USER_OBJECTS
WHERE OBJECT_NAME = 'PR_CREATE_REINSPECTION';
