param(
    [string]$InputJson = ".\whut_job_candidates_v023_enriched.json",
    [string]$OutputSql = ".\whut_jobs_import_v025_detail.sql"
)

$ErrorActionPreference = "Stop"

if (-not (Test-Path $InputJson)) {
    throw "Input JSON not found: $InputJson"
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

$rawJson = Get-Content -Path $InputJson -Raw -Encoding UTF8
$rows = @($rawJson | ConvertFrom-Json)

$detailRows = @(
    $rows | Where-Object {
        ([string]$_.detail_status -eq "success") -and
        -not [string]::IsNullOrWhiteSpace([string]$_.job_id) -and
        -not [string]::IsNullOrWhiteSpace([string]$_.detail_raw_payload)
    }
)

if ($detailRows.Count -eq 0) {
    throw "No successful detail rows found in $InputJson"
}

$runTime = (Get-Date).ToString("yyyy-MM-dd HH:mm:ss")
$sb = New-Object System.Text.StringBuilder

[void]$sb.AppendLine("-- WHUT full-JD detail import v0.2.5")
[void]$sb.AppendLine("-- Source: whut_job_candidates_v023_enriched.json")
[void]$sb.AppendLine("-- Generated at: $runTime")
[void]$sb.AppendLine("-- NOTE: generated SQL may contain source contact data inside raw_payload; keep it private.")
[void]$sb.AppendLine("PRAGMA foreign_keys = ON;")
[void]$sb.AppendLine("BEGIN TRANSACTION;")
[void]$sb.AppendLine("")

[void]$sb.AppendLine("DELETE FROM career_job_snapshots WHERE source='whut' AND snapshot_time=$(Sql-Text $runTime);")
[void]$sb.AppendLine("DELETE FROM career_collection_runs WHERE source='whut' AND collector_version='v0.2.5-detail-import' AND started_at=$(Sql-Text $runTime);")
[void]$sb.AppendLine("")

foreach ($r in $detailRows) {
    $sourceJobId = Sql-Text $r.job_id
    $sourceEmployerId = Sql-Text $r.com_id
    $company = Sql-Text $r.company
    $jobTitle = Sql-Text $r.job_title
    $companySize = Sql-Text $r.company_size
    $rawPayload = Sql-Text $r.detail_raw_payload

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

    [void]$sb.AppendLine(@"
INSERT INTO career_job_postings (
    source, source_job_id, source_employer_id,
    employer_name, job_title,
    province, city, headcount, education,
    salary_min, salary_max, company_size, benefits,
    publish_time,
    school_name, school_platform_listed, on_campus_verified,
    first_seen_at, last_seen_at, is_active
) VALUES (
    'whut', $sourceJobId, $sourceEmployerId,
    $company, $jobTitle,
    $(Sql-Text $r.province), $(Sql-Text $r.city), $(Sql-Text $r.headcount), $(Sql-Text $r.education),
    $(Sql-Num $r.salary_min), $(Sql-Num $r.salary_max), $companySize, $(Sql-Text $r.benefits),
    $(Sql-Text $r.publish_time),
    $(Sql-Text $r.school), $(Sql-Bool01 $r.school_platform_listed), $(Sql-Bool01 $r.on_campus_verified),
    $(Sql-Text $runTime), $(Sql-Text $runTime), 1
)
ON CONFLICT(source, source_job_id) DO UPDATE SET
    source_employer_id=excluded.source_employer_id,
    employer_name=excluded.employer_name,
    job_title=excluded.job_title,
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
    last_seen_at=excluded.last_seen_at,
    is_active=1,
    updated_at=CURRENT_TIMESTAMP;
"@)

    [void]$sb.AppendLine(@"
INSERT INTO career_job_snapshots (
    source, source_job_id, snapshot_time,
    employer_name, job_title, target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    city, education, salary_min, salary_max, headcount, benefits,
    publish_time, school_platform_listed, on_campus_verified,
    raw_payload
)
SELECT
    p.source, p.source_job_id, $(Sql-Text $runTime),
    p.employer_name, p.job_title, p.target_track, p.job_nature, p.recommendation,
    p.market_relevance_score, p.personal_fit_score,
    p.city, p.education, p.salary_min, p.salary_max, p.headcount, p.benefits,
    p.publish_time, p.school_platform_listed, p.on_campus_verified,
    $rawPayload
FROM career_job_postings p
WHERE p.source='whut' AND p.source_job_id=$sourceJobId;
"@)
}

$count = $detailRows.Count

[void]$sb.AppendLine(@"
INSERT INTO career_collection_runs (
    source, collector_version, started_at, finished_at,
    pages_requested, pages_succeeded,
    raw_records, candidate_records,
    inserted_records, updated_records, snapshot_records,
    status, notes
) VALUES (
    'whut', 'v0.2.5-detail-import', $(Sql-Text $runTime), $(Sql-Text $runTime),
    NULL, NULL,
    $count, $count,
    NULL, NULL, $count,
    'success',
    'Full JD detail import from whut_job_candidates_v023_enriched.json; raw_payload persisted to career_job_snapshots'
);
"@)

[void]$sb.AppendLine("COMMIT;")

$outputPath = Join-Path (Get-Location) $OutputSql.TrimStart(".\")
[System.IO.File]::WriteAllText(
    $outputPath,
    $sb.ToString(),
    [System.Text.UTF8Encoding]::new($false)
)

Write-Host ""
Write-Host "WHUT detail importer v0.2.5 SQL generated." -ForegroundColor Green
Write-Host "Detail rows: $count"
Write-Host "Output: $OutputSql" -ForegroundColor Yellow
Write-Host ""
Write-Host "Next command:" -ForegroundColor Cyan
Write-Host "npx wrangler d1 execute shipping-career-history --remote --file=$OutputSql"
Write-Host ""
Write-Host "Then verify:" -ForegroundColor Cyan
Write-Host "npx wrangler d1 execute shipping-career-history --remote --command=`"SELECT source_job_id, employer_name, job_title, length(raw_payload) AS raw_len FROM career_job_snapshots WHERE source='whut' AND raw_payload IS NOT NULL ORDER BY snapshot_time DESC LIMIT 10;`""
