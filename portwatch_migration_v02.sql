-- PortWatch v02 migration: atomic publish gate (review fix 2026-12-27)
-- Run once against databases created with portwatch_chokepoint_v01.sql
-- before deploying the publish-gated code.
ALTER TABLE portwatch_ingest_runs ADD COLUMN published_at TEXT;
ALTER TABLE portwatch_ingest_runs ADD COLUMN warnings TEXT;
-- Existing completed runs were readable when they finished.
UPDATE portwatch_ingest_runs
SET published_at = finished_at
WHERE status = 'completed' AND published_at IS NULL;
