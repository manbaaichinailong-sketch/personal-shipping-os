param(
    [string]$ServerPath = ".\src\server.ts"
)

$ErrorActionPreference = "Stop"

if (-not (Test-Path $ServerPath)) {
    throw "server.ts not found: $ServerPath"
}

$text = [System.IO.File]::ReadAllText($ServerPath)

if ($text -match 'market_layers: marketLayers\.results') {
    Write-Host "Market-layer logic already exists. No changes made." -ForegroundColor Yellow
    exit 0
}

$anchor = @'
      const snapshotCoverage = await db
'@

if (-not $text.Contains($anchor)) {
    throw "Could not find snapshotCoverage anchor."
}

$marketBlock = @'
      const marketLayers = await db
        .prepare(`
          SELECT
            CASE
              WHEN target_track IN (
                '航运运营/经营',
                '港口运营/业务',
                '船舶管理岸基',
                '船厂/海工经营项目',
                '船级社/检验'
              ) THEN 'core_target'
              WHEN target_track IN (
                '船厂生产管理',
                '港口技术/设备支持',
                '物流/供应链',
                '航运相关销售'
              ) THEN 'adjacent'
              ELSE 'review_or_non_target'
            END AS market_layer,
            COUNT(*) AS job_count,
            COUNT(DISTINCT employer_name) AS employer_count,
            AVG(personal_fit_score) AS avg_personal_fit_score,
            SUM(CASE WHEN personal_fit_score >= 85 THEN 1 ELSE 0 END) AS high_fit_count,
            AVG(CASE
              WHEN salary_min IS NOT NULL AND salary_max IS NOT NULL
              THEN (salary_min + salary_max) / 2.0
              ELSE NULL
            END) AS avg_salary_midpoint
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
            SUM(CASE WHEN personal_fit_score >= 85 THEN 1 ELSE 0 END) AS high_fit_count
          FROM career_job_postings
          ${whereSql}
            AND target_track IN (
              '航运运营/经营',
              '港口运营/业务',
              '船舶管理岸基',
              '船厂/海工经营项目',
              '船级社/检验'
            )
          GROUP BY target_track
          ORDER BY job_count DESC, avg_personal_fit_score DESC
        `)
        .bind(...baseBindings)
        .all();

'@

$text = $text.Replace($anchor, $marketBlock + $anchor)

$outputAnchor = @'
                salary_bands: salaryBands.results,
                snapshot_coverage: snapshotCoverage,
'@

$outputReplacement = @'
                salary_bands: salaryBands.results,
                market_layers: marketLayers.results,
                core_track_breakdown: coreTrackBreakdown.results,
                market_layer_definition: {
                  core_target: [
                    "航运运营/经营",
                    "港口运营/业务",
                    "船舶管理岸基",
                    "船厂/海工经营项目",
                    "船级社/检验"
                  ],
                  adjacent: [
                    "船厂生产管理",
                    "港口技术/设备支持",
                    "物流/供应链",
                    "航运相关销售"
                  ],
                  review_or_non_target: [
                    "行业公司职能岗",
                    "其他相关",
                    "以及其他未明确映射到核心/相邻方向的岗位"
                  ],
                  note:
                    "review_or_non_target is intentionally not called noise because some jobs in 其他相关 may still require manual review or later reclassification."
                },
                snapshot_coverage: snapshotCoverage,
'@

if (-not $text.Contains($outputAnchor)) {
    throw "Could not find analyze_job_market output anchor."
}

$text = $text.Replace($outputAnchor, $outputReplacement)

$backup = "$ServerPath.analyze-job-market-v12-backup"
Copy-Item $ServerPath $backup -Force

[System.IO.File]::WriteAllText(
    $ServerPath,
    $text,
    [System.Text.UTF8Encoding]::new($false)
)

Write-Host ""
Write-Host "analyze_job_market v1.2 market-layer logic inserted." -ForegroundColor Green
Write-Host "Backup: $backup" -ForegroundColor Yellow
Write-Host ""
Write-Host "Layers:" -ForegroundColor Cyan
Write-Host "  core_target          = 核心目标市场"
Write-Host "  adjacent             = 相邻机会市场"
Write-Host "  review_or_non_target = 待复核/非目标市场"
Write-Host ""
Write-Host "Next:" -ForegroundColor Cyan
Write-Host '$env:NODE_NO_WARNINGS="1"; npx -y node@22 .\node_modules\wrangler\bin\wrangler.js deploy --dry-run'
