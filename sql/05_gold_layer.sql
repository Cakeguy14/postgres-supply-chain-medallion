-- ============================================================
-- GOLD LAYER — materialized views for analytics
-- ============================================================
CREATE SCHEMA IF NOT EXISTS gold;

DROP MATERIALIZED VIEW IF EXISTS gold.supplier_reliability CASCADE;

CREATE MATERIALIZED VIEW gold.supplier_reliability AS
SELECT 
    s.supplier_id,
    sup.supplier_name,
    COUNT(s.shipment_id) AS total_shipments,
    COUNT(CASE WHEN s.status = 'delayed' THEN 1 END) AS delayed_count,
    ROUND(
        100.0 * COUNT(CASE WHEN s.status = 'delayed' THEN 1 END)
        / NULLIF(COUNT(s.shipment_id), 0)
    , 2) AS delayed_pct,
    ROUND(AVG(s.actual_date - s.promised_date), 2) AS avg_delay_days
FROM silver.shipments s
JOIN silver.suppliers sup ON sup.supplier_id = s.supplier_id
GROUP BY s.supplier_id, sup.supplier_name;

-- Unique index — REQUIRED for CONCURRENTLY refresh
CREATE UNIQUE INDEX idx_supplier_reliability_pk 
    ON gold.supplier_reliability (supplier_id);

-- Refresh without blocking readers
REFRESH MATERIALIZED VIEW CONCURRENTLY gold.supplier_reliability;

-- Query the gold view
SELECT * FROM gold.supplier_reliability
ORDER BY delayed_pct DESC;