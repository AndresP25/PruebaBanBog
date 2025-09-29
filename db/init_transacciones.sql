
BEGIN;

--Creamos la tabla Stage si no existe.
CREATE TABLE IF NOT EXISTS Stage_Transacciones (
    Transaccion_Id INTEGER PRIMARY KEY,
    Cliente_Id INTEGER REFERENCES D_Clientes(Cliente_Id),
    Fecha DATE,
    Monto FLOAT,
    Tipo TEXT
);


--Creamos la tabla Stage si no existe.
CREATE TABLE IF NOT EXISTS Rechazos_Transacciones (
    Transaccion_Id INTEGER PRIMARY KEY,
    Cliente_Id INTEGER REFERENCES D_Clientes(Cliente_Id),
    Fecha DATE,
    Monto FLOAT,
    Tipo TEXT,
    Severidad INTEGER,
    Descripcion_Severidad TEXT

);
        
COMMIT;

