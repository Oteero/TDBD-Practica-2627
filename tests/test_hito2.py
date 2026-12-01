"""Tests automaticos del Hito 2 (se ejecutan en GitHub Actions tras cargar los scripts)."""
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


def capture_table(title):
    cols = [d[0] for d in cur.description] if cur.description else []
    rows = cur.fetchall()
    tables.append({
        "title": title,
        "columns": cols,
        "rows": [[fmt_val(v) for v in r] for r in rows],
    })
    return rows


def check(category, nombre, ok, detalle=""):
    print(("[OK]   " if ok else "[FALLO] ") + nombre + ("" if ok else f" -> {detalle}"))
    checks.append({
        "category": category,
        "name": nombre,
        "ok": bool(ok),
        "detail": "" if ok else str(detalle),
    })
    if not ok:
        fallos.append(nombre)


def load_sql_statements(path):
    texto = Path(path).read_text(encoding="utf-8")
    texto = "\n".join(l for l in texto.splitlines() if not l.strip().startswith("--"))
    return [q.strip() for q in texto.split(";") if q.strip()]


# ---------------------------------------------------------------- Estructura
CAT_EST = "Estructura y RI1"
cur.execute("SELECT object_type || ' ' || object_name FROM user_objects WHERE status = 'INVALID'")
invalidos = [r[0] for r in cur]
check(CAT_EST, "Sin objetos invalidos (triggers compilados)", not invalidos, invalidos)
cur.execute("SELECT COUNT(*) FROM user_tables")
n = cur.fetchone()[0]
check(CAT_EST, "20 tablas creadas", n == 20, n)
cur.execute("SELECT COUNT(*) FROM user_triggers")
n = cur.fetchone()[0]
check(CAT_EST, "9 triggers creados (RI1 x3, RI2, RI3 x2, RI4, RI6, RI2/4/6 en PRODUCTO_SANITARIO)", n == 9, n)

# ---------------------------------- Bloque 5: Totalidad y particion RI1
cur.execute("""
    SELECT ps.id_producto
      FROM PRODUCTO_SANITARIO ps
     WHERE (
         (SELECT COUNT(*) FROM PRODUCTO_HOSPITALARIO ph WHERE ph.id_producto = ps.id_producto) +
         (SELECT COUNT(*) FROM PRODUCTO_SERIE psr       WHERE psr.id_producto = ps.id_producto) +
         (SELECT COUNT(*) FROM PRODUCTO_A_MEDIDA pam    WHERE pam.id_producto = ps.id_producto)
     ) <> 1
""")
huerfanos = [r[0] for r in cur.fetchall()]
check(CAT_EST, "RI1 totalidad y particion exclusiva en instancia cargada", not huerfanos, huerfanos)

# ------------------------------- Bloque 2: Verificacion de transacciones T2-T4
CAT_TRX = "Transacciones T2-T4"
cur.execute("""
    SELECT estado, TO_CHAR(fecha_inicio_com, 'YYYY-MM-DD')
      FROM COMERCIALIZAR
     WHERE id_agente = 'DIST02' AND id_producto = 'P05'
""")
row_t2_ins = cur.fetchone()
check(CAT_TRX, "T2 INSERT ('DIST02','P05') activo desde 2026-06-01",
      row_t2_ins == ("ACTIVO", "2026-06-01"), row_t2_ins)

cur.execute("""
    SELECT TO_CHAR(fecha_ult_actualizacion, 'YYYY-MM-DD')
      FROM COMERCIALIZAR
     WHERE id_agente = 'ABDCDE' AND id_producto = 'P02'
""")
row_t2_upd = cur.fetchone()
check(CAT_TRX, "T2 UPDATE renovacion anual ('ABDCDE','P02') a 2026-11-30",
      row_t2_upd == ("2026-11-30",), row_t2_upd)

cur.execute("""
    SELECT id_producto, num_serie_lote, id_proveedor, id_entidad_receptora, dni_profesional_receptor
      FROM SUMINISTRO
     WHERE id_suministro = 'SUM-003'
""")
row_t3 = cur.fetchone()
check(CAT_TRX, "T3 INSERT lote LOT-002 y suministro SUM-003 a FARM01",
      row_t3 == ("P02", "LOT-002", "ABDCDE", "FARM01", None), row_t3)

dml_stmts = load_sql_statements("hito2/DMLGrupo11.sql")
t4_selects = [s for s in dml_stmts if s.upper().startswith("SELECT")]
check(CAT_TRX, "T4 SELECT presente en DMLGrupo11.sql", len(t4_selects) == 1, len(t4_selects))
if len(t4_selects) == 1:
    cur.execute(t4_selects[0])
    rows = capture_table("Transaccion T4 (Trazabilidad UDI-P03 / SER-999)")
    t4_rows = [(r[0], r[7]) for r in rows]
    check(CAT_TRX, "T4 cadena cronologica de trazabilidad",
          t4_rows == [("SUM-001", "ENTIDAD"), ("SUM-002", "PROFESIONAL")], t4_rows)

# ---------------------------------------------------- Resultados de consultas
CAT_CON = "Consultas (Instancia principal)"
consultas = load_sql_statements("hito2/ConsultasGrupo11.sql")
check(CAT_CON, "5 consultas en ConsultasGrupo11.sql", len(consultas) == 5, len(consultas))

esperado = [
    ((0,), {("HOSP01",)}),
    ((0,), {("P02",), ("P05",)}),
    ((0,), {("P02",), ("P05",)}),
    ((0,), {("DIST02",), ("FARM01",)}),
    ((0, 2, 4), {("ABDCDE", p, c) for p in ("P02", "P05") for c in ("CAT", "CYL", "MAD")}),
]
for i, (q, (cols, exp)) in enumerate(zip(consultas, esperado), 1):
    try:
        cur.execute(q)
        rows = capture_table(f"Consulta {i} (Instancia principal)")
        obtenido = {tuple(r[c] for c in cols) for r in rows}
        check(CAT_CON, f"Consulta {i}", obtenido == exp, f"obtenido={sorted(obtenido)} esperado={sorted(exp)}")
    except oracledb.Error as e:
        check(CAT_CON, f"Consulta {i}", False, e)

# ------------------------------------------- Pruebas negativas (deben fallar)
CAT_NEG = "Pruebas negativas (RI1-RI7, CHECK, UNIQUE)"
negativas = [
    ("RI1 producto serie en PRODUCTO_HOSPITALARIO", "ORA-20001",
     [], "INSERT INTO PRODUCTO_HOSPITALARIO VALUES ('P02','HOSP01')"),
    ("RI1 producto hospitalario en PRODUCTO_SERIE", "ORA-20001",
     [], "INSERT INTO PRODUCTO_SERIE VALUES ('P01','UDI-DUP-1')"),
    ("RI1 producto a medida en PRODUCTO_SERIE", "ORA-20001",
     [], "INSERT INTO PRODUCTO_SERIE VALUES ('P04','UDI-DUP-4')"),
    ("RI1 producto hospitalario en PRODUCTO_A_MEDIDA", "ORA-20001",
     [], "INSERT INTO PRODUCTO_A_MEDIDA VALUES ('P01','MX1','X','FABM01',NULL)"),
    ("RI1 producto serie en PRODUCTO_A_MEDIDA", "ORA-20001",
     [], "INSERT INTO PRODUCTO_A_MEDIDA VALUES ('P02','MX2','X','FABM01',NULL)"),
    ("RI2 hospital fabrica clase III implantable", "ORA-20002",
     ["INSERT INTO PRODUCTO_SANITARIO VALUES ('PX2','X','X','X','III','S','S')"],
     "INSERT INTO PRODUCTO_HOSPITALARIO VALUES ('PX2','HOSP01')"),
    ("RI2 hospital fabrica clase IIb no implantable", "ORA-20002",
     ["INSERT INTO PRODUCTO_SANITARIO VALUES ('PX2B','X','X','X','IIb','N','N')"],
     "INSERT INTO PRODUCTO_HOSPITALARIO VALUES ('PX2B','HOSP01')"),
    ("RI2 hospital fabrica clase I implantable", "ORA-20002",
     ["INSERT INTO PRODUCTO_SANITARIO VALUES ('PX2I','X','X','X','I','S','N')"],
     "INSERT INTO PRODUCTO_HOSPITALARIO VALUES ('PX2I','HOSP01')"),
    ("RI3 farmacia en COMERCIALIZAR", "ORA-20003", [],
     "INSERT INTO COMERCIALIZAR VALUES ('FARM01','P02','X','X','X',SYSDATE,SYSDATE,NULL,'ACTIVO')"),
    ("RI3 agente con inscripciones intenta INSERT como punto venta", "ORA-20003",
     ["INSERT INTO COMERCIALIZAR VALUES ('FABM01','P02','X','X','X',SYSDATE,SYSDATE,NULL,'ACTIVO')"],
     "INSERT INTO DISTRIBUIDOR_VENDEDOR VALUES ('FABM01', DATE '2026-01-01', 'S', NULL)"),
    ("RI4 lote clase III sin UDI completo", "ORA-20004", [],
     "INSERT INTO LOTE_UNIDAD VALUES ('P03','SER-X',NULL)"),
    ("RI4 UPDATE pone UDI_completo NULL en clase III implantable", "ORA-20004", [],
     "UPDATE LOTE_UNIDAD SET UDI_completo = NULL WHERE id_producto = 'P03' AND num_serie_lote = 'SER-999'"),
    ("RI5 suministro sin receptor", "ORA-02290", [],
     "INSERT INTO SUMINISTRO VALUES ('SX1',SYSDATE,'P03','SER-999','DIST02',NULL,NULL)"),
    ("RI5 suministro con dos receptores", "ORA-02290", [],
     "INSERT INTO SUMINISTRO VALUES ('SX2',SYSDATE,'P03','SER-999','DIST02','HOSP01','55555555E')"),
    ("RI6 a medida clase III sin certificado", "ORA-20006",
     ["INSERT INTO PRODUCTO_SANITARIO VALUES ('PX6','X','X','X','III','S','S')"],
     "INSERT INTO PRODUCTO_A_MEDIDA VALUES ('PX6','M6','X','FABM01',NULL)"),
    ("RI6 UPDATE quita certificado a medida clase III implantable", "ORA-20006", [],
     "UPDATE PRODUCTO_A_MEDIDA SET cod_certificado = NULL WHERE id_producto = 'P04'"),
    ("RI7 distribuidor sin tecnico", "ORA-02290", [],
     "UPDATE DISTRIBUIDOR_VENDEDOR SET dni_tecnico = NULL WHERE id_entidad = 'ABDCDE'"),
    ("Dominio clase_riesgo", "ORA-02290", [],
     "UPDATE PRODUCTO_SANITARIO SET clase_riesgo = 'IV' WHERE id_producto = 'P02'"),
    ("Dominio es_implantable", "ORA-02290", [],
     "UPDATE PRODUCTO_SANITARIO SET es_implantable = 'X' WHERE id_producto = 'P02'"),
    ("Dominio sujeto_prescripcion", "ORA-02290", [],
     "UPDATE PRODUCTO_SANITARIO SET sujeto_prescripcion = 'X' WHERE id_producto = 'P02'"),
    ("Dominio es_punto_venta_exclusivo", "ORA-02290", [],
     "UPDATE DISTRIBUIDOR_VENDEDOR SET es_punto_venta_exclusivo = 'X' WHERE id_entidad = 'ABDCDE'"),
    ("Dominio COMERCIALIZAR.estado", "ORA-02290", [],
     "UPDATE COMERCIALIZAR SET estado = 'PENDIENTE' WHERE id_agente = 'ABDCDE' AND id_producto = 'P02'"),
    ("UDI_DI unico", "ORA-00001", [],
     "UPDATE PRODUCTO_SERIE SET UDI_DI = 'UDI-P02' WHERE id_producto = 'P03'"),
    ("nombre_ccaa unico (uq_ccaa_nombre)", "ORA-00001", [],
     "INSERT INTO COMUNIDAD_AUTONOMA VALUES ('CYL2', 'Castilla y Leon')"),
    ("RI2 producto hospitalario pasa a clase III", "ORA-20002", [],
     "UPDATE PRODUCTO_SANITARIO SET clase_riesgo = 'III' WHERE id_producto = 'P01'"),
    ("RI2 producto hospitalario pasa a implantable", "ORA-20002", [],
     "UPDATE PRODUCTO_SANITARIO SET es_implantable = 'S' WHERE id_producto = 'P01'"),
    ("RI4 producto con lotes sin UDI pasa a III implantable", "ORA-20004", [],
     "UPDATE PRODUCTO_SANITARIO SET clase_riesgo = 'III', es_implantable = 'S' WHERE id_producto = 'P02'"),
    ("RI6 producto a medida sin certificado pasa a III implantable", "ORA-20006",
     ["INSERT INTO PRODUCTO_SANITARIO VALUES ('PX7','X','X','X','I','N','N')",
      "INSERT INTO PRODUCTO_A_MEDIDA VALUES ('PX7','M7','X','FABM01',NULL)"],
     "UPDATE PRODUCTO_SANITARIO SET clase_riesgo = 'III', es_implantable = 'S' WHERE id_producto = 'PX7'"),
    ("RI3 distribuidor con inscripciones pasa a punto de venta", "ORA-20003", [],
     "UPDATE DISTRIBUIDOR_VENDEDOR SET es_punto_venta_exclusivo = 'S' WHERE id_entidad = 'ABDCDE'"),
    ("ck_hosp_fechas cese anterior a inicio", "ORA-02290", [],
     "UPDATE HOSPITAL SET fecha_cese_fab = DATE '2023-01-01' WHERE id_entidad = 'HOSP01'"),
    ("ck_resp_med_fechas cese anterior a alta", "ORA-02290", [],
     "UPDATE RESPONSABLE_A_MEDIDA SET fecha_cese_reg21 = DATE '2022-01-01' WHERE id_entidad = 'FABM01'"),
    ("ck_com_fechas actualizacion anterior a inicio", "ORA-02290", [],
     "UPDATE COMERCIALIZAR SET fecha_ult_actualizacion = DATE '2020-01-01' WHERE id_agente = 'ABDCDE' AND id_producto = 'P02'"),
    ("ck_com_fechas cese anterior a inicio", "ORA-02290", [],
     "UPDATE COMERCIALIZAR SET estado = 'CESADO', fecha_cese_com = DATE '2020-01-01' WHERE id_agente = 'ABDCDE' AND id_producto = 'P02'"),
    ("Comercializacion CESADA sin fecha de cese", "ORA-02290", [],
     "UPDATE COMERCIALIZAR SET estado = 'CESADO' WHERE id_agente = 'ABDCDE' AND id_producto = 'P02'"),
    ("Comercializacion ACTIVA con fecha de cese", "ORA-02290", [],
     "UPDATE COMERCIALIZAR SET fecha_cese_com = DATE '2026-12-01' WHERE id_agente = 'ABDCDE' AND id_producto = 'P02'"),
]
for nombre, codigo, previas, sql in negativas:
    try:
        for p in previas:
            cur.execute(p)
        cur.execute(sql)
        check(CAT_NEG, nombre, False, "la sentencia invalida fue ACEPTADA")
    except oracledb.Error as e:
        check(CAT_NEG, nombre, codigo in str(e), str(e).splitlines()[0])
    finally:
        conn.rollback()

# ---------------------------------- Bloque 3a: Borrado restrictivo (NO ACTION)
CAT_DEL_R = "Borrado restrictivo (NO ACTION)"
restrictivas = [
    ("FK restrictiva DELETE PRODUCTO_SERIE con lotes", "ORA-02292",
     "DELETE FROM PRODUCTO_SERIE WHERE id_producto = 'P02'"),
    ("FK restrictiva DELETE LOTE_UNIDAD con suministros", "ORA-02292",
     "DELETE FROM LOTE_UNIDAD WHERE id_producto = 'P03' AND num_serie_lote = 'SER-999'"),
    ("FK restrictiva DELETE COMUNIDAD_AUTONOMA en uso", "ORA-02292",
     "DELETE FROM COMUNIDAD_AUTONOMA WHERE cod_ccaa = 'CYL'"),
    ("FK restrictiva DELETE CERTIFICADO_CONFORMIDAD en uso", "ORA-02292",
     "DELETE FROM CERTIFICADO_CONFORMIDAD WHERE cod_certificado = 'CERT-2026-001'"),
    ("FK restrictiva DELETE RESPONSABLE_HOSPITAL en uso", "ORA-02292",
     "DELETE FROM RESPONSABLE_HOSPITAL WHERE DNI_NIE = '11111111A'"),
    ("FK restrictiva DELETE PRODUCTO_SANITARIO con historial", "ORA-02292",
     "DELETE FROM PRODUCTO_SANITARIO WHERE id_producto = 'P03'"),
]
for nombre, codigo, sql in restrictivas:
    try:
        cur.execute(sql)
        check(CAT_DEL_R, nombre, False, "el DELETE invalido fue ACEPTADO")
    except oracledb.Error as e:
        check(CAT_DEL_R, nombre, codigo in str(e), str(e).splitlines()[0])
    finally:
        conn.rollback()

# -------------------------------------- Bloque 3b: Pruebas ON DELETE CASCADE
CAT_DEL_C = "Borrado en cascada (ON DELETE CASCADE)"
try:
    cur.execute("INSERT INTO PRODUCTO_SANITARIO VALUES ('P_TMP','Tmp','M','T','I','N','N')")
    cur.execute("INSERT INTO PRODUCTO_HOSPITALARIO VALUES ('P_TMP','HOSP01')")
    cur.execute("DELETE FROM PRODUCTO_SANITARIO WHERE id_producto = 'P_TMP'")
    cur.execute("SELECT COUNT(*) FROM PRODUCTO_HOSPITALARIO WHERE id_producto = 'P_TMP'")
    check(CAT_DEL_C, "ON DELETE CASCADE PRODUCTO_SANITARIO -> PRODUCTO_HOSPITALARIO", cur.fetchone()[0] == 0)
except oracledb.Error as e:
    check(CAT_DEL_C, "ON DELETE CASCADE PRODUCTO_SANITARIO -> PRODUCTO_HOSPITALARIO", False, str(e).splitlines()[0])
finally:
    conn.rollback()

try:
    cur.execute("INSERT INTO ENTIDAD VALUES ('D_TMP','Tmp Dist','Dir','Contacto','CYL')")
    cur.execute("INSERT INTO AGENTE_ECONOMICO VALUES ('D_TMP','DISTRIBUIDOR',NULL)")
    cur.execute("INSERT INTO DISTRIBUIDOR_VENDEDOR VALUES ('D_TMP', DATE '2026-01-01', 'N', '33333333C')")
    cur.execute("INSERT INTO ESTABLECIMIENTO_ALMACEN VALUES ('EST_TMP','Dir','ALMACEN','Serie', DATE '2026-01-02','D_TMP','CYL')")
    cur.execute("DELETE FROM ENTIDAD WHERE id_entidad = 'D_TMP'")
    cur.execute("""
        SELECT (SELECT COUNT(*) FROM AGENTE_ECONOMICO WHERE id_entidad = 'D_TMP') +
               (SELECT COUNT(*) FROM DISTRIBUIDOR_VENDEDOR WHERE id_entidad = 'D_TMP') +
               (SELECT COUNT(*) FROM ESTABLECIMIENTO_ALMACEN WHERE id_distribuidor = 'D_TMP')
          FROM DUAL
    """)
    check(CAT_DEL_C, "ON DELETE CASCADE ENTIDAD -> AGENTE -> DISTRIBUIDOR -> ESTABLECIMIENTO", cur.fetchone()[0] == 0)
except oracledb.Error as e:
    check(CAT_DEL_C, "ON DELETE CASCADE ENTIDAD -> AGENTE -> DISTRIBUIDOR -> ESTABLECIMIENTO", False, str(e).splitlines()[0])
finally:
    conn.rollback()

try:
    cur.execute("INSERT INTO PERSONA VALUES ('99999999Z','Tmp Persona','tmp@test.es')")
    cur.execute("INSERT INTO PROFESIONAL_RECEPTOR VALUES ('99999999Z','Enfermeria')")
    cur.execute("DELETE FROM PERSONA WHERE DNI_NIE = '99999999Z'")
    cur.execute("SELECT COUNT(*) FROM PROFESIONAL_RECEPTOR WHERE DNI_NIE = '99999999Z'")
    check(CAT_DEL_C, "ON DELETE CASCADE PERSONA -> PROFESIONAL_RECEPTOR", cur.fetchone()[0] == 0)
except oracledb.Error as e:
    check(CAT_DEL_C, "ON DELETE CASCADE PERSONA -> PROFESIONAL_RECEPTOR", False, str(e).splitlines()[0])
finally:
    conn.rollback()

# ------------------------------- Pruebas positivas (deben aceptarse)
CAT_POS = "Pruebas positivas"
positivas = [
    ("Cambio de clase valido (P02 a IIb, no hospitalario)",
     "UPDATE PRODUCTO_SANITARIO SET clase_riesgo = 'IIb' WHERE id_producto = 'P02'"),
    ("Producto a medida con certificado sigue siendo III implantable",
     "UPDATE PRODUCTO_SANITARIO SET modelo = 'ICP-M2', clase_riesgo = 'III' WHERE id_producto = 'P04'"),
    ("Farmacia sin inscripciones sigue como punto de venta",
     "UPDATE DISTRIBUIDOR_VENDEDOR SET es_punto_venta_exclusivo = 'S' WHERE id_entidad = 'FARM01'"),
    ("Cese de una comercializacion con su fecha",
     "UPDATE COMERCIALIZAR SET estado = 'CESADO', fecha_cese_com = DATE '2026-12-01' "
     "WHERE id_agente = 'ABDCDE' AND id_producto = 'P02'"),
    ("Comercializacion en estado BAJA sin fecha de cese",
     "UPDATE COMERCIALIZAR SET estado = 'BAJA', fecha_cese_com = NULL "
     "WHERE id_agente = 'ABDCDE' AND id_producto = 'P02'"),
    ("Comercializacion en estado BAJA con fecha de cese",
     "UPDATE COMERCIALIZAR SET estado = 'BAJA', fecha_cese_com = DATE '2026-12-01' "
     "WHERE id_agente = 'ABDCDE' AND id_producto = 'P02'"),
]
for nombre, sql in positivas:
    try:
        cur.execute(sql)
        check(CAT_POS, nombre, cur.rowcount == 1, f"filas={cur.rowcount}")
    except oracledb.Error as e:
        check(CAT_POS, nombre, False, str(e).splitlines()[0])
    finally:
        conn.rollback()

if args.json_path:
    out = Path(args.json_path)
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(json.dumps({
        "suite": "Suite principal (Oracle 23 Free)",
        "checks": checks,
        "tables": tables,
    }, ensure_ascii=False, indent=2), encoding="utf-8")

print(f"\n{len(fallos)} fallo(s)")
sys.exit(1 if fallos else 0)
