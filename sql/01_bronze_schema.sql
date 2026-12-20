-- ============================================================
-- BRONZE LAYER — raw, append-only ingestion
-- ============================================================
CREATE SCHEMA IF NOT EXISTS bronze;

DROP TABLE IF EXISTS bronze.raw_shipments CASCADE;
DROP TABLE IF EXISTS bronze.raw_suppliers CASCADE;

-- Raw shipments — everything as TEXT, no constraints
CREATE TABLE bronze.raw_shipments (
    _bronze_id      BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    _ingested_at    TIMESTAMPTZ NOT NULL DEFAULT now(),
    _source_file    TEXT,
    shipment_id     TEXT,
    supplier_id     TEXT,
    order_date      TEXT,
    promised_date   TEXT,
    actual_date     TEXT,
    weight_kg       TEXT,
    status          TEXT
);

-- Raw suppliers — hierarchy + contact info as TEXT
CREATE TABLE bronze.raw_suppliers (
    _bronze_id      BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    _ingested_at    TIMESTAMPTZ NOT NULL DEFAULT now(),
    _source_file    TEXT,
    supplier_id     TEXT,
    supplier_name   TEXT,
    parent_id       TEXT,
    country         TEXT,
    contact_email   TEXT
);