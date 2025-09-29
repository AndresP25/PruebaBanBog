
BEGIN;

--Creamos la Dimensión de Clientes si no existe.
CREATE TABLE IF NOT EXISTS D_Clientes (
    Cliente_Id INTEGER PRIMARY KEY,
    Nombre TEXT,
    Ciudad TEXT,
    Fecha_Registro DATE 
);

--Insertamos o remplazamos los datos de prueba
INSERT OR REPLACE INTO D_Clientes (Cliente_Id, Nombre, Ciudad, Fecha_Registro) VALUES
(1, 'Ana Torres', 'Bogotá', '2024-03-01'),
(2, 'Juan Pérez', 'Medellín', '2023-12-15'),
(3, 'Carlos López', 'Cali', '2024-01-20');

COMMIT;

