param(
    [string]$ServerPath = ".\src\server.ts"
)

$ErrorActionPreference = "Stop"

if (-not (Test-Path $ServerPath)) {
    throw "server.ts not found: $ServerPath"
}

$text = [System.IO.File]::ReadAllText($ServerPath)

$old = @'
      const snapshotCoverage = await db
        .prepare(`
          SELECT
            COUNT(DISTINCT snapshot_time) AS distinct_snapshot_times,
            MIN(snapshot_time) AS first_snapshot_time,
            MAX(snapshot_time) AS latest_snapshot_time,
            COUNT(*) AS snapshot_rows
          FROM career_job_snapshots
          WHERE source = 'whut'
        `)
        .first();

      const latestRun = await db
        .prepare(`
          SELECT
            collector_version,
            started_at,
            finished_at,
            candidate_records,
            snapshot_records,
            status
          FROM career_collection_runs
          WHERE source = 'whut'
          ORDER BY id DESC
          LIMIT 1
        `)
        .first();

      const snapshotTimes = Number(
        (snapshotCoverage as any)?.distinct_snapshot_times ?? 0
      );

      const trendStatus =
        snapshotTimes >= 2
          ? {
              available: true,
              note:
                "At least two distinct snapshot times exist. Trend comparison is structurally possible, but interpretation should still check collection coverage consistency."
            }
          : {
              available: false,
              note:
                "Only one distinct snapshot time is available. Do not infer hiring growth/decline yet. Collect another comparable snapshot first."
            };
'@

$new = @'
      const snapshotCoverage = await db
        .prepare(`
          SELECT
            COUNT(DISTINCT snapshot_time) AS distinct_snapshot_times,
            MIN(snapshot_time) AS first_snapshot_time,
            MAX(snapshot_time) AS latest_snapshot_time,
            COUNT(*) AS snapshot_rows
          FROM career_job_snapshots
          WHERE source = 'whut'
        `)
        .first();

      const collectionRunCoverage = await db
        .prepare(`
          SELECT
            COUNT(*) AS successful_run_count,
            COUNT(DISTINCT started_at) AS distinct_successful_run_times,
            MIN(started_at) AS first_successful_run_time,
            MAX(started_at) AS latest_successful_run_time
          FROM career_collection_runs
          WHERE source = 'whut'
            AND status = 'success'
            AND candidate_records IS NOT NULL
        `)
        .first();

      const latestRun = await db
        .prepare(`
          SELECT
            collector_version,
            started_at,
            finished_at,
            candidate_records,
            snapshot_records,
            status
          FROM career_collection_runs
          WHERE source = 'whut'
          ORDER BY id DESC
          LIMIT 1
        `)
        .first();

      const successfulRunCount = Number(
        (collectionRunCoverage as any)?.successful_run_count ?? 0
      );

      const trendStatus =
        successfulRunCount >= 2
          ? {
              available: true,
              note:
                "At least two completed WHUT collection runs exist. Trend comparison is structurally possible, but each run must still have comparable collection coverage before interpreting hiring growth or decline."
            }
          : {
              available: false,
              note:
                "Only one completed WHUT collection run exists. Multiple snapshot_time values created during the same chunked/manual import do not count as independent labor-market observations. Do not infer hiring growth or decline yet."
            };
'@

if (-not $text.Contains($old)) {
    throw "Target analyze_job_market snapshot/trend block not found. No changes made."
}

$text = $text.Replace($old, $new)

$oldOutput = @'
                snapshot_coverage: snapshotCoverage,
                latest_collection_run: latestRun,
                trend_status: trendStatus,
'@

$newOutput = @'
                snapshot_coverage: snapshotCoverage,
                collection_run_coverage: collectionRunCoverage,
                latest_collection_run: latestRun,
                trend_status: trendStatus,
'@

if (-not $text.Contains($oldOutput)) {
    throw "Target analyze_job_market output block not found. No changes made."
}

$text = $text.Replace($oldOutput, $newOutput)

$backup = "$ServerPath.analyze-job-market-trend-backup"
Copy-Item $ServerPath $backup -Force

[System.IO.File]::WriteAllText(
    $ServerPath,
    $text,
    [System.Text.UTF8Encoding]::new($false)
)

Write-Host ""
Write-Host "analyze_job_market trend logic fixed." -ForegroundColor Green
Write-Host "Backup: $backup" -ForegroundColor Yellow
Write-Host ""
Write-Host "Important change:" -ForegroundColor Cyan
Write-Host "Trend availability now depends on >=2 successful collection runs, not merely >=2 snapshot timestamps."
Write-Host ""
Write-Host "Next:" -ForegroundColor Cyan
Write-Host '$env:NODE_NO_WARNINGS="1"; npx -y node@22 .\node_modules\wrangler\bin\wrangler.js deploy --dry-run'
