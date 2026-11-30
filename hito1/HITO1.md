# Hito 1 — Diseño Conceptual (Modelo E/R)

Práctica de **Tecnologías y Diseño de Bases de Datos (TDBD)** — Curso **2026/27** (Grupo 11).

## Objetivo
Modelar mediante un esquema Entidad/Relación (E/R) el dominio regulado por el **Real Decreto 192/2023** (`BOE-A-2023-7416.pdf`), relativo a los productos sanitarios en España: agentes económicos, hospitales, establecimientos/almacenes, organismos notificados, certificados de conformidad, lotes y personas responsables.

## Archivos del Hito 1
- `Hito1Grupo11.lun` / `Hito1Grupo11.pdf`: Diagrama E/R en Luna y su exportación en PDF.
- `schema ESQUEMA ER1.txt` / `schema ESQUEMA ER1.pdf`: Definición textual del esquema E/R (entidades, jerarquías *is-a*, atributos y roles).
- `BOE-A-2023-7416.pdf`: Normativa de referencia.
- `practica-2627-enunciado.pdf`: Enunciado de la práctica.

## Resumen del Modelo E/R (`ESQUEMA E/R/1`)
- **Jerarquía `ENTIDAD`**:
  - `AGENTE_ECONÓMICO` → subtipos `DISTRIBUIDOR_VENDEDOR` y `RESPONSABLE_A_MEDIDA`.
  - `HOSPITAL` → fabricación para uso exclusivo y designación de responsable.
- **Jerarquía `PERSONA`**:
  - `PROFESIONAL_RECEPTOR`, `TECNICO_RESPONSABLE`, `RESPONSABLE_HOSPITAL`.
- **Jerarquía `PRODUCTO_SANITARIO`**:
  - `PRODUCTO_HOSPITALARIO`, `PRODUCTO_A_MEDIDA`, `PRODUCTO_SERIE`.
- **Otras entidades principales**:
  - `COMUNIDAD_AUTONOMA`, `ESTABLECIMIENTO_ALMACEN`, `ORGANISMO_NOTIFICADO`, `CERTIFICADO_CONFORMIDAD`, `LOTE_UNIDAD`.
