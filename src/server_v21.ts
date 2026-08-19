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

type RoleCandidate = {
  rule_id: string;
  segment: string;
  subsegment: string | null;
  cycle_position: string;
  cycle_confidence: string;
  opportunity_node: string;
  role_family: string;
  target_track: string;
  recruitment_keywords: string[];
  upstream_priority: "A" | "A_MINUS" | "A_CONDITIONAL" | "B_PLUS" | "B";
  mechanism: string;
  inference_basis: string;
};

const PRIORITY_ORDER: Record<RoleCandidate["upstream_priority"], number> = {
  A: 1,
  A_MINUS: 2,
  A_CONDITIONAL: 3,
  B_PLUS: 4,
  B: 5
};

const RECRUITMENT_ORDER: Record<string, number> = {
  ROLE_KEYWORD_CONFIRMED: 1,
  ROLE_KEYWORD_LIMITED: 2,
  TRACK_ONLY: 3,
  NO_RECRUITMENT_EVIDENCE: 4
};

function pushCandidate(
  out: RoleCandidate[],
  row: any,
  candidate: Omit<
    RoleCandidate,
    "segment" | "subsegment" | "cycle_position" | "cycle_confidence"
  >
) {
  out.push({
    ...candidate,
    segment: row.segment,
    subsegment: row.subsegment ?? null,
    cycle_position: row.cycle_position,
    cycle_confidence: row.confidence
  });
}

function generateRoleCandidates(cycleRows: any[]): RoleCandidate[] {
  const out: RoleCandidate[] = [];

  for (const row of cycleRows) {
    // No opportunity invention when the cycle engine itself failed its core gate.
    if (row.evidence_gate !== "PASS_CORE_BLOCKS") continue;
    if (row.cycle_position === "UNKNOWN") continue;

    if (row.segment === "dry_bulk") {
      if (row.cycle_position === "TIGHTENING") {
        pushCandidate(out, row, {
          rule_id: "DRY_TIGHTENING_01",
          opportunity_node: "FREIGHT_MARGIN_CAPTURE",
          role_family: "Chartering / Freight Trading",
          target_track: "航运运营/经营",
          recruitment_keywords: ["租船", "Chartering", "经营", "商务", "运价", "货运"],
          upstream_priority: "A_CONDITIONAL",
          mechanism:
            "Dry-bulk demand is outgrowing effective supply while nominal supply remains disciplined/moderate; commercial freight exposure and chartering decision quality become more valuable.",
          inference_basis:
            "RULE_V0.1_FROM_CYCLE_BLOCKS; conditional because current dry-bulk demand/effective-supply inputs remain scenario-heavy."
        });

        pushCandidate(out, row, {
          rule_id: "DRY_TIGHTENING_02",
          opportunity_node: "VOYAGE_EXECUTION_LEVERAGE",
          role_family: "Commercial / Voyage Operations",
          target_track: "航运运营/经营",
          recruitment_keywords: ["船务", "运营", "操作", "调度", "航运"],
          upstream_priority: "A_CONDITIONAL",
          mechanism:
            "Tighter freight conditions increase the value of voyage execution, schedule control, port coordination and commercial-operational decisions.",
          inference_basis:
            "RULE_V0.1_FROM_CYCLE_BLOCKS; conditional until observed ton-mile/ship-demand history improves confidence."
        });

        pushCandidate(out, row, {
          rule_id: "DRY_TIGHTENING_03",
          opportunity_node: "MARKET_SIGNALING",
          role_family: "Market Intelligence / Freight Analysis",
          target_track: "行业公司职能岗",
          recruitment_keywords: ["市场", "分析", "研究", "运价", "经营"],
          upstream_priority: "B_PLUS",
          mechanism:
            "When demand/supply balance tightens, freight-market monitoring and forward-supply interpretation have higher decision value.",
          inference_basis: "RULE_V0.1_FROM_CYCLE_BLOCKS"
        });

        pushCandidate(out, row, {
          rule_id: "DRY_TIGHTENING_04",
          opportunity_node: "COMMERCIAL_RISK_CONTROL",
          role_family: "Commercial Risk / Planning",
          target_track: "行业公司职能岗",
          recruitment_keywords: ["风险", "风控", "计划", "经营", "商务"],
          upstream_priority: "B_PLUS",
          mechanism:
            "Higher freight sensitivity raises the value of planning, exposure control and commercial-risk discipline.",
          inference_basis: "RULE_V0.1_FROM_CYCLE_BLOCKS"
        });
      } else if (row.cycle_position === "BALANCED") {
        pushCandidate(out, row, {
          rule_id: "DRY_BALANCED_01",
          opportunity_node: "EXECUTION_EFFICIENCY",
          role_family: "Commercial / Voyage Operations",
          target_track: "航运运营/经营",
          recruitment_keywords: ["船务", "运营", "操作", "调度", "航运"],
          upstream_priority: "B_PLUS",
          mechanism:
            "Balanced conditions reduce pure cycle beta and shift value toward execution quality and cost discipline.",
          inference_basis: "RULE_V0.1_FROM_CYCLE_BLOCKS"
        });
        pushCandidate(out, row, {
          rule_id: "DRY_BALANCED_02",
          opportunity_node: "MARKET_DISCIPLINE",
          role_family: "Market Intelligence / Commercial Planning",
          target_track: "行业公司职能岗",
          recruitment_keywords: ["市场", "计划", "分析", "经营"],
          upstream_priority: "B",
          mechanism:
            "Near-balanced markets reward disciplined planning and signal interpretation rather than aggressive expansion exposure.",
          inference_basis: "RULE_V0.1_FROM_CYCLE_BLOCKS"
        });
      } else if (row.cycle_position === "LOOSENING") {
        pushCandidate(out, row, {
          rule_id: "DRY_LOOSENING_01",
          opportunity_node: "COST_AND_RISK_DEFENSE",
          role_family: "Commercial Risk / Cost Planning",
          target_track: "行业公司职能岗",
          recruitment_keywords: ["风险", "风控", "成本", "计划", "经营"],
          upstream_priority: "B_PLUS",
          mechanism:
            "When effective/nominal supply pressure rises relative to demand, defensive commercial planning and cost control become more valuable than pure freight-beta roles.",
          inference_basis: "RULE_V0.1_FROM_CYCLE_BLOCKS"
        });
        pushCandidate(out, row, {
          rule_id: "DRY_LOOSENING_02",
          opportunity_node: "EXECUTION_EFFICIENCY",
          role_family: "Voyage Operations / Cost Control",
          target_track: "航运运营/经营",
          recruitment_keywords: ["运营", "操作", "船务", "成本", "调度"],
          upstream_priority: "B",
          mechanism:
            "Looser freight conditions increase pressure on voyage economics, operational efficiency and controllable cost.",
          inference_basis: "RULE_V0.1_FROM_CYCLE_BLOCKS"
        });
      } else {
        pushCandidate(out, row, {
          rule_id: "DRY_MIXED_01",
          opportunity_node: "MARKET_AND_RISK_NAVIGATION",
          role_family: "Market Intelligence / Commercial Risk",
          target_track: "行业公司职能岗",
          recruitment_keywords: ["市场", "分析", "风险", "计划", "经营"],
          upstream_priority: "B_PLUS",
          mechanism:
            "Mixed block states increase the value of monitoring, scenario interpretation and risk-aware commercial planning.",
          inference_basis: "RULE_V0.1_FROM_CYCLE_BLOCKS"
        });
      }
    }

    if (row.segment === "container") {
      if (row.cycle_position === "MIXED") {
        pushCandidate(out, row, {
          rule_id: "CONTAINER_MIXED_01",
          opportunity_node: "CAPACITY_ALLOCATION",
          role_family: "Network / Capacity Planning",
          target_track: "航运运营/经营",
          recruitment_keywords: ["航线", "运力", "箱管", "计划", "调度"],
          upstream_priority: "A",
          mechanism:
            "Observed demand is strong while the orderbook is heavy and effective tightness is disruption-dependent; capacity allocation and network decisions have high leverage under conflicting blocks.",
          inference_basis: "RULE_V0.1_FROM_OBSERVED_PLUS_SCENARIO_BLOCK_CONFLICT"
        });

        pushCandidate(out, row, {
          rule_id: "CONTAINER_MIXED_02",
          opportunity_node: "REVENUE_OPTIMIZATION",
          role_family: "Revenue / Pricing / Commercial Planning",
          target_track: "航运运营/经营",
          recruitment_keywords: ["商务", "市场", "经营", "运价", "收益"],
          upstream_priority: "A_MINUS",
          mechanism:
            "A mixed market with strong cargo growth but heavy forward supply increases the value of pricing, revenue quality and commercial discipline rather than simple volume expansion.",
          inference_basis: "RULE_V0.1_FROM_OBSERVED_PLUS_SCENARIO_BLOCK_CONFLICT"
        });

        pushCandidate(out, row, {
          rule_id: "CONTAINER_MIXED_03",
          opportunity_node: "SCHEDULE_CONTROL",
          role_family: "Schedule Reliability / Operations Control",
          target_track: "航运运营/经营",
          recruitment_keywords: ["船务", "运营", "调度", "操作", "航线"],
          upstream_priority: "A_MINUS",
          mechanism:
            "Route disruption materially supports effective tightness, so schedule control, operational recovery and network execution remain decision-critical.",
          inference_basis: "RULE_V0.1_FROM_ROUTE_NORMALIZATION_RISK"
        });

        pushCandidate(out, row, {
          rule_id: "CONTAINER_MIXED_04",
          opportunity_node: "COST_PERFORMANCE_CONTROL",
          role_family: "Commercial Operations / Cost & Performance",
          target_track: "行业公司职能岗",
          recruitment_keywords: ["成本", "绩效", "经营", "商务", "计划"],
          upstream_priority: "B_PLUS",
          mechanism:
            "Heavy pipeline risk raises the importance of unit-cost, performance and commercial-control roles as market tightness normalizes.",
          inference_basis: "RULE_V0.1_FROM_HEAVY_PIPELINE_RISK"
        });
      } else if (row.cycle_position === "TIGHTENING") {
        pushCandidate(out, row, {
          rule_id: "CONTAINER_TIGHTENING_01",
          opportunity_node: "REVENUE_CAPTURE",
          role_family: "Revenue / Pricing / Commercial Planning",
          target_track: "航运运营/经营",
          recruitment_keywords: ["商务", "市场", "经营", "运价", "收益"],
          upstream_priority: "A",
          mechanism:
            "Tightening container conditions increase the value of revenue capture and commercial allocation.",
          inference_basis: "RULE_V0.1_FROM_CYCLE_BLOCKS"
        });
        pushCandidate(out, row, {
          rule_id: "CONTAINER_TIGHTENING_02",
          opportunity_node: "CAPACITY_ALLOCATION",
          role_family: "Network / Capacity Planning",
          target_track: "航运运营/经营",
          recruitment_keywords: ["航线", "运力", "箱管", "计划", "调度"],
          upstream_priority: "A_MINUS",
          mechanism:
            "Tight capacity makes network allocation and equipment/capacity planning more valuable.",
          inference_basis: "RULE_V0.1_FROM_CYCLE_BLOCKS"
        });
      } else if (row.cycle_position === "BALANCED") {
        pushCandidate(out, row, {
          rule_id: "CONTAINER_BALANCED_01",
          opportunity_node: "NETWORK_EFFICIENCY",
          role_family: "Network / Capacity Planning",
          target_track: "航运运营/经营",
          recruitment_keywords: ["航线", "运力", "箱管", "计划", "调度"],
          upstream_priority: "A_MINUS",
          mechanism:
            "Balanced conditions reward network efficiency and capacity discipline more than cycle chasing.",
          inference_basis: "RULE_V0.1_FROM_CYCLE_BLOCKS"
        });
        pushCandidate(out, row, {
          rule_id: "CONTAINER_BALANCED_02",
          opportunity_node: "SCHEDULE_CONTROL",
          role_family: "Schedule Reliability / Operations Control",
          target_track: "航运运营/经营",
          recruitment_keywords: ["船务", "运营", "调度", "操作", "航线"],
          upstream_priority: "B_PLUS",
          mechanism:
            "Stable market balance increases the relative importance of reliability, utilization and execution quality.",
          inference_basis: "RULE_V0.1_FROM_CYCLE_BLOCKS"
        });
      } else if (row.cycle_position === "LOOSENING") {
        pushCandidate(out, row, {
          rule_id: "CONTAINER_LOOSENING_01",
          opportunity_node: "COST_AND_CAPACITY_DEFENSE",
          role_family: "Capacity / Cost Control",
          target_track: "航运运营/经营",
          recruitment_keywords: ["运力", "成本", "航线", "计划", "箱管"],
          upstream_priority: "A_MINUS",
          mechanism:
            "Loosening conditions and excess forward supply increase the value of capacity discipline and cost control.",
          inference_basis: "RULE_V0.1_FROM_CYCLE_BLOCKS"
        });
        pushCandidate(out, row, {
          rule_id: "CONTAINER_LOOSENING_02",
          opportunity_node: "SCHEDULE_EFFICIENCY",
          role_family: "Operations Control / Schedule Reliability",
          target_track: "航运运营/经营",
          recruitment_keywords: ["船务", "运营", "调度", "操作", "航线"],
          upstream_priority: "B_PLUS",
          mechanism:
            "When market beta weakens, utilization and execution quality become more important for preserving economics.",
          inference_basis: "RULE_V0.1_FROM_CYCLE_BLOCKS"
        });
      }
    }
  }

  return out.sort(
    (a, b) =>
      PRIORITY_ORDER[a.upstream_priority] - PRIORITY_ORDER[b.upstream_priority]
  );
}

async function validateCandidateRecruitment(
  db: any,
  candidate: RoleCandidate,
  jobNature: string,
  limitPerFamily: number
) {
  const trackSummary = await db
    .prepare(`
      SELECT
        COUNT(*) AS job_count,
        COUNT(DISTINCT employer_name) AS employer_count
      FROM career_job_postings
      WHERE source = 'whut'
        AND is_active = 1
        AND target_track = ?
        AND job_nature = ?
    `)
    .bind(candidate.target_track, jobNature)
    .first();

  const keywordWhere = candidate.recruitment_keywords
    .map(() => `job_title LIKE ?`)
    .join(" OR ");
  const keywordBindings = candidate.recruitment_keywords.map((k) => `%${k}%`);

  const roleSummary = await db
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
        END) AS avg_salary_midpoint,
        AVG(personal_fit_score) AS avg_personal_fit_score,
        MAX(personal_fit_score) AS max_personal_fit_score
      FROM career_job_postings
      WHERE source = 'whut'
        AND is_active = 1
        AND target_track = ?
        AND job_nature = ?
        AND (${keywordWhere})
    `)
    .bind(candidate.target_track, jobNature, ...keywordBindings)
    .first();

  const topJobs = await db
    .prepare(`
      SELECT
        source_job_id,
        employer_name,
        job_title,
        target_track,
        city,
        education,
        salary_min,
        salary_max,
        headcount,
        publish_time,
        school_platform_listed,
        on_campus_verified,
        personal_fit_score,
        personal_fit_reason
      FROM career_job_postings
      WHERE source = 'whut'
        AND is_active = 1
        AND target_track = ?
        AND job_nature = ?
        AND (${keywordWhere})
      ORDER BY
        on_campus_verified DESC,
        school_platform_listed DESC,
        publish_time DESC,
        employer_name,
        job_title
      LIMIT ?
    `)
    .bind(
      candidate.target_track,
      jobNature,
      ...keywordBindings,
      limitPerFamily
    )
    .all();

  const roleCount = Number(roleSummary?.job_count ?? 0);
  const roleEmployers = Number(roleSummary?.employer_count ?? 0);
  const trackCount = Number(trackSummary?.job_count ?? 0);

  let recruitmentStatus = "NO_RECRUITMENT_EVIDENCE";
  if (roleCount >= 2 && roleEmployers >= 2) {
    recruitmentStatus = "ROLE_KEYWORD_CONFIRMED";
  } else if (roleCount >= 1) {
    recruitmentStatus = "ROLE_KEYWORD_LIMITED";
  } else if (trackCount >= 1) {
    recruitmentStatus = "TRACK_ONLY";
  }

  return {
    recruitment_status: recruitmentStatus,
    track_summary: trackSummary,
    role_keyword_summary: roleSummary,
    top_jobs: topJobs.results,
    personal_fit_governance:
      "personal_fit_score is downstream context only: it is not used to generate the role family, filter the cycle opportunity, or sort external opportunity priority."
  };
}

function createServer(env: any) {
  const server = new McpServer({
    name: "Personal Shipping OS",
    version: "2.1.0-alpha"
  });

  server.registerTool(
    "get_system_status",
    {
      description:
        "检查 Personal Shipping OS 核心 D1 表/视图是否存在，并确认当前 Segment Cycle Engine 与自动岗位生成链路。",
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
          "Evidence -> Canonical Metrics -> Segment Cycle -> Opportunity Node -> Role Family Generator -> Recruitment Validation -> Personal Fit",
        role_generation_policy:
          "Role families are generated from upstream cycle/block states. The user does not supply target_track to recommend_roles.",
        active_cycle_summary_view: cycleView,
        cycle_engine_status:
          cycleView === "v_segment_cycle_summary_v02"
            ? "V0.2 available"
            : cycleView === "v_segment_cycle_summary_v01"
              ? "V0.1.1 fallback"
              : "not installed",
        opportunity_role_engine_status: "V0.1 rule engine available in recommend_roles",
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

      const result = await db.prepare(sql).bind(...bindings).all();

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
        "不给岗位名、不要求 target_track。系统直接从当前 Segment Cycle block-state 生成 Opportunity Node / Role Family，再自动用 WHUT 招聘库验证真实岗位，最后附带 Personal Fit 作为下游进入性上下文。",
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
        const recruitment = await validateCandidateRecruitment(
          db,
          candidate,
          job_nature,
          limit_per_family
        );

        recommendations.push({
          ...candidate,
          recruitment
        });
      }

      recommendations.sort((a, b) => {
        const priorityDelta =
          PRIORITY_ORDER[a.upstream_priority as RoleCandidate["upstream_priority"]] -
          PRIORITY_ORDER[b.upstream_priority as RoleCandidate["upstream_priority"]];
        if (priorityDelta !== 0) return priorityDelta;

        const recruitmentDelta =
          (RECRUITMENT_ORDER[a.recruitment.recruitment_status] ?? 99) -
          (RECRUITMENT_ORDER[b.recruitment.recruitment_status] ?? 99);
        if (recruitmentDelta !== 0) return recruitmentDelta;

        return (
          Number(b.recruitment.role_keyword_summary?.job_count ?? 0) -
          Number(a.recruitment.role_keyword_summary?.job_count ?? 0)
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

      return textResult({
        purpose:
          "System-generated role recommendations. No role name or target_track is supplied by the user.",
        architecture:
          "Cycle state -> Opportunity node -> Role family -> Recruitment validation -> Personal Fit context",
        input_policy: {
          user_supplied_role: false,
          user_supplied_target_track: false,
          job_nature
        },
        recommendation_count: recommendations.length,
        recommendations,
        unresolved_segments: unresolvedSegments,
        governance: [
          "External reality comes first: Personal Fit cannot create or upgrade an upstream opportunity.",
          "UNKNOWN segments produce no invented role recommendation.",
          "Role-generation rules are explicit V0.1 inferences from cycle/block states and must later be backtested against hiring/outcome data.",
          "No unified [-1,1] career score is used. Ranking uses upstream opportunity tier first, recruitment validation second; Personal Fit is downstream context only."
        ]
      });
    }
  );

  server.registerTool(
    "validate_recruitment_market",
    {
      description:
        "兼容性工具：在上游已经生成 Role Family / target_track 后，用 WHUT 招聘数据库验证真实需求。不会使用 personal_fit_score 决定是否研究该岗位族。正常职业推荐应优先调用 recommend_roles，而不是让用户先给 target_track。",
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
        "Personal Shipping OS v2.1 alpha\nMCP endpoint: /mcp\nAuto role tool: recommend_roles\n",
        { headers: { "content-type": "text/plain; charset=utf-8" } }
      );
    }

    return createMcpHandler(() => createServer(env), {
      route: "/mcp",
      responseMode: "auto"
    })(request, env, ctx);
  }
} satisfies ExportedHandler;
