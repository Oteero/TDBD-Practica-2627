"""Verifica las 5 consultas sobre la instancia alternativa (tests/alt_instance.sql)."""
import argparse
import json
import sys
from pathlib import Path

import oracledb

parser = argparse.ArgumentParser()
parser.add_argument("--json", dest="json_path", help="Ruta para guardar el reporte JSON")
args = parser.parse_args()

conn = oracledb.connect(user="test", password="test", dsn="localhost:1521/FREEPDB1")
cur = conn.cursor()
checks = []
tables = []
fallos = []


def fmt_val(v):
    if v is None:
        return "NULL"
    if hasattr(v, "strftime"):
        return v.strftime("%Y-%m-%d")
    return str(v)


def check(nombre, ok, detalle=""):
    print(("[OK]   " if ok else "[FALLO] ") + nombre + ("" if ok else f" -> {detalle}"))
    checks.append({
        "category": "Consultas (Instancia alternativa)",
        "name": nombre,
        "ok": bool(ok),
        "detail": "" if ok else str(detalle),
    })
    if not ok:
        fallos.append(nombre)


texto = Path("hito2/ConsultasGrupo11.sql").read_text(encoding="utf-8")
texto = "\n".join(l for l in texto.splitlines() if not l.strip().startswith("--"))
consultas = [q.strip() for q in texto.split(";") if q.strip()]
check("5 consultas presentes", len(consultas) == 5, len(consultas))

esperado = [
    ("Consulta 1 (sin duplicados por multiples productos)",
     (0,), 1, {("H_ALT1",)}),
    ("Consulta 2 (ABDCDE con activas y cesadas)",
     (0,), 3, {("PS_NAC",), ("PS_SOLO_AB",), ("PS_CES",)}),
    ("Consulta 3 (division colaborativa entre ABDCDE + D_SUR)",
     (0,), 1, {("PS_NAC",)}),
    ("Consulta 4 (CyL con codigo ES-CL, incluye D_CESADO y D_SIN_PROD)",
     (0,), 3, {("D_SUR",), ("D_CESADO",), ("D_SIN_PROD",)}),
    ("Consulta 5 (DISTINCT pese a 2 almacenes en ES-CL, excluye PS_CES)",
     (0, 2, 4), 4, {("ABDCDE", "PS_NAC", "ES-CL"),
                     ("ABDCDE", "PS_NAC", "ES-MD"),
                     ("ABDCDE", "PS_SOLO_AB", "ES-CL"),
                     ("ABDCDE", "PS_SOLO_AB", "ES-MD")}),
]

for idx, (q, (nombre, cols, num_filas, exp)) in enumerate(zip(consultas, esperado), 1):
    try:
        cur.execute(q)
        col_names = [d[0] for d in cur.description] if cur.description else []
        filas = cur.fetchall()
        tables.append({
            "title": f"Consulta {idx} (Instancia alternativa)",
            "columns": col_names,
            "rows": [[fmt_val(v) for v in r] for r in filas],
        })
        obtenido = {tuple(r[c] for c in cols) for r in filas}
        ok = len(filas) == num_filas and obtenido == exp
        check(nombre, ok, f"filas={len(filas)} obtenido={sorted(obtenido)} esperado={sorted(exp)}")
    except oracledb.Error as e:
        check(nombre, False, e)

if args.json_path:
    out = Path(args.json_path)
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(json.dumps({
        "suite": "Instancia alternativa (Oracle 23 Free)",
        "checks": checks,
        "tables": tables,
    }, ensure_ascii=False, indent=2), encoding="utf-8")

print(f"\n{len(fallos)} fallo(s)")
sys.exit(1 if fallos else 0)
