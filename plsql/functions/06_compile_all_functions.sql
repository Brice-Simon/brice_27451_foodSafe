/*
Student: Nsabimana Simon Brice
Project: FoodSafe Inspect
Phase V - PL/SQL Development
Script: 06_compile_all_functions.sql
*/

SET SERVEROUTPUT ON;

@D:\Brice\PL\brice_27451_foodSafe\plsql\functions\01_get_inspection_grade.sql
@D:\Brice\PL\brice_27451_foodSafe\plsql\functions\02_count_violations.sql
@D:\Brice\PL\brice_27451_foodSafe\plsql\functions\03_get_total_points.sql
@D:\Brice\PL\brice_27451_foodSafe\plsql\functions\04_get_facility_score.sql
@D:\Brice\PL\brice_27451_foodSafe\plsql\functions\05_is_reinspection_overdue.sql

PROMPT ===== FUNCTION STATUS =====

SELECT OBJECT_NAME, STATUS
FROM USER_OBJECTS
WHERE OBJECT_TYPE = 'FUNCTION'
AND OBJECT_NAME IN (
    'FN_GET_INSPECTION_GRADE',
    'FN_COUNT_VIOLATIONS',
    'FN_GET_TOTAL_POINTS',
    'FN_GET_FACILITY_SCORE',
    'FN_IS_REINSPECTION_OVERDUE'
)
ORDER BY OBJECT_NAME;

PROMPT ===== FUNCTION ERRORS =====

SELECT NAME, LINE, POSITION, TEXT
FROM USER_ERRORS
WHERE TYPE = 'FUNCTION'
AND NAME IN (
    'FN_GET_INSPECTION_GRADE',
    'FN_COUNT_VIOLATIONS',
    'FN_GET_TOTAL_POINTS',
    'FN_GET_FACILITY_SCORE',
    'FN_IS_REINSPECTION_OVERDUE'
)
ORDER BY NAME, SEQUENCE;
