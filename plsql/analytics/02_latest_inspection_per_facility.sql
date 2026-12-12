-- Student: Nsabimana Simon Brice
-- Student ID: 27451
-- Group: Thursday Group D
-- Project: FoodSafe Inspect
-- Phase V: Analytics 02
-- Business question: What is the most recent inspection at each facility?
-- Window function: ROW_NUMBER()

WITH RANKED_INSPECTIONS AS (
    SELECT
        I.SERIAL_NUMBER,
        I.FACILITY_ID,
        F.FACILITY_NAME,
        I.ACTIVITY_DATE,
        I.SCORE,
        I.GRADE,
        ROW_NUMBER() OVER (
            PARTITION BY I.FACILITY_ID
            ORDER BY I.ACTIVITY_DATE DESC, I.SERIAL_NUMBER DESC
        ) AS INSPECTION_ROW_NUMBER
    FROM INSPECTION I
    JOIN FACILITY F
        ON F.FACILITY_ID = I.FACILITY_ID
    WHERE I.ACTIVITY_DATE IS NOT NULL
)
SELECT
    SERIAL_NUMBER,
    FACILITY_ID,
    FACILITY_NAME,
    ACTIVITY_DATE,
    SCORE,
    GRADE
FROM RANKED_INSPECTIONS
WHERE INSPECTION_ROW_NUMBER = 1
ORDER BY FACILITY_NAME;
