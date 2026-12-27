import { McpServer } from "@modelcontextprotocol/server";
import { createMcpHandler } from "agents/mcp/server";
import { z } from "zod";
import {
  generateRoleCandidates,
  PRIORITY_ORDER,
  RECRUITMENT_ORDER,
  type Priority
} from "./role_generator_v02";
import { validateCandidateRecruitmentJD } from "./jd_aware_recruitment_validator";
import { getChokepointStatus, ingestPortWatch } from "./portwatch";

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
    version: "2.2.1-alpha"
  });

  server.registerTool(
    "get_system_status",
    {
      description:
        "检查 Personal Shipping OS V2.2.1：Cycle Engine、block-driven Role Generator、JD-aware Recruitment Validator 与 D1 数据对象。",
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
      const jdCoverage = await db
        .prepare(`
          SELECT
            COUNT(DISTINCT source_job_id) AS full_jd_job_count,
            MAX(snapshot_time) AS latest_full_jd_snapshot_time
          FROM career_job_snapshots
          WHERE source = 'whut'
            AND raw_payload IS NOT NULL
            AND json_valid(raw_payload)
            AND COALESCE(
              json_extract(raw_payload, '$.data.jobInfo.remarks'),
              json_extract(raw_payload, '$.data.remarks')
            ) IS NOT NULL
        `)
        .first();

      return textResult({
        system: "Personal Shipping OS",
        version: "2.2.1-alpha",
        architecture:
          "Evidence -> Canonical Metrics -> Segment Cycle Blocks -> Opportunity Node -> Role Family -> JD-aware Recruitment Validation -> Personal Fit",
        role_generation_policy:
          "Role families are generated from explicit Demand / Nominal Supply / Effective Supply block configurations, not from user-supplied target roles.",
        recruitment_policy:
          "Only full-JD core-keyword matches can confirm a Role Family. Title-only core matches and support-only matches cannot confirm it; exclusion keywords override positive matches.",
        active_cycle_summary_view: cycleView,
        cycle_engine_status:
          cycleView === "v_segment_cycle_summary_v02"
            ? "V0.2 available"
            : cycleView === "v_segment_cycle_summary_v01"
              ? "V0.1.1 fallback"
              : "not installed",
        opportunity_role_engine_status: "V0.2 block-driven role engine available",
        recruitment_validator_status: "V0.1 JD-aware validator available",
        jd_coverage: jdCoverage,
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
        segment: z.string().optional().describe("可选，如 dry_bulk、container、tanker、gas")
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
        segment: z.string().optional().describe("如 dry_bulk、container、tanker、gas"),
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
              text: "Segment Cycle Engine 未安装，无法读取周期。"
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
      const result = await db.prepare(sql).bind(...bindings).all();

      return textResult({
        engine_view: view,
        count: result.results.length,
        rows: result.results,
        governance:
          "Cycle position is upstream external reality and cannot be changed because a job has high Personal Fit."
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
        ORDER BY observation_date DESC, metric, evidence_id
        LIMIT ?
      `;
      bindings.push(limit);

      const result = await db.prepare(sql).bind(...bindings).all();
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
    "recommend_roles",
    {
      description:
        "不给岗位名、不要求 target_track。系统从当前周期 block-state 自动生成 Role Family，再读取 WHUT 最新完整 JD 做严格招聘验证，最后附 Personal Fit 下游上下文。",
      inputSchema: {
        job_nature: z.string().default("shore_based"),
        limit_per_family: z.number().int().min(1).max(20).default(5)
      }
    },
    async ({ job_nature, limit_per_family }) => {
      const db = env.shipping_career_history;
      const view = await resolveCycleSummaryView(db);

      if (!view) {
        return {
          content: [
            {
              type: "text" as const,
              text: "Segment Cycle Engine 未安装，无法生成岗位。"
            }
          ],
          isError: true
        };
      }

      const cycleResult = await db
        .prepare(`SELECT * FROM ${view} ORDER BY segment, subsegment`)
        .all();

      const candidates = generateRoleCandidates(cycleResult.results);
      const recommendations: any[] = [];

      for (const candidate of candidates) {
        const recruitment = await validateCandidateRecruitmentJD(
          db,
          candidate,
          job_nature,
          limit_per_family
        );
        recommendations.push({ ...candidate, recruitment });
      }

      recommendations.sort((a, b) => {
        const priorityDelta =
          PRIORITY_ORDER[a.upstream_priority as Priority] -
          PRIORITY_ORDER[b.upstream_priority as Priority];
        if (priorityDelta !== 0) return priorityDelta;

        const recruitmentDelta =
          (RECRUITMENT_ORDER[a.recruitment.recruitment_status] ?? 99) -
          (RECRUITMENT_ORDER[b.recruitment.recruitment_status] ?? 99);
        if (recruitmentDelta !== 0) return recruitmentDelta;

        const coverageDelta =
          Number(b.recruitment.jd_coverage_count ?? 0) -
          Number(a.recruitment.jd_coverage_count ?? 0);
        if (coverageDelta !== 0) return coverageDelta;

        return (
          Number(b.recruitment.jd_core_count ?? 0) -
          Number(a.recruitment.jd_core_count ?? 0)
        );
      });

      const unresolvedSegments = cycleResult.results
        .filter(
          (r: any) =>
            r.cycle_position === "UNKNOWN" || r.evidence_gate !== "PASS_CORE_BLOCKS"
        )
        .map((r: any) => ({
          segment: r.segment,
          subsegment: r.subsegment ?? null,
          cycle_position: r.cycle_position,
          confidence: r.confidence,
          evidence_gate: r.evidence_gate,
          reason:
            "No role family generated because upstream cycle evidence is insufficient. UNKNOWN is preserved rather than inventing an opportunity."
        }));

      const generatedKeys = new Set(
        candidates.map((c) => `${c.segment}::${c.subsegment ?? ""}`)
      );
      const unmappedBlockConfigurations = cycleResult.results
        .filter(
          (r: any) =>
            r.cycle_position !== "UNKNOWN" &&
            r.evidence_gate === "PASS_CORE_BLOCKS" &&
            !generatedKeys.has(`${r.segment}::${r.subsegment ?? ""}`)
        )
        .map((r: any) => ({
          segment: r.segment,
          subsegment: r.subsegment ?? null,
          cycle_position: r.cycle_position,
          confidence: r.confidence,
          demand_state: r.demand_state,
          nominal_supply_state: r.nominal_supply_state,
          effective_supply_state: r.effective_supply_state,
          market_confirmation_state: r.market_confirmation_state,
          reason:
            "Core cycle blocks are available, but V0.2 has no explicit Opportunity/Role rule for this exact block configuration. No generic role is invented."
        }));

      return textResult({
        purpose:
          "System-generated role recommendations validated by actual job-description evidence. No role name or target_track is supplied by the user.",
        architecture:
          "Cycle block states -> Opportunity node -> Role family -> JD-aware recruitment validation -> Personal Fit context",
        validator_version: "JD-Aware Recruitment Validator V0.1",
        input_policy: {
          user_supplied_role: false,
          user_supplied_target_track: false,
          job_nature
        },
        recommendation_count: recommendations.length,
        recommendations,
        unresolved_segments: unresolvedSegments,
        unmapped_block_configurations: unmappedBlockConfigurations,
        governance: [
          "External reality comes first: Personal Fit cannot create or upgrade an upstream opportunity.",
          "Role generation reads Demand / Nominal Supply / Effective Supply block configurations directly; a broad cycle label alone is insufficient.",
          "Only full-JD role-specific core-keyword matches can confirm a Role Family.",
          "Title-only core matches and support-only matches are downgraded; exclusion keywords override positive matches.",
          "Poor JD coverage reduces recruitment-validation confidence and must not be treated as strong negative market evidence.",
          "UNKNOWN or unmapped block configurations produce no invented role recommendation.",
          "Ranking uses upstream opportunity tier first, JD-aware recruitment status second, JD evidence coverage third; Personal Fit remains downstream context."
        ]
      });
    }
  );

  server.registerTool(
    "validate_recruitment_market",
    {
      description:
        "兼容性工具：在上游已经产生 target_track 后查询 WHUT 招聘库。正常岗位推荐优先使用 recommend_roles。",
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
          "Recruitment lookup after upstream opportunity analysis; not opportunity generation.",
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
          "personal_fit_score is downstream entry-fit context only."
      });
    }
  );

  server.registerTool(
    "get_chokepoint_status",
    {
      description:
        "IMF PortWatch 咽喉要道日频证据（只读，不进周期评分）：观测通行量与估算运量的 7/28 日均值、环比与同比相对变化、船型拆分、滞后与 AIS 盲区标注。数据过期或未安装时返回 UNKNOWN。portid 与 segment 二选一，都不填返回系统性咽喉（苏伊士/曼德/好望角/巴拿马/霍尔木兹/马六甲）。",
      inputSchema: {
        portid: z.string().optional(),
        segment: z.enum(["container", "dry_bulk", "tanker"]).optional(),
        as_of: z.string().optional()
      }
    },
    async ({ portid, segment, as_of }) => {
      const db = env.shipping_career_history;
      try {
        return textResult(await getChokepointStatus(db, { portid, segment, asOf: as_of }));
      } catch (error) {
        return textResult({
          evidence_status: "UNKNOWN",
          reason: error instanceof Error ? error.message : String(error)
        });
      }
    }
  );

  return server;
}

function timingSafeEqual(a: string, b: string): boolean {
  const enc = new TextEncoder();
  const ba = enc.encode(a);
  const bb = enc.encode(b);
  let diff = ba.length ^ bb.length;
  const len = Math.max(ba.length, bb.length);
  for (let i = 0; i < len; i += 1) diff |= (ba[i % ba.length] ?? 0) ^ (bb[i % bb.length] ?? 0);
  return diff === 0;
}

export default {
  fetch(request, env, ctx) {
    const url = new URL(request.url);

    // MCP auth: fail closed. The Alpha URL is documented, so /mcp
    // requires Authorization: Bearer <MCP_AUTH_TOKEN> (Worker secret).
    if (url.pathname === "/mcp") {
      const token = (env as any).MCP_AUTH_TOKEN as string | undefined;
      if (!token) {
        return new Response("MCP auth not configured", { status: 503 });
      }
      const header = request.headers.get("authorization") ?? "";
      const presented = header.startsWith("Bearer ") ? header.slice(7) : "";
      if (!presented || !timingSafeEqual(presented, token)) {
        return new Response("Unauthorized", {
          status: 401,
          headers: { "www-authenticate": 'Bearer realm="personal-shipping-os"' }
        });
      }
    }

    if (url.pathname === "/") {
      return new Response(
        "Personal Shipping OS v2.2.1 alpha\nMCP endpoint: /mcp\nAuto role tool: recommend_roles\nRecruitment validator: JD-aware V0.1\n",
        { headers: { "content-type": "text/plain; charset=utf-8" } }
      );
    }

    return createMcpHandler(() => createServer(env), {
      route: "/mcp",
      responseMode: "auto"
    })(request, env, ctx);
  },

  // Weekly PortWatch ingest (cron in wrangler.v221.deploy.jsonc:
  // Wed 08:00 Beijing = Tue 24:00 UTC, after the Tuesday ET release).
  // This is the only scheduled handler; do not add another entry point.
  async scheduled(controller, env, ctx) {
    // Propagate failure to the scheduler instead of swallowing it; the
    // run row already records the failure stage for the status tool.
    ctx.waitUntil(ingestPortWatch((env as any).shipping_career_history));
  }
} satisfies ExportedHandler;
