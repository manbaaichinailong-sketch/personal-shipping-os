import { McpServer } from "@modelcontextprotocol/server";
import { createMcpHandler } from "agents/mcp/server";
import { z } from "zod";

const textResult = (value: unknown) => ({
  content: [
    {
      type: "text" as const,
      text: JSON.stringify(value, null, 2)
    }
  ]
});

async function objectExists(db: any, name: string) {
  return await db
    .prepare(`
      SELECT name, type
      FROM sqlite_master
      WHERE name = ?
      LIMIT 1
    `)
    .bind(name)
    .first();
}

async function resolveCycleSummaryView(db: any) {
  if (await objectExists(db, "v_segment_cycle_summary_v02")) {
    return "v_segment_cycle_summary_v02";
  }

  if (await objectExists(db, "v_segment_cycle_summary_v01")) {
    return "v_segment_cycle_summary_v01";
  }

  return null;
}

function createServer(env: any) {
  const server = new McpServer({
    name: "Personal Shipping OS",
    version: "2.0.0-alpha"
  });

  server.registerTool(
    "get_system_status",
    {
      description:
        "检查 Personal Shipping OS 核心 D1 表/视图是否存在，并确认当前 Segment Cycle Engine 版本。",
      inputSchema: {}
    },
    async () => {
      const db = env.shipping_career_history;
      const names = [
        "cycle_metric_evidence",
        "cycle_metric_definitions",
        "v_cycle_evidence_classified",
        "v_cycle_metric_canonical",
        "v_cycle_metric_quality_summary",
        "v_cycle_metric_basis_conflicts",
        "v_segment_cycle_summary_v02",
        "v_segment_cycle_summary_v01",
        "career_job_postings",
        "career_job_snapshots",
        "career_campus_events"
      ];

      const objects = [] as any[];
      for (const name of names) {
        objects.push({ name, object: await objectExists(db, name) });
      }

      const cycleView = await resolveCycleSummaryView(db);

      return textResult({
        system: "Personal Shipping OS",
        architecture:
          "Evidence -> Canonical Metrics -> Segment Cycle -> Opportunity -> Recruitment Validation -> Personal Fit",
        active_cycle_summary_view: cycleView,
        cycle_engine_status:
          cycleView === "v_segment_cycle_summary_v02"
            ? "V0.2 available"
            : cycleView === "v_segment_cycle_summary_v01"
              ? "V0.1.1 fallback"
              : "not installed",
        objects
      });
    }
  );

  server.registerTool(
    "get_cycle_metric_quality",
    {
      description:
        "读取分市场 Evidence / Canonical 数据质量摘要与 basis conflicts。Evidence count 只表示覆盖率，不直接决定周期位置。",
      inputSchema: {
        segment: z
          .string()
          .optional()
          .describe("可选，如 dry_bulk、container、tanker、gas")
      }
    },
    async ({ segment }) => {
      const db = env.shipping_career_history;

      let qualitySql = `SELECT * FROM v_cycle_metric_quality_summary`;
      const qualityBindings: any[] = [];
      if (segment) {
        qualitySql += ` WHERE segment = ?`;
        qualityBindings.push(segment);
      }
      qualitySql += ` ORDER BY segment`;

      let conflictSql = `SELECT * FROM v_cycle_metric_basis_conflicts`;
      const conflictBindings: any[] = [];
      if (segment) {
        conflictSql += ` WHERE segment = ?`;
        conflictBindings.push(segment);
      }
      conflictSql += ` ORDER BY segment, subsegment, metric`;

      const [quality, conflicts] = await Promise.all([
        db.prepare(qualitySql).bind(...qualityBindings).all(),
        db.prepare(conflictSql).bind(...conflictBindings).all()
      ]);

      return textResult({
        segment: segment ?? "all",
        quality: quality.results,
        basis_conflicts: conflicts.results,
        rule:
          "Missing critical demand / effective-supply / forward-supply evidence must reduce confidence or return UNKNOWN."
      });
    }
  );

  server.registerTool(
    "get_segment_cycle_state",
    {
      description:
        "读取分市场 Cycle Engine 输出。优先使用 V0.2 block-state engine；V0.2 未安装时回退到 V0.1.1。",
      inputSchema: {
        segment: z
          .string()
          .optional()
          .describe("如 dry_bulk、container、tanker、gas"),
        subsegment: z.string().optional()
      }
    },
    async ({ segment, subsegment }) => {
      const db = env.shipping_career_history;
      const view = await resolveCycleSummaryView(db);

      if (!view) {
        return {
          content: [
            {
              type: "text" as const,
              text:
                "Segment Cycle Engine 未安装。请先执行 canonical_metric_layer_v01.sql 与 segment_cycle_engine_v011_patch.sql；如需 V0.2，再执行 segment_cycle_engine_v02.sql。"
            }
          ],
          isError: true
        };
      }

      let sql = `SELECT * FROM ${view} WHERE 1=1`;
      const bindings: any[] = [];

      if (segment) {
        sql += ` AND segment = ?`;
        bindings.push(segment);
      }

      if (subsegment) {
        sql += ` AND COALESCE(subsegment, '') = ?`;
        bindings.push(subsegment);
      }

      sql += ` ORDER BY segment, subsegment`;

      const result = await db
        .prepare(sql)
        .bind(...bindings)
        .all();

      return textResult({
        engine_view: view,
        count: result.results.length,
        rows: result.results,
        governance:
          "Cycle position is an upstream external-reality state and must not be changed merely because a job has high Personal Fit."
      });
    }
  );

  server.registerTool(
    "get_segment_cycle_evidence",
    {
      description:
        "读取某分市场的证据链：observed / estimate / forecast / scenario、source tier、basis、freshness 与 canonical role。",
      inputSchema: {
        segment: z.string(),
        subsegment: z.string().optional(),
        cycle_block: z
          .enum([
            "demand",
            "nominal_supply",
            "effective_supply",
            "market_confirmation",
            "structure"
          ])
          .optional(),
        evidence_role: z
          .enum([
            "CANONICAL_ELIGIBLE",
            "CROSS_VALIDATION",
            "SCENARIO_OR_EFFECTIVE",
            "FORECAST_OR_FORWARD",
            "STALE",
            "EVIDENCE_ONLY"
          ])
          .optional(),
        limit: z.number().int().min(1).max(300).default(100)
      }
    },
    async ({ segment, subsegment, cycle_block, evidence_role, limit }) => {
      const db = env.shipping_career_history;

      let sql = `
        SELECT
          evidence_id,
          segment,
          subsegment,
          cycle_block,
          metric,
          value,
          value_low,
          value_high,
          unit,
          qualifier,
          basis,
          observation_date,
          period_label,
          value_type,
          source_id,
          source_title,
          source_ref,
          source_tier,
          confidence,
          canonical_status,
          freshness_status,
          evidence_role,
          notes
        FROM v_cycle_evidence_classified
        WHERE segment = ?
      `;

      const bindings: any[] = [segment];

      if (subsegment) {
        sql += ` AND COALESCE(subsegment, '') = ?`;
        bindings.push(subsegment);
      }

      if (cycle_block) {
        sql += ` AND cycle_block = ?`;
        bindings.push(cycle_block);
      }

      if (evidence_role) {
        sql += ` AND evidence_role = ?`;
        bindings.push(evidence_role);
      }

      sql += `
        ORDER BY
          CASE freshness_status
            WHEN 'current' THEN 1
            WHEN 'recent' THEN 2
            WHEN 'stale' THEN 4
            ELSE 3
          END,
          observation_date DESC,
          metric,
          evidence_id
        LIMIT ?
      `;
      bindings.push(limit);

      const result = await db
        .prepare(sql)
        .bind(...bindings)
        .all();

      return textResult({
        segment,
        subsegment: subsegment ?? null,
        cycle_block: cycle_block ?? null,
        evidence_role: evidence_role ?? null,
        count: result.results.length,
        rows: result.results
      });
    }
  );

  server.registerTool(
    "validate_recruitment_market",
    {
      description:
        "在上游已经生成 Role Family / target_track 后，用 WHUT 招聘数据库验证真实需求。不会使用 personal_fit_score 决定是否研究该岗位族。",
      inputSchema: {
        target_track: z.string(),
        job_nature: z.string().default("shore_based"),
        city: z.string().optional(),
        company: z.string().optional(),
        limit: z.number().int().min(1).max(200).default(50)
      }
    },
    async ({ target_track, job_nature, city, company, limit }) => {
      const db = env.shipping_career_history;

      let whereSql = `
        WHERE source = 'whut'
          AND is_active = 1
          AND target_track = ?
          AND job_nature = ?
      `;
      const bindings: any[] = [target_track, job_nature];

      if (city) {
        whereSql += ` AND city = ?`;
        bindings.push(city);
      }

      if (company) {
        whereSql += ` AND employer_name LIKE ?`;
        bindings.push(`%${company}%`);
      }

      const summary = await db
        .prepare(`
          SELECT
            COUNT(*) AS job_count,
            COUNT(DISTINCT employer_name) AS employer_count,
            SUM(CASE WHEN school_platform_listed = 1 THEN 1 ELSE 0 END)
              AS school_platform_listed_count,
            SUM(CASE WHEN on_campus_verified = 1 THEN 1 ELSE 0 END)
              AS on_campus_verified_count,
            SUM(CASE
              WHEN salary_min IS NOT NULL AND salary_max IS NOT NULL
              THEN 1 ELSE 0 END
            ) AS salary_sample_count,
            AVG(CASE
              WHEN salary_min IS NOT NULL AND salary_max IS NOT NULL
              THEN (salary_min + salary_max) / 2.0
              ELSE NULL
            END) AS avg_salary_midpoint
          FROM career_job_postings
          ${whereSql}
        `)
        .bind(...bindings)
        .first();

      const rows = await db
        .prepare(`
          SELECT
            source_job_id,
            employer_name,
            job_title,
            target_track,
            job_nature,
            province,
            city,
            education,
            salary_min,
            salary_max,
            headcount,
            publish_time,
            school_platform_listed,
            on_campus_verified,
            personal_fit_score,
            personal_fit_reason,
            last_seen_at
          FROM career_job_postings
          ${whereSql}
          ORDER BY
            on_campus_verified DESC,
            school_platform_listed DESC,
            publish_time DESC,
            employer_name,
            job_title
          LIMIT ?
        `)
        .bind(...bindings, limit)
        .all();

      return textResult({
        purpose:
          "Recruitment validation after upstream cycle/opportunity analysis; not opportunity generation.",
        filters: {
          target_track,
          job_nature,
          city: city ?? null,
          company: company ?? null
        },
        summary,
        count: rows.results.length,
        rows: rows.results,
        personal_fit_note:
          "personal_fit_score is returned only as downstream entry-fit context and is not used as an upstream filter."
      });
    }
  );

  return server;
}

export default {
  fetch(request, env, ctx) {
    const url = new URL(request.url);

    if (url.pathname === "/") {
      return new Response(
        "Personal Shipping OS v2 alpha\nMCP endpoint: /mcp\n",
        { headers: { "content-type": "text/plain; charset=utf-8" } }
      );
    }

    return createMcpHandler(() => createServer(env), {
      route: "/mcp",
      responseMode: "auto"
    })(request, env, ctx);
  }
} satisfies ExportedHandler;
