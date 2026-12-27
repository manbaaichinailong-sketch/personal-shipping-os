-- IMF PortWatch chokepoint daily evidence layer (MVP, Issue #3)
-- Evidence only: these tables must not feed cycle scoring until the
-- event-validation plan in docs/PORTWATCH_MVP.md passes.
-- Source: Kpler; UN Global Platform; IMF PortWatch (portwatch.imf.org)
-- Capacity figures are draft-change estimates, not customs data.
-- Install: npx wrangler d1 execute shipping-career-history --remote --file=portwatch_chokepoint_v01.sql

CREATE TABLE IF NOT EXISTS portwatch_ingest_runs (
  run_id TEXT PRIMARY KEY,
  started_at TEXT NOT NULL,
  finished_at TEXT,
  status TEXT NOT NULL CHECK (status IN ('running', 'completed', 'failed')),
  source_latest_date TEXT,
  rows_fetched INTEGER NOT NULL DEFAULT 0,
  rows_changed INTEGER NOT NULL DEFAULT 0,
  error TEXT,
  -- Set by the single atomic UPDATE that publishes a run. History rows
  -- are invisible to readers until published_at is set.
  published_at TEXT,
  warnings TEXT,
  -- When the source data was collected (backfill file generation);
  -- visibility uses import-time published_at, never this.
  collected_at TEXT,
  -- Earliest observation date this run fetched; with source_latest_date
  -- it bounds the run's coverage for stale-snapshot rejection.
  fetch_from_date TEXT
);

-- Latest known value per (portid, date). Upserted on every ingest;
-- first_seen_at preserves when this observation first appeared.
CREATE TABLE IF NOT EXISTS portwatch_chokepoint_daily (
  portid TEXT NOT NULL,
  date TEXT NOT NULL,
  portname TEXT NOT NULL,
  n_container INTEGER NOT NULL,
  n_dry_bulk INTEGER NOT NULL,
  n_general_cargo INTEGER NOT NULL,
  n_roro INTEGER NOT NULL,
  n_tanker INTEGER NOT NULL,
  n_cargo INTEGER NOT NULL,
  n_total INTEGER NOT NULL,
  capacity_container INTEGER NOT NULL,
  capacity_dry_bulk INTEGER NOT NULL,
  capacity_general_cargo INTEGER NOT NULL,
  capacity_roro INTEGER NOT NULL,
  capacity_tanker INTEGER NOT NULL,
  capacity_cargo INTEGER NOT NULL,
  capacity INTEGER NOT NULL,
  first_seen_at TEXT NOT NULL,
  fetched_at TEXT NOT NULL,
  source_run_id TEXT NOT NULL,
  PRIMARY KEY (portid, date)
);

-- Append-only revision history: one row per (portid, date, run) where the
-- observed values were new or changed versus the previous latest.
-- Lets backtests replay the vintage that was actually available then.
CREATE TABLE IF NOT EXISTS portwatch_chokepoint_history (
  portid TEXT NOT NULL,
  date TEXT NOT NULL,
  run_id TEXT NOT NULL,
  observed_at TEXT NOT NULL,
  change_type TEXT NOT NULL CHECK (change_type IN ('new', 'revised')),
  portname TEXT NOT NULL,
  n_container INTEGER NOT NULL,
  n_dry_bulk INTEGER NOT NULL,
  n_general_cargo INTEGER NOT NULL,
  n_roro INTEGER NOT NULL,
  n_tanker INTEGER NOT NULL,
  n_cargo INTEGER NOT NULL,
  n_total INTEGER NOT NULL,
  capacity_container INTEGER NOT NULL,
  capacity_dry_bulk INTEGER NOT NULL,
  capacity_general_cargo INTEGER NOT NULL,
  capacity_roro INTEGER NOT NULL,
  capacity_tanker INTEGER NOT NULL,
  capacity_cargo INTEGER NOT NULL,
  capacity INTEGER NOT NULL,
  PRIMARY KEY (portid, date, run_id)
);

CREATE INDEX IF NOT EXISTS idx_portwatch_daily_date
  ON portwatch_chokepoint_daily (date);
CREATE INDEX IF NOT EXISTS idx_portwatch_history_observed
  ON portwatch_chokepoint_history (observed_at);

-- Per-key confirmation watermark: every published run that actually
-- contained a key confirms it at its collected_at, even when the value
-- was unchanged and no history row was written. Stale-snapshot
-- rejection compares against the latest confirmation, so an old value
-- cannot slip in after a zero-change confirmation of the new value.
CREATE TABLE IF NOT EXISTS portwatch_run_confirmations (
  run_id TEXT NOT NULL,
  portid TEXT NOT NULL,
  date TEXT NOT NULL,
  collected_at TEXT NOT NULL,
  PRIMARY KEY (run_id, portid, date)
);
CREATE INDEX IF NOT EXISTS idx_portwatch_confirmations_key
  ON portwatch_run_confirmations (portid, date, collected_at);
