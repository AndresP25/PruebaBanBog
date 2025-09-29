from pathlib import Path
import pandas as pd
import sqlite3
import modules.utilidades as ut

def init_estructuras(conn: sqlite3.Connection,
                     init_clientes_sql: Path,
                     init_transacciones_sql: Path,
                     init_maxids_sql: Path,
                     init_destino_sql: Path) -> pd.DataFrame:

    ut.run_sql_file(conn, init_clientes_sql)
    ut.run_sql_file(conn, init_maxids_sql)
    ut.run_sql_file(conn, init_destino_sql) 
    ut.run_sql_file(conn, init_transacciones_sql)
    return ut.read_df(conn, "SELECT * FROM D_Clientes")

def init_vistas(conn: sqlite3.Connection,
                 vista_transformaciones_sql: Path,
                 vista_movs_cliente_sql: Path):
    
    ut.run_sql_file(conn, vista_transformaciones_sql)
    ut.run_sql_file(conn, vista_movs_cliente_sql)
    
    