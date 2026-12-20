-- ============================================================
-- RECURSIVE CTE + INDEX OPTIMIZATION
-- ============================================================

-- 1. Recursive CTE: find all descendants of a supplier
WITH RECURSIVE supplier_tree AS (
    -- Base case: start with the root supplier
    SELECT supplier_id, supplier_name, parent_id, 1 AS level
    FROM silver.suppliers
    WHERE parent_id IS NULL

    UNION ALL

    -- Recursive case: find children
    SELECT s.supplier_id, s.supplier_name, s.parent_id, st.level + 1
    FROM silver.suppliers s
    JOIN supplier_tree st ON s.parent_id = st.supplier_id
)
SELECT supplier_id, supplier_name, level
FROM supplier_tree
ORDER BY level, supplier_name;

-- 2. Before index — EXPLAIN ANALYZE
EXPLAIN (ANALYZE, BUFFERS)
SELECT s.supplier_id, s.supplier_name
FROM silver.suppliers s
WHERE s.parent_id = '00000000-0000-0000-0000-000000000001';

-- 3. Create composite index
CREATE INDEX IF NOT EXISTS idx_suppliers_parent ON silver.suppliers (parent_id);

-- 4. After index — EXPLAIN ANALYZE
-- Should show Index Scan instead of Seq Scan
EXPLAIN (ANALYZE, BUFFERS)
SELECT s.supplier_id, s.supplier_name
FROM silver.suppliers s
WHERE s.parent_id = '00000000-0000-0000-0000-000000000001';

-- 5. Composite index for the join
CREATE INDEX IF NOT EXISTS idx_suppliers_parent_id ON silver.suppliers (parent_id, supplier_id);