WHENEVER SQLERROR EXIT FAILURE
WHENEVER OSERROR EXIT FAILURE
SET DEFINE OFF
SET SQLBLANKLINES ON
SET ECHO ON FEEDBACK ON LINESIZE 250 PAGESIZE 100

PROMPT ===== DDLGrupo11.sql =====
@/scripts/hito2/DDLGrupo11.sql
PROMPT ===== DMLInsercionGrupo11.sql =====
@/scripts/hito2/DMLInsercionGrupo11.sql
PROMPT ===== DMLGrupo11.sql =====
@/scripts/hito2/DMLGrupo11.sql
PROMPT ===== ConsultasGrupo11.sql =====
@/scripts/hito2/ConsultasGrupo11.sql

EXIT
