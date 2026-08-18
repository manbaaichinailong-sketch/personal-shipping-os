param(
    [string]$InputCsv = ".\whut_job_candidates_v024_scored.csv",
    [string]$OutputSql = ".\whut_jobs_import_v024.sql"
)

$ErrorActionPreference = "Stop"

if (-not (Test-Path $InputCsv)) {
    throw "Input CSV not found: $InputCsv"
}

function Sql-Text([object]$value) {
    if ($null -eq $value) { return "NULL" }
    $s = [string]$value
    if ([string]::IsNullOrWhiteSpace($s)) { return "NULL" }
    return "'" + $s.Replace("'", "''") + "'"
}

function Sql-Num([object]$value) {
    if ($null -eq $value) { return "NULL" }
    $s = ([string]$value).Trim()
    if ([string]::IsNullOrWhiteSpace($s)) { return "NULL" }

    $n = 0.0
    if ([double]::TryParse(
        $s,
        [System.Globalization.NumberStyles]::Any,
        [System.Globalization.CultureInfo]::InvariantCulture,
        [ref]$n
    )) {
        return $n.ToString([System.Globalization.CultureInfo]::InvariantCulture)
    }
    return "NULL"
}

function Sql-Bool01([object]$value) {
    $s = ([string]$value).Trim().ToLowerInvariant()
    if ($s -in @("1","true","yes")) { return "1" }
    return "0"
}

$rows = Import-Csv $InputCsv
if (-not $rows -or $rows.Count -eq 0) {
    throw "CSV contains no rows."
}

$runTime = (Get-Date).ToString("yyyy-MM-dd HH:mm:ss")
$sb = New-Object System.Text.StringBuilder

[void]$sb.AppendLine("-- WHUT job import generated from WHUT Job Filter v0.2.4")
[void]$sb.AppendLine("-- Generated at: $runTime")
[void]$sb.AppendLine("PRAGMA foreign_keys = ON;")
[void]$sb.AppendLine("BEGIN TRANSACTION;")
[void]$sb.AppendLine("")

# Make re-running this exact generated SQL idempotent for snapshots/run log.
[void]$sb.AppendLine("DELETE FROM career_job_snapshots WHERE source='whut' AND snapshot_time=$(Sql-Text $runTime);")
[void]$sb.AppendLine("DELETE FROM career_collection_runs WHERE source='whut' AND collector_version='v0.2.4-import' AND started_at=$(Sql-Text $runTime);")
[void]$sb.AppendLine("")

foreach ($r in $rows) {
    $sourceJobId = Sql-Text $r.job_id
    $sourceEmployerId = Sql-Text $r.com_id
    $company = Sql-Text $r.company
    $companySize = Sql-Text $r.company_size

    # Employer: insert if absent, then refresh last-seen/name/size.
    [void]$sb.AppendLine(@"
INSERT INTO career_employers
(source_employer_id, canonical_name, raw_name, company_size, source, first_seen_at, last_seen_at)
SELECT
$sourceEmployerId, $company, $company, $companySize, 'whut', $(Sql-Text $runTime), $(Sql-Text $runTime)
WHERE NOT EXISTS (
    SELECT 1 FROM career_employers
    WHERE source='whut' AND source_employer_id=$sourceEmployerId
);
UPDATE career_employers
SET canonical_name=$company,
    raw_name=$company,
    company_size=$companySize,
    last_seen_at=$(Sql-Text $runTime),
    updated_at=CURRENT_TIMESTAMP
WHERE source='whut' AND source_employer_id=$sourceEmployerId;
"@)

    # Current-state job row.
    [void]$sb.AppendLine(@"
INSERT INTO career_job_postings (
    source, source_job_id, source_employer_id,
    employer_name, job_title,
    target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    province, city, headcount, education,
    salary_min, salary_max, company_size, benefits,
    publish_time,
    school_name, school_platform_listed, on_campus_verified,
    market_reason, personal_fit_reason,
    first_seen_at, last_seen_at, is_active
) VALUES (
    'whut', $sourceJobId, $sourceEmployerId,
    $company, $(Sql-Text $r.job_title),
    $(Sql-Text $r.target_track), $(Sql-Text $r.job_nature), $(Sql-Text $r.recommendation),
    $(Sql-Num $r.market_relevance_score), $(Sql-Num $r.personal_fit_score),
    $(Sql-Text $r.province), $(Sql-Text $r.city), $(Sql-Text $r.headcount), $(Sql-Text $r.education),
    $(Sql-Num $r.salary_min), $(Sql-Num $r.salary_max), $companySize, $(Sql-Text $r.benefits),
    $(Sql-Text $r.publish_time),
    $(Sql-Text $r.school), $(Sql-Bool01 $r.school_platform_listed), $(Sql-Bool01 $r.on_campus_verified),
    $(Sql-Text $r.market_reason), $(Sql-Text $r.personal_fit_reason),
    $(Sql-Text $runTime), $(Sql-Text $runTime), 1
)
ON CONFLICT(source, source_job_id) DO UPDATE SET
    source_employer_id=excluded.source_employer_id,
    employer_name=excluded.employer_name,
    job_title=excluded.job_title,
    target_track=excluded.target_track,
    job_nature=excluded.job_nature,
    recommendation=excluded.recommendation,
    market_relevance_score=excluded.market_relevance_score,
    personal_fit_score=excluded.personal_fit_score,
    province=excluded.province,
    city=excluded.city,
    headcount=excluded.headcount,
    education=excluded.education,
    salary_min=excluded.salary_min,
    salary_max=excluded.salary_max,
    company_size=excluded.company_size,
    benefits=excluded.benefits,
    publish_time=excluded.publish_time,
    school_name=excluded.school_name,
    school_platform_listed=excluded.school_platform_listed,
    on_campus_verified=excluded.on_campus_verified,
    market_reason=excluded.market_reason,
    personal_fit_reason=excluded.personal_fit_reason,
    last_seen_at=excluded.last_seen_at,
    is_active=1,
    updated_at=CURRENT_TIMESTAMP;
"@)

    # Historical snapshot.
    [void]$sb.AppendLine(@"
INSERT INTO career_job_snapshots (
    source, source_job_id, snapshot_time,
    employer_name, job_title, target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    city, education, salary_min, salary_max, headcount, benefits,
    publish_time, school_platform_listed, on_campus_verified
) VALUES (
    'whut', $sourceJobId, $(Sql-Text $runTime),
    $company, $(Sql-Text $r.job_title), $(Sql-Text $r.target_track), $(Sql-Text $r.job_nature), $(Sql-Text $r.recommendation),
    $(Sql-Num $r.market_relevance_score), $(Sql-Num $r.personal_fit_score),
    $(Sql-Text $r.city), $(Sql-Text $r.education), $(Sql-Num $r.salary_min), $(Sql-Num $r.salary_max), $(Sql-Text $r.headcount), $(Sql-Text $r.benefits),
    $(Sql-Text $r.publish_time), $(Sql-Bool01 $r.school_platform_listed), $(Sql-Bool01 $r.on_campus_verified)
);
"@)
}

$count = $rows.Count

[void]$sb.AppendLine(@"
INSERT INTO career_collection_runs (
    source, collector_version, started_at, finished_at,
    pages_requested, pages_succeeded,
    raw_records, candidate_records,
    inserted_records, updated_records, snapshot_records,
    status, notes
) VALUES (
    'whut', 'v0.2.4-import', $(Sql-Text $runTime), $(Sql-Text $runTime),
    NULL, NULL,
    NULL, $count,
    NULL, NULL, $count,
    'success',
    'Initial normalized import from whut_job_candidates_v024_scored.csv'
);
"@)

[void]$sb.AppendLine("COMMIT;")

[System.IO.File]::WriteAllText(
    (Join-Path (Get-Location) $OutputSql.TrimStart(".\")),
    $sb.ToString(),
    [System.Text.UTF8Encoding]::new($false)
)

Write-Host ""
Write-Host "Generated SQL successfully." -ForegroundColor Green
Write-Host "Rows: $count"
Write-Host "Output: $OutputSql" -ForegroundColor Yellow
Write-Host ""
Write-Host "Next command:" -ForegroundColor Cyan
Write-Host "npx wrangler d1 execute shipping-career-history --remote --file=$OutputSql"
