"""Ejecuta el bloque DROP TABLE comentado de DDLGrupo11.sql y verifica limpieza total."""
import re
import sys
from pathlib import Path

import oracledb

ddl = Path("hito2/DDLGrupo11.sql").read_text(encoding="utf-8")
drops = re.findall(r"DROP\s+TABLE\s+\w+\s+CASCADE\s+CONSTRAINTS", ddl, re.IGNORECASE)
if len(drops) != 20:
    print(f"[FALLO] Se esperaban 20 DROP TABLE en DDLGrupo11.sql y se encontraron {len(drops)}")
    sys.exit(1)

conn = oracledb.connect(user="test", password="test", dsn="localhost:1521/FREEPDB1")
cur = conn.cursor()
for stmt in drops:
    cur.execute(stmt)

cur.execute("SELECT COUNT(*) FROM user_tables")
restantes = cur.fetchone()[0]
if restantes != 0:
    print(f"[FALLO] Quedaron {restantes} tablas tras ejecutar el bloque DROP TABLE")
    sys.exit(1)

print(f"[OK]   Bloque DROP TABLE de DDLGrupo11.sql ejecutado ({len(drops)} tablas eliminadas, 0 restantes)")
