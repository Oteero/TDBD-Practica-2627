<div align="center">

# 🏥 Registro de Productos Sanitarios — TDBD (2026/27)

**Tecnología y Diseño de Bases de Datos · Grado en Ingeniería Informática · Universidad de Valladolid (UVa)**  
**Grupo 11** · Normativa de referencia: *Real Decreto 192/2023, de 21 de marzo* (`BOE-A-2023-7416`)

[![Test SQL Hito 2 (Oracle)](https://github.com/Oteero/TDBD-Practica-2627/actions/workflows/test-sql.yml/badge.svg)](https://github.com/Oteero/TDBD-Practica-2627/actions/workflows/test-sql.yml)
![Oracle SQL](https://img.shields.io/badge/Oracle_SQL-23_Free-F80000?style=flat&logo=oracle&logoColor=white)
![PL/SQL](https://img.shields.io/badge/PL%2FSQL-9_Triggers-CC0000?style=flat)
![Normalización](https://img.shields.io/badge/Normalizaci%C3%B3n-20%2F20_FNBC-2E7D32?style=flat)
![Tests CI](https://img.shields.io/badge/Tests_CI-Oracle_Free_23_%2B_Instancia_Alt-0E7490?style=flat)
![LaTeX](https://img.shields.io/badge/LaTeX-Memorias_PDF-008080?style=flat&logo=latex&logoColor=white)
![Curso](https://img.shields.io/badge/Curso-2026%2F27-8C1D40?style=flat)
![Grupo](https://img.shields.io/badge/Grupo-11_UVa-1F2937?style=flat)

</div>

---

> [!NOTE]
> Repositorio oficial de la práctica anual de **TDBD (Curso 2026/27)**. Abarca todo el ciclo de vida de la base de datos: desde el **modelado conceptual E/R y diseño lógico** ([Hito 1](#-hito-1--modelado-conceptual-y-diseño-lógico)) hasta su **análisis de dependencias funcionales en FNBC, implementación física en Oracle SQL y validación automática en CI** ([Hito 2](#-hito-2--base-de-datos-relacional-en-oracle-sql)).

---

## 🔄 Flujo del Proyecto

```mermaid
flowchart LR
    A["📜 RD 192/2023<br/>Arts. 9, 18, 19, 21, 24"] --> B["🧩 Hito 1: Esquema E/R<br/>19 Entidades · 15 Relaciones<br/>20 Tablas · RI1–RI7 · T1–T6"]
    B --> C["📐 Hito 2: Diseño Relacional<br/>DFs + Claves Candidatas<br/>20/20 Relaciones en FNBC"]
    C --> D["🗄️ Oracle DDL & DML<br/>20 Tablas · 11 CHECK · 9 Triggers<br/>T2, T3, T4 + 5 Consultas"]
    D --> E["✅ GitHub Actions CI<br/>Oracle Free 23 + oracledb<br/>16 Tests Negativos + 4 Positivos"]
```

---

## 🧩 Hito 1 — Modelado Conceptual y Diseño Lógico

- **Rama de entrega:** [`hito-1`](../../tree/hito-1) · **Memoria:** [`hito1/Hito1Grupo11.pdf`](hito1/Hito1Grupo11.pdf) · **Fuente LaTeX:** [`Latex/Hito1/`](Latex/Hito1/) · **Resumen:** [`hito1/HITO1.md`](hito1/HITO1.md)
- **Síntesis:** Modelado E/R del registro nacional de productos sanitarios regulado en el RD 192/2023 (**9 suposiciones**, **8 requisitos de datos**, **6 transacciones**, **10 comprobaciones de calidad**), con **19 tipos de entidad** (incluidas 3 jerarquías) y **15 relaciones**, transformado a **20 esquemas relacionales** y **7 restricciones semánticas (`RI1–RI7`)**.

### 📑 Apartados de la Memoria del Hito 1

| Sección | Apartado y Fuente | Contenido resumido |
| :---: | :--- | :--- |
| **1** | **Introducción**<br/>[`Introduccion.tex`](Latex/Hito1/Index/Introduccion.tex) | Marco normativo (Reglamento UE 2017/745 y RD 192/2023), papel de la AEMPS y las CCAA, y síntesis de los 5 artículos cubiertos (**Arts. 9, 18, 19, 21 y 24/25**). |
| **2** | **Suposiciones**<br/>[`Suposiciones.tex`](Latex/Hito1/Index/Suposiciones.tex) | **9 suposiciones (`S1–S9`)** para resolver ambigüedades legales: identificadores únicos, partición de productos, lotes trazables, envíos fraccionables, almacenes CCAA y exención de farmacias. |
| **3** | **Modelado Conceptual**<br/>[`ModeladoConceptual.tex`](Latex/Hito1/Index/ModeladoConceptual.tex) | **3.1** Requisitos de datos (`RD1–RD8`) y transacciones (`T1–T6`) · **3.2** Propuesta E/R inicial · **3.3** 10 comprobaciones de calidad (reificación de `SUMINISTRO` y eliminación de redundancias/ciclos) · **3.4** Esquema E/R final (19 entidades, 15 relaciones) validado frente a `T1–T6`. |
| **4** | **Transformación al Nivel Lógico**<br/>[`TransformacionLogica.tex`](Latex/Hito1/Index/TransformacionLogica.tex) | **4.1** Reglas de transformación (opción *a* en las 3 jerarquías, absorción en 14 relaciones `1-N`, tabla puente `COMERCIALIZAR` y entidad débil `LOTE_UNIDAD`) · **4.2** **20 esquemas relacionales** · **4.3** Integridad de entidad, referencial y **`RI1–RI7`**. |

### 🧬 Jerarquías de Entidades del Modelo

```mermaid
flowchart TB
    subgraph E["🏢 Jerarquía ENTIDAD (parcial y solapada)"]
        ENT["ENTIDAD"] --> HOSP["HOSPITAL"]
        ENT --> AG["AGENTE_ECONOMICO"]
        AG --> RAM["RESPONSABLE_A_MEDIDA"]
        AG --> DV["DISTRIBUIDOR_VENDEDOR"]
    end
    subgraph P["👤 Jerarquía PERSONA (parcial)"]
        PER["PERSONA"] --> RH["RESPONSABLE_HOSPITAL"]
        PER --> TR["TECNICO_RESPONSABLE"]
        PER --> PR["PROFESIONAL_RECEPTOR"]
    end
    subgraph S["🩺 Jerarquía PRODUCTO_SANITARIO (Partición P: total y exclusiva)"]
        PS["PRODUCTO_SANITARIO"] --> PH["PRODUCTO_HOSPITALARIO"]
        PS --> PSE["PRODUCTO_SERIE"]
        PS --> PAM["PRODUCTO_A_MEDIDA"]
    end
```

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
- **Síntesis:** Análisis formal de dependencias funcionales y normalización (**20/20 relaciones en FNBC**), implementación completa en **Oracle SQL** (`20 tablas`, `11 CHECK`, `9 triggers PL/SQL` bidireccionales), instancia de prueba, transacciones `T2`, `T3` y `T4`, las **5 consultas** del enunciado y validación continua con **Oracle Database 23 Free**.

### 📑 Apartados de la Memoria del Hito 2

| Sección | Apartado y Fuente | Contenido resumido |
| :---: | :--- | :--- |
| **1** | **Introducción**<br/>[`Introduccion.tex`](Latex/Hito2/Index/Introduccion.tex) | Continuidad respecto al Hito 1, elección de **Oracle SQL** como SGBD, listado de los 4 scripts SQL y orden de ejecución. |
| **2** | **Base de Datos de Partida**<br/>[`BaseDatosPartida.tex`](Latex/Hito2/Index/BaseDatosPartida.tex) | **2.1** Diagrama E/R final y transacciones `T1–T6` · **2.2** Los **20 esquemas relacionales** heredados del Hito 1 · **2.3** Restricciones de entidad, referenciales y **`RI1–RI7`**. |
| **3** | **Diseño Relacional**<br/>[`DisenoRelacional.tex`](Latex/Hito2/Index/DisenoRelacional.tex) | **3.1** Metodología (cierre, equivalente minimal, 1FN–FNBC y atomicidad) · **3.2** DFs, semántica, DFs descartadas y claves candidatas de las 20 relaciones · **3.3** Confirmación **20/20 en FNBC** sin descomposición · **3.4** Mejoras no estructurales (`uq_ccaa_nombre`, `CHECK`s, `ck_com_estado_cese`, disparadores). |
| **4** | **Creación y Manipulación de la BD**<br/>[`CreacionManipulacionBD.tex`](Latex/Hito2/Index/CreacionManipulacionBD.tex) | **4.1** Decisiones DDL en `DDLGrupo11.sql` (tipos Oracle, políticas `ON DELETE`, `11 CHECK` y `9 triggers` sin mutating table) · **4.2** Instancia de prueba (`DMLInsercionGrupo11.sql`) · **4.3** Transacciones `T2`, `T3` y `T4` (`DMLGrupo11.sql`) · **4.4** Validación CI (**16 pruebas negativas + 4 positivas**). |
| **5** | **Consultas del Enunciado**<br/>[`Consultas.tex`](Latex/Hito2/Index/Consultas.tex) | Expresión auxiliar de álgebra relacional `VENTA_CCAA`, más interpretación, planteamiento relacional, SQL y resultado de las **5 consultas** (`ConsultasGrupo11.sql`). |

<details>
<summary>📋 Ver detalle de Restricciones Semánticas (RI1–RI7), las 5 Consultas y Validación CI</summary>

### Restricciones Semánticas (`RI1–RI7`)

| ID | Regla de negocio (RD 192/2023) | Mecanismo en Oracle |
| :--- | :--- | :--- |
| **RI1** | Partición total y exclusiva de `PRODUCTO_SANITARIO` en sus 3 subtipos | 3 *triggers* (`trg_ri1_prod_hosp`, `trg_ri1_prod_serie`, `trg_ri1_prod_medida`) + totalidad transaccional |
| **RI2** | `PRODUCTO_HOSPITALARIO` no puede ser clase `IIb`/`III` ni implantable | 2 *triggers* bidireccionales (`trg_ri2_prod_hosp`, `trg_ri246_prod_sanitario`) |
| **RI3** | Puntos de venta exclusivos (`'S'`) exentos de `COMERCIALIZAR` | 2 *triggers* bidireccionales (`trg_ri3_comerc_no_farmacia`, `trg_ri3_dist_punto_venta`) |
| **RI4** | `UDI_completo` obligatorio en `LOTE_UNIDAD` para clase `III` implantable | 2 *triggers* bidireccionales (`trg_ri4_lote_udi_completo`, `trg_ri246_prod_sanitario`) |
| **RI5** | Receptor exclusivo en `SUMINISTRO` (`ENTIDAD` XOR `PROFESIONAL_RECEPTOR`) | `CHECK` (`ck_ri5_receptor_exclusivo`) |
| **RI6** | `cod_certificado` obligatorio en `PRODUCTO_A_MEDIDA` clase `III` implantable | 2 *triggers* bidireccionales (`trg_ri6_medida_certificado`, `trg_ri246_prod_sanitario`) |
| **RI7** | Técnico responsable obligatorio si `es_punto_venta_exclusivo = 'N'` | `CHECK` (`ck_ri7_tecnico_oblig`) |

### Consultas SQL (`ConsultasGrupo11.sql`)

| # | Objetivo de la consulta | Técnica relacional y SQL principal |
| :---: | :--- | :--- |
| **1** | Hospitales fabricantes para uso interno y su persona de contacto | `JOIN` (`HOSPITAL`, `ENTIDAD`, `PERSONA`) + semirreunión `EXISTS` |
| **2** | Productos sanitarios comercializados por el distribuidor `'ABDCDE'` | `JOIN` (`DISTRIBUIDOR_VENDEDOR`, `COMERCIALIZAR`, `PRODUCTO_SERIE`, `PRODUCTO_SANITARIO`) |
| **3** | Productos sanitarios distribuidos en todo el territorio nacional | División relacional con doble `NOT EXISTS` sobre `COMUNIDAD_AUTONOMA` |
| **4** | Distribuidores sin ningún producto activo a la venta en CyL | Diferencia con `NOT EXISTS` sobre `VENTA_CCAA` filtrando CyL |
| **5** | Distribuidores que operan en CyL, productos y dónde se comercializan | Semirreunión `EXISTS` en CyL + `JOIN` con `COMERCIALIZAR` y `ESTABLECIMIENTO_ALMACEN` (`DISTINCT`) |

### Validación Automática en CI ([`.github/workflows/test-sql.yml`](.github/workflows/test-sql.yml))

1. **Coherencia SQL ↔ LaTeX ([`tests/test_docs_sync.py`](tests/test_docs_sync.py)):** Verifica que las 20 tablas, restricciones `CHECK`/`UNIQUE` y 9 *triggers* del DDL están documentados en `Latex/Hito2/` sin `\todo` pendientes.
2. **Ejecución en Oracle Database 23 Free ([`tests/run_scripts.sql`](tests/run_scripts.sql)):** Ejecuta los 4 scripts en orden con `WHENEVER SQLERROR EXIT FAILURE`.
3. **Suite principal ([`tests/test_hito2.py`](tests/test_hito2.py)):** Verifica 20 tablas, 9 *triggers*, 0 objetos `INVALID`, totalidad/partición de `RI1`, transacciones `T2–T4`, las 5 consultas, pruebas `ON DELETE CASCADE` / `NO ACTION` (`ORA-02292`), matriz completa de pruebas negativas (`RI1–RI7`, dominios, fechas, `UNIQUE`) y pruebas positivas.
4. **Instancia alternativa ([`tests/drop_schema.py`](tests/drop_schema.py), [`tests/alt_instance.sql`](tests/alt_instance.sql), [`tests/test_alt_instance.py`](tests/test_alt_instance.py)):** Ejecuta el bloque `DROP TABLE` del DDL, recrea el esquema desde cero y valida división colaborativa entre varios distribuidores, códigos CCAA alternativos (`'ES-CL'`), `CESADO` y `DISTINCT`.

</details>

### 🧪 Resultados de la Última Ejecución CI

<!-- TESTS:START -->
*Los resultados detallados se actualizarán automáticamente al completarse el workflow de GitHub Actions.*
<!-- TESTS:END -->

---

## 📦 Entregables del Repositorio

| Archivo | Descripción | Hito |
| :--- | :--- | :---: |
| [`hito1/Hito1Grupo11.pdf`](hito1/Hito1Grupo11.pdf) | Memoria final del modelado conceptual y transformación lógica | Hito 1 |
| [`hito1/Hito1Grupo11.lun`](hito1/Hito1Grupo11.lun) | Diagrama E/R en formato Luna | Hito 1 |
| [`hito2/Hito2Grupo11.pdf`](hito2/Hito2Grupo11.pdf) | Memoria final de normalización, DDL, DML y consultas | Hito 2 |
| [`hito2/DDLGrupo11.sql`](hito2/DDLGrupo11.sql) | Script de creación de las 20 tablas, `11 CHECK` y `9 triggers` PL/SQL | Hito 2 |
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
│   ├── alt_instance.sql          # Instancia alternativa de pruebas límite
│   ├── drop_schema.py            # Verificación del bloque DROP TABLE
│   ├── generate_report.py        # Reporte Markdown en Job Summary y README
│   ├── run_alt.sql               # Recreación DDL + carga alternativa
│   ├── run_scripts.sql           # Ejecución secuencial en sqlplus
│   ├── test_alt_instance.py      # Validación de consultas en instancia alt.
│   ├── test_docs_sync.py         # Coherencia DDL ↔ memoria LaTeX
│   └── test_hito2.py             # Suite principal (T2–T4, DELETE, RI1–RI7)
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
