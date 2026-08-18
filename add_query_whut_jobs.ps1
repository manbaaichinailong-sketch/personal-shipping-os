param(
    [string]$ServerPath = ".\src\server.ts"
)

$ErrorActionPreference = "Stop"

if (-not (Test-Path $ServerPath)) {
    throw "server.ts not found: $ServerPath"
}

$text = [System.IO.File]::ReadAllText($ServerPath)

if ($text -match '"query_whut_jobs"') {
    Write-Host "query_whut_jobs already exists. No changes made." -ForegroundColor Yellow
    exit 0
}

$toolBlock = @'
  server.registerTool(
    "query_whut_jobs",
    {
      description:
        "Query normalized Wuhan University of Technology (WHUT) career-market job postings stored in D1. Supports filters for target track, city, recommendation level, minimum personal-fit score, job nature, and company.",
      inputSchema: {
        target_track: z
          .string()
          .optional()
          .describe(
            "Optional normalized track, e.g. 航运运营/经营、港口运营/业务、船舶管理岸基、船厂/海工经营项目、船级社/检验。"
          ),

        city: z
          .string()
          .optional()
          .describe("Optional city filter, e.g. 上海市、宁波市、武汉市、舟山市。"),

        recommendation: z
          .string()
          .optional()
          .describe("Optional recommendation level, e.g. A-重点关注、B-值得跟踪。"),

        min_personal_fit_score: z
          .number()
          .min(0)
          .max(100)
          .default(0)
          .describe("Minimum personal-fit score, 0-100."),

        job_nature: z
          .string()
          .optional()
          .describe(
            "Optional job nature, e.g. shore_based、shipboard_oceangoing、shipboard_port_tug、shipboard_port_unknown、technical_design。"
          ),

        company: z
          .string()
          .optional()
          .describe("Optional partial company-name match."),

        limit: z
          .number()
          .int()
          .min(1)
          .max(200)
          .default(50)
      }
    },

    async ({
      target_track,
      city,
      recommendation,
      min_personal_fit_score,
      job_nature,
      company,
      limit
    }) => {
      const db = env.shipping_career_history;

      let sql = `
        SELECT
          source_job_id,
          employer_name,
          job_title,
          target_track,
          job_nature,
          recommendation,
          market_relevance_score,
          personal_fit_score,
          province,
          city,
          headcount,
          education,
          salary_min,
          salary_max,
          company_size,
          benefits,
          publish_time,
          school_name,
          school_platform_listed,
          on_campus_verified,
          last_seen_at
        FROM career_job_postings
        WHERE source = 'whut'
          AND is_active = 1
          AND personal_fit_score >= ?
      `;

      const bindings: any[] = [min_personal_fit_score];

      if (target_track) {
        sql += ` AND target_track = ?`;
        bindings.push(target_track);
      }

      if (city) {
        sql += ` AND city = ?`;
        bindings.push(city);
      }

      if (recommendation) {
        sql += ` AND recommendation = ?`;
        bindings.push(recommendation);
      }

      if (job_nature) {
        sql += ` AND job_nature = ?`;
        bindings.push(job_nature);
      }

      if (company) {
        sql += ` AND employer_name LIKE ?`;
        bindings.push(`%${company}%`);
      }

      sql += `
        ORDER BY
          personal_fit_score DESC,
          market_relevance_score DESC,
          publish_time DESC
        LIMIT ?
      `;
      bindings.push(limit);

      const result = await db
        .prepare(sql)
        .bind(...bindings)
        .all();

      return {
        content: [
          {
            type: "text",
            text: JSON.stringify(
              {
                source: "whut",
                filters: {
                  target_track: target_track ?? null,
                  city: city ?? null,
                  recommendation: recommendation ?? null,
                  min_personal_fit_score,
                  job_nature: job_nature ?? null,
                  company: company ?? null,
                  limit
                },
                count: result.results.length,
                rows: result.results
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

$backup = "$ServerPath.query-whut-jobs-backup"
Copy-Item $ServerPath $backup -Force

$newText = $text.Insert($m.Index, $toolBlock)

[System.IO.File]::WriteAllText(
    $ServerPath,
    $newText,
    [System.Text.UTF8Encoding]::new($false)
)

Write-Host ""
Write-Host "query_whut_jobs inserted successfully." -ForegroundColor Green
Write-Host "Backup: $backup" -ForegroundColor Yellow
Write-Host ""
Write-Host "Next check:" -ForegroundColor Cyan
Write-Host 'Select-String -Path .\src\server.ts -Pattern "query_whut_jobs" -Context 3,12'
