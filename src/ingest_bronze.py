import os
import psycopg2
from dotenv import load_dotenv
import pandas as pd


load_dotenv()

conn = psycopg2.connect(
    host=os.getenv("POSTGRES_HOST"),
    port=os.getenv("POSTGRES_PORT"),
    user=os.getenv("POSTGRES_USER"),
    password=os.getenv("POSTGRES_PASSWORD"),
    dbname=os.getenv("POSTGRES_DB"),        # ← fixed: dbname, not db
)

cur = conn.cursor()

def ingest_file(path: str, table: str, columns: list):   # ← fixed: list
    df = pd.read_csv(path, dtype=str)
    placeholders = ",".join(["%s"] * (len(columns) + 1))  # ← fixed: list * N
    cols = ",".join(columns + ["_source_file"])           # ← fixed: _source_file
    sql = f"INSERT INTO {table} ({cols}) VALUES ({placeholders})"  # ← fixed: parens
    for _, row in df.iterrows():
        cur.execute(sql, list(row.values) + [os.path.basename(path)])
    conn.commit()
    print(f"Loaded {len(df)} rows from {path} into {table}")

if __name__ == "__main__":
    ingest_file(
        "data/raw/shipments.csv",
        "bronze.raw_shipments",
        ["shipment_id", "supplier_id", "order_date", "promised_date",
         "actual_date", "weight_kg", "status"]
    )
    ingest_file(
        "data/raw/suppliers.csv",
        "bronze.raw_suppliers",
        ["supplier_id", "supplier_name", "parent_id", "country", "contact_email"]
    )