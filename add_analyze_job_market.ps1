param(
    [string]$ServerPath = ".\src\server.ts"
)

$ErrorActionPreference = "Stop"

if (-not (Test-Path $ServerPath)) {
    throw "server.ts not found: $ServerPath"
}

$text = [System.IO.File]::ReadAllText($ServerPath)

if ($text -match '"analyze_job_market"') {
    Write-Host "analyze_job_market already exists. No changes made." -ForegroundColor Yellow
    exit 0
}

$toolBlock = @'
  server.registerTool(
    "analyze_job_market",
    {
      description:
        "Analyze the normalized WHUT shipping-related job market stored in D1. Returns market size, high-fit jobs, track/city/company distribution, salary sample statistics, campus-verification coverage, and whether trend analysis is currently supported by snapshot history.",
      inputSchema: {
        min_personal_fit_score: z
          .number()
          .min(0)
          .max(100)
          .default(0)
          .describe("Minimum personal-fit score included in the analysis."),

        job_nature: z
          .string()
          .default("shore_based")
          .describe(
            "Job nature to analyze. Default shore_based. Examples: shore_based, shipboard_oceangoing, shipboard_port_tug, shipboard_port_unknown, technical_design."
          ),

        target_track: z
          .string()
          .optional()
          .describe("Optional normalized target-track filter."),

        city: z
          .string()
          .optional()
          .describe("Optional exact city filter."),

        top_n: z
          .number()
          .int()
          .min(3)
          .max(30)
          .default(10)
          .describe("Number of top tracks, cities and employers to return.")
      }
    },

    async ({
      min_personal_fit_score,
      job_nature,
      target_track,
      city,
      top_n
    }) => {
      const db = env.shipping_career_history;

      let whereSql = `
        WHERE source = 'whut'
          AND is_active = 1
          AND personal_fit_score >= ?
          AND job_nature = ?
      `;

      const baseBindings: any[] = [
        min_personal_fit_score,
        job_nature
      ];

      if (target_track) {
        whereSql += ` AND target_track = ?`;
        baseBindings.push(target_track);
      }

      if (city) {
        whereSql += ` AND city = ?`;
        baseBindings.push(city);
      }

      const summary = await db
        .prepare(`
          SELECT
            COUNT(*) AS job_count,
            COUNT(DISTINCT employer_name) AS employer_count,
            SUM(CASE WHEN personal_fit_score >= 85 THEN 1 ELSE 0 END) AS high_fit_count,
            AVG(personal_fit_score) AS avg_personal_fit_score,
            SUM(CASE WHEN school_platform_listed = 1 THEN 1 ELSE 0 END) AS school_platform_listed_count,
            SUM(CASE WHEN on_campus_verified = 1 THEN 1 ELSE 0 END) AS on_campus_verified_count,
            SUM(CASE WHEN salary_min IS NOT NULL AND salary_max IS NOT NULL THEN 1 ELSE 0 END) AS salary_sample_count,
            AVG(CASE
              WHEN salary_min IS NOT NULL AND salary_max IS NOT NULL
              THEN (salary_min + salary_max) / 2.0
              ELSE NULL
            END) AS avg_salary_midpoint
          FROM career_job_postings
          ${whereSql}
        `)
        .bind(...baseBindings)
        .first();

      const byTrack = await db
        .prepare(`
          SELECT
            target_track,
            COUNT(*) AS job_count,
            COUNT(DISTINCT employer_name) AS employer_count,
            AVG(personal_fit_score) AS avg_personal_fit_score
          FROM career_job_postings
          ${whereSql}
          GROUP BY target_track
          ORDER BY job_count DESC, avg_personal_fit_score DESC
          LIMIT ?
        `)
        .bind(...baseBindings, top_n)
        .all();

      const byCity = await db
        .prepare(`
          SELECT
            COALESCE(NULLIF(city, ''), '未知') AS city,
            COUNT(*) AS job_count,
            COUNT(DISTINCT employer_name) AS employer_count,
            AVG(personal_fit_score) AS avg_personal_fit_score
          FROM career_job_postings
          ${whereSql}
          GROUP BY COALESCE(NULLIF(city, ''), '未知')
          ORDER BY job_count DESC, avg_personal_fit_score DESC
          LIMIT ?
        `)
        .bind(...baseBindings, top_n)
        .all();

      const byEmployer = await db
        .prepare(`
          SELECT
            employer_name,
            COUNT(*) AS job_count,
            MAX(personal_fit_score) AS max_personal_fit_score,
            AVG(personal_fit_score) AS avg_personal_fit_score
          FROM career_job_postings
          ${whereSql}
          GROUP BY employer_name
          ORDER BY job_count DESC, max_personal_fit_score DESC
          LIMIT ?
        `)
        .bind(...baseBindings, top_n)
        .all();

      const salaryBands = await db
        .prepare(`
          SELECT
            CASE
              WHEN salary_min IS NULL OR salary_max IS NULL THEN 'unknown'
              WHEN ((salary_min + salary_max) / 2.0) < 7000 THEN '<7k'
              WHEN ((salary_min + salary_max) / 2.0) < 9000 THEN '7k-9k'
              WHEN ((salary_min + salary_max) / 2.0) < 11000 THEN '9k-11k'
              WHEN ((salary_min + salary_max) / 2.0) < 15000 THEN '11k-15k'
              ELSE '15k+'
            END AS salary_band,
            COUNT(*) AS job_count
          FROM career_job_postings
          ${whereSql}
          GROUP BY salary_band
          ORDER BY
            CASE salary_band
              WHEN '<7k' THEN 1
              WHEN '7k-9k' THEN 2
              WHEN '9k-11k' THEN 3
              WHEN '11k-15k' THEN 4
              WHEN '15k+' THEN 5
              ELSE 6
            END
        `)
        .bind(...baseBindings)
        .all();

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

      return {
        content: [
          {
            type: "text",
            text: JSON.stringify(
              {
                source: "whut",
                filters: {
                  min_personal_fit_score,
                  job_nature,
                  target_track: target_track ?? null,
                  city: city ?? null,
                  top_n
                },
                summary,
                by_track: byTrack.results,
                by_city: byCity.results,
                by_employer: byEmployer.results,
                salary_bands: salaryBands.results,
                snapshot_coverage: snapshotCoverage,
                latest_collection_run: latestRun,
                trend_status: trendStatus,
                evidence_note:
                  "school_platform_listed=1 only proves the job was listed on the WHUT employment platform. on_campus_verified=1 requires separate campus-event evidence."
              },
              null,
              2
            )
          }
        ]
      };
    }
  );

'@

$pattern = '(?m)^\s*server\.registerTool\(\s*\r?\n\s*"analyze_dry_bulk_cycle"'
$m = [regex]::Match($text, $pattern)

if (-not $m.Success) {
    throw 'Could not find the "analyze_dry_bulk_cycle" registration anchor.'
}

$backup = "$ServerPath.analyze-job-market-backup"
Copy-Item $ServerPath $backup -Force

$newText = $text.Insert($m.Index, $toolBlock)

[System.IO.File]::WriteAllText(
    $ServerPath,
    $newText,
    [System.Text.UTF8Encoding]::new($false)
)

Write-Host ""
Write-Host "analyze_job_market inserted successfully." -ForegroundColor Green
Write-Host "Backup: $backup" -ForegroundColor Yellow
Write-Host ""
Write-Host "Next check:" -ForegroundColor Cyan
Write-Host '$env:NODE_NO_WARNINGS="1"; npx -y node@22 .\node_modules\wrangler\bin\wrangler.js deploy --dry-run'
