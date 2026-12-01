WHENEVER SQLERROR EXIT FAILURE
WHENEVER OSERROR EXIT FAILURE
SET DEFINE OFF
SET SQLBLANKLINES ON
SET ECHO ON FEEDBACK ON LINESIZE 250 PAGESIZE 100

PROMPT ===== Recreando DDLGrupo11.sql =====
@/scripts/hito2/DDLGrupo11.sql
PROMPT ===== Cargando instancia alternativa =====
@/scripts/tests/alt_instance.sql
PROMPT ===== Ejecutando ConsultasGrupo11.sql sobre instancia alternativa =====
@/scripts/hito2/ConsultasGrupo11.sql

EXIT
