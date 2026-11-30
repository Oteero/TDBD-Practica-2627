-- ============================================================================
-- Hito 2 - Practica TDBD 2026/27 - Grupo 11
-- Script DML (Insercion): Poblacion de la instancia de prueba (Oracle SQL)
-- ============================================================================

-- 1. COMUNIDAD_AUTONOMA
INSERT INTO COMUNIDAD_AUTONOMA VALUES ('CYL', 'Castilla y Leon');
INSERT INTO COMUNIDAD_AUTONOMA VALUES ('MAD', 'Comunidad de Madrid');
INSERT INTO COMUNIDAD_AUTONOMA VALUES ('CAT', 'Cataluna');

-- 2. PERSONA y subtipos
INSERT INTO PERSONA VALUES ('11111111A', 'Dra. Elena Ruiz Sanz',   'elena.ruiz@hcuva.es / 983111001');
INSERT INTO PERSONA VALUES ('22222222B', 'Dr. Carlos Perez Gil',   'carlos.perez@hmadrid.es / 910222002');
INSERT INTO PERSONA VALUES ('33333333C', 'Laura Gomez Martin',     'laura.gomez@abdcde.es / 983333003');
INSERT INTO PERSONA VALUES ('44444444D', 'Marcos Diaz Lopez',      'marcos.diaz@dist02.es / 910444004');
INSERT INTO PERSONA VALUES ('55555555E', 'Dr. Javier Vega Alonso', 'j.vega@clinica.es / 600555005');

INSERT INTO RESPONSABLE_HOSPITAL VALUES ('11111111A');
INSERT INTO RESPONSABLE_HOSPITAL VALUES ('22222222B');

INSERT INTO TECNICO_RESPONSABLE VALUES ('33333333C', 'Licenciada en Farmacia');
INSERT INTO TECNICO_RESPONSABLE VALUES ('44444444D', 'Graduado en Ingenieria Biomedica');

INSERT INTO PROFESIONAL_RECEPTOR VALUES ('55555555E', 'Medico Especialista en Cirugia');

-- 3. ENTIDAD y especializaciones
INSERT INTO ENTIDAD VALUES ('HOSP01', 'Hospital Clinico Universitario Valladolid', 'Av. Ramon y Cajal 3, Valladolid', 'contacto@hcuv.es', 'CYL');
INSERT INTO ENTIDAD VALUES ('HOSP02', 'Hospital General Madrid Centro', 'C/ Alcala 100, Madrid', 'info@hgm.es', 'MAD');
INSERT INTO ENTIDAD VALUES ('ABDCDE', 'Distribuciones Medicas ABDCDE S.L.', 'Pol. San Cristobal 12, Valladolid', 'ventas@abdcde.es', 'CYL');
INSERT INTO ENTIDAD VALUES ('DIST02', 'Suministros Sanitarios Centro S.A.', 'Av. America 45, Madrid', 'info@dist02.es', 'MAD');
INSERT INTO ENTIDAD VALUES ('FARM01', 'Farmacia Plaza Mayor', 'Plaza Mayor 8, Valladolid', 'farmacia@plazamayor.es', 'CYL');
INSERT INTO ENTIDAD VALUES ('FABM01', 'Ortopedia a Medida Iberica S.L.', 'C/ Serrano 20, Madrid', 'ortopedia@iberica.es', 'MAD');

INSERT INTO HOSPITAL VALUES (
    'HOSP01', TO_DATE('2024-01-15', 'YYYY-MM-DD'), NULL,
    'Declaracion art. 5.5.e UE 2017/745 firmada', 'Doc. tecnica ref. HCUV-2024-01', '11111111A'
);
INSERT INTO HOSPITAL VALUES (
    'HOSP02', TO_DATE('2024-06-01', 'YYYY-MM-DD'), NULL,
    'Declaracion art. 5.5.e UE 2017/745 firmada', 'Doc. tecnica ref. HGM-2024-02', '22222222B'
);

INSERT INTO AGENTE_ECONOMICO VALUES ('ABDCDE', 'DISTRIBUIDOR', NULL);
INSERT INTO AGENTE_ECONOMICO VALUES ('DIST02', 'DISTRIBUIDOR', NULL);
INSERT INTO AGENTE_ECONOMICO VALUES ('FARM01', 'FARMACIA',     NULL);
INSERT INTO AGENTE_ECONOMICO VALUES ('FABM01', 'FABRICANTE',   NULL);

INSERT INTO RESPONSABLE_A_MEDIDA VALUES (
    'FABM01', 'FABRICANTE', TO_DATE('2023-05-10', 'YYYY-MM-DD'), NULL
);

INSERT INTO DISTRIBUIDOR_VENDEDOR VALUES ('ABDCDE', TO_DATE('2023-04-01', 'YYYY-MM-DD'), 'N', '33333333C');
INSERT INTO DISTRIBUIDOR_VENDEDOR VALUES ('DIST02', TO_DATE('2023-07-20', 'YYYY-MM-DD'), 'N', '44444444D');
INSERT INTO DISTRIBUIDOR_VENDEDOR VALUES ('FARM01', TO_DATE('2023-09-01', 'YYYY-MM-DD'), 'S', NULL);

-- 4. ESTABLECIMIENTO_ALMACEN
INSERT INTO ESTABLECIMIENTO_ALMACEN VALUES ('EST-01', 'Pol. San Cristobal 12, Valladolid', 'ALMACEN', 'Productos en serie', TO_DATE('2023-04-05', 'YYYY-MM-DD'), 'ABDCDE', 'CYL');
INSERT INTO ESTABLECIMIENTO_ALMACEN VALUES ('EST-02', 'C/ Alcala 210, Madrid',             'ALMACEN', 'Productos en serie', TO_DATE('2023-04-10', 'YYYY-MM-DD'), 'ABDCDE', 'MAD');
INSERT INTO ESTABLECIMIENTO_ALMACEN VALUES ('EST-03', 'Av. Diagonal 400, Barcelona',       'ALMACEN', 'Productos en serie', TO_DATE('2023-04-15', 'YYYY-MM-DD'), 'ABDCDE', 'CAT');
INSERT INTO ESTABLECIMIENTO_ALMACEN VALUES ('EST-04', 'Av. America 45, Madrid',            'ALMACEN', 'Implantes',          TO_DATE('2023-07-25', 'YYYY-MM-DD'), 'DIST02', 'MAD');
INSERT INTO ESTABLECIMIENTO_ALMACEN VALUES ('EST-05', 'Plaza Mayor 8, Valladolid',         'PUNTO_VENTA', 'Uso comun',      TO_DATE('2023-09-05', 'YYYY-MM-DD'), 'FARM01', 'CYL');

-- 5. ORGANISMO_NOTIFICADO y CERTIFICADO_CONFORMIDAD
INSERT INTO ORGANISMO_NOTIFICADO VALUES ('ON0318', 'Centro Nacional de Certificacion de Productos Sanitarios');
INSERT INTO CERTIFICADO_CONFORMIDAD VALUES ('CERT-2026-001', TO_DATE('2026-01-10', 'YYYY-MM-DD'), 'VIGENTE', 'ON0318');

-- 6. PRODUCTO_SANITARIO y subtipos
INSERT INTO PRODUCTO_SANITARIO VALUES ('P01', 'Ferula Intrahospitalaria HCUV', 'FH-01', 'Ortopedia',  'I',   'N', 'N');
INSERT INTO PRODUCTO_SANITARIO VALUES ('P02', 'Jeringa Esteril 5ml',           'JE-5',  'Consumible', 'IIa', 'N', 'N');
INSERT INTO PRODUCTO_SANITARIO VALUES ('P03', 'Protesis Valvular Cardiaca',    'PVC-3', 'Cardiologia','III', 'S', 'S');
INSERT INTO PRODUCTO_SANITARIO VALUES ('P04', 'Implante Craneal PEEK',         'ICP-M', 'Neurocirugia','III','S', 'S');
INSERT INTO PRODUCTO_SANITARIO VALUES ('P05', 'Aposito Hidrocoloide 10x10',    'AH-10', 'Curas',      'I',   'N', 'N');

INSERT INTO PRODUCTO_HOSPITALARIO VALUES ('P01', 'HOSP01');

INSERT INTO PRODUCTO_SERIE VALUES ('P02', 'UDI-P02');
INSERT INTO PRODUCTO_SERIE VALUES ('P03', 'UDI-P03');
INSERT INTO PRODUCTO_SERIE VALUES ('P05', 'UDI-P05');

INSERT INTO PRODUCTO_A_MEDIDA VALUES ('P04', 'MED-004', 'Implante craneal adaptado por TAC 3D', 'FABM01', 'CERT-2026-001');

-- 7. COMERCIALIZAR
INSERT INTO COMERCIALIZAR VALUES (
    'ABDCDE', 'P02', 'Jeringa Esteril ABDCDE', 'Etiqueta ES v1', 'Manual ES v1',
    TO_DATE('2024-02-01', 'YYYY-MM-DD'), TO_DATE('2026-02-01', 'YYYY-MM-DD'), NULL, 'ACTIVO'
);
INSERT INTO COMERCIALIZAR VALUES (
    'ABDCDE', 'P05', 'Aposito Hidrocoloide ABDCDE', 'Etiqueta ES v2', 'Manual ES v2',
    TO_DATE('2024-03-15', 'YYYY-MM-DD'), TO_DATE('2026-03-15', 'YYYY-MM-DD'), NULL, 'ACTIVO'
);
INSERT INTO COMERCIALIZAR VALUES (
    'DIST02', 'P03', 'Valvula Cardiaca Centro', 'Etiqueta ES v1', 'Manual ES v1',
    TO_DATE('2025-01-10', 'YYYY-MM-DD'), TO_DATE('2026-01-10', 'YYYY-MM-DD'), NULL, 'ACTIVO'
);

-- 8. LOTE_UNIDAD y SUMINISTRO
INSERT INTO LOTE_UNIDAD VALUES ('P02', 'LOT-001', NULL);
INSERT INTO LOTE_UNIDAD VALUES ('P03', 'SER-999', 'UDI-COMPLETO-P03-999');

INSERT INTO SUMINISTRO VALUES (
    'SUM-001', TO_DATE('2026-05-01', 'YYYY-MM-DD'), 'P03', 'SER-999', 'DIST02', 'HOSP01', NULL
);
INSERT INTO SUMINISTRO VALUES (
    'SUM-002', TO_DATE('2026-05-15', 'YYYY-MM-DD'), 'P03', 'SER-999', 'DIST02', NULL, '55555555E'
);

COMMIT;
