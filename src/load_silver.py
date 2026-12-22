"""
Transform Bronze → Silver.
- Cast types
- Validate constraints (CHECK, FK)
- Upsert with freshness guard
- Write to outbox (journal)
"""
import os
import math
import psycopg2
from dotenv import load_dotenv

load_dotenv()

conn = psycopg2.connect(
    host=os.getenv("POSTGRES_HOST"),
    port=os.getenv("POSTGRES_PORT"),
    user=os.getenv("POSTGRES_USER"),
    password=os.getenv("POSTGRES_PASSWORD"),
    dbname=os.getenv("POSTGRES_DB"),
)
cur = conn.cursor()

def clean(v):
    if v is None:
        return None
    if isinstance(v, float) and math.isnan(v):
        return None
    if isinstance(v, str) and v.strip() in ('', 'NaN', 'nan', 'NA', 'N/A', 'null', 'NULL'):
        return None
    return v

UPSERT_SUPPLIER = """
INSERT INTO silver.suppliers
    (supplier_id, supplier_name, parent_id, country, contact_email, updated_at)
VALUES (%s, %s, %s, %s, %s, now())
ON CONFLICT (supplier_id) DO UPDATE SET
    supplier_name = EXCLUDED.supplier_name,
    parent_id     = EXCLUDED.parent_id,
    country       = EXCLUDED.country,
    contact_email = EXCLUDED.contact_email,
    updated_at    = EXCLUDED.updated_at
WHERE silver.suppliers.updated_at < EXCLUDED.updated_at;
"""

def upsert_suppliers():
    cur.execute("""
        SELECT DISTINCT ON (supplier_id)
            supplier_id, supplier_name, parent_id, country, contact_email
        FROM bronze.raw_suppliers
        ORDER BY supplier_id, _ingested_at DESC
    """)
    rows = cur.fetchall()
    for r in rows:
        cur.execute(UPSERT_SUPPLIER, tuple(clean(v) for v in r))
    conn.commit()
    print(f"Upserted {len(rows)} suppliers")
    
UPSERT_SHIPMENT = """
INSERT INTO silver.shipments 
    (shipment_id, supplier_id, order_date, promised_date, actual_date, weight_kg, status, updated_at)
VALUES (%s, %s, %s, %s, %s, %s, %s, now())
ON CONFLICT (shipment_id) DO UPDATE SET
    supplier_id   = EXCLUDED.supplier_id,
    order_date    = EXCLUDED.order_date,
    promised_date = EXCLUDED.promised_date,
    actual_date   = EXCLUDED.actual_date,
    weight_kg     = EXCLUDED.weight_kg,
    status        = EXCLUDED.status,
    updated_at    = EXCLUDED.updated_at
WHERE silver.shipments.updated_at < EXCLUDED.updated_at;
"""

def upsert_shipments():
    cur.execute("""
        SELECT DISTINCT ON (shipment_id)
            shipment_id, supplier_id, order_date, promised_date,
            actual_date, weight_kg, status
        FROM bronze.raw_shipments
        ORDER BY shipment_id, _ingested_at DESC
    """)
    rows = cur.fetchall()
    for r in rows:
        cur.execute(UPSERT_SHIPMENT, tuple(clean(v) for v in r))
        cur.execute(
            "INSERT INTO silver.shipment_outbox (shipment_id, operation) VALUES (%s, %s)",
            (r[0], 'INSERT')
        )
    conn.commit()
    print(f"Upserted {len(rows)} shipments")

if __name__ == "__main__":
    upsert_suppliers()      # ← FIRST
    upsert_shipments()      # ← THEN