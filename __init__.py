import sqlite3
from pathlib import Path
import pandas as pd
import modules.utilidades as ut
import modules.extraccion as ex
import modules.crea_estructuras as cenv
import modules.carga_modelo as cm
import modules.carga_stage as cstg

# Orquestación 
def run_pipeline(
    db_path: Path,
    csv_path: Path,
    init_clientes_sql: Path,
    init_transacciones_sql: Path,
    init_maxids_sql: Path,
    init_destino_sql: Path,
    vista_transformaciones_sql: Path,
    vista_movs_cliente_sql: Path,
    sp_cargamodelo_sql: Path,
    export_movs_csv: Path,
) -> dict[str, pd.DataFrame]:
    # Corre todo el ETL y devuelve un dict de DataFrames.

    with sqlite3.connect(db_path) as conn:
        
        # Init estructuras y vistas
        df_clientes = cenv.init_estructuras(conn, init_clientes_sql, init_transacciones_sql, init_maxids_sql, init_destino_sql)
        cenv.init_vistas(conn, vista_movs_cliente_sql, vista_transformaciones_sql )
        
        # Extracción
        df_transacciones = ex.extract_csv(csv_path)

        # Carga a stage
        df_stage,df_vt = cstg.load_stage(conn, df_transacciones)

        # Carga a modelo: F_Transacciones, rechazos, actualización de Max_Ids
        df_ft, df_rej, df_maxids, df_vmc = cm.cargar_modelo(conn, sp_cargamodelo_sql)


    # Crea movimientos_clientes.csv
    df_vmc.to_csv(export_movs_csv, index=False)

    return {
        "D_Clientes": df_clientes,
        "Stage_Transacciones": df_stage,
        "V_Transformaciones": df_vt,
        "F_Transacciones": df_ft,
        "Rechazos_Transacciones": df_rej,
        "Max_Ids": df_maxids,
        "V_Movimientos_Clientes": df_vmc,
    }

# Ejecución principal
if __name__ == "__main__":
    base = Path(".")
    dfs = run_pipeline(
        db_path = base / "db/db.db",
        csv_path = base / "source/transacciones.csv",
        init_clientes_sql = base / "db/init_clientes.sql",
        init_transacciones_sql = base / "db/init_transacciones.sql",
        init_maxids_sql = base / "db/init_maxids.sql",
        init_destino_sql = base / "db/init_destino.sql",
        vista_transformaciones_sql = base / "db/vista_transformaciones.sql",
        vista_movs_cliente_sql = base / "db/vista_movimientos_clientes.sql",
        sp_cargamodelo_sql = base / "db/sp_cargamodelo.sql",
        export_movs_csv = base / "movimientos_clientes.csv",
    )

    # Muestra resultados
    print("\nVisualización de estructuras obtenidas")
    for k, v in dfs.items():
        print(f"\n{k}")
        print(v.head())
    print("\nDatos cargados exitosamente.")
