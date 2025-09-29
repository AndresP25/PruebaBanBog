import sqlite3
from pathlib import Path
import pandas as pd

def run_sql_file(conn: sqlite3.Connection, path: Path):
    # Ejecuta un archivo .sql completo dentro de la conexión.
    sql = path.read_text(encoding="utf-8")
    conn.executescript(sql)

def read_df(conn: sqlite3.Connection, query: str) -> pd.DataFrame:
    # Lee un DataFrame desde una consulta SQL.
    return pd.read_sql_query(query, conn)