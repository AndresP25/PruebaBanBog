from pathlib import Path
import pandas as pd
import sqlite3
import modules.utilidades as ut


def load_stage(conn: sqlite3.Connection, df_stage: pd.DataFrame) -> tuple[pd.DataFrame,pd.DataFrame]:
   
    df_stage.to_sql("Stage_Transacciones", conn, if_exists="replace", index=False)
    df_stage = ut.read_df(conn, "SELECT * FROM Stage_Transacciones")
    df_vt = ut.read_df(conn, "SELECT * FROM V_Transformaciones")
    return (df_stage,df_vt)
            