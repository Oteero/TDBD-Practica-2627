-- ============================================================================
-- Hito 2 - Practica TDBD 2026/27 - Grupo 11
-- Script DDL: Creacion de la base de datos relacional (Oracle SQL)
-- ============================================================================

-- Limpieza previa (descomentar si se requiere recrear el esquema desde cero)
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

-- TODO: 1. COMUNIDAD_AUTONOMA(cod_ccaa, nombre_ccaa)

-- TODO: 3. PERSONA(DNI_NIE, nombre_completo, datos_contacto)

-- TODO: 12. PRODUCTO_SANITARIO(id_producto, nombre_comercial, modelo,
--           tipo_producto, clase_riesgo, es_implantable, sujeto_prescripcion)
--           CHECK clase_riesgo IN ('I', 'IIa', 'IIb', 'III')
--           CHECK es_implantable IN ('S', 'N')
--           CHECK sujeto_prescripcion IN ('S', 'N')

-- TODO: 15. ORGANISMO_NOTIFICADO(num_id_CE, nombre_organismo)


-- ----------------------------------------------------------------------------
-- 2. Entidades y subtipos de Persona
-- ----------------------------------------------------------------------------

-- TODO: 2. ENTIDAD(id_entidad, nombre, domicilio, datos_contacto, cod_ccaa_sede)

-- TODO: 4. RESPONSABLE_HOSPITAL(DNI_NIE)

-- TODO: 5. TECNICO_RESPONSABLE(DNI_NIE, cualificacion_titulacion)

-- TODO: 6. PROFESIONAL_RECEPTOR(DNI_NIE, tipo_profesional)


-- ----------------------------------------------------------------------------
-- 3. Especializaciones de Entidad e Instalaciones
-- ----------------------------------------------------------------------------

-- TODO: 7. HOSPITAL(id_entidad, fecha_inicio_fab, fecha_cese_fab*,
--           declaracion_art5_5e, doc_tecnica_art5_5, dni_responsable)

-- TODO: 8. AGENTE_ECONOMICO(id_entidad, tipo_agente, decl_reprocesamiento_UE*)

-- TODO: 9. RESPONSABLE_A_MEDIDA(id_entidad, rol_art21, fecha_alta_reg21, fecha_cese_reg21*)

-- TODO: 10. DISTRIBUIDOR_VENDEDOR(id_entidad, fecha_com_inicio_sede,
--           es_punto_venta_exclusivo, dni_tecnico*)
--           Incluir CHECK RI7: es_punto_venta_exclusivo = 'S' OR dni_tecnico IS NOT NULL

-- TODO: 11. ESTABLECIMIENTO_ALMACEN(cod_establecimiento, direccion, tipo_instalacion,
--           tipos_productos, fecha_comunicacion_ccaa, id_distribuidor, cod_ccaa)


-- ----------------------------------------------------------------------------
-- 4. Especializaciones de Producto y Certificados
-- ----------------------------------------------------------------------------

-- TODO: 13. PRODUCTO_HOSPITALARIO(id_producto, id_hospital)

-- TODO: 14. PRODUCTO_SERIE(id_producto, UDI_DI) -- UNIQUE(UDI_DI) NOT NULL

-- TODO: 16. CERTIFICADO_CONFORMIDAD(cod_certificado, fecha_emision, estado, num_id_CE)

-- TODO: 17. PRODUCTO_A_MEDIDA(id_producto, codigo, descripcion,
--           id_responsable_medida, cod_certificado*)


-- ----------------------------------------------------------------------------
-- 5. Comercializacion, Lotes y Trazabilidad (Suministros)
-- ----------------------------------------------------------------------------

-- TODO: 18. COMERCIALIZAR(id_agente, id_producto, nombre_comercial_esp, etiquetado,
--           instrucciones_uso, fecha_inicio_com, fecha_ult_actualizacion,
--           fecha_cese_com*, estado)

-- TODO: 19. LOTE_UNIDAD(id_producto, num_serie_lote, UDI_completo*)

-- TODO: 20. SUMINISTRO(id_suministro, fecha_entrega, id_producto, num_serie_lote,
--           id_proveedor, id_entidad_receptora*, dni_profesional_receptor*)
--           Incluir CHECK RI5: arco exclusivo receptor entidad vs profesional


-- ----------------------------------------------------------------------------
-- 6. Triggers para restricciones semanticas inter-tabla (RI1, RI2, RI3, RI4, RI6)
-- ----------------------------------------------------------------------------

-- TODO: Trigger RI1 (Exclusividad y cobertura de subtipos de PRODUCTO_SANITARIO)

-- TODO: Trigger RI2 (PRODUCTO_HOSPITALARIO no puede ser clase IIb/III ni implantable)

-- TODO: Trigger RI3 (Exencion de puntos de venta exclusivos en COMERCIALIZAR)

-- TODO: Trigger RI4 (UDI_completo obligatorio en LOTE_UNIDAD para clase III implantable)

-- TODO: Trigger RI6 (cod_certificado obligatorio en PRODUCTO_A_MEDIDA clase III implantable)
