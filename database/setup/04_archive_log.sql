-- Student: Nsabimana Simon Brice
-- Student ID: 27451
-- Group: Thursday Group D
-- Project: FoodSafe Inspect
-- Run as SYSDBA in CDB$ROOT.
--
-- ARCHIVELOG is a CDB-level setting because redo logs belong to the
-- entire Oracle database instance, rather than to an individual PDB.
-- Enabling it therefore affects every PDB hosted by this CDB.
-- The change requires SYSDBA access and restarting the CDB in MOUNT mode.
-- Only enable ARCHIVELOG on a privately managed local database.

SET LINESIZE 200
SET PAGESIZE 100
WHENEVER SQLERROR EXIT SQL.SQLCODE

ALTER SESSION SET CONTAINER = CDB$ROOT;

PROMPT ===== ARCHIVE LOG MODE =====
ARCHIVE LOG LIST;

PROMPT ===== ARCHIVE DESTINATION =====
SELECT NAME, VALUE
FROM V$PARAMETER
WHERE NAME = 'log_archive_dest_1';

SELECT DEST_ID, STATUS, DESTINATION, ERROR
FROM V$ARCHIVE_DEST
WHERE DEST_ID = 1;

PROMPT ===== RECENT ARCHIVED LOGS =====
SELECT SEQUENCE#, NAME, COMPLETION_TIME
FROM V$ARCHIVED_LOG
WHERE NAME IS NOT NULL
ORDER BY SEQUENCE# DESC
FETCH FIRST 5 ROWS ONLY;

-- Initial activation procedure for a database still in NOARCHIVELOG mode:
-- 1. Take a complete consistent RMAN backup first.
-- 2. SHUTDOWN IMMEDIATE;
-- 3. STARTUP MOUNT;
-- 4. ALTER DATABASE ARCHIVELOG;
-- 5. ALTER DATABASE OPEN;
-- 6. ALTER PLUGGABLE DATABASE ALL OPEN;
--
-- This installation has already completed these steps successfully.