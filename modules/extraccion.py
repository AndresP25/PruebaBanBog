from pathlib import Path
import pandas as pd


def extract_csv(csv_path: Path) -> pd.DataFrame:

    df = pd.read_csv(csv_path)
    # normaliza columnas esperadas
    df = df.rename(columns={
        "id_transaccion": "Transaccion_Id",
        "cliente_id": "Cliente_Id",
        "fecha": "Fecha",
        "monto": "Monto",
        "tipo": "Tipo",
    })

    return df