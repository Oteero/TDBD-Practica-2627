"""Ejecuta el bloque DROP TABLE comentado de DDLGrupo11.sql y verifica limpieza total."""
import argparse
import json
import re
import sys
from pathlib import Path

import oracledb

parser = argparse.ArgumentParser()
parser.add_argument("--json", dest="json_path", help="Ruta para guardar el reporte JSON")
args = parser.parse_args()

checks = []
fallos = []


def record(nombre, ok, detalle=""):
    print(("[OK]   " if ok else "[FALLO] ") + nombre + ("" if ok else f" -> {detalle}"))
    checks.append({
        "category": "Limpieza DROP TABLE",
        "name": nombre,
        "ok": bool(ok),
        "detail": str(detalle),
    })
    if not ok:
        fallos.append(nombre)


def save_report():
    if args.json_path:
        out = Path(args.json_path)
        out.parent.mkdir(parents=True, exist_ok=True)
        out.write_text(json.dumps({
            "suite": "Limpieza DROP TABLE",
            "checks": checks,
            "tables": [],
        }, ensure_ascii=False, indent=2), encoding="utf-8")


ddl = Path("hito2/DDLGrupo11.sql").read_text(encoding="utf-8")
drops = re.findall(r"DROP\s+TABLE\s+\w+\s+CASCADE\s+CONSTRAINTS", ddl, re.IGNORECASE)
if len(drops) != 20:
    record("20 sentencias DROP TABLE en DDLGrupo11.sql", False, f"encontradas={len(drops)}")
    save_report()
    sys.exit(1)

conn = oracledb.connect(user="test", password="test", dsn="localhost:1521/FREEPDB1")
cur = conn.cursor()
try:
    for stmt in drops:
        cur.execute(stmt)
    cur.execute("SELECT COUNT(*) FROM user_tables")
    restantes = cur.fetchone()[0]
    ok = restantes == 0
    record(
        "Bloque DROP TABLE de DDLGrupo11.sql",
        ok,
        f"{len(drops)} tablas eliminadas, {restantes} restantes" if ok else f"restantes={restantes}",
    )
except oracledb.Error as e:
    record("Bloque DROP TABLE de DDLGrupo11.sql", False, str(e).splitlines()[0])

save_report()
sys.exit(1 if fallos else 0)
