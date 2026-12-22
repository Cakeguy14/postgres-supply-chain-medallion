import os
import time
from pathlib import Path
import pandas as pd
from sqlalchemy import create_engine
from dotenv import load_dotenv

# Load .env from the project root
load_dotenv(Path(__file__).resolve().parent.parent / ".env")

engine = create_engine(
    f"postgresql+psycopg2://{os.getenv('POSTGRES_USER')}:{os.getenv('POSTGRES_PASSWORD')}"
    f"@{os.getenv('POSTGRES_HOST')}:{os.getenv('POSTGRES_PORT')}/{os.getenv('POSTGRES_DB')}"
)

def benchmark(df: pd.DataFrame):
    """Compare CSV vs Parquet size and read speed."""
    csv_path = "data/gold/supplier_reliability.csv"
    parquet_path = "data/gold/supplier_reliability.parquet"

    t0 = time.time()
    df.to_csv(csv_path, index=False)
    csv_write = time.time() - t0

    t0 = time.time()
    df.to_parquet(parquet_path, index=False)
    parquet_write = time.time() - t0

    t0 = time.time()
    _ = pd.read_csv(csv_path)
    csv_read = time.time() - t0

    t0 = time.time()
    _ = pd.read_parquet(parquet_path)
    parquet_read = time.time() - t0

    print(f"CSV:     size={os.path.getsize(csv_path):>8} bytes  write={csv_write*1000:>6.1f}ms  read={csv_read*1000:>6.1f}ms")
    print(f"Parquet: size={os.path.getsize(parquet_path):>8} bytes  write={parquet_write*1000:>6.1f}ms  read={parquet_read*1000:>6.1f}ms")

if __name__ == "__main__":
    df = pd.read_sql("SELECT * FROM gold.supplier_reliability", engine)
    benchmark(df)