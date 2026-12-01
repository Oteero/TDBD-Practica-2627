"""Comprueba coherencia entre hito2/DDLGrupo11.sql y Latex/Hito2/."""
import argparse
import json
import re
import sys
from pathlib import Path

parser = argparse.ArgumentParser()
parser.add_argument("--json", dest="json_path", help="Ruta para guardar el reporte JSON")
args = parser.parse_args()

ddl = Path("hito2/DDLGrupo11.sql").read_text(encoding="utf-8")
latex_dir = Path("Latex/Hito2")
index_dir = latex_dir / "Index"

base_tex = (index_dir / "BaseDatosPartida.tex").read_text(encoding="utf-8")
diseno_tex = (index_dir / "DisenoRelacional.tex").read_text(encoding="utf-8")
creacion_tex = (index_dir / "CreacionManipulacionBD.tex").read_text(encoding="utf-8")

checks = []
fallos = []


def check(nombre, ok, detalle=""):
    print(("[OK]   " if ok else "[FALLO] ") + nombre + ("" if ok else f" -> {detalle}"))
    checks.append({
        "category": "Coherencia SQL <-> LaTeX",
        "name": nombre,
        "ok": bool(ok),
        "detail": "" if ok else str(detalle),
    })
    if not ok:
        fallos.append(nombre)


def esc(ident):
    return ident.replace("_", r"\_")


tablas = re.findall(r"CREATE\s+TABLE\s+(\w+)", ddl, re.IGNORECASE)
check("20 CREATE TABLE en DDLGrupo11.sql", len(tablas) == 20, len(tablas))

faltan_base = [t for t in tablas if esc(t) not in base_tex]
check("Todas las tablas en BaseDatosPartida.tex", not faltan_base, faltan_base)

faltan_diseno = [t for t in tablas if esc(t) not in diseno_tex]
check("Todas las tablas en DisenoRelacional.tex", not faltan_diseno, faltan_diseno)

checks_uq = re.findall(r"CONSTRAINT\s+((?:ck|uq)_\w+)", ddl, re.IGNORECASE)
faltan_ck = [c for c in checks_uq if esc(c) not in creacion_tex and esc(c) not in diseno_tex]
check(f"Todas las restricciones CHECK/UNIQUE ({len(checks_uq)}) documentadas", not faltan_ck, faltan_ck)

triggers = re.findall(r"CREATE\s+OR\s+REPLACE\s+TRIGGER\s+(\w+)", ddl, re.IGNORECASE)
check("9 triggers en DDLGrupo11.sql", len(triggers) == 9, len(triggers))

faltan_trg = [t for t in triggers if esc(t) not in creacion_tex]
check("Todos los triggers documentados en CreacionManipulacionBD.tex", not faltan_trg, faltan_trg)

pendientes = []
for tex_file in sorted(latex_dir.rglob("*.tex")):
    txt = tex_file.read_text(encoding="utf-8")
    if r"\todo{" in txt or "TODO:" in txt:
        pendientes.append(str(tex_file))
check("Sin marcadores TODO pendientes en Latex/Hito2/", not pendientes, pendientes)

if args.json_path:
    out = Path(args.json_path)
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(json.dumps({
        "suite": "Coherencia SQL <-> LaTeX",
        "checks": checks,
        "tables": [],
    }, ensure_ascii=False, indent=2), encoding="utf-8")

print(f"\n{len(fallos)} fallo(s)")
sys.exit(1 if fallos else 0)
