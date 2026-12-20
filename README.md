repo-supply-chain-medallion/
├── docker-compose.yml
├── README.md
├── .env
├── sql/
│   ├── 01_bronze_schema.sql
│   ├── 02_silver_schema_and_upserts.sql
│   ├── 03_concurrency_test.sql
│   ├── 04_recursive_and_indexes.sql
│   └── 05_gold_layer.sql
├── src/
│   ├── ingest_bronze.py
│   ├── load_silver.py
│   ├── export_gold_to_parquet.py
│   ├── feature_pipeline.py
│   └── train_model.py
├── data/
│   ├── raw/            ← bronze CSVs
│   └── gold/           ← parquet files
└── benchmarks/
    ├── explain_plans/  ← saved EXPLAIN outputs
    └── model_metrics.csv