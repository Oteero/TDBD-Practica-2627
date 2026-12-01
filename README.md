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
✅ **79 / 79 pruebas superadas** (`2026-12-01 19:56 UTC` · Commit [`37db533`](https://github.com/Oteero/TDBD-Practica-2627/commit/37db53344e2a61bc4f50b6e1211b622ca3c42447))

| Suite | Pasadas | Fallidas | Estado |
| :--- | :---: | :---: | :---: |
| Coherencia SQL <-> LaTeX | 7 | 0 | ✅ |
| Suite principal (Oracle 23 Free) | 65 | 0 | ✅ |
| Limpieza DROP TABLE | 1 | 0 | ✅ |
| Instancia alternativa (Oracle 23 Free) | 6 | 0 | ✅ |

<details>
<summary>📊 Resultados reales de las consultas y T4 (Oracle Database 23 Free)</summary>

**Transaccion T4 (Trazabilidad UDI-P03 / SER-999)** (2 filas)

| ID_SUMINISTRO | FECHA_ENTREGA | UDI_DI | NUM_SERIE_LOTE | UDI_COMPLETO | PROVEEDOR | RECEPTOR | TIPO_RECEPTOR |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| SUM-001 | 2026-05-01 | UDI-P03 | SER-999 | UDI-COMPLETO-P03-999 | Suministros Sanitarios Centro S.A. | Hospital Clinico Universitario Valladolid | ENTIDAD |
| SUM-002 | 2026-05-15 | UDI-P03 | SER-999 | UDI-COMPLETO-P03-999 | Suministros Sanitarios Centro S.A. | Dr. Javier Vega Alonso | PROFESIONAL |

**Consulta 1 (Instancia principal)** (1 fila)

| ID_ENTIDAD | NOMBRE_HOSPITAL | DOMICILIO | CONTACTO_HOSPITAL | COD_CCAA_SEDE | DNI_RESPONSABLE | PERSONA_CONTACTO | CONTACTO_RESPONSABLE |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| HOSP01 | Hospital Clinico Universitario Valladolid | Av. Ramon y Cajal 3, Valladolid | contacto@hcuv.es | CYL | 11111111A | Dra. Elena Ruiz Sanz | elena.ruiz@hcuva.es / 983111001 |

**Consulta 2 (Instancia principal)** (2 filas)

| ID_PRODUCTO | NOMBRE_COMERCIAL | MODELO | TIPO_PRODUCTO | CLASE_RIESGO | UDI_DI | NOMBRE_COMERCIAL_ESP | ESTADO |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| P02 | Jeringa Esteril 5ml | JE-5 | Consumible | IIa | UDI-P02 | Jeringa Esteril ABDCDE | ACTIVO |
| P05 | Aposito Hidrocoloide 10x10 | AH-10 | Curas | I | UDI-P05 | Aposito Hidrocoloide ABDCDE | ACTIVO |

**Consulta 3 (Instancia principal)** (2 filas)

| ID_PRODUCTO | NOMBRE_COMERCIAL | MODELO | UDI_DI |
| :--- | :--- | :--- | :--- |
| P02 | Jeringa Esteril 5ml | JE-5 | UDI-P02 |
| P05 | Aposito Hidrocoloide 10x10 | AH-10 | UDI-P05 |

**Consulta 4 (Instancia principal)** (2 filas)

| ID_ENTIDAD | NOMBRE_DISTRIBUIDOR | DOMICILIO |
| :--- | :--- | :--- |
| DIST02 | Suministros Sanitarios Centro S.A. | Av. America 45, Madrid |
| FARM01 | Farmacia Plaza Mayor | Plaza Mayor 8, Valladolid |

**Consulta 5 (Instancia principal)** (6 filas)

| ID_DISTRIBUIDOR | NOMBRE_DISTRIBUIDOR | ID_PRODUCTO | PRODUCTO | COD_CCAA | DONDE_SE_COMERCIALIZA |
| :--- | :--- | :--- | :--- | :--- | :--- |
| ABDCDE | Distribuciones Medicas ABDCDE S.L. | P02 | Jeringa Esteril 5ml | CAT | Cataluna |
| ABDCDE | Distribuciones Medicas ABDCDE S.L. | P02 | Jeringa Esteril 5ml | CYL | Castilla y Leon |
| ABDCDE | Distribuciones Medicas ABDCDE S.L. | P02 | Jeringa Esteril 5ml | MAD | Comunidad de Madrid |
| ABDCDE | Distribuciones Medicas ABDCDE S.L. | P05 | Aposito Hidrocoloide 10x10 | CAT | Cataluna |
| ABDCDE | Distribuciones Medicas ABDCDE S.L. | P05 | Aposito Hidrocoloide 10x10 | CYL | Castilla y Leon |
| ABDCDE | Distribuciones Medicas ABDCDE S.L. | P05 | Aposito Hidrocoloide 10x10 | MAD | Comunidad de Madrid |

**Consulta 1 (Instancia alternativa)** (1 fila)

| ID_ENTIDAD | NOMBRE_HOSPITAL | DOMICILIO | CONTACTO_HOSPITAL | COD_CCAA_SEDE | DNI_RESPONSABLE | PERSONA_CONTACTO | CONTACTO_RESPONSABLE |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| H_ALT1 | Hospital Universitario Salamanca | Paseo San Vicente | h1@alt.es | ES-CL | 70000001A | Dra. Ana Torres | ana@halt1.es |

**Consulta 2 (Instancia alternativa)** (3 filas)

| ID_PRODUCTO | NOMBRE_COMERCIAL | MODELO | TIPO_PRODUCTO | CLASE_RIESGO | UDI_DI | NOMBRE_COMERCIAL_ESP | ESTADO |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| PS_NAC | Cateter Nacional | CN | Cardio | IIb | UDI-ALT-NAC | Cateter Nac AB | ACTIVO |
| PS_SOLO_AB | Venda Central | VC | Curas | I | UDI-ALT-AB | Venda AB | ACTIVO |
| PS_CES | Termometro Cesado | TC | Diagnostico | I | UDI-ALT-CES | Termometro AB | CESADO |

**Consulta 3 (Instancia alternativa)** (1 fila)

| ID_PRODUCTO | NOMBRE_COMERCIAL | MODELO | UDI_DI |
| :--- | :--- | :--- | :--- |
| PS_NAC | Cateter Nacional | CN | UDI-ALT-NAC |

**Consulta 4 (Instancia alternativa)** (3 filas)

| ID_ENTIDAD | NOMBRE_DISTRIBUIDOR | DOMICILIO |
| :--- | :--- | :--- |
| D_SUR | Distribuidor Sur y Noroeste | Av. Sur 10 |
| D_CESADO | Distribuidor Cesado CyL | C/ Leon 4 |
| D_SIN_PROD | Distribuidor Sin Productos | C/ Burgos 8 |

**Consulta 5 (Instancia alternativa)** (4 filas)

| ID_DISTRIBUIDOR | NOMBRE_DISTRIBUIDOR | ID_PRODUCTO | PRODUCTO | COD_CCAA | DONDE_SE_COMERCIALIZA |
| :--- | :--- | :--- | :--- | :--- | :--- |
| ABDCDE | Distribuidor ABDCDE Alternativo | PS_NAC | Cateter Nacional | ES-CL | Castilla y León |
| ABDCDE | Distribuidor ABDCDE Alternativo | PS_NAC | Cateter Nacional | ES-MD | Madrid |
| ABDCDE | Distribuidor ABDCDE Alternativo | PS_SOLO_AB | Venda Central | ES-CL | Castilla y León |
| ABDCDE | Distribuidor ABDCDE Alternativo | PS_SOLO_AB | Venda Central | ES-MD | Madrid |

</details>

<details>
<summary>📋 Listado completo de las 79 pruebas ejecutadas</summary>

#### Coherencia SQL <-> LaTeX (7/7)

| Estado | Prueba | Detalle |
| :---: | :--- | :--- |
| ✅ | 20 CREATE TABLE en DDLGrupo11.sql | — |
| ✅ | Todas las tablas en BaseDatosPartida.tex | — |
| ✅ | Todas las tablas en DisenoRelacional.tex | — |
| ✅ | Todas las restricciones CHECK/UNIQUE (13) documentadas | — |
| ✅ | 9 triggers en DDLGrupo11.sql | — |
| ✅ | Todos los triggers documentados en CreacionManipulacionBD.tex | — |
| ✅ | Sin marcadores TODO pendientes en Latex/Hito2/ | — |

#### Estructura y RI1 (4/4)

| Estado | Prueba | Detalle |
| :---: | :--- | :--- |
| ✅ | Sin objetos invalidos (triggers compilados) | — |
| ✅ | 20 tablas creadas | — |
| ✅ | 9 triggers creados (RI1 x3, RI2, RI3 x2, RI4, RI6, RI2/4/6 en PRODUCTO_SANITARIO) | — |
| ✅ | RI1 totalidad y particion exclusiva en instancia cargada | — |

#### Transacciones T2-T4 (5/5)

| Estado | Prueba | Detalle |
| :---: | :--- | :--- |
| ✅ | T2 INSERT ('DIST02','P05') activo desde 2026-06-01 | — |
| ✅ | T2 UPDATE renovacion anual ('ABDCDE','P02') a 2026-11-30 | — |
| ✅ | T3 INSERT lote LOT-002 y suministro SUM-003 a FARM01 | — |
| ✅ | T4 SELECT presente en DMLGrupo11.sql | — |
| ✅ | T4 cadena cronologica de trazabilidad | — |

#### Consultas (Instancia principal) (6/6)

| Estado | Prueba | Detalle |
| :---: | :--- | :--- |
| ✅ | 5 consultas en ConsultasGrupo11.sql | — |
| ✅ | Consulta 1 | — |
| ✅ | Consulta 2 | — |
| ✅ | Consulta 3 | — |
| ✅ | Consulta 4 | — |
| ✅ | Consulta 5 | — |

#### Pruebas negativas (RI1-RI7, CHECK, UNIQUE) (35/35)

| Estado | Prueba | Detalle |
| :---: | :--- | :--- |
| ✅ | RI1 producto serie en PRODUCTO_HOSPITALARIO | — |
| ✅ | RI1 producto hospitalario en PRODUCTO_SERIE | — |
| ✅ | RI1 producto a medida en PRODUCTO_SERIE | — |
| ✅ | RI1 producto hospitalario en PRODUCTO_A_MEDIDA | — |
| ✅ | RI1 producto serie en PRODUCTO_A_MEDIDA | — |
| ✅ | RI2 hospital fabrica clase III implantable | — |
| ✅ | RI2 hospital fabrica clase IIb no implantable | — |
| ✅ | RI2 hospital fabrica clase I implantable | — |
| ✅ | RI3 farmacia en COMERCIALIZAR | — |
| ✅ | RI3 agente con inscripciones intenta INSERT como punto venta | — |
| ✅ | RI4 lote clase III sin UDI completo | — |
| ✅ | RI4 UPDATE pone UDI_completo NULL en clase III implantable | — |
| ✅ | RI5 suministro sin receptor | — |
| ✅ | RI5 suministro con dos receptores | — |
| ✅ | RI6 a medida clase III sin certificado | — |
| ✅ | RI6 UPDATE quita certificado a medida clase III implantable | — |
| ✅ | RI7 distribuidor sin tecnico | — |
| ✅ | Dominio clase_riesgo | — |
| ✅ | Dominio es_implantable | — |
| ✅ | Dominio sujeto_prescripcion | — |
| ✅ | Dominio es_punto_venta_exclusivo | — |
| ✅ | Dominio COMERCIALIZAR.estado | — |
| ✅ | UDI_DI unico | — |
| ✅ | nombre_ccaa unico (uq_ccaa_nombre) | — |
| ✅ | RI2 producto hospitalario pasa a clase III | — |
| ✅ | RI2 producto hospitalario pasa a implantable | — |
| ✅ | RI4 producto con lotes sin UDI pasa a III implantable | — |
| ✅ | RI6 producto a medida sin certificado pasa a III implantable | — |
| ✅ | RI3 distribuidor con inscripciones pasa a punto de venta | — |
| ✅ | ck_hosp_fechas cese anterior a inicio | — |
| ✅ | ck_resp_med_fechas cese anterior a alta | — |
| ✅ | ck_com_fechas actualizacion anterior a inicio | — |
| ✅ | ck_com_fechas cese anterior a inicio | — |
| ✅ | Comercializacion CESADA sin fecha de cese | — |
| ✅ | Comercializacion ACTIVA con fecha de cese | — |

#### Borrado restrictivo (NO ACTION) (6/6)

| Estado | Prueba | Detalle |
| :---: | :--- | :--- |
| ✅ | FK restrictiva DELETE PRODUCTO_SERIE con lotes | — |
| ✅ | FK restrictiva DELETE LOTE_UNIDAD con suministros | — |
| ✅ | FK restrictiva DELETE COMUNIDAD_AUTONOMA en uso | — |
| ✅ | FK restrictiva DELETE CERTIFICADO_CONFORMIDAD en uso | — |
| ✅ | FK restrictiva DELETE RESPONSABLE_HOSPITAL en uso | — |
| ✅ | FK restrictiva DELETE PRODUCTO_SANITARIO con historial | — |

#### Borrado en cascada (ON DELETE CASCADE) (3/3)

| Estado | Prueba | Detalle |
| :---: | :--- | :--- |
| ✅ | ON DELETE CASCADE PRODUCTO_SANITARIO -> PRODUCTO_HOSPITALARIO | — |
| ✅ | ON DELETE CASCADE ENTIDAD -> AGENTE -> DISTRIBUIDOR -> ESTABLECIMIENTO | — |
| ✅ | ON DELETE CASCADE PERSONA -> PROFESIONAL_RECEPTOR | — |

#### Pruebas positivas (6/6)

| Estado | Prueba | Detalle |
| :---: | :--- | :--- |
| ✅ | Cambio de clase valido (P02 a IIb, no hospitalario) | — |
| ✅ | Producto a medida con certificado sigue siendo III implantable | — |
| ✅ | Farmacia sin inscripciones sigue como punto de venta | — |
| ✅ | Cese de una comercializacion con su fecha | — |
| ✅ | Comercializacion en estado BAJA sin fecha de cese | — |
| ✅ | Comercializacion en estado BAJA con fecha de cese | — |

#### Limpieza DROP TABLE (1/1)

| Estado | Prueba | Detalle |
| :---: | :--- | :--- |
| ✅ | Bloque DROP TABLE de DDLGrupo11.sql | `20 tablas eliminadas, 0 restantes` |

#### Consultas (Instancia alternativa) (6/6)

| Estado | Prueba | Detalle |
| :---: | :--- | :--- |
| ✅ | 5 consultas presentes | — |
| ✅ | Consulta 1 (sin duplicados por multiples productos) | — |
| ✅ | Consulta 2 (ABDCDE con activas y cesadas) | — |
| ✅ | Consulta 3 (division colaborativa entre ABDCDE + D_SUR) | — |
| ✅ | Consulta 4 (CyL con codigo ES-CL, incluye D_CESADO y D_SIN_PROD) | — |
| ✅ | Consulta 5 (DISTINCT pese a 2 almacenes en ES-CL, excluye PS_CES) | — |

</details>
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
