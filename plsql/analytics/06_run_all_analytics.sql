-- Student: Bizaba Loic
-- Student ID: [INSERT STUDENT ID]
-- Group: [INSERT GROUP]
-- Project: FoodSafe Inspect
-- Phase V: Analytics runner

SET ECHO ON
SET PAGESIZE 100
SET LINESIZE 220
SET FEEDBACK ON

PROMPT ======================================================
PROMPT ANALYTICS 01: FACILITY RANKING BY AVERAGE SCORE
PROMPT ======================================================
@D:\Brice\PL\brice_27451_foodSafe\plsql\analytics\01_rank_facilities_by_average_score.sql

PROMPT ======================================================
PROMPT ANALYTICS 02: LATEST INSPECTION PER FACILITY
PROMPT ======================================================
@D:\Brice\PL\brice_27451_foodSafe\plsql\analytics\02_latest_inspection_per_facility.sql

PROMPT ======================================================
PROMPT ANALYTICS 03: COMPARISON WITH PREVIOUS INSPECTION
PROMPT ======================================================
@D:\Brice\PL\brice_27451_foodSafe\plsql\analytics\03_compare_previous_inspection_score.sql

PROMPT ======================================================
PROMPT ANALYTICS 04: CUMULATIVE INSPECTIONS OVER TIME
PROMPT ======================================================
@D:\Brice\PL\brice_27451_foodSafe\plsql\analytics\04_cumulative_inspections_over_time.sql

PROMPT ======================================================
PROMPT ANALYTICS 05: VIOLATION FREQUENCY RANKING
PROMPT ======================================================
@D:\Brice\PL\brice_27451_foodSafe\plsql\analytics\05_rank_violation_types_by_frequency.sql
