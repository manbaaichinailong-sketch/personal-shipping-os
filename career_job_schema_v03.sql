-- Career Intelligence data layer v0.3
-- Focus: WHUT job postings + snapshots + campus evidence + collection coverage
-- Safe to run repeatedly: CREATE TABLE/INDEX IF NOT EXISTS.

PRAGMA foreign_keys = ON;

CREATE TABLE IF NOT EXISTS career_employers (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    source_employer_id TEXT,
    canonical_name TEXT NOT NULL,
    raw_name TEXT,
    company_type TEXT,
    industry_tag TEXT,
    company_size TEXT,
    source TEXT NOT NULL DEFAULT 'whut',
    first_seen_at TEXT,
    last_seen_at TEXT,
    created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE UNIQUE INDEX IF NOT EXISTS ux_career_employers_source_id
ON career_employers(source, source_employer_id)
WHERE source_employer_id IS NOT NULL;

CREATE INDEX IF NOT EXISTS ix_career_employers_name
ON career_employers(canonical_name);


CREATE TABLE IF NOT EXISTS career_job_postings (
    id INTEGER PRIMARY KEY AUTOINCREMENT,

    source TEXT NOT NULL DEFAULT 'whut',
    source_job_id TEXT NOT NULL,
    source_employer_id TEXT,

    employer_name TEXT NOT NULL,
    job_title TEXT NOT NULL,

    target_track TEXT,
    job_nature TEXT,
    recommendation TEXT,

    market_relevance_score REAL,
    personal_fit_score REAL,

    province TEXT,
    city TEXT,
    headcount TEXT,
    education TEXT,

    salary_min REAL,
    salary_max REAL,
    company_size TEXT,
    benefits TEXT,

    publish_time TEXT,

    school_name TEXT,
    school_platform_listed INTEGER NOT NULL DEFAULT 0,
    on_campus_verified INTEGER NOT NULL DEFAULT 0,

    market_reason TEXT,
    personal_fit_reason TEXT,

    first_seen_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    last_seen_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    is_active INTEGER NOT NULL DEFAULT 1,

    created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE UNIQUE INDEX IF NOT EXISTS ux_career_job_postings_source_job
ON career_job_postings(source, source_job_id);

CREATE INDEX IF NOT EXISTS ix_career_job_postings_employer
ON career_job_postings(employer_name);

CREATE INDEX IF NOT EXISTS ix_career_job_postings_track
ON career_job_postings(target_track);

CREATE INDEX IF NOT EXISTS ix_career_job_postings_city
ON career_job_postings(city);

CREATE INDEX IF NOT EXISTS ix_career_job_postings_publish_time
ON career_job_postings(publish_time);

CREATE INDEX IF NOT EXISTS ix_career_job_postings_fit
ON career_job_postings(personal_fit_score DESC);


CREATE TABLE IF NOT EXISTS career_job_snapshots (
    id INTEGER PRIMARY KEY AUTOINCREMENT,

    source TEXT NOT NULL DEFAULT 'whut',
    source_job_id TEXT NOT NULL,

    snapshot_time TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,

    employer_name TEXT,
    job_title TEXT,
    target_track TEXT,
    job_nature TEXT,
    recommendation TEXT,

    market_relevance_score REAL,
    personal_fit_score REAL,

    city TEXT,
    education TEXT,
    salary_min REAL,
    salary_max REAL,
    headcount TEXT,
    benefits TEXT,

    publish_time TEXT,
    school_platform_listed INTEGER,
    on_campus_verified INTEGER,

    raw_payload TEXT
);

CREATE INDEX IF NOT EXISTS ix_career_job_snapshots_job
ON career_job_snapshots(source, source_job_id, snapshot_time);

CREATE INDEX IF NOT EXISTS ix_career_job_snapshots_time
ON career_job_snapshots(snapshot_time);


CREATE TABLE IF NOT EXISTS career_campus_events (
    id INTEGER PRIMARY KEY AUTOINCREMENT,

    source TEXT NOT NULL DEFAULT 'whut',
    source_event_id TEXT,
    event_type TEXT NOT NULL,             -- preach / jobfair / notice / other
    employer_name TEXT,
    event_title TEXT NOT NULL,

    event_date TEXT,
    venue TEXT,
    school_name TEXT NOT NULL DEFAULT '武汉理工大学',

    source_url TEXT,
    raw_text TEXT,

    first_seen_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    last_seen_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,

    created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE UNIQUE INDEX IF NOT EXISTS ux_career_campus_events_source_event
ON career_campus_events(source, source_event_id)
WHERE source_event_id IS NOT NULL;

CREATE INDEX IF NOT EXISTS ix_career_campus_events_employer
ON career_campus_events(employer_name);

CREATE INDEX IF NOT EXISTS ix_career_campus_events_date
ON career_campus_events(event_date);


CREATE TABLE IF NOT EXISTS career_collection_runs (
    id INTEGER PRIMARY KEY AUTOINCREMENT,

    source TEXT NOT NULL,
    collector_version TEXT NOT NULL,

    started_at TEXT NOT NULL,
    finished_at TEXT,

    pages_requested INTEGER,
    pages_succeeded INTEGER,
    raw_records INTEGER,
    candidate_records INTEGER,
    inserted_records INTEGER,
    updated_records INTEGER,
    snapshot_records INTEGER,

    status TEXT NOT NULL,                 -- running / success / partial / failed
    error_summary TEXT,
    notes TEXT,

    created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX IF NOT EXISTS ix_career_collection_runs_time
ON career_collection_runs(source, started_at DESC);


CREATE VIEW IF NOT EXISTS vw_career_active_target_jobs AS
SELECT
    id,
    source,
    source_job_id,
    employer_name,
    job_title,
    target_track,
    job_nature,
    recommendation,
    market_relevance_score,
    personal_fit_score,
    city,
    education,
    salary_min,
    salary_max,
    publish_time,
    school_name,
    school_platform_listed,
    on_campus_verified,
    last_seen_at
FROM career_job_postings
WHERE is_active = 1
  AND job_nature = 'shore_based';


CREATE VIEW IF NOT EXISTS vw_career_whut_high_fit AS
SELECT *
FROM career_job_postings
WHERE source = 'whut'
  AND is_active = 1
  AND job_nature = 'shore_based'
  AND personal_fit_score >= 85;
