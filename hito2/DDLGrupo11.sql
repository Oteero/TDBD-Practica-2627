-- ============================================================================
-- Hito 2 - Practica TDBD 2026/27 - Grupo 11
-- Script DDL: Creacion de la base de datos relacional (Oracle SQL)
-- ============================================================================

-- Limpieza previa (descomentar si se desea recrear el esquema desde cero)
/*
DROP TABLE SUMINISTRO CASCADE CONSTRAINTS;
DROP TABLE LOTE_UNIDAD CASCADE CONSTRAINTS;
DROP TABLE COMERCIALIZAR CASCADE CONSTRAINTS;
DROP TABLE PRODUCTO_A_MEDIDA CASCADE CONSTRAINTS;
DROP TABLE CERTIFICADO_CONFORMIDAD CASCADE CONSTRAINTS;
DROP TABLE ORGANISMO_NOTIFICADO CASCADE CONSTRAINTS;
DROP TABLE PRODUCTO_SERIE CASCADE CONSTRAINTS;
DROP TABLE PRODUCTO_HOSPITALARIO CASCADE CONSTRAINTS;
DROP TABLE PRODUCTO_SANITARIO CASCADE CONSTRAINTS;
DROP TABLE ESTABLECIMIENTO_ALMACEN CASCADE CONSTRAINTS;
DROP TABLE DISTRIBUIDOR_VENDEDOR CASCADE CONSTRAINTS;
DROP TABLE RESPONSABLE_A_MEDIDA CASCADE CONSTRAINTS;
DROP TABLE AGENTE_ECONOMICO CASCADE CONSTRAINTS;
DROP TABLE HOSPITAL CASCADE CONSTRAINTS;
DROP TABLE PROFESIONAL_RECEPTOR CASCADE CONSTRAINTS;
DROP TABLE TECNICO_RESPONSABLE CASCADE CONSTRAINTS;
DROP TABLE RESPONSABLE_HOSPITAL CASCADE CONSTRAINTS;
DROP TABLE PERSONA CASCADE CONSTRAINTS;
DROP TABLE ENTIDAD CASCADE CONSTRAINTS;
DROP TABLE COMUNIDAD_AUTONOMA CASCADE CONSTRAINTS;
*/

-- ----------------------------------------------------------------------------
-- 1. Tablas maestras e independientes
-- ----------------------------------------------------------------------------

CREATE TABLE COMUNIDAD_AUTONOMA (
    cod_ccaa    VARCHAR2(10)  NOT NULL,
    nombre_ccaa VARCHAR2(100) NOT NULL,
    CONSTRAINT pk_comunidad_autonoma PRIMARY KEY (cod_ccaa),
    CONSTRAINT uq_ccaa_nombre UNIQUE (nombre_ccaa)
);

CREATE TABLE PERSONA (
    DNI_NIE         VARCHAR2(15)  NOT NULL,
    nombre_completo VARCHAR2(150) NOT NULL,
    datos_contacto  VARCHAR2(200) NOT NULL,
    CONSTRAINT pk_persona PRIMARY KEY (DNI_NIE)
);

CREATE TABLE PRODUCTO_SANITARIO (
    id_producto         VARCHAR2(30)  NOT NULL,
    nombre_comercial    VARCHAR2(150) NOT NULL,
    modelo              VARCHAR2(100) NOT NULL,
    tipo_producto       VARCHAR2(100) NOT NULL,
    clase_riesgo        VARCHAR2(3)   NOT NULL,
    es_implantable      CHAR(1)       NOT NULL,
    sujeto_prescripcion CHAR(1)       NOT NULL,
    CONSTRAINT pk_producto_sanitario PRIMARY KEY (id_producto),
    CONSTRAINT ck_prod_clase_riesgo CHECK (clase_riesgo IN ('I', 'IIa', 'IIb', 'III')),
    CONSTRAINT ck_prod_implantable  CHECK (es_implantable IN ('S', 'N')),
    CONSTRAINT ck_prod_prescripcion CHECK (sujeto_prescripcion IN ('S', 'N'))
);

CREATE TABLE ORGANISMO_NOTIFICADO (
    num_id_CE        VARCHAR2(20)  NOT NULL,
    nombre_organismo VARCHAR2(150) NOT NULL,
    CONSTRAINT pk_organismo_notificado PRIMARY KEY (num_id_CE)
);

-- ----------------------------------------------------------------------------
-- 2. Entidades y subtipos de Persona
-- ----------------------------------------------------------------------------

CREATE TABLE ENTIDAD (
    id_entidad     VARCHAR2(20)  NOT NULL,
    nombre         VARCHAR2(150) NOT NULL,
    domicilio      VARCHAR2(200) NOT NULL,
    datos_contacto VARCHAR2(200) NOT NULL,
    cod_ccaa_sede  VARCHAR2(10)  NOT NULL,
    CONSTRAINT pk_entidad PRIMARY KEY (id_entidad),
    CONSTRAINT fk_entidad_ccaa FOREIGN KEY (cod_ccaa_sede)
        REFERENCES COMUNIDAD_AUTONOMA (cod_ccaa)
);

CREATE TABLE RESPONSABLE_HOSPITAL (
    DNI_NIE VARCHAR2(15) NOT NULL,
    CONSTRAINT pk_responsable_hospital PRIMARY KEY (DNI_NIE),
    CONSTRAINT fk_resp_hosp_persona FOREIGN KEY (DNI_NIE)
        REFERENCES PERSONA (DNI_NIE) ON DELETE CASCADE
);

CREATE TABLE TECNICO_RESPONSABLE (
    DNI_NIE                  VARCHAR2(15)  NOT NULL,
    cualificacion_titulacion VARCHAR2(150) NOT NULL,
    CONSTRAINT pk_tecnico_responsable PRIMARY KEY (DNI_NIE),
    CONSTRAINT fk_tec_resp_persona FOREIGN KEY (DNI_NIE)
        REFERENCES PERSONA (DNI_NIE) ON DELETE CASCADE
);

CREATE TABLE PROFESIONAL_RECEPTOR (
    DNI_NIE          VARCHAR2(15) NOT NULL,
    tipo_profesional VARCHAR2(80) NOT NULL,
    CONSTRAINT pk_profesional_receptor PRIMARY KEY (DNI_NIE),
    CONSTRAINT fk_prof_rec_persona FOREIGN KEY (DNI_NIE)
        REFERENCES PERSONA (DNI_NIE) ON DELETE CASCADE
);

-- ----------------------------------------------------------------------------
-- 3. Especializaciones de Entidad e Instalaciones
-- ----------------------------------------------------------------------------

CREATE TABLE HOSPITAL (
    id_entidad          VARCHAR2(20)  NOT NULL,
    fecha_inicio_fab    DATE          NOT NULL,
    fecha_cese_fab      DATE,
    declaracion_art5_5e VARCHAR2(250) NOT NULL,
    doc_tecnica_art5_5  VARCHAR2(250) NOT NULL,
    dni_responsable     VARCHAR2(15)  NOT NULL,
    CONSTRAINT pk_hospital PRIMARY KEY (id_entidad),
    CONSTRAINT fk_hosp_entidad FOREIGN KEY (id_entidad)
        REFERENCES ENTIDAD (id_entidad) ON DELETE CASCADE,
    CONSTRAINT fk_hosp_responsable FOREIGN KEY (dni_responsable)
        REFERENCES RESPONSABLE_HOSPITAL (DNI_NIE),
    CONSTRAINT ck_hosp_fechas CHECK (fecha_cese_fab IS NULL OR fecha_cese_fab >= fecha_inicio_fab)
);

CREATE TABLE AGENTE_ECONOMICO (
    id_entidad              VARCHAR2(20) NOT NULL,
    tipo_agente             VARCHAR2(60) NOT NULL,
    decl_reprocesamiento_UE VARCHAR2(200),
    CONSTRAINT pk_agente_economico PRIMARY KEY (id_entidad),
    CONSTRAINT fk_agente_entidad FOREIGN KEY (id_entidad)
        REFERENCES ENTIDAD (id_entidad) ON DELETE CASCADE
);

CREATE TABLE RESPONSABLE_A_MEDIDA (
    id_entidad       VARCHAR2(20) NOT NULL,
    rol_art21        VARCHAR2(60) NOT NULL,
    fecha_alta_reg21 DATE         NOT NULL,
    fecha_cese_reg21 DATE,
    CONSTRAINT pk_responsable_medida PRIMARY KEY (id_entidad),
    CONSTRAINT fk_resp_med_agente FOREIGN KEY (id_entidad)
        REFERENCES AGENTE_ECONOMICO (id_entidad) ON DELETE CASCADE,
    CONSTRAINT ck_resp_med_fechas CHECK (fecha_cese_reg21 IS NULL OR fecha_cese_reg21 >= fecha_alta_reg21)
);

CREATE TABLE DISTRIBUIDOR_VENDEDOR (
    id_entidad               VARCHAR2(20) NOT NULL,
    fecha_com_inicio_sede    DATE         NOT NULL,
    es_punto_venta_exclusivo CHAR(1)      NOT NULL,
    dni_tecnico              VARCHAR2(15),
    CONSTRAINT pk_distribuidor_vendedor PRIMARY KEY (id_entidad),
    CONSTRAINT fk_dist_agente FOREIGN KEY (id_entidad)
        REFERENCES AGENTE_ECONOMICO (id_entidad) ON DELETE CASCADE,
    CONSTRAINT fk_dist_tecnico FOREIGN KEY (dni_tecnico)
        REFERENCES TECNICO_RESPONSABLE (DNI_NIE),
    CONSTRAINT ck_dist_punto_venta CHECK (es_punto_venta_exclusivo IN ('S', 'N')),
    CONSTRAINT ck_ri7_tecnico_oblig CHECK (es_punto_venta_exclusivo = 'S' OR dni_tecnico IS NOT NULL)
);

CREATE TABLE ESTABLECIMIENTO_ALMACEN (
    cod_establecimiento     VARCHAR2(30)  NOT NULL,
    direccion               VARCHAR2(200) NOT NULL,
    tipo_instalacion        VARCHAR2(80)  NOT NULL,
    tipos_productos         VARCHAR2(150) NOT NULL,
    fecha_comunicacion_ccaa DATE          NOT NULL,
    id_distribuidor         VARCHAR2(20)  NOT NULL,
    cod_ccaa                VARCHAR2(10)  NOT NULL,
    CONSTRAINT pk_establecimiento PRIMARY KEY (cod_establecimiento),
    CONSTRAINT fk_estab_dist FOREIGN KEY (id_distribuidor)
        REFERENCES DISTRIBUIDOR_VENDEDOR (id_entidad) ON DELETE CASCADE,
    CONSTRAINT fk_estab_ccaa FOREIGN KEY (cod_ccaa)
        REFERENCES COMUNIDAD_AUTONOMA (cod_ccaa)
);

-- ----------------------------------------------------------------------------
-- 4. Especializaciones de Producto y Certificados
-- ----------------------------------------------------------------------------

CREATE TABLE PRODUCTO_HOSPITALARIO (
    id_producto VARCHAR2(30) NOT NULL,
    id_hospital VARCHAR2(20) NOT NULL,
    CONSTRAINT pk_producto_hospitalario PRIMARY KEY (id_producto),
    CONSTRAINT fk_prod_hosp_prod FOREIGN KEY (id_producto)
        REFERENCES PRODUCTO_SANITARIO (id_producto) ON DELETE CASCADE,
    CONSTRAINT fk_prod_hosp_hosp FOREIGN KEY (id_hospital)
        REFERENCES HOSPITAL (id_entidad)
);

CREATE TABLE PRODUCTO_SERIE (
    id_producto VARCHAR2(30) NOT NULL,
    UDI_DI      VARCHAR2(50) NOT NULL,
    CONSTRAINT pk_producto_serie PRIMARY KEY (id_producto),
    CONSTRAINT uq_prod_serie_udi UNIQUE (UDI_DI),
    CONSTRAINT fk_prod_serie_prod FOREIGN KEY (id_producto)
        REFERENCES PRODUCTO_SANITARIO (id_producto) ON DELETE CASCADE
);

CREATE TABLE CERTIFICADO_CONFORMIDAD (
    cod_certificado VARCHAR2(40) NOT NULL,
    fecha_emision   DATE         NOT NULL,
    estado          VARCHAR2(30) NOT NULL,
    num_id_CE       VARCHAR2(20) NOT NULL,
    CONSTRAINT pk_certificado PRIMARY KEY (cod_certificado),
    CONSTRAINT fk_cert_organismo FOREIGN KEY (num_id_CE)
        REFERENCES ORGANISMO_NOTIFICADO (num_id_CE)
);

CREATE TABLE PRODUCTO_A_MEDIDA (
    id_producto           VARCHAR2(30)  NOT NULL,
    codigo                VARCHAR2(40)  NOT NULL,
    descripcion           VARCHAR2(250) NOT NULL,
    id_responsable_medida VARCHAR2(20)  NOT NULL,
    cod_certificado       VARCHAR2(40),
    CONSTRAINT pk_producto_medida PRIMARY KEY (id_producto),
    CONSTRAINT fk_prod_med_prod FOREIGN KEY (id_producto)
        REFERENCES PRODUCTO_SANITARIO (id_producto) ON DELETE CASCADE,
    CONSTRAINT fk_prod_med_resp FOREIGN KEY (id_responsable_medida)
        REFERENCES RESPONSABLE_A_MEDIDA (id_entidad),
    CONSTRAINT fk_prod_med_cert FOREIGN KEY (cod_certificado)
        REFERENCES CERTIFICADO_CONFORMIDAD (cod_certificado)
);

-- ----------------------------------------------------------------------------
-- 5. Comercializacion, Lotes y Trazabilidad (Suministros)
-- ----------------------------------------------------------------------------

CREATE TABLE COMERCIALIZAR (
    id_agente               VARCHAR2(20)  NOT NULL,
    id_producto             VARCHAR2(30)  NOT NULL,
    nombre_comercial_esp    VARCHAR2(150) NOT NULL,
    etiquetado              VARCHAR2(200) NOT NULL,
    instrucciones_uso       VARCHAR2(200) NOT NULL,
    fecha_inicio_com        DATE          NOT NULL,
    fecha_ult_actualizacion DATE          NOT NULL,
    fecha_cese_com          DATE,
    estado                  VARCHAR2(20)  NOT NULL,
    CONSTRAINT pk_comercializar PRIMARY KEY (id_agente, id_producto),
    CONSTRAINT fk_com_agente FOREIGN KEY (id_agente)
        REFERENCES AGENTE_ECONOMICO (id_entidad),
    CONSTRAINT fk_com_prod FOREIGN KEY (id_producto)
        REFERENCES PRODUCTO_SERIE (id_producto),
    CONSTRAINT ck_com_estado CHECK (estado IN ('ACTIVO', 'CESADO', 'BAJA')),
    CONSTRAINT ck_com_fechas CHECK (
        fecha_ult_actualizacion >= fecha_inicio_com
        AND (fecha_cese_com IS NULL OR fecha_cese_com >= fecha_inicio_com)
    ),
    -- Coherencia estado/fecha de cese: una comercializacion ACTIVA no tiene fecha
    -- de cese y una CESADA debe tenerla (BAJA admite ambos casos).
    CONSTRAINT ck_com_estado_cese CHECK (
        (estado <> 'ACTIVO' OR fecha_cese_com IS NULL)
        AND (estado <> 'CESADO' OR fecha_cese_com IS NOT NULL)
    )
);

CREATE TABLE LOTE_UNIDAD (
    id_producto    VARCHAR2(30) NOT NULL,
    num_serie_lote VARCHAR2(50) NOT NULL,
    UDI_completo   VARCHAR2(80),
    CONSTRAINT pk_lote_unidad PRIMARY KEY (id_producto, num_serie_lote),
    CONSTRAINT fk_lote_prod_serie FOREIGN KEY (id_producto)
        REFERENCES PRODUCTO_SERIE (id_producto)
);

CREATE TABLE SUMINISTRO (
    id_suministro            VARCHAR2(30) NOT NULL,
    fecha_entrega            DATE         NOT NULL,
    id_producto              VARCHAR2(30) NOT NULL,
    num_serie_lote           VARCHAR2(50) NOT NULL,
    id_proveedor             VARCHAR2(20) NOT NULL,
    id_entidad_receptora     VARCHAR2(20),
    dni_profesional_receptor VARCHAR2(15),
    CONSTRAINT pk_suministro PRIMARY KEY (id_suministro),
    CONSTRAINT fk_sum_lote FOREIGN KEY (id_producto, num_serie_lote)
        REFERENCES LOTE_UNIDAD (id_producto, num_serie_lote),
    CONSTRAINT fk_sum_proveedor FOREIGN KEY (id_proveedor)
        REFERENCES AGENTE_ECONOMICO (id_entidad),
    CONSTRAINT fk_sum_entidad_rec FOREIGN KEY (id_entidad_receptora)
        REFERENCES ENTIDAD (id_entidad),
    CONSTRAINT fk_sum_prof_rec FOREIGN KEY (dni_profesional_receptor)
        REFERENCES PROFESIONAL_RECEPTOR (DNI_NIE),
    CONSTRAINT ck_ri5_receptor_exclusivo CHECK (
        (id_entidad_receptora IS NOT NULL AND dni_profesional_receptor IS NULL)
        OR (id_entidad_receptora IS NULL AND dni_profesional_receptor IS NOT NULL)
    )
);

-- ----------------------------------------------------------------------------
-- 6. Triggers para restricciones semanticas inter-tabla (RI1, RI2, RI3, RI4, RI6)
--    Se comprueban desde las dos tablas implicadas en cada restriccion.
-- ----------------------------------------------------------------------------

-- RI1 (Exclusividad de subtipos de PRODUCTO_SANITARIO): PRODUCTO_HOSPITALARIO
CREATE OR REPLACE TRIGGER trg_ri1_prod_hosp
BEFORE INSERT OR UPDATE OF id_producto ON PRODUCTO_HOSPITALARIO
FOR EACH ROW
DECLARE
    v_cnt NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_cnt FROM PRODUCTO_SERIE WHERE id_producto = :NEW.id_producto;
    IF v_cnt > 0 THEN
        RAISE_APPLICATION_ERROR(-20001, 'RI1: El producto ya existe en PRODUCTO_SERIE.');
    END IF;
    SELECT COUNT(*) INTO v_cnt FROM PRODUCTO_A_MEDIDA WHERE id_producto = :NEW.id_producto;
    IF v_cnt > 0 THEN
        RAISE_APPLICATION_ERROR(-20001, 'RI1: El producto ya existe en PRODUCTO_A_MEDIDA.');
    END IF;
END;
/

-- RI1 (Exclusividad): PRODUCTO_SERIE
CREATE OR REPLACE TRIGGER trg_ri1_prod_serie
BEFORE INSERT OR UPDATE OF id_producto ON PRODUCTO_SERIE
FOR EACH ROW
DECLARE
    v_cnt NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_cnt FROM PRODUCTO_HOSPITALARIO WHERE id_producto = :NEW.id_producto;
    IF v_cnt > 0 THEN
        RAISE_APPLICATION_ERROR(-20001, 'RI1: El producto ya existe en PRODUCTO_HOSPITALARIO.');
    END IF;
    SELECT COUNT(*) INTO v_cnt FROM PRODUCTO_A_MEDIDA WHERE id_producto = :NEW.id_producto;
    IF v_cnt > 0 THEN
        RAISE_APPLICATION_ERROR(-20001, 'RI1: El producto ya existe en PRODUCTO_A_MEDIDA.');
    END IF;
END;
/

-- RI1 (Exclusividad): PRODUCTO_A_MEDIDA
CREATE OR REPLACE TRIGGER trg_ri1_prod_medida
BEFORE INSERT OR UPDATE OF id_producto ON PRODUCTO_A_MEDIDA
FOR EACH ROW
DECLARE
    v_cnt NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_cnt FROM PRODUCTO_HOSPITALARIO WHERE id_producto = :NEW.id_producto;
    IF v_cnt > 0 THEN
        RAISE_APPLICATION_ERROR(-20001, 'RI1: El producto ya existe en PRODUCTO_HOSPITALARIO.');
    END IF;
    SELECT COUNT(*) INTO v_cnt FROM PRODUCTO_SERIE WHERE id_producto = :NEW.id_producto;
    IF v_cnt > 0 THEN
        RAISE_APPLICATION_ERROR(-20001, 'RI1: El producto ya existe en PRODUCTO_SERIE.');
    END IF;
END;
/

-- RI2: PRODUCTO_HOSPITALARIO no puede ser clase IIb/III ni implantable
CREATE OR REPLACE TRIGGER trg_ri2_prod_hosp
BEFORE INSERT OR UPDATE OF id_producto ON PRODUCTO_HOSPITALARIO
FOR EACH ROW
DECLARE
    v_clase       PRODUCTO_SANITARIO.clase_riesgo%TYPE;
    v_implantable PRODUCTO_SANITARIO.es_implantable%TYPE;
BEGIN
    SELECT clase_riesgo, es_implantable
      INTO v_clase, v_implantable
      FROM PRODUCTO_SANITARIO
     WHERE id_producto = :NEW.id_producto;

    IF v_clase IN ('IIb', 'III') OR v_implantable = 'S' THEN
        RAISE_APPLICATION_ERROR(-20002, 'RI2: Un hospital no puede fabricar productos clase IIb, III o implantables.');
    END IF;
END;
/

-- RI3: Los puntos de venta exclusivos al publico no pueden figurar en COMERCIALIZAR
CREATE OR REPLACE TRIGGER trg_ri3_comerc_no_farmacia
BEFORE INSERT OR UPDATE OF id_agente ON COMERCIALIZAR
FOR EACH ROW
DECLARE
    v_cnt NUMBER;
BEGIN
    SELECT COUNT(*)
      INTO v_cnt
      FROM DISTRIBUIDOR_VENDEDOR
     WHERE id_entidad = :NEW.id_agente
       AND es_punto_venta_exclusivo = 'S';

    IF v_cnt > 0 THEN
        RAISE_APPLICATION_ERROR(-20003, 'RI3: Un punto de venta exclusivo al publico esta exento de COMERCIALIZAR.');
    END IF;
END;
/

-- RI4: UDI_completo obligatorio en LOTE_UNIDAD para clase III implantable
CREATE OR REPLACE TRIGGER trg_ri4_lote_udi_completo
BEFORE INSERT OR UPDATE OF id_producto, UDI_completo ON LOTE_UNIDAD
FOR EACH ROW
DECLARE
    v_clase       PRODUCTO_SANITARIO.clase_riesgo%TYPE;
    v_implantable PRODUCTO_SANITARIO.es_implantable%TYPE;
BEGIN
    SELECT clase_riesgo, es_implantable
      INTO v_clase, v_implantable
      FROM PRODUCTO_SANITARIO
     WHERE id_producto = :NEW.id_producto;

    IF v_clase = 'III' AND v_implantable = 'S' AND :NEW.UDI_completo IS NULL THEN
        RAISE_APPLICATION_ERROR(-20004, 'RI4: UDI_completo es obligatorio para productos clase III implantables.');
    END IF;
END;
/

-- RI6: cod_certificado obligatorio en PRODUCTO_A_MEDIDA clase III implantable
CREATE OR REPLACE TRIGGER trg_ri6_medida_certificado
BEFORE INSERT OR UPDATE OF id_producto, cod_certificado ON PRODUCTO_A_MEDIDA
FOR EACH ROW
DECLARE
    v_clase       PRODUCTO_SANITARIO.clase_riesgo%TYPE;
    v_implantable PRODUCTO_SANITARIO.es_implantable%TYPE;
BEGIN
    SELECT clase_riesgo, es_implantable
      INTO v_clase, v_implantable
      FROM PRODUCTO_SANITARIO
     WHERE id_producto = :NEW.id_producto;

    IF v_clase = 'III' AND v_implantable = 'S' AND :NEW.cod_certificado IS NULL THEN
        RAISE_APPLICATION_ERROR(-20006, 'RI6: cod_certificado es obligatorio en productos a medida clase III implantables.');
    END IF;
END;
/

-- RI2, RI4 y RI6 (lado de PRODUCTO_SANITARIO): impedir que un cambio posterior de
-- clase_riesgo o es_implantable deje incumplidas las restricciones ya verificadas
-- al insertar en PRODUCTO_HOSPITALARIO, LOTE_UNIDAD o PRODUCTO_A_MEDIDA.
CREATE OR REPLACE TRIGGER trg_ri246_prod_sanitario
BEFORE UPDATE OF clase_riesgo, es_implantable ON PRODUCTO_SANITARIO
FOR EACH ROW
DECLARE
    v_cnt NUMBER;
BEGIN
    IF :NEW.clase_riesgo IN ('IIb', 'III') OR :NEW.es_implantable = 'S' THEN
        SELECT COUNT(*) INTO v_cnt FROM PRODUCTO_HOSPITALARIO WHERE id_producto = :NEW.id_producto;
        IF v_cnt > 0 THEN
            RAISE_APPLICATION_ERROR(-20002, 'RI2: Un producto hospitalario no puede pasar a clase IIb, III o implantable.');
        END IF;
    END IF;

    IF :NEW.clase_riesgo = 'III' AND :NEW.es_implantable = 'S' THEN
        SELECT COUNT(*) INTO v_cnt
          FROM LOTE_UNIDAD
         WHERE id_producto = :NEW.id_producto
           AND UDI_completo IS NULL;
        IF v_cnt > 0 THEN
            RAISE_APPLICATION_ERROR(-20004, 'RI4: El producto tiene lotes sin UDI_completo; no puede pasar a clase III implantable.');
        END IF;

        SELECT COUNT(*) INTO v_cnt
          FROM PRODUCTO_A_MEDIDA
         WHERE id_producto = :NEW.id_producto
           AND cod_certificado IS NULL;
        IF v_cnt > 0 THEN
            RAISE_APPLICATION_ERROR(-20006, 'RI6: El producto a medida no tiene certificado; no puede pasar a clase III implantable.');
        END IF;
    END IF;
END;
/

-- RI3 (lado de DISTRIBUIDOR_VENDEDOR): un agente con inscripciones en COMERCIALIZAR
-- no puede registrarse ni pasar a ser punto de venta exclusivo al publico.
CREATE OR REPLACE TRIGGER trg_ri3_dist_punto_venta
BEFORE INSERT OR UPDATE OF es_punto_venta_exclusivo ON DISTRIBUIDOR_VENDEDOR
FOR EACH ROW
WHEN (NEW.es_punto_venta_exclusivo = 'S')
DECLARE
    v_cnt NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_cnt FROM COMERCIALIZAR WHERE id_agente = :NEW.id_entidad;
    IF v_cnt > 0 THEN
        RAISE_APPLICATION_ERROR(-20003, 'RI3: Un agente inscrito en COMERCIALIZAR no puede ser punto de venta exclusivo al publico.');
    END IF;
END;
/
