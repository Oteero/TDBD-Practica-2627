"""Tests automaticos del Hito 2 (se ejecutan en GitHub Actions tras cargar los scripts)."""
import re
import sys
from pathlib import Path

import oracledb

conn = oracledb.connect(user="test", password="test", dsn="localhost:1521/FREEPDB1")
cur = conn.cursor()
fallos = []


def check(nombre, ok, detalle=""):
    print(("[OK]   " if ok else "[FALLO] ") + nombre + ("" if ok else f" -> {detalle}"))
    if not ok:
        fallos.append(nombre)


# ---------------------------------------------------------------- Estructura
cur.execute("SELECT object_type || ' ' || object_name FROM user_objects WHERE status = 'INVALID'")
invalidos = [r[0] for r in cur]
check("Sin objetos invalidos (triggers compilados)", not invalidos, invalidos)
cur.execute("SELECT COUNT(*) FROM user_tables")
n = cur.fetchone()[0]
check("20 tablas creadas", n == 20, n)
cur.execute("SELECT COUNT(*) FROM user_triggers")
n = cur.fetchone()[0]
check("9 triggers creados (RI1 x3, RI2, RI3 x2, RI4, RI6, RI2/4/6 en PRODUCTO_SANITARIO)", n == 9, n)

# ---------------------------------------------------- Resultados de consultas
texto = Path("hito2/ConsultasGrupo11.sql").read_text(encoding="utf-8")
texto = "\n".join(l for l in texto.splitlines() if not l.strip().startswith("--"))
consultas = [q.strip() for q in texto.split(";") if q.strip()]
check("5 consultas en ConsultasGrupo11.sql", len(consultas) == 5, len(consultas))

# (indices de columnas clave, conjunto esperado)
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
        obtenido = {tuple(r[c] for c in cols) for r in cur.fetchall()}
        check(f"Consulta {i}", obtenido == exp, f"obtenido={sorted(obtenido)} esperado={sorted(exp)}")
    except oracledb.Error as e:
        check(f"Consulta {i}", False, e)

# ------------------------------------------- Pruebas negativas (deben fallar)
negativas = [
    ("RI1 producto en dos subtipos", "ORA-20001",
     [], "INSERT INTO PRODUCTO_HOSPITALARIO VALUES ('P02','HOSP01')"),
    ("RI2 hospital fabrica clase III implantable", "ORA-20002",
     ["INSERT INTO PRODUCTO_SANITARIO VALUES ('PX2','X','X','X','III','S','S')"],
     "INSERT INTO PRODUCTO_HOSPITALARIO VALUES ('PX2','HOSP01')"),
    ("RI3 farmacia en COMERCIALIZAR", "ORA-20003", [],
     "INSERT INTO COMERCIALIZAR VALUES ('FARM01','P02','X','X','X',SYSDATE,SYSDATE,NULL,'ACTIVO')"),
    ("RI4 lote clase III sin UDI completo", "ORA-20004", [],
     "INSERT INTO LOTE_UNIDAD VALUES ('P03','SER-X',NULL)"),
    ("RI5 suministro sin receptor", "ORA-02290", [],
     "INSERT INTO SUMINISTRO VALUES ('SX1',SYSDATE,'P03','SER-999','DIST02',NULL,NULL)"),
    ("RI5 suministro con dos receptores", "ORA-02290", [],
     "INSERT INTO SUMINISTRO VALUES ('SX2',SYSDATE,'P03','SER-999','DIST02','HOSP01','55555555E')"),
    ("RI6 a medida clase III sin certificado", "ORA-20006",
     ["INSERT INTO PRODUCTO_SANITARIO VALUES ('PX6','X','X','X','III','S','S')"],
     "INSERT INTO PRODUCTO_A_MEDIDA VALUES ('PX6','M6','X','FABM01',NULL)"),
    ("RI7 distribuidor sin tecnico", "ORA-02290", [],
     "UPDATE DISTRIBUIDOR_VENDEDOR SET dni_tecnico = NULL WHERE id_entidad = 'ABDCDE'"),
    ("Dominio clase_riesgo", "ORA-02290", [],
     "UPDATE PRODUCTO_SANITARIO SET clase_riesgo = 'IV' WHERE id_producto = 'P02'"),
    ("UDI_DI unico", "ORA-00001", [],
     "UPDATE PRODUCTO_SERIE SET UDI_DI = 'UDI-P02' WHERE id_producto = 'P03'"),
    # Restricciones comprobadas desde la otra tabla implicada
    ("RI2 producto hospitalario pasa a clase III", "ORA-20002", [],
     "UPDATE PRODUCTO_SANITARIO SET clase_riesgo = 'III' WHERE id_producto = 'P01'"),
    ("RI4 producto con lotes sin UDI pasa a III implantable", "ORA-20004", [],
     "UPDATE PRODUCTO_SANITARIO SET clase_riesgo = 'III', es_implantable = 'S' WHERE id_producto = 'P02'"),
    ("RI6 producto a medida sin certificado pasa a III implantable", "ORA-20006",
     ["INSERT INTO PRODUCTO_SANITARIO VALUES ('PX7','X','X','X','I','N','N')",
      "INSERT INTO PRODUCTO_A_MEDIDA VALUES ('PX7','M7','X','FABM01',NULL)"],
     "UPDATE PRODUCTO_SANITARIO SET clase_riesgo = 'III', es_implantable = 'S' WHERE id_producto = 'PX7'"),
    ("RI3 distribuidor con inscripciones pasa a punto de venta", "ORA-20003", [],
     "UPDATE DISTRIBUIDOR_VENDEDOR SET es_punto_venta_exclusivo = 'S' WHERE id_entidad = 'ABDCDE'"),    # Coherencia estado / fecha de cese en COMERCIALIZAR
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
        check(nombre, False, "la sentencia invalida fue ACEPTADA")
    except oracledb.Error as e:
        check(nombre, codigo in str(e), str(e).splitlines()[0])
    finally:
        conn.rollback()

# ------------------------------- Pruebas positivas (deben aceptarse)
positivas = [
    ("Cambio de clase valido (P02 a IIb, no hospitalario)",
     "UPDATE PRODUCTO_SANITARIO SET clase_riesgo = 'IIb' WHERE id_producto = 'P02'"),
    ("Producto a medida con certificado sigue siendo III implantable",
     "UPDATE PRODUCTO_SANITARIO SET modelo = 'ICP-M2', clase_riesgo = 'III' WHERE id_producto = 'P04'"),
    ("Farmacia sin inscripciones sigue como punto de venta",
     "UPDATE DISTRIBUIDOR_VENDEDOR SET es_punto_venta_exclusivo = 'S' WHERE id_entidad = 'FARM01'"),    ("Cese de una comercializacion con su fecha",
     "UPDATE COMERCIALIZAR SET estado = 'CESADO', fecha_cese_com = DATE '2026-12-01' "
     "WHERE id_agente = 'ABDCDE' AND id_producto = 'P02'"),
]
for nombre, sql in positivas:
    try:
        cur.execute(sql)
        check(nombre, cur.rowcount == 1, f"filas={cur.rowcount}")
    except oracledb.Error as e:
        check(nombre, False, str(e).splitlines()[0])
    finally:
        conn.rollback()

print(f"\n{len(fallos)} fallo(s)")
sys.exit(1 if fallos else 0)
