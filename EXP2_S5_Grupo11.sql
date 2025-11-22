-- *************************************************************************************
-- CASO 1 *************************************


SELECT
    -- Formato visual del RUT
    LPAD(
        TO_CHAR(C.NUMRUN, 'FM99G999G999') || '-' || C.DVRUN,
        12
    ) AS "Rut Cliente",

    -- Nombre capitalizado para mejor presentación
    INITCAP(
        C.PNOMBRE || ' ' || C.APPATERNO
    ) AS "Nombre Cliente",

    -- Profesión en mayúsculas para estandarizar el filtro
    UPPER(PO.NOMBRE_PROF_OFIC) AS "Profesión Cliente",

    -- Fecha con formato día-mes-año
    TO_CHAR(C.FECHA_INSCRIPCION, 'DD-MM-YYYY') AS "Fecha de Inscripción",

    -- Dirección con formato capitalizado
    INITCAP(C.DIRECCION) AS "Dirección Cliente"

FROM CLIENTE C

    -- Relación con la profesión del cliente
    JOIN PROFESION_OFICIO PO
        ON C.COD_PROF_OFIC = PO.COD_PROF_OFIC

    -- Relación con el tipo de cliente
    JOIN TIPO_CLIENTE TC
        ON C.COD_TIPO_CLIENTE = TC.COD_TIPO_CLIENTE

WHERE
    -- Filtro por profesiones específicas
    UPPER(PO.NOMBRE_PROF_OFIC) IN ('CONTADOR', 'VENDEDOR')

    -- Tipo de cliente requerido según condición del caso
    AND UPPER(TC.NOMBRE_TIPO_CLIENTE) = 'TRABAJADORES DEPENDIENTES'

    -- Año de inscripción mayor al promedio del total
    AND EXTRACT(YEAR FROM C.FECHA_INSCRIPCION) >
        (
            SELECT ROUND(AVG(EXTRACT(YEAR FROM FECHA_INSCRIPCION)))
            FROM CLIENTE
        )

ORDER BY
    C.NUMRUN ASC;
    
    
-- *************************************************************************************
-- CASO 2 *************************************

DROP TABLE clientes_cupos_compra CASCADE CONSTRAINTS;

CREATE TABLE clientes_cupos_compra AS
SELECT 
    -- RUT concatenado en un solo campo
    c.numrun || '-' || c.dvrun AS "RUT_CLIENTE",

    -- Cálculo de edad considerando solo el año
    EXTRACT(YEAR FROM SYSDATE) - EXTRACT(YEAR FROM c.fecha_nacimiento) AS "EDAD",

    -- Cupo disponible con formato monetario
    TO_CHAR(tc.cupo_disp_compra, '$99g999g999', 'NLS_NUMERIC_CHARACTERS=,.') AS "CUPO_DISPONIBLE_COMPRA",

    -- Tipo de cliente en mayúsculas para estandarizar
    UPPER(tipo.nombre_tipo_cliente) AS "TIPO_CLIENTE"

FROM 
    TARJETA_CLIENTE tc
    INNER JOIN CLIENTE c ON tc.numrun = c.numrun
    INNER JOIN TIPO_CLIENTE tipo ON c.cod_tipo_cliente = tipo.cod_tipo_cliente

WHERE 
    -- Se seleccionan solo los clientes cuyo cupo es igual al máximo del año anterior
    tc.cupo_disp_compra >= (
        SELECT MAX(cupo_disp_compra)
        FROM TARJETA_CLIENTE
        WHERE EXTRACT(YEAR FROM fecha_solic_tarjeta) = EXTRACT(YEAR FROM SYSDATE) - 1
    )

ORDER BY 
    -- Orden por edad ascendente
    (EXTRACT(YEAR FROM SYSDATE) - EXTRACT(YEAR FROM c.fecha_nacimiento)) ASC;

-- Visualización de los datos generados
SELECT * FROM clientes_cupos_compra;