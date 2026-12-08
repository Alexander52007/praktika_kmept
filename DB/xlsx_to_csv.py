from pathlib import Path

import pandas as pd

folder = Path(__file__).resolve().parent
excel_path = folder / "result.xlsx"
output = folder / "csv"
output.mkdir(exist_ok=True)

for sheet_name, df in pd.read_excel(excel_path, sheet_name=None).items():
    df.to_csv(output / f"{sheet_name}.csv", index=False, encoding="utf-8-sig")
