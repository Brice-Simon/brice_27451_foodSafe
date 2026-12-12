-- Student: Bizaba Loic
-- Student ID: [INSERT STUDENT ID]
-- Group: [INSERT GROUP]
-- Project: FoodSafe Inspect
-- Phase V: Package body
--
-- The package creates reinspection tasks in batches for Grade C inspections
-- that do not already have a reinspection task.
-- Transaction control remains with the calling session.

CREATE OR REPLACE PACKAGE BODY PKG_FOODSAFE_OPERATIONS AS

    -- Private validation procedure: not exposed in the package specification.
    PROCEDURE PR_VALIDATE_BATCH_INPUT (
        P_DUE_DATE IN DATE,
        P_MAX_ROWS IN PLS_INTEGER
    ) IS
    BEGIN
        IF P_DUE_DATE IS NULL THEN
            RAISE_APPLICATION_ERROR(
                -20501,
                'A due date is required.'
            );
        END IF;

        IF P_DUE_DATE < SYSDATE THEN
            RAISE_APPLICATION_ERROR(
                -20502,
                'The due date cannot be in the past.'
            );
        END IF;

        IF P_MAX_ROWS IS NULL OR P_MAX_ROWS < 1 OR P_MAX_ROWS > 500 THEN
            RAISE_APPLICATION_ERROR(
                -20503,
                'Batch size must be between 1 and 500.'
            );
        END IF;
    END PR_VALIDATE_BATCH_INPUT;


    PROCEDURE PR_CREATE_REINSPECTION_BATCH (
        P_DUE_DATE       IN DATE,
        P_MAX_ROWS       IN PLS_INTEGER DEFAULT 100,
        P_CREATED_COUNT  OUT PLS_INTEGER
    ) IS
        CURSOR C_ELIGIBLE_INSPECTIONS IS
            SELECT I.SERIAL_NUMBER
            FROM INSPECTION I
            WHERE I.GRADE = 'C'
              AND NOT EXISTS (
                  SELECT 1
                  FROM REINSPECTION_TASK T
                  WHERE T.FAILED_SERIAL_NUMBER = I.SERIAL_NUMBER
              )
            ORDER BY I.ACTIVITY_DATE, I.SERIAL_NUMBER;

        TYPE T_SERIAL_LIST IS TABLE OF INSPECTION.SERIAL_NUMBER%TYPE
            INDEX BY PLS_INTEGER;

        V_SERIALS       T_SERIAL_LIST;
        V_BATCH_COUNT   PLS_INTEGER := 0;

    BEGIN
        P_CREATED_COUNT := 0;

        PR_VALIDATE_BATCH_INPUT(
            P_DUE_DATE,
            P_MAX_ROWS
        );

        -- Protect the caller's transaction if any batch fails.
        SAVEPOINT SP_FOODSAFE_BATCH_START;

        OPEN C_ELIGIBLE_INSPECTIONS;

        LOOP
            FETCH C_ELIGIBLE_INSPECTIONS
            BULK COLLECT INTO V_SERIALS
            LIMIT P_MAX_ROWS;

            EXIT WHEN V_SERIALS.COUNT = 0;

            FORALL I IN INDICES OF V_SERIALS
                INSERT INTO REINSPECTION_TASK (
                    FAILED_SERIAL_NUMBER,
                    DUE_DATE,
                    STATUS
                )
                VALUES (
                    V_SERIALS(I),
                    P_DUE_DATE,
                    'PENDING'
                );

            V_BATCH_COUNT := SQL%ROWCOUNT;
            P_CREATED_COUNT := P_CREATED_COUNT + V_BATCH_COUNT;
        END LOOP;

        CLOSE C_ELIGIBLE_INSPECTIONS;

        -- No COMMIT here. The caller controls COMMIT or ROLLBACK.

    EXCEPTION
        WHEN OTHERS THEN
            IF C_ELIGIBLE_INSPECTIONS%ISOPEN THEN
                CLOSE C_ELIGIBLE_INSPECTIONS;
            END IF;

            ROLLBACK TO SP_FOODSAFE_BATCH_START;
            P_CREATED_COUNT := 0;

            RAISE_APPLICATION_ERROR(
                -20599,
                'Batch reinspection creation failed: ' || SQLERRM
            );
    END PR_CREATE_REINSPECTION_BATCH;

END PKG_FOODSAFE_OPERATIONS;
/

