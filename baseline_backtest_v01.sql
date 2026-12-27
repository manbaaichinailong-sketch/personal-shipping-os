PRAGMA foreign_keys = ON;

-- Personal Shipping OS
-- Baseline Backtest Layer V0.1
-- Purpose: freeze decision outputs at T0 and append future observations without rewriting history.

CREATE TABLE IF NOT EXISTS decision_baseline_runs (
  id TEXT PRIMARY KEY DEFAULT (lower(hex(randomblob(16)))),
  baseline_key TEXT NOT NULL UNIQUE,
  baseline_time TEXT NOT NULL,
  system_version TEXT NOT NULL,
  cycle_engine_version TEXT NOT NULL,
  role_engine_version TEXT NOT NULL,
  recruitment_validator_version TEXT,
  evidence_as_of TEXT,
  recruitment_as_of TEXT,
  raw_recommendation_json TEXT,
  notes TEXT,
  created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS decision_baseline_roles (
  id TEXT PRIMARY KEY DEFAULT (lower(hex(randomblob(16)))),
  baseline_run_id TEXT NOT NULL,
  recommendation_order INTEGER,

  segment TEXT NOT NULL,
  subsegment TEXT NOT NULL DEFAULT '',

  cycle_position TEXT NOT NULL,
  cycle_confidence TEXT,
  demand_state TEXT,
  nominal_supply_state TEXT,
  effective_supply_state TEXT,
  market_confirmation_state TEXT,
  demand_effective_supply_gap_pp REAL,

  opportunity_node TEXT NOT NULL,
  role_family TEXT NOT NULL,
  target_track TEXT,
  upstream_priority TEXT NOT NULL CHECK (
    upstream_priority IN ('A','A_MINUS','A_CONDITIONAL','B_PLUS','B')
  ),

  recruitment_status TEXT NOT NULL CHECK (
    recruitment_status IN (
      'ROLE_CORE_CONFIRMED',
      'ROLE_CORE_LIMITED',
      'ROLE_SUPPORT_ONLY',
      'TRACK_ONLY',
      'NO_RECRUITMENT_EVIDENCE'
    )
  ),
  core_job_count INTEGER NOT NULL DEFAULT 0 CHECK (core_job_count >= 0),
  core_employer_count INTEGER NOT NULL DEFAULT 0 CHECK (core_employer_count >= 0),
  support_job_count INTEGER NOT NULL DEFAULT 0 CHECK (support_job_count >= 0),
  support_employer_count INTEGER NOT NULL DEFAULT 0 CHECK (support_employer_count >= 0),
  track_job_count INTEGER NOT NULL DEFAULT 0 CHECK (track_job_count >= 0),
  track_employer_count INTEGER NOT NULL DEFAULT 0 CHECK (track_employer_count >= 0),
  avg_salary_midpoint REAL,

  avg_personal_fit_score REAL,

  core_keywords_json TEXT,
  support_keywords_json TEXT,
  exclude_keywords_json TEXT,
  mechanism TEXT,
  inference_basis TEXT,
  raw_role_json TEXT,

  created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,

  FOREIGN KEY (baseline_run_id)
    REFERENCES decision_baseline_runs(id)
    ON DELETE RESTRICT,

  UNIQUE (
    baseline_run_id,
    segment,
    subsegment,
    opportunity_node,
    role_family
  )
);

CREATE TABLE IF NOT EXISTS decision_validation_snapshots (
  id TEXT PRIMARY KEY DEFAULT (lower(hex(randomblob(16)))),
  baseline_role_id TEXT NOT NULL,
  observation_time TEXT NOT NULL,

  recruitment_status TEXT NOT NULL CHECK (
    recruitment_status IN (
      'ROLE_CORE_CONFIRMED',
      'ROLE_CORE_LIMITED',
      'ROLE_SUPPORT_ONLY',
      'TRACK_ONLY',
      'NO_RECRUITMENT_EVIDENCE'
    )
  ),
  core_job_count INTEGER NOT NULL DEFAULT 0 CHECK (core_job_count >= 0),
  core_employer_count INTEGER NOT NULL DEFAULT 0 CHECK (core_employer_count >= 0),
  support_job_count INTEGER NOT NULL DEFAULT 0 CHECK (support_job_count >= 0),
  support_employer_count INTEGER NOT NULL DEFAULT 0 CHECK (support_employer_count >= 0),
  track_job_count INTEGER NOT NULL DEFAULT 0 CHECK (track_job_count >= 0),
  track_employer_count INTEGER NOT NULL DEFAULT 0 CHECK (track_employer_count >= 0),
  avg_salary_midpoint REAL,

  application_count INTEGER NOT NULL DEFAULT 0 CHECK (application_count >= 0),
  interview_count INTEGER NOT NULL DEFAULT 0 CHECK (interview_count >= 0),
  offer_count INTEGER NOT NULL DEFAULT 0 CHECK (offer_count >= 0),

  source_coverage_note TEXT,
  taxonomy_note TEXT,
  notes TEXT,
  raw_snapshot_json TEXT,
  created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,

  FOREIGN KEY (baseline_role_id)
    REFERENCES decision_baseline_roles(id)
    ON DELETE RESTRICT,

  UNIQUE (baseline_role_id, observation_time)
);

CREATE INDEX IF NOT EXISTS idx_baseline_roles_run
  ON decision_baseline_roles(baseline_run_id, recommendation_order);

CREATE INDEX IF NOT EXISTS idx_baseline_roles_family
  ON decision_baseline_roles(segment, role_family);

CREATE INDEX IF NOT EXISTS idx_validation_role_time
  ON decision_validation_snapshots(baseline_role_id, observation_time);

-- Baseline tables are append-only. Corrections must be recorded as a new run/snapshot.
CREATE TRIGGER IF NOT EXISTS trg_baseline_runs_no_update
BEFORE UPDATE ON decision_baseline_runs
BEGIN
  SELECT RAISE(ABORT, 'decision_baseline_runs is immutable; create a new baseline run');
END;

CREATE TRIGGER IF NOT EXISTS trg_baseline_runs_no_delete
BEFORE DELETE ON decision_baseline_runs
BEGIN
  SELECT RAISE(ABORT, 'decision_baseline_runs is immutable; deletion is not allowed');
END;

CREATE TRIGGER IF NOT EXISTS trg_baseline_roles_no_update
BEFORE UPDATE ON decision_baseline_roles
BEGIN
  SELECT RAISE(ABORT, 'decision_baseline_roles is immutable; create a new baseline run');
END;

CREATE TRIGGER IF NOT EXISTS trg_baseline_roles_no_delete
BEFORE DELETE ON decision_baseline_roles
BEGIN
  SELECT RAISE(ABORT, 'decision_baseline_roles is immutable; deletion is not allowed');
END;

CREATE TRIGGER IF NOT EXISTS trg_validation_snapshots_no_update
BEFORE UPDATE ON decision_validation_snapshots
BEGIN
  SELECT RAISE(ABORT, 'decision_validation_snapshots is append-only; add a new snapshot');
END;

CREATE TRIGGER IF NOT EXISTS trg_validation_snapshots_no_delete
BEFORE DELETE ON decision_validation_snapshots
BEGIN
  SELECT RAISE(ABORT, 'decision_validation_snapshots is append-only; deletion is not allowed');
END;

-- Latest observation for each frozen role family.
CREATE VIEW IF NOT EXISTS v_decision_latest_validation AS
SELECT s.*
FROM decision_validation_snapshots s
JOIN (
  SELECT baseline_role_id, MAX(observation_time) AS max_observation_time
  FROM decision_validation_snapshots
  GROUP BY baseline_role_id
) latest
  ON latest.baseline_role_id = s.baseline_role_id
 AND latest.max_observation_time = s.observation_time;

-- Derived changes are calculated, never persisted.
CREATE VIEW IF NOT EXISTS v_decision_baseline_deltas AS
SELECT
  r.id AS baseline_role_id,
  r.baseline_run_id,
  b.baseline_key,
  b.baseline_time,
  r.segment,
  r.subsegment,
  r.opportunity_node,
  r.role_family,
  r.upstream_priority,
  r.recruitment_status AS baseline_recruitment_status,
  r.core_job_count AS baseline_core_job_count,
  r.core_employer_count AS baseline_core_employer_count,
  r.support_job_count AS baseline_support_job_count,
  r.track_job_count AS baseline_track_job_count,
  r.avg_salary_midpoint AS baseline_avg_salary_midpoint,

  s.observation_time AS latest_observation_time,
  s.recruitment_status AS latest_recruitment_status,
  s.core_job_count AS latest_core_job_count,
  s.core_employer_count AS latest_core_employer_count,
  s.support_job_count AS latest_support_job_count,
  s.track_job_count AS latest_track_job_count,
  s.avg_salary_midpoint AS latest_avg_salary_midpoint,

  CASE WHEN s.id IS NULL THEN NULL ELSE s.core_job_count - r.core_job_count END
    AS delta_core_job_count,
  CASE WHEN s.id IS NULL THEN NULL ELSE s.core_employer_count - r.core_employer_count END
    AS delta_core_employer_count,
  CASE WHEN s.id IS NULL THEN NULL ELSE s.support_job_count - r.support_job_count END
    AS delta_support_job_count,
  CASE WHEN s.id IS NULL THEN NULL ELSE s.track_job_count - r.track_job_count END
    AS delta_track_job_count,
  CASE
    WHEN s.id IS NULL OR s.avg_salary_midpoint IS NULL OR r.avg_salary_midpoint IS NULL
    THEN NULL
    ELSE s.avg_salary_midpoint - r.avg_salary_midpoint
  END AS delta_avg_salary_midpoint,

  s.application_count,
  s.interview_count,
  s.offer_count
FROM decision_baseline_roles r
JOIN decision_baseline_runs b
  ON b.id = r.baseline_run_id
LEFT JOIN v_decision_latest_validation s
  ON s.baseline_role_id = r.id;

-- Governance notes:
-- 1) A baseline is historical truth at T0, not a living record.
-- 2) New evidence must be appended as a new snapshot.
-- 3) Personal Fit is stored only as downstream context.
-- 4) No row in these tables should be used to retroactively alter the upstream cycle state.
-- 5) One future observation is not a trend; prefer 2+ comparable observations, ideally 3+.
