BEGIN;
--Creamos la tabla si no existe.
CREATE TABLE IF NOT EXISTS Max_Ids (
    Nombre_tabla TEXT PRIMARY KEY,
    MaxId INTEGER 
);
COMMIT;
