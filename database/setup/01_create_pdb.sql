-- Student: Nsabimana Simon Brice
-- Student ID: 27451
-- Group: Thursday Group D
-- Project: FoodSafe Inspect
-- Run as SYSDBA in CDB$ROOT.
-- Existing PDBs are detected and are not recreated.
-- If creating on a fresh installation, replace ADMIN_PASSWORD first.

SET SERVEROUTPUT ON
WHENEVER SQLERROR EXIT SQL.SQLCODE
DEFINE ADMIN_PASSWORD = 'REPLACE_WITH_LOCAL_PASSWORD'

ALTER SESSION SET CONTAINER = CDB$ROOT;

DECLARE
    l_count NUMBER;
    l_open_mode VARCHAR2(20);
BEGIN
    SELECT COUNT(*)
    INTO l_count
    FROM DBA_PDBS
    WHERE PDB_NAME = 'D_27451_BRICE_FOODSAFE_DB';

    IF l_count = 0 THEN
        EXECUTE IMMEDIATE q'~
            CREATE PLUGGABLE DATABASE D_27451_BRICE_FOODSAFE_DB
            ADMIN USER BRICE_ADMIN
            IDENTIFIED BY "&&ADMIN_PASSWORD"
            ROLES = (DBA)
            FILE_NAME_CONVERT = (
                'D:\USER\APP\ORADATA\ORCL\PDBSEED\',
                'D:\USER\APP\ORADATA\ORCL\D_27451_BRICE_FOODSAFE_DB\'
            )
        ~';
        DBMS_OUTPUT.PUT_LINE('FoodSafe PDB created.');
    ELSE
        DBMS_OUTPUT.PUT_LINE('FoodSafe PDB already exists; creation skipped.');
    END IF;

    SELECT OPEN_MODE
    INTO l_open_mode
    FROM V$PDBS
    WHERE NAME = 'D_27451_BRICE_FOODSAFE_DB';

    IF l_open_mode <> 'READ WRITE' THEN
        EXECUTE IMMEDIATE
            'ALTER PLUGGABLE DATABASE D_27451_BRICE_FOODSAFE_DB OPEN';
    END IF;

    EXECUTE IMMEDIATE
        'ALTER PLUGGABLE DATABASE D_27451_BRICE_FOODSAFE_DB SAVE STATE';

    DBMS_OUTPUT.PUT_LINE('FoodSafe PDB is open and its state is saved.');
END;
/

UNDEFINE ADMIN_PASSWORD