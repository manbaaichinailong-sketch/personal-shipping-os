param(
    [string]$ServerPath = ".\src\server.ts"
)

$ErrorActionPreference = "Stop"

if (-not (Test-Path $ServerPath)) {
    throw "server.ts not found."
}

$text = [System.IO.File]::ReadAllText($ServerPath)

if ($text -match 'market_layers\s*:\s*marketLayers\.results') {
    Write-Host "v1.2 already exists. No changes made." -ForegroundColor Yellow
    exit 0
}

$marketBlock = @'

      const marketLayers = await db
        .prepare(`
          SELECT
            CASE
              WHEN target_track IN (
                '\u822a\u8fd0\u8fd0\u8425/\u7ecf\u8425',
                '\u6e2f\u53e3\u8fd0\u8425/\u4e1a\u52a1',
                '\u8239\u8236\u7ba1\u7406\u5cb8\u57fa',
                '\u8239\u5382/\u6d77\u5de5\u7ecf\u8425\u9879\u76ee',
                '\u8239\u7ea7\u793e/\u68c0\u9a8c'
              ) THEN 'core_target'

              WHEN target_track IN (
                '\u8239\u5382\u751f\u4ea7\u7ba1\u7406',
                '\u6e2f\u53e3\u6280\u672f/\u8bbe\u5907\u652f\u6301',
                '\u7269\u6d41/\u4f9b\u5e94\u94fe',
                '\u822a\u8fd0\u76f8\u5173\u9500\u552e'
              ) THEN 'adjacent'

              ELSE 'review_or_non_target'
            END AS market_layer,

            COUNT(*) AS job_count,
            COUNT(DISTINCT employer_name) AS employer_count,
            AVG(personal_fit_score) AS avg_personal_fit_score,

            SUM(
              CASE
                WHEN personal_fit_score >= 85 THEN 1
                ELSE 0
              END
            ) AS high_fit_count,

            AVG(
              CASE
                WHEN salary_min IS NOT NULL
                  AND salary_max IS NOT NULL
                THEN (salary_min + salary_max) / 2.0
                ELSE NULL
              END
            ) AS avg_salary_midpoint

          FROM career_job_postings

          ${whereSql}

          GROUP BY market_layer

          ORDER BY
            CASE market_layer
              WHEN 'core_target' THEN 1
              WHEN 'adjacent' THEN 2
              ELSE 3
            END
        `)
        .bind(...baseBindings)
        .all();


      const coreTrackBreakdown = await db
        .prepare(`
          SELECT
            target_track,
            COUNT(*) AS job_count,
            COUNT(DISTINCT employer_name) AS employer_count,
            AVG(personal_fit_score) AS avg_personal_fit_score,

            SUM(
              CASE
                WHEN personal_fit_score >= 85 THEN 1
                ELSE 0
              END
            ) AS high_fit_count

          FROM career_job_postings

          ${whereSql}

            AND target_track IN (
              '\u822a\u8fd0\u8fd0\u8425/\u7ecf\u8425',
              '\u6e2f\u53e3\u8fd0\u8425/\u4e1a\u52a1',
              '\u8239\u8236\u7ba1\u7406\u5cb8\u57fa',
              '\u8239\u5382/\u6d77\u5de5\u7ecf\u8425\u9879\u76ee',
              '\u8239\u7ea7\u793e/\u68c0\u9a8c'
            )

          GROUP BY target_track

          ORDER BY
            job_count DESC,
            avg_personal_fit_score DESC
        `)
        .bind(...baseBindings)
        .all();

'@

$pattern1 = '(?m)^(\s*const snapshotCoverage = await db)'

if (-not [regex]::IsMatch($text, $pattern1)) {
    throw "snapshotCoverage anchor not found."
}

$text = [regex]::Replace(
    $text,
    $pattern1,
    $marketBlock + '$1',
    1
)


$outputBlock = @'

                market_layers: marketLayers.results,

                core_track_breakdown: coreTrackBreakdown.results,

                market_layer_definition: {
                  core_target: [
                    "\u822a\u8fd0\u8fd0\u8425/\u7ecf\u8425",
                    "\u6e2f\u53e3\u8fd0\u8425/\u4e1a\u52a1",
                    "\u8239\u8236\u7ba1\u7406\u5cb8\u57fa",
                    "\u8239\u5382/\u6d77\u5de5\u7ecf\u8425\u9879\u76ee",
                    "\u8239\u7ea7\u793e/\u68c0\u9a8c"
                  ],

                  adjacent: [
                    "\u8239\u5382\u751f\u4ea7\u7ba1\u7406",
                    "\u6e2f\u53e3\u6280\u672f/\u8bbe\u5907\u652f\u6301",
                    "\u7269\u6d41/\u4f9b\u5e94\u94fe",
                    "\u822a\u8fd0\u76f8\u5173\u9500\u552e"
                  ],

                  review_or_non_target: [
                    "\u884c\u4e1a\u516c\u53f8\u804c\u80fd\u5c97",
                    "\u5176\u4ed6\u76f8\u5173"
                  ],

                  note:
                    "review_or_non_target may contain jobs that require manual review and should not automatically be treated as noise."
                },
'@

$pattern2 = '(?m)^(\s*salary_bands:\s*salaryBands\.results,\s*)$'

if (-not [regex]::IsMatch($text, $pattern2)) {
    throw "salary_bands output anchor not found."
}

$text = [regex]::Replace(
    $text,
    $pattern2,
    '$1' + $outputBlock,
    1
)

$backup = "$ServerPath.analyze-job-market-v12-ascii-backup"

Copy-Item $ServerPath $backup -Force

[System.IO.File]::WriteAllText(
    $ServerPath,
    $text,
    (New-Object System.Text.UTF8Encoding($false))
)

Write-Host ""
Write-Host "analyze_job_market v1.2 ASCII patch inserted successfully." -ForegroundColor Green
Write-Host "Backup:"
Write-Host $backup
Write-Host ""