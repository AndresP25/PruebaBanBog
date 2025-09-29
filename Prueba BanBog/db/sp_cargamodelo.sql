BEGIN;

-- Insertamos en la tabla de hechos los registros que cumplieron con las reglas de validación
-- Actualizamos los registros que ya se encuentren en la tabla destino
INSERT INTO F_Transacciones (
    Sk_Transaccion
    ,Cliente_Id
    ,Transaccion_Id
    ,Fecha_Transaccion
    ,Tipo
    ,Cv_Monto
    ,Lote_Load
    ,Lote_Update
    ,Severidad
)
    SELECT 
        Sk_Transaccion
        ,Cliente_Id
        ,Transaccion_Id
        ,Fecha_Transaccion
        ,Tipo
        ,Monto
        ,(SELECT strftime('%y', 'now')||strftime('%m', 'now')||strftime('%d', 'now')
            ||(cast(strftime('%H', 'now') as integer)+cast(strftime('%M', 'now')as integer)
                +cast(strftime('%S', 'now')as integer))) as Lote_Load
        ,NULL as Lote_Update
        ,Severidad
    FROM V_Transformaciones Vstg
    WHERE Vstg.Severidad = 1
ON CONFLICT(Sk_Transaccion) DO UPDATE SET
  Tipo = excluded.Tipo,
  Cv_Monto = excluded.Cv_Monto,
  Lote_Update = (SELECT strftime('%y', 'now')||strftime('%m', 'now')||strftime('%d', 'now')
                    ||(cast(strftime('%H', 'now') as integer)+cast(strftime('%M', 'now')as integer)
                        +cast(strftime('%S', 'now')as integer)));



-- Insertamos en la tabla de reachazos los registros que no cumplieron con las reglas de validación
-- Actualizamos los registros que ya se encuentren en la tabla
INSERT INTO Rechazos_Transacciones (
    Transaccion_Id
    ,Cliente_Id
    ,Fecha
    ,Monto
    ,Tipo
    ,Severidad
    ,Descripcion_Severidad
)
    SELECT 
        Transaccion_Id
        ,Cliente_Id
        ,Fecha
        ,Monto
        ,Tipo
        ,Severidad
        ,Descripcion_Severidad
    FROM V_Transformaciones Vstg
    WHERE Vstg.Severidad = 2
ON CONFLICT(Transaccion_Id) DO UPDATE SET
  Tipo = excluded.Tipo,
  Monto = excluded.Monto,
  Severidad = excluded.Severidad,
  Descripcion_Severidad = excluded.Descripcion_Severidad;


DELETE FROM Stage_Transacciones;

UPDATE Max_Ids
SET MaxId = (SELECT MAX(Sk_Transaccion) FROM F_Transacciones) 
WHERE Nombre_Tabla = 'F_Transacciones';

COMMIT;