-- ============================================================================
-- Hito 2 - Practica TDBD 2026/27 - Grupo 11
-- Script DML (Insercion): Poblacion de la instancia de prueba (Oracle SQL)
-- ============================================================================

-- Checklist de casos de prueba minimos a cubrir (respetando RI1-RI7):
--   [ ] Comunidades Autonomas (incluir 'CyL' / Castilla y Leon y varias mas para division)
--   [ ] Hospitales que fabriquen productos de uso interno (clase I/IIa, no implantables)
--   [ ] Distribuidor con NIF/id_entidad = 'ABDCDE' y productos comercializados
--   [ ] Al menos un producto distribuido en TODAS las CCAA cargadas (Consulta 3)
--   [ ] Al menos un distribuidor SIN productos a la venta en CyL (Consulta 4)
--   [ ] Distribuidores operando en CyL con productos y zonas de comercializacion (Consulta 5)
--   [ ] Productos a medida (incluyendo clase III implantable con certificado)
--   [ ] Lotes y cadena de suministros (entidades y profesionales receptores)

-- 1. COMUNIDAD_AUTONOMA
-- TODO: INSERT INTO COMUNIDAD_AUTONOMA ...

-- 2. PERSONA y subtipos (RESPONSABLE_HOSPITAL, TECNICO_RESPONSABLE, PROFESIONAL_RECEPTOR)
-- TODO: INSERT INTO PERSONA ...

-- 3. ENTIDAD y subtipos (HOSPITAL, AGENTE_ECONOMICO, RESPONSABLE_A_MEDIDA, DISTRIBUIDOR_VENDEDOR)
-- TODO: INSERT INTO ENTIDAD ...

-- 4. ESTABLECIMIENTO_ALMACEN
-- TODO: INSERT INTO ESTABLECIMIENTO_ALMACEN ...

-- 5. ORGANISMO_NOTIFICADO y CERTIFICADO_CONFORMIDAD
-- TODO: INSERT INTO ORGANISMO_NOTIFICADO ...

-- 6. PRODUCTO_SANITARIO y subtipos (PRODUCTO_HOSPITALARIO, PRODUCTO_SERIE, PRODUCTO_A_MEDIDA)
-- TODO: INSERT INTO PRODUCTO_SANITARIO ...

-- 7. COMERCIALIZAR
-- TODO: INSERT INTO COMERCIALIZAR ...

-- 8. LOTE_UNIDAD y SUMINISTRO
-- TODO: INSERT INTO LOTE_UNIDAD ...

COMMIT;
