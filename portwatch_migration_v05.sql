-- PortWatch v05 migration: per-key confirmation watermark + sealed runs
-- (review fix 2026-12-27)
CREATE TABLE IF NOT EXISTS portwatch_run_confirmations (
  run_id TEXT NOT NULL,
  portid TEXT NOT NULL,
  date TEXT NOT NULL,
  collected_at TEXT NOT NULL,
  PRIMARY KEY (run_id, portid, date)
);
CREATE INDEX IF NOT EXISTS idx_portwatch_confirmations_key
  ON portwatch_run_confirmations (portid, date, collected_at);
-- Seed confirmations from already-published history.
INSERT OR IGNORE INTO portwatch_run_confirmations (run_id, portid, date, collected_at)
SELECT h.run_id, h.portid, h.date, r.collected_at
FROM portwatch_chokepoint_history h
JOIN portwatch_ingest_runs r
  ON r.run_id = h.run_id AND r.status = 'completed' AND r.collected_at IS NOT NULL;
