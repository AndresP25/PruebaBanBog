
BEGIN;

--Creamos la tabla de hechos si no existe.
CREATE TABLE IF NOT EXISTS F_Transacciones (
    Sk_Transaccion INTEGER PRIMARY KEY,
    Cliente_Id INTEGER REFERENCES D_Clientes(Cliente_id),
    Transaccion_Id INTEGER,
    Fecha_Transaccion DATE,
    Tipo TEXT,
    Cv_Monto FLOAT,
    Lote_Load INTEGER,
    Lote_Update INTEGER,
    Severidad INTEGER
);


--Creamos el Max Id de la tabla
INSERT INTO Max_Ids (Nombre_Tabla,MaxId)
VALUES ('F_Transacciones',0)
ON CONFLICT(Nombre_Tabla) DO NOTHING;

COMMIT;

