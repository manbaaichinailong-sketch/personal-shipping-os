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
  const row = await db
    .prepare(`
      SELECT name, type
      FROM sqlite_master
      WHERE name = ?
      LIMIT 1
    `)
    .bind(name)
    .first();

  return row ?? null;
}

async function resolveCycleSummaryView(db: any) {
  const v02 = await objectExists(db, "v_segment_cycle_summary_v02");
  if (v02) return "v_segment_cycle_summary_v02";

  const v01 = await objectExists(db, "v_segment_cycle_summary_v01");
  if (v01) return "v_segment_cycle_summary_v01";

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
        "检查 Personal Shipping OS 核心 D1 表/视图是否存在，并确认当前 Segment Cycle Engine 是 V0.2、V0.1.1 还是未安装。",
      inputSchema: {}
    },
    async () => {
      const db = env.shipping_career_history;

      const required = [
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

      const rows = [] as any[];
      for (const name of required) {
        rows.push({ name, object: await objectExists(db, name) });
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
        objects: rows
      });
    }
  );

  server.registerTool(
    "get_cycle_metric_quality",
    {
      description:
        "读取各航运分市场的 Evidence / Canonical 数据质量摘要与 basis conflicts。先检查覆盖率，再决定是否允许输出周期结论。",
      inputSchema: {
        segment: z.string().optional().describe("可选，如 dry_bulk、container、tanker、gas")
      }
    },
    async ({ segment }) => {
      const db = env.shipping_career_history;

      let qualitySql = `
        SELECT *
        FROM v_cycle_metric_quality_summary
      `;
      const bindings: any[] = [];

      if (segment) {
        qualitySql += ` WHERE segment = ?`;
        bindings.push(segment);
      }

      qualitySql += ` ORDER BY segment`;

      const quality = await db
        .prepare(qualitySql)
        .bind(...bindings)
        .all();

      let conflictSql = `
        SELECT *
        FROM v_cycle_metric_basis_conflicts
      `;
      const conflictBindings: any[] = [];

      if (segment) {
        conflictSql += ` WHERE segment = ?`;
        conflictBindings.push(segment);
      }

      conflictSql += ` ORDER BY segment, subsegment, metric`;

      const conflicts = await db
        .prepare(conflictSql)
        .bind(...conflictBindings)
        .all();

      return textResult({
        segment: segment ?? "all",
        quality: quality.results,
        basis_conflicts: conflicts.results,
        interpretation_rule:
          "Evidence count is a coverage signal, not a cycle label. Missing demand/effective-supply/forward-supply evidence must reduce confidence or produce UNKNOWN."
      });
    }
  );

  server.registerTool(
    "get_segment_cycle_state",
    {
      description:
        "读取分市场 Cycle Engine 输出。优先使用 V0.2 block-state engine；若 V0.2 尚未安装，则回退到 V0.1.1。",
      inputSchema: {
        segment: z.string().optional().describe("如 dry_bulk、container、tanker、gas"),
        subsegment: z.string().optional().describe("如 crude_tanker、product_tanker、lng_carrier、lpg")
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
              text: "Segment Cycle Engine 未安装。请先执行 canonical_metric_layer_v01.sql 与 segment_cycle_engine_v02.sql（或 V0.1.1 fallback）。"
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
          "Cycle position is an upstream external-reality state. It must not be changed merely because a job has high personal fit."
      });
    }
  );

  server.registerTool(
    "get_segment_cycle_evidence",
    {
      description:
        "读取某分市场的完整证据链，包含 observed / estimate / forecast / scenario、source tier、basis、freshness 与 canonical role。",
      inputSchema: {
        segment: z.string().describe("必填，如 dry_bulk、container、tanker、gas"),
        subsegment: z.string().optional(),
        cycle_block: z
          .enum(["demand", "nominal_supply", "effective_supply", "market_confirmation", "structure"])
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
    "query_shipping_history",
    {
      description:
        "查询 D1 中的 UNCTAD/历史航运结构数据。历史数据用于结构和周期对照，不直接替代 2026 实时需求证据。",
      inputSchema: {
        dataset: z.enum([
          "merchant_fleet",
          "seaborne_trade",
          "shipbuilding",
          "ship_recycling",
          "container_port_throughput",
          "liner_connectivity"
        ]),
        economy: z.string().optional(),
        category: z.string().optional(),
        start_date: z.string().optional(),
        end_date: z.string().optional(),
        limit: z.number().int().min(1).max(1000).default(100)
      }
    },
    async ({ dataset, economy, category, start_date, end_date, limit }) => {
      const db = env.shipping_career_history;

      const configs = {
        merchant_fleet: {
          table: "merchant_fleet_history",
          valueColumn: "dwt_thousand",
          categoryColumn: "ship_type"
        },
        seaborne_trade: {
          table: "seaborne_trade_history",
          valueColumn: "metric_tons_thousand",
          categoryColumn: "cargo_type"
        },
        shipbuilding: {
          table: "shipbuilding_history",
          valueColumn: "gross_tonnage",
          categoryColumn: null
        },
        ship_recycling: {
          table: "ship_recycling_history",
          valueColumn: "gross_tonnage",
          categoryColumn: null
        },
        container_port_throughput: {
          table: "container_port_throughput_history",
          valueColumn: "teu",
          categoryColumn: null
        },
        liner_connectivity: {
          table: "liner_connectivity_history",
          valueColumn: "lsci_index",
          categoryColumn: null
        }
      } as const;

      const config = configs[dataset];
      let selectedEconomy = economy;

      if (!selectedEconomy && dataset !== "liner_connectivity") {
        selectedEconomy = "World";
      }

      if (!selectedEconomy && dataset === "liner_connectivity") {
        return {
          content: [
            {
              type: "text" as const,
              text: "liner_connectivity 必须指定 economy。"
            }
          ],
          isError: true
        };
      }

      const categorySelect = config.categoryColumn
        ? `, ${config.categoryColumn} AS category`
        : "";

      let sql = `
        SELECT
          economy
          ${categorySelect},
          ${config.valueColumn} AS value,
          date,
          source
        FROM ${config.table}
        WHERE ${config.valueColumn} IS NOT NULL
      `;

      const bindings: any[] = [];

      if (selectedEconomy) {
        sql += ` AND economy = ?`;
        bindings.push(selectedEconomy);
      }

      if (config.categoryColumn && category) {
        sql += ` AND ${config.categoryColumn} = ?`;
        bindings.push(category);
      }

      if (start_date) {
        sql += ` AND date >= ?`;
        bindings.push(start_date);
      }

      if (end_date) {
        sql += ` AND date <= ?`;
        bindings.push(end_date);
      }

      sql += ` ORDER BY date DESC LIMIT ?`;
      bindings.push(limit);

      const result = await db
        .prepare(sql)
        .bind(...bindings)
        .all();

      return textResult({
        dataset,
        economy: selectedEconomy,
        category: category ?? null,
        count: result.results.length,
        rows: result.results
      });
    }
  );

  server.registerTool(
    "validate_recruitment_market",
    {
      description:
        "在上游已经确定 Role Family / target_track 后，使用 WHUT 招聘数据库验证真实招聘需求。此工具不以 personal_fit_score 作为上游筛选条件。",
      inputSchema: {
        target_track: z.string().describe("已由上游机会模型生成的岗位族/标准化 track"),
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
          "personal_fit_score is returned only as downstream entry-fit context and is not used to decide whether the role family deserves upstream analysis."
      });
    }
  );

  server.registerTool(
    "get_metric_history",
    {
      description: "读取 market_history 中指定指标的历史记录。",
      inputSchema: {
        metric: z.string(),
        limit: z.number().int().min(1).max(365).default(30)
      }
    },
    async ({ metric, limit }) => {
      const db = env.shipping_career_history;
      const result = await db
        .prepare(`
          SELECT metric, value, date, source, created_at
          FROM market_history
          WHERE metric = ?
          ORDER BY date DESC
          LIMIT ?
        `)
        .bind(metric, limit)
        .all();

      return textResult({ metric, rows: result.results });
    }
  );

  return server;
}

export default {
  fetch(request: Request, env: any) {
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
    })(request, env);
  }
};
