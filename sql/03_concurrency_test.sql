-- ============================================================
-- CONCURRENCY TEST — FOR UPDATE SKIP LOCKED
-- ============================================================
-- Simulate 2 workers processing the outbox simultaneously.
-- Each worker grabs a row and locks it; the other SKIPS it.
--
-- RUN IN TWO SEPARATE SESSIONS (e.g., two psql tabs):
--   SESSION 1: BEGIN; SELECT ... FOR UPDATE SKIP LOCKED LIMIT 1;
--   SESSION 2: BEGIN; SELECT ... FOR UPDATE SKIP LOCKED LIMIT 1;
-- Session 2 should get the NEXT row, not block on Session 1's row.
-- ============================================================

-- Session 1
BEGIN;
SELECT id, shipment_id, operation
FROM silver.shipment_outbox
WHERE operation = 'INSERT'
ORDER BY id
FOR UPDATE SKIP LOCKED
LIMIT 1;
-- → gets row 1, locks it

-- Session 2 (run while Session 1 is still open)
BEGIN;
SELECT id, shipment_id, operation
FROM silver.shipment_outbox
WHERE operation = 'INSERT'
ORDER BY id
FOR UPDATE SKIP LOCKED
LIMIT 1;
-- → SKIPS row 1 (locked), gets row 2 ✅

-- Then in Session 1:
COMMIT;
-- Row 1 is released

-- Session 2:
COMMIT;