BEGIN;

DROP VIEW IF EXISTS V_Transformaciones;

CREATE VIEW V_Transformaciones
AS SELECT 
    --Campos para cargar al modelo

    --Se genera un identificador único para el registro, 
    --teniendo en cuenta los campos del order by como llaves de negocio del modelo
    CASE WHEN vt.Severidad = 2 THEN 0
         WHEN vt.Sk_Transaccion IS NULL AND vt.Severidad <> 2 
            THEN vt.MaxId + RANK()OVER(PARTITION BY (vt.Sk_Transaccion IS NULL AND vt.Severidad <> 2)
                ORDER BY vt.Transaccion_Id,vt.Cliente_Id,vt.Fecha_Transaccion asc ) 
        ELSE vt.Sk_Transaccion END  AS Sk_Transaccion
    ,vt.Nombre
    ,vt.Ciudad
    ,vt.Fecha_Registro
    ,vt.Fecha_Transaccion

    --Campos de validación
    ,vt.Severidad
    ,vt.Descripcion_Severidad
    
    --Campos para tabla de rechazos
    ,vt.Transaccion_Id
    ,vt.Cliente_Id
    ,vt.Fecha
    ,vt.Monto
    ,vt.Tipo
FROM (

    SELECT
        --Campos para cargar al modelo
        FT.Sk_Transaccion
        ,Conteo.MaxId
        ,CLI.Nombre
        ,CLI.Ciudad
        ,strftime('%Y%m%d', CLI.Fecha_Registro) as Fecha_Registro
        ,strftime('%Y%m%d', STG.Fecha) as Fecha_Transaccion
            
        --Campos de validación
        --Validamos que los campos que son parte de la llave de negocio no sean nulos.
        --Validamos que los montos no sean negativos
        --Validamos que los clientes existan en la Dimension de Clientes
        ,CASE WHEN (STG.Monto < 0) OR
                   (STG.Transaccion_Id is null) OR
                   (STG.Fecha is null) OR
                   (CLI.Cliente_Id is null)
              THEN 2 
              ELSE 1 
        END as Severidad
        ,CASE WHEN (CLI.Cliente_Id is null) THEN 'Cliente no existe, ' ELSE '' END || 
         CASE WHEN (STG.Transaccion_Id is null) THEN 'Transaccion inválida, ' ELSE '' END || 
         CASE WHEN (STG.Fecha is null) THEN 'Fecha inválida, ' ELSE '' END || 
         CASE WHEN (STG.Monto < 0) THEN 'Monto inválido, ' ELSE ''  
        END as Descripcion_Severidad

        --Campos para tabla de rechazos
        ,STG.Transaccion_Id
        ,STG.Cliente_Id
        ,STG.Fecha
        ,STG.Monto
        ,STG.Tipo

    FROM Stage_Transacciones STG

    --Tomamos el mayor identificador registrado de la tabla destino
    CROSS JOIN (SELECT MaxId FROM Max_Ids
    WHERE Nombre_Tabla = 'F_Transacciones') Conteo

    --Buscamos integridad con la dimensión de clientes
    LEFT JOIN D_Clientes CLI 
    ON STG.Cliente_Id = CLI.Cliente_Id

    --Buscamos el registro existente en la tabla destino
    LEFT JOIN F_Transacciones FT
    ON FT.Cliente_Id  = CLI.Cliente_Id
    AND FT.Transaccion_Id = STG.Transaccion_Id
    AND FT.Fecha_Transaccion = strftime('%Y%m%d', STG.Fecha)

) vt;

COMMIT;
