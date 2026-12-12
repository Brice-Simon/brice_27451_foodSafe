-- Student: Nsabimana Simon Brice
-- Student ID: 27451
-- Group: Thursday Group D
-- Project: FoodSafe Inspect
-- Phase V: Analytics 03
-- Business question: How has a facility's inspection score changed
-- compared with its previous inspection?
-- Window function: LAG()

WITH INSPECTION_HISTORY AS (
    SELECT
        I.SERIAL_NUMBER,
        I.FACILITY_ID,
        F.FACILITY_NAME,
        I.ACTIVITY_DATE,
        I.SCORE,
        LAG(I.SCORE) OVER (
            PARTITION BY I.FACILITY_ID
            ORDER BY I.ACTIVITY_DATE, I.SERIAL_NUMBER
        ) AS PREVIOUS_SCORE
    FROM INSPECTION I
    JOIN FACILITY F
        ON F.FACILITY_ID = I.FACILITY_ID
    WHERE I.SCORE IS NOT NULL
)
SELECT
    SERIAL_NUMBER,
    FACILITY_ID,
    FACILITY_NAME,
    ACTIVITY_DATE,
    SCORE AS CURRENT_SCORE,
    PREVIOUS_SCORE,
    CASE
        WHEN PREVIOUS_SCORE IS NULL THEN NULL
        ELSE SCORE - PREVIOUS_SCORE
    END AS SCORE_CHANGE
FROM INSPECTION_HISTORY
ORDER BY FACILITY_NAME, ACTIVITY_DATE, SERIAL_NUMBER;
