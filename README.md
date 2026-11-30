<div align="center">

# 🏥 Registro de Productos Sanitarios — TDBD (2026/27)

**Tecnología y Diseño de Bases de Datos · Grado en Ingeniería Informática · Universidad de Valladolid (UVa)**  
**Grupo 11** · Normativa de referencia: *Real Decreto 192/2023, de 21 de marzo* (`BOE-A-2023-7416`)

[![Test SQL Hito 2 (Oracle)](https://github.com/Oteero/TDBD-Practica-2627/actions/workflows/test-sql.yml/badge.svg)](https://github.com/Oteero/TDBD-Practica-2627/actions/workflows/test-sql.yml)
![Oracle SQL](https://img.shields.io/badge/Oracle_SQL-23_Free-F80000?style=flat&logo=oracle&logoColor=white)
![PL/SQL](https://img.shields.io/badge/PL%2FSQL-9_Triggers-CC0000?style=flat)
![LaTeX](https://img.shields.io/badge/LaTeX-Memorias_PDF-008080?style=flat&logo=latex&logoColor=white)
![Curso](https://img.shields.io/badge/Curso-2026%2F27-8C1D40?style=flat)
![Grupo](https://img.shields.io/badge/Grupo-11_UVa-1F2937?style=flat)

</div>

---

> [!NOTE]
> Repositorio oficial de la práctica anual de **TDBD (Curso 2026/27)**. Abarca todo el ciclo de vida de la base de datos: desde el **modelado conceptual E/R y diseño lógico** ([Hito 1](#-hito-1--modelado-conceptual-y-diseño-lógico)) hasta su **normalización, implementación física en Oracle SQL y validación automática en CI** ([Hito 2](#-hito-2--base-de-datos-relacional-en-oracle-sql)).

---

## 🔄 Flujo del Proyecto

```mermaid
flowchart LR
    A["📜 RD 192/2023<br/>(Arts. 9, 18, 19, 21, 24)"] --> B["🧩 Hito 1: Esquema E/R<br/>3 Jerarquías + 20 Tablas"]
    B --> C["📐 Hito 2: Diseño Relacional<br/>DFs + Normalización"]
    C --> D["🗄️ Oracle DDL & DML<br/>20 Tablas · 11 CHECK · 9 Triggers"]
    D --> E["✅ GitHub Actions CI<br/>Oracle Free 23 + Pytest/oracledb"]
```

---

## 🧩 Hito 1 — Modelado Conceptual y Diseño Lógico

- **Rama de entrega:** [`hito-1`](../../tree/hito-1) · **Memoria:** [`hito1/Hito1Grupo11.pdf`](hito1/Hito1Grupo11.pdf) · **Resumen:** [`hito1/HITO1.md`](hito1/HITO1.md)
- **Alcance normativo (RD 192/2023):**
  1. **Art. 9:** Fabricación intrahospitalaria (*in-house*) para uso exclusivo y designación de responsable.
  2. **Art. 18:** Registro nacional de comercialización en la AEMPS (excluyendo productos a medida y puntos de venta exclusiva).
  3. **Art. 19:** Trazabilidad de lotes/unidades (`UDI-DI` y `UDI_completo` en implantes de clase III) y cadena de suministros.
  4. **Art. 21:** Responsables de puesta en el mercado de productos a medida y certificados de conformidad.
  5. **Art. 24:** Comunicaciones de distribuidores/vendedores, técnicos responsables y establecimientos/almacenes por CCAA.
- **Diseño conceptual y transformación lógica:**
  - **3 jerarquías principales:** `ENTIDAD` (`HOSPITAL`, `AGENTE_ECONOMICO` → `RESPONSABLE_A_MEDIDA`, `DISTRIBUIDOR_VENDEDOR`), `PERSONA` (`RESPONSABLE_HOSPITAL`, `TECNICO_RESPONSABLE`, `PROFESIONAL_RECEPTOR`) y `PRODUCTO_SANITARIO` (partición total y exclusiva en `PRODUCTO_HOSPITALARIO`, `PRODUCTO_SERIE`, `PRODUCTO_A_MEDIDA`).
  - **Resultado:** **20 esquemas relacionales**, **7 restricciones de integridad semántica (`RI1–RI7`)** y **6 transacciones de usuario (`T1–T6`)**.

<details>
<summary>🖼️ Ver diagramas E/R del Hito 1 (Propuesta Inicial vs. Propuesta Final)</summary>

| Propuesta Inicial | Propuesta Final Validada |
| :---: | :---: |
| ![Propuesta Inicial](Latex/Recursos/propuestaInicial.png) | ![Propuesta Final](Latex/Recursos/propuestaFinal.png) |

- Ficheros fuente Luna y esquemas exportados disponibles en [`hito1/`](hito1/).

</details>

---

## 🗄️ Hito 2 — Base de Datos Relacional en Oracle SQL

- **Rama actual:** [`main`](../../tree/main) · **Memoria entregable:** [`hito2/Hito2Grupo11.pdf`](hito2/Hito2Grupo11.pdf) · **Fuente LaTeX:** [`Latex/Hito2/`](Latex/Hito2/)
- **Contenido implementado:**
  - **Diseño relacional:** Análisis completo de dependencias funcionales (con su semántica), claves candidatas y nivel de normalización de las 20 relaciones en [`Latex/Hito2/Index/DisenoRelacional.tex`](Latex/Hito2/Index/DisenoRelacional.tex).
  - **Definición DDL ([`hito2/DDLGrupo11.sql`](hito2/DDLGrupo11.sql)):** 20 tablas en Oracle SQL, claves primarias/alternativas (`UNIQUE(UDI_DI)`), claves ajenas, **11 restricciones `CHECK`** (incluyendo dominio, fechas, coherencia `estado`/`fecha_cese_com` con `ck_com_estado_cese`, `RI5` y `RI7`) y **9 *triggers* PL/SQL** para validación bidireccional entre tablas padre e hijas (`RI1`, `RI2`, `RI3`, `RI4` y `RI6`).
  - **Población y transacciones ([`hito2/DMLInsercionGrupo11.sql`](hito2/DMLInsercionGrupo11.sql) y [`hito2/DMLGrupo11.sql`](hito2/DMLGrupo11.sql)):** Instancia de prueba coherente con `RI1–RI7` e implementación de las transacciones **T2** (inscripción y renovación anual), **T3** (registro de lote y suministro) y **T4** (consulta cronológica de cadena de trazabilidad).
  - **Consultas del enunciado ([`hito2/ConsultasGrupo11.sql`](hito2/ConsultasGrupo11.sql)):** Resolución en Oracle SQL de las 5 consultas propuestas.
  - **Integración Continua ([`.github/workflows/test-sql.yml`](.github/workflows/test-sql.yml)):** Cada `push` o *Pull Request* levanta un contenedor **Oracle Database 23 Free** (`gvenzl/oracle-free:23-slim-faststart`), ejecuta los 4 scripts y verifica resultados y pruebas negativas con [`tests/test_hito2.py`](tests/test_hito2.py).

<details>
<summary>📋 Ver resumen de Restricciones de Integridad (RI1–RI7) y las 5 Consultas</summary>

### Restricciones Semánticas (`RI1–RI7`)

| ID | Regla de negocio (RD 192/2023) | Mecanismo en Oracle |
| :--- | :--- | :--- |
| **RI1** | Partición total y exclusiva de `PRODUCTO_SANITARIO` en sus 3 subtipos | 3 *triggers* (`trg_ri1_prod_hosp`, `trg_ri1_prod_serie`, `trg_ri1_prod_medida`) |
| **RI2** | `PRODUCTO_HOSPITALARIO` no puede ser clase `IIb`/`III` ni implantable | 2 *triggers* (`trg_ri2_prod_hosp`, `trg_ri246_prod_sanitario`) |
| **RI3** | Puntos de venta exclusivos (`'S'`) exentos de `COMERCIALIZAR` | 2 *triggers* (`trg_ri3_comerc_no_farmacia`, `trg_ri3_dist_punto_venta`) |
| **RI4** | `UDI_completo` obligatorio en `LOTE_UNIDAD` para clase `III` implantable | 2 *triggers* (`trg_ri4_lote_udi_completo`, `trg_ri246_prod_sanitario`) |
| **RI5** | Receptor exclusivo en `SUMINISTRO` (`ENTIDAD` XOR `PROFESIONAL_RECEPTOR`) | `CHECK` (`ck_ri5_receptor_exclusivo`) |
| **RI6** | `cod_certificado` obligatorio en `PRODUCTO_A_MEDIDA` clase `III` implantable | 2 *triggers* (`trg_ri6_medida_certificado`, `trg_ri246_prod_sanitario`) |
| **RI7** | Técnico responsable obligatorio si `es_punto_venta_exclusivo = 'N'` | `CHECK` (`ck_ri7_tecnico_oblig`) |

### Consultas SQL (`ConsultasGrupo11.sql`)

| # | Objetivo de la consulta | Técnica SQL principal |
| :---: | :--- | :--- |
| **1** | Hospitales fabricantes para uso interno y su persona de contacto | `JOIN` (`HOSPITAL`, `ENTIDAD`, `PERSONA`) + `EXISTS` |
| **2** | Productos sanitarios comercializados por el distribuidor `'ABDCDE'` | `JOIN` (`DISTRIBUIDOR_VENDEDOR`, `COMERCIALIZAR`, `PRODUCTO_SERIE`, `PRODUCTO_SANITARIO`) |
| **3** | Productos sanitarios distribuidos en todo el territorio nacional | División relacional mediante doble `NOT EXISTS` sobre `COMUNIDAD_AUTONOMA` |
| **4** | Distribuidores sin ningún producto activo a la venta en CyL | `NOT EXISTS` filtrando instalaciones/comercialización en CyL |
| **5** | Distribuidores que operan en CyL, productos y dónde se comercializan | `EXISTS` en CyL + `JOIN` con `COMERCIALIZAR` y `ESTABLECIMIENTO_ALMACEN` |

</details>

---

## 📦 Entregables del Repositorio

| Archivo | Descripción | Hito |
| :--- | :--- | :---: |
| [`hito1/Hito1Grupo11.pdf`](hito1/Hito1Grupo11.pdf) | Memoria final del modelado conceptual y transformación lógica | Hito 1 |
| [`hito1/Hito1Grupo11.lun`](hito1/Hito1Grupo11.lun) | Diagrama E/R en formato Luna | Hito 1 |
| [`hito2/Hito2Grupo11.pdf`](hito2/Hito2Grupo11.pdf) | Memoria final de normalización, DDL, DML y consultas | Hito 2 |
| [`hito2/DDLGrupo11.sql`](hito2/DDLGrupo11.sql) | Script de creación de tablas, `CHECK`s y *triggers* PL/SQL | Hito 2 |
| [`hito2/DMLInsercionGrupo11.sql`](hito2/DMLInsercionGrupo11.sql) | Script de inserción de la instancia de prueba | Hito 2 |
| [`hito2/DMLGrupo11.sql`](hito2/DMLGrupo11.sql) | Transacciones seleccionadas del Hito 1 (`T2`, `T3`, `T4`) | Hito 2 |
| [`hito2/ConsultasGrupo11.sql`](hito2/ConsultasGrupo11.sql) | Las 5 consultas del enunciado en Oracle SQL | Hito 2 |

---

## 📁 Estructura de Carpetas

```text
Práctica/
├── .github/workflows/
│   └── test-sql.yml              # Pipeline CI con Oracle Database 23 Free
├── docs/
│   ├── BOE-A-2023-7416.pdf       # Real Decreto 192/2023
│   └── practica-2627-enunciado.pdf
├── hito1/                        # Entregables y diagramas del Hito 1
├── hito2/                        # Entregables finales del Hito 2 (PDF + 4 scripts .sql)
├── Latex/
│   ├── Hito1/                    # Fuente LaTeX modular del Hito 1
│   ├── Hito2/                    # Fuente LaTeX modular del Hito 2
│   └── Recursos/                 # Logo UVa y diagramas E/R en PNG
├── tests/
│   ├── run_scripts.sql           # Ejecución secuencial en sqlplus
│   └── test_hito2.py             # Validación automática de consultas y RI1–RI7
└── README.md
```

---

## 👥 Integrantes — Grupo 11

| Nombre y Apellidos | GitHub |
| :--- | :--- |
| **Hugo Adán de la Fuente** | [@Cyber231](https://github.com/Cyber231) |
| **Juan Merino Garrido** | [@juaanmgg](https://github.com/juaanmgg) |
| **Sergio Otero García** | [@Oteero](https://github.com/Oteero) |
| **Marina Ponce Pajares** | [@MarinaPonce18](https://github.com/MarinaPonce18) |
| **Jaime Val Crespo** | [@Chispo16](https://github.com/Chispo16) |
