-- Student: Bizaba Loic
-- Student ID: [INSERT STUDENT ID]
-- Group: [INSERT GROUP]
-- Project: FoodSafe Inspect
-- Phase V: Compile package

SET ECHO ON
SET SERVEROUTPUT ON

PROMPT ==========================================
PROMPT COMPILING FOODSAFE PACKAGE SPECIFICATION
PROMPT ==========================================

@D:\Brice\PL\brice_27451_foodSafe\plsql\packages\01_pkg_foodsafe_operations_spec.sql

PROMPT ==========================================
PROMPT COMPILING FOODSAFE PACKAGE BODY
PROMPT ==========================================

@D:\Brice\PL\brice_27451_foodSafe\plsql\packages\02_pkg_foodsafe_operations_body.sql

PROMPT ==========================================
PROMPT PACKAGE COMPILATION STATUS
PROMPT ==========================================

SELECT OBJECT_NAME, OBJECT_TYPE, STATUS
FROM USER_OBJECTS
WHERE OBJECT_NAME = 'PKG_FOODSAFE_OPERATIONS'
ORDER BY OBJECT_TYPE;

PROMPT ==========================================
PROMPT PACKAGE COMPILATION ERRORS
PROMPT ==========================================

SELECT NAME, TYPE, LINE, POSITION, TEXT
FROM USER_ERRORS
WHERE NAME = 'PKG_FOODSAFE_OPERATIONS'
ORDER BY TYPE, SEQUENCE;
