-- ============================================================
-- SILVER LAYER — 3NF, constraints, upserts
-- ============================================================
CREATE SCHEMA IF NOT EXISTS silver;

DROP TABLE IF EXISTS silver.shipment_outbox CASCADE;
DROP TABLE IF EXISTS silver.shipments CASCADE;
DROP TABLE IF EXISTS silver.suppliers CASCADE;

-- Suppliers — parent-child hierarchy (self-referencing FK)
CREATE TABLE silver.suppliers (
    supplier_id     UUID PRIMARY KEY,
    supplier_name   TEXT NOT NULL,
    parent_id UUID REFERENCES silver.suppliers(supplier_id) DEFERRABLE INITIALLY DEFERRED,
    country         TEXT NOT NULL,
    contact_email   TEXT NOT NULL UNIQUE,
    updated_at      TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- Shipments — operational facts
CREATE TABLE silver.shipments (
    shipment_id     UUID PRIMARY KEY,
    supplier_id     UUID NOT NULL REFERENCES silver.suppliers(supplier_id),
    order_date      DATE NOT NULL,
    promised_date   DATE NOT NULL,
    actual_date     DATE,
    weight_kg       NUMERIC(10,2) NOT NULL CHECK (weight_kg > 0),
    status          TEXT NOT NULL CHECK (status IN ('delivered', 'in_transit', 'delayed')),
    updated_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
    CONSTRAINT chk_dates CHECK (promised_date >= order_date),
    CONSTRAINT chk_actual_after_order CHECK (actual_date IS NULL OR actual_date >= order_date)
);

CREATE INDEX idx_shipments_supplier ON silver.shipments (supplier_id);
CREATE INDEX idx_shipments_status   ON silver.shipments (status);
CREATE INDEX idx_shipments_dates    ON silver.shipments (order_date, promised_date);

-- Outbox — journal of every change (for downstream processing)
CREATE TABLE silver.shipment_outbox (
    id              BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    shipment_id     UUID NOT NULL,
    operation       TEXT NOT NULL CHECK (operation IN ('INSERT', 'UPDATE')),
    changed_at      TIMESTAMPTZ NOT NULL DEFAULT now()
);