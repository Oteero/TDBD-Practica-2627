-- ============================================================================
-- Hito 2 - Practica TDBD 2026/27 - Grupo 11
-- Script DML: Resolucion de 3 transacciones propuestas en el Hito 1 (Oracle SQL)
-- ============================================================================

-- ----------------------------------------------------------------------------
-- Transaccion seleccionada 1: T2 - Inscripcion y actualizacion anual en el
-- Registro de Comercializacion (Art. 18)
-- ----------------------------------------------------------------------------
INSERT INTO COMERCIALIZAR (
    id_agente, id_producto, nombre_comercial_esp, etiquetado, instrucciones_uso,
    fecha_inicio_com, fecha_ult_actualizacion, fecha_cese_com, estado
) VALUES (
    'DIST02', 'P05', 'Aposito Centro 10x10', 'Etiqueta ES Centro', 'Manual ES Centro',
    TO_DATE('2026-06-01', 'YYYY-MM-DD'), TO_DATE('2026-06-01', 'YYYY-MM-DD'), NULL, 'ACTIVO'
);

UPDATE COMERCIALIZAR
   SET fecha_ult_actualizacion = TO_DATE('2026-11-30', 'YYYY-MM-DD')
 WHERE id_agente = 'ABDCDE'
   AND id_producto = 'P02';

COMMIT;

-- ----------------------------------------------------------------------------
-- Transaccion seleccionada 2: T3 - Registro de envio/suministro para
-- trazabilidad (Art. 19)
-- ----------------------------------------------------------------------------
INSERT INTO LOTE_UNIDAD (id_producto, num_serie_lote, UDI_completo)
VALUES ('P02', 'LOT-002', NULL);

INSERT INTO SUMINISTRO (
    id_suministro, fecha_entrega, id_producto, num_serie_lote,
    id_proveedor, id_entidad_receptora, dni_profesional_receptor
) VALUES (
    'SUM-003', TO_DATE('2026-06-10', 'YYYY-MM-DD'), 'P02', 'LOT-002',
    'ABDCDE', 'FARM01', NULL
);

COMMIT;

-- ----------------------------------------------------------------------------
-- Transaccion seleccionada 3: T4 - Consulta de cadena de trazabilidad de un
-- lote dado su UDI-DI y numero de serie/lote (Art. 19)
-- ----------------------------------------------------------------------------
SELECT s.id_suministro,
       s.fecha_entrega,
       ps.UDI_DI,
       lu.num_serie_lote,
       lu.UDI_completo,
       ep.nombre AS proveedor,
       COALESCE(er.nombre, pr.nombre_completo) AS receptor,
       CASE
           WHEN s.id_entidad_receptora IS NOT NULL THEN 'ENTIDAD'
           ELSE 'PROFESIONAL'
       END AS tipo_receptor
  FROM SUMINISTRO s
  JOIN LOTE_UNIDAD lu
    ON s.id_producto = lu.id_producto AND s.num_serie_lote = lu.num_serie_lote
  JOIN PRODUCTO_SERIE ps
    ON lu.id_producto = ps.id_producto
  JOIN ENTIDAD ep
    ON s.id_proveedor = ep.id_entidad
  LEFT JOIN ENTIDAD er
    ON s.id_entidad_receptora = er.id_entidad
  LEFT JOIN PERSONA pr
    ON s.dni_profesional_receptor = pr.DNI_NIE
 WHERE ps.UDI_DI = 'UDI-P03'
   AND lu.num_serie_lote = 'SER-999'
 ORDER BY s.fecha_entrega ASC, s.id_suministro ASC;
