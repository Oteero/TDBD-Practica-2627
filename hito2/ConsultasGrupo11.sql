-- ============================================================================
-- Hito 2 - Practica TDBD 2026/27 - Grupo 11
-- Script de Consultas del Enunciado (Oracle SQL)
-- ============================================================================

-- ----------------------------------------------------------------------------
-- 1. Hospitales que producen medicamentos para su uso interno, indicando
--    datos identificativos del hospital, y persona de contacto.
-- ----------------------------------------------------------------------------
SELECT e.id_entidad,
       e.nombre          AS nombre_hospital,
       e.domicilio,
       e.datos_contacto  AS contacto_hospital,
       e.cod_ccaa_sede,
       p.DNI_NIE         AS dni_responsable,
       p.nombre_completo AS persona_contacto,
       p.datos_contacto  AS contacto_responsable
  FROM HOSPITAL h
  JOIN ENTIDAD e
    ON h.id_entidad = e.id_entidad
  JOIN PERSONA p
    ON h.dni_responsable = p.DNI_NIE
 WHERE EXISTS (
           SELECT 1
             FROM PRODUCTO_HOSPITALARIO ph
            WHERE ph.id_hospital = h.id_entidad
       );

-- ----------------------------------------------------------------------------
-- 2. Productos sanitarios comercializados por el distribuidor con NIF 'ABDCDE'.
-- ----------------------------------------------------------------------------
SELECT psn.id_producto,
       psn.nombre_comercial,
       psn.modelo,
       psn.tipo_producto,
       psn.clase_riesgo,
       psr.UDI_DI,
       c.nombre_comercial_esp,
       c.estado
  FROM DISTRIBUIDOR_VENDEDOR dv
  JOIN COMERCIALIZAR c
    ON dv.id_entidad = c.id_agente
  JOIN PRODUCTO_SERIE psr
    ON c.id_producto = psr.id_producto
  JOIN PRODUCTO_SANITARIO psn
    ON psr.id_producto = psn.id_producto
 WHERE dv.id_entidad = 'ABDCDE';

-- ----------------------------------------------------------------------------
-- 3. Productos sanitarios distribuidos en todo el territorio nacional.
-- ----------------------------------------------------------------------------
SELECT psn.id_producto,
       psn.nombre_comercial,
       psn.modelo,
       psr.UDI_DI
  FROM PRODUCTO_SANITARIO psn
  JOIN PRODUCTO_SERIE psr
    ON psn.id_producto = psr.id_producto
 WHERE NOT EXISTS (
           SELECT 1
             FROM COMUNIDAD_AUTONOMA ca
            WHERE NOT EXISTS (
                      SELECT 1
                        FROM COMERCIALIZAR c
                        JOIN ESTABLECIMIENTO_ALMACEN ea
                          ON c.id_agente = ea.id_distribuidor
                       WHERE c.id_producto = psr.id_producto
                         AND c.estado = 'ACTIVO'
                         AND ea.cod_ccaa = ca.cod_ccaa
                  )
       );

-- ----------------------------------------------------------------------------
-- 4. Distribuidores que no tienen ningun producto a la venta en la
--    Comunidad Autonoma de CyL.
-- ----------------------------------------------------------------------------
SELECT dv.id_entidad,
       e.nombre AS nombre_distribuidor,
       e.domicilio
  FROM DISTRIBUIDOR_VENDEDOR dv
  JOIN ENTIDAD e
    ON dv.id_entidad = e.id_entidad
 WHERE NOT EXISTS (
           SELECT 1
             FROM COMERCIALIZAR c
             JOIN ESTABLECIMIENTO_ALMACEN ea
               ON c.id_agente = ea.id_distribuidor
             JOIN COMUNIDAD_AUTONOMA ca
               ON ea.cod_ccaa = ca.cod_ccaa
            WHERE c.id_agente = dv.id_entidad
              AND c.estado = 'ACTIVO'
              AND (UPPER(ca.cod_ccaa) = 'CYL'
                   OR UPPER(ca.nombre_ccaa) LIKE '%CASTILLA%LE%')
       );

-- ----------------------------------------------------------------------------
-- 5. Distribuidores que operan en CyL, indicando que productos distribuyen
--    y donde se comercializan.
-- ----------------------------------------------------------------------------
SELECT DISTINCT
       dv.id_entidad        AS id_distribuidor,
       e.nombre             AS nombre_distribuidor,
       psn.id_producto,
       psn.nombre_comercial AS producto,
       ca.cod_ccaa,
       ca.nombre_ccaa       AS donde_se_comercializa
  FROM DISTRIBUIDOR_VENDEDOR dv
  JOIN ENTIDAD e
    ON dv.id_entidad = e.id_entidad
  JOIN COMERCIALIZAR c
    ON dv.id_entidad = c.id_agente
  JOIN PRODUCTO_SANITARIO psn
    ON c.id_producto = psn.id_producto
  JOIN ESTABLECIMIENTO_ALMACEN ea
    ON dv.id_entidad = ea.id_distribuidor
  JOIN COMUNIDAD_AUTONOMA ca
    ON ea.cod_ccaa = ca.cod_ccaa
 WHERE c.estado = 'ACTIVO'
   AND EXISTS (
           SELECT 1
             FROM ESTABLECIMIENTO_ALMACEN ea_cyl
             JOIN COMUNIDAD_AUTONOMA ca_cyl
               ON ea_cyl.cod_ccaa = ca_cyl.cod_ccaa
            WHERE ea_cyl.id_distribuidor = dv.id_entidad
              AND (UPPER(ca_cyl.cod_ccaa) = 'CYL'
                   OR UPPER(ca_cyl.nombre_ccaa) LIKE '%CASTILLA%LE%')
       )
 ORDER BY dv.id_entidad, psn.id_producto, ca.cod_ccaa;
