-- Personal Shipping OS — JD-Aware Recruitment Validator acceptance checks V0.1
-- Read-only smoke tests for the current WHUT full-JD import.

-- A. Latest full-JD coverage: one current detail row per source_job_id.
WITH latest AS (
  SELECT s.*
  FROM career_job_snapshots s
  WHERE s.source = 'whut'
    AND s.raw_payload IS NOT NULL
    AND s.id = (
      SELECT s2.id
      FROM career_job_snapshots s2
      WHERE s2.source = s.source
        AND s2.source_job_id = s.source_job_id
        AND s2.raw_payload IS NOT NULL
      ORDER BY s2.snapshot_time DESC, s2.id DESC
      LIMIT 1
    )
)
SELECT
  p.source_job_id,
  p.employer_name,
  p.job_title,
  latest.snapshot_time,
  length(latest.raw_payload) AS raw_len,
  length(COALESCE(
    json_extract(latest.raw_payload, '$.data.jobInfo.remarks'),
    json_extract(latest.raw_payload, '$.data.remarks')
  )) AS jd_html_len
FROM career_job_postings p
JOIN latest
  ON latest.source = p.source
 AND latest.source_job_id = p.source_job_id
WHERE p.source = 'whut'
ORDER BY latest.snapshot_time DESC, p.employer_name, p.job_title;

-- B. Deduplication check: latest full-JD rows must equal distinct jobs.
WITH latest AS (
  SELECT s.*
  FROM career_job_snapshots s
  WHERE s.source = 'whut'
    AND s.raw_payload IS NOT NULL
    AND s.id = (
      SELECT s2.id
      FROM career_job_snapshots s2
      WHERE s2.source = s.source
        AND s2.source_job_id = s.source_job_id
        AND s2.raw_payload IS NOT NULL
      ORDER BY s2.snapshot_time DESC, s2.id DESC
      LIMIT 1
    )
)
SELECT
  COUNT(*) AS latest_snapshot_rows,
  COUNT(DISTINCT source_job_id) AS distinct_jobs,
  CASE
    WHEN COUNT(*) = COUNT(DISTINCT source_job_id) THEN 'PASS'
    ELSE 'FAIL'
  END AS dedup_check
FROM latest;

-- C. Confirm the validator source field is jobInfo.remarks / fallback data.remarks,
-- not company introduction. The two fields are shown separately on purpose.
WITH latest AS (
  SELECT s.*
  FROM career_job_snapshots s
  WHERE s.source = 'whut'
    AND s.raw_payload IS NOT NULL
    AND s.id = (
      SELECT s2.id
      FROM career_job_snapshots s2
      WHERE s2.source = s.source
        AND s2.source_job_id = s.source_job_id
        AND s2.raw_payload IS NOT NULL
      ORDER BY s2.snapshot_time DESC, s2.id DESC
      LIMIT 1
    )
)
SELECT
  p.source_job_id,
  p.employer_name,
  p.job_title,
  substr(COALESCE(
    json_extract(latest.raw_payload, '$.data.jobInfo.remarks'),
    json_extract(latest.raw_payload, '$.data.remarks')
  ), 1, 180) AS jd_source_excerpt,
  substr(json_extract(latest.raw_payload, '$.data.comInfo.content'), 1, 180) AS company_intro_excerpt
FROM career_job_postings p
JOIN latest
  ON latest.source = p.source
 AND latest.source_job_id = p.source_job_id
WHERE p.source = 'whut'
ORDER BY p.employer_name, p.job_title;

-- D. Current smoke-test keyword visibility.
-- These are test observations only; they are NOT production Role Family rules.
WITH latest AS (
  SELECT s.*
  FROM career_job_snapshots s
  WHERE s.source = 'whut'
    AND s.raw_payload IS NOT NULL
    AND s.id = (
      SELECT s2.id
      FROM career_job_snapshots s2
      WHERE s2.source = s.source
        AND s2.source_job_id = s.source_job_id
        AND s2.raw_payload IS NOT NULL
      ORDER BY s2.snapshot_time DESC, s2.id DESC
      LIMIT 1
    )
), jd AS (
  SELECT
    p.source_job_id,
    p.employer_name,
    p.job_title,
    COALESCE(
      json_extract(latest.raw_payload, '$.data.jobInfo.remarks'),
      json_extract(latest.raw_payload, '$.data.remarks'),
      ''
    ) AS jd_html
  FROM career_job_postings p
  JOIN latest
    ON latest.source = p.source
   AND latest.source_job_id = p.source_job_id
  WHERE p.source = 'whut'
)
SELECT
  source_job_id,
  employer_name,
  job_title,
  CASE WHEN instr(lower(jd_html), 'chartering') > 0 OR instr(jd_html, '租船') > 0 THEN 1 ELSE 0 END AS chartering_visible_in_jd,
  CASE WHEN instr(jd_html, '船舶代理') > 0 OR instr(jd_html, '船代') > 0 THEN 1 ELSE 0 END AS agency_visible_in_jd,
  CASE WHEN instr(jd_html, '集装箱') > 0 OR instr(jd_html, '集箱') > 0 OR instr(jd_html, '箱管') > 0 THEN 1 ELSE 0 END AS container_visible_in_jd,
  CASE WHEN instr(lower(jd_html), 'cet6') > 0 OR instr(jd_html, '六级') > 0 THEN 1 ELSE 0 END AS cet6_visible_in_jd,
  CASE WHEN instr(jd_html, '四级') > 0 THEN 1 ELSE 0 END AS cet4_visible_in_jd
FROM jd
ORDER BY employer_name, job_title;
