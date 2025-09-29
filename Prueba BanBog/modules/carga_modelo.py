from pathlib import Path
import pandas as pd
import sqlite3
import modules.utilidades as ut


def cargar_modelo(conn: sqlite3.Connection, sp_cargamodelo_sql: Path
                  ) -> tuple[pd.DataFrame, pd.DataFrame, pd.DataFrame, pd.DataFrame]:
   
    ut.run_sql_file(conn, sp_cargamodelo_sql)
    df_ft = ut.read_df(conn, "SELECT * FROM F_Transacciones")
    df_rej = ut.read_df(conn, "SELECT * FROM Rechazos_Transacciones")
    df_max = ut.read_df(conn, "SELECT * FROM Max_Ids")
    df_vmc = ut.read_df(conn, "SELECT * FROM V_Movimientos_Clientes")
    return df_ft, df_rej, df_max, df_vmc
