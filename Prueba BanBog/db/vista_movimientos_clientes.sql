BEGIN;

DROP VIEW IF EXISTS V_Movimientos_Clientes;

CREATE VIEW V_Movimientos_Clientes
AS SELECT 
    
    CLI.Nombre as Nombre_Cliente
    ,CLI.Ciudad as Ciudad_Cliente
    ,FT.Transaccion_Id
    ,FT.Fecha_Transaccion
    ,FT.Tipo
    ,FT.Cv_Monto 
    
FROM F_Transacciones FT
LEFT JOIN d_clientes CLI 
ON FT.Cliente_Id = CLI.Cliente_Id
;

COMMIT;
