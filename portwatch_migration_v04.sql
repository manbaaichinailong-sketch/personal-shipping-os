-- PortWatch v04 migration: stale-snapshot ordering (review fix 2026-12-27)
ALTER TABLE portwatch_ingest_runs ADD COLUMN fetch_from_date TEXT;
-- Legacy runs predate collected_at; publication time is the best
-- available ordering key and prevents silent overwrite by old files.
UPDATE portwatch_ingest_runs
SET collected_at = COALESCE(published_at, started_at)
WHERE collected_at IS NULL;
