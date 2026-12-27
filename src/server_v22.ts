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

type Priority = "A" | "A_MINUS" | "A_CONDITIONAL" | "B_PLUS" | "B";

type RoleCandidate = {
  rule_id: string;
  segment: string;
  subsegment: string | null;
  cycle_position: string;
  cycle_confidence: string;
  block_snapshot: {
    demand_state: string;
    nominal_supply_state: string;
    effective_supply_state: string;
    market_confirmation_state: string;
    demand_effective_supply_gap_pp: number | null;
  };
  opportunity_node: string;
  role_family: string;
  target_track: string;
  core_keywords: string[];
  support_keywords: string[];
  exclude_keywords: string[];
  upstream_priority: Priority;
  mechanism: string;
  inference_basis: string;
};

const PRIORITY_ORDER: Record<Priority, number> = {
  A: 1,
  A_MINUS: 2,
  A_CONDITIONAL: 3,
  B_PLUS: 4,
  B: 5
};

const RECRUITMENT_ORDER: Record<string, number> = {
  ROLE_CORE_CONFIRMED: 1,
  ROLE_CORE_LIMITED: 2,
  ROLE_SUPPORT_ONLY: 3,
  TRACK_ONLY: 4,
  NO_RECRUITMENT_EVIDENCE: 5
};

function inSet(value: string, allowed: string[]) {
  return allowed.includes(value);
}

function pushCandidate(
  out: RoleCandidate[],
  row: any,
  candidate: Omit<
    RoleCandidate,
    | "segment"
    | "subsegment"
    | "cycle_position"
    | "cycle_confidence"
    | "block_snapshot"
  >
) {
  const rawGap = row.demand_effective_supply_gap_pp;
  out.push({
    ...candidate,
    segment: row.segment,
    subsegment: row.subsegment ?? null,
    cycle_position: row.cycle_position,
    cycle_confidence: row.confidence,
    block_snapshot: {
      demand_state: row.demand_state,
      nominal_supply_state: row.nominal_supply_state,
      effective_supply_state: row.effective_supply_state,
      market_confirmation_state: row.market_confirmation_state,
      demand_effective_supply_gap_pp:
        rawGap === null || rawGap === undefined ? null : Number(rawGap)
    }
  });
}

function generateRoleCandidates(cycleRows: any[]): RoleCandidate[] {
  const out: RoleCandidate[] = [];

  for (const row of cycleRows) {
    if (row.evidence_gate !== "PASS_CORE_BLOCKS") continue;
    if (row.cycle_position === "UNKNOWN") continue;

    const demand = String(row.demand_state ?? "UNKNOWN");
    const nominal = String(row.nominal_supply_state ?? "UNKNOWN");
    const effective = String(row.effective_supply_state ?? "UNKNOWN");
    const gap =
      row.demand_effective_supply_gap_pp === null ||
      row.demand_effective_supply_gap_pp === undefined
        ? null
        : Number(row.demand_effective_supply_gap_pp);

    if (row.segment === "dry_bulk") {
      const demandSupportive = inSet(demand, [
        "MODERATE_GROWTH_SCENARIO",
        "STRONG_GROWTH_SCENARIO"
      ]);
      const nominalDisciplined = inSet(nominal, ["DISCIPLINED", "MODERATE"]);
      const effectiveNotFast = inSet(effective, [
        "CONSTRAINED_GROWTH_SCENARIO",
        "MODERATE_GROWTH_SCENARIO"
      ]);

      if (
        row.cycle_position === "TIGHTENING" &&
        demandSupportive &&
        nominalDisciplined &&
        effectiveNotFast &&
        gap !== null &&
        gap >= 0.5
      ) {
        pushCandidate(out, row, {
          rule_id: "DRY_BLOCK_TIGHTENING_01",
          opportunity_node: "FREIGHT_MARGIN_CAPTURE",
          role_family: "Chartering / Freight Trading",
          target_track: "航运运营/经营",
          core_keywords: [
            "租船",
            "Chartering",
            "chartering",
            "Fixture",
            "fixture",
            "Freight Trading",
            "freight trading"
          ],
          support_keywords: ["运价", "货运", "经营", "商务"],
          exclude_keywords: ["船期", "班期", "schedule reliability"],
          upstream_priority: "A_CONDITIONAL",
          mechanism:
            "Demand growth is above effective-supply growth while nominal supply remains disciplined/moderate, increasing the value of freight exposure, chartering and fixture quality.",
          inference_basis:
            "RULE_V0.2_FROM_DEMAND+NOMINAL_SUPPLY+EFFECTIVE_SUPPLY+GAP; conditional because dry-bulk demand/effective-supply evidence remains scenario-heavy."
        });

        pushCandidate(out, row, {
          rule_id: "DRY_BLOCK_TIGHTENING_02",
          opportunity_node: "VOYAGE_EXECUTION_LEVERAGE",
          role_family: "Commercial / Voyage Operations",
          target_track: "航运运营/经营",
          core_keywords: [
            "船务",
            "航次",
            "Voyage",
            "voyage",
            "Operator",
            "operator",
            "运营调度"
          ],
          support_keywords: ["运营", "操作", "调度", "航运", "港口"],
          exclude_keywords: ["Chartering", "chartering", "租船", "Fixture", "fixture"],
          upstream_priority: "A_CONDITIONAL",
          mechanism:
            "Tighter dry-bulk conditions increase the economic value of voyage execution, port coordination and operational recovery decisions.",
          inference_basis:
            "RULE_V0.2_FROM_DEMAND+NOMINAL_SUPPLY+EFFECTIVE_SUPPLY+GAP; conditional until observed ton-mile/ship-demand history improves confidence."
        });

        pushCandidate(out, row, {
          rule_id: "DRY_BLOCK_TIGHTENING_03",
          opportunity_node: "MARKET_SIGNALING",
          role_family: "Market Intelligence / Freight Analysis",
          target_track: "行业公司职能岗",
          core_keywords: [
            "市场分析",
            "市场研究",
            "运价分析",
            "Freight Analysis",
            "freight analysis",
            "Market Intelligence",
            "market intelligence"
          ],
          support_keywords: ["市场", "分析", "研究", "运价", "经营"],
          exclude_keywords: [],
          upstream_priority: "B_PLUS",
          mechanism:
            "A tightening demand/effective-supply gap raises the decision value of freight-market monitoring, forward-supply interpretation and scenario analysis.",
          inference_basis:
            "RULE_V0.2_FROM_DEMAND+NOMINAL_SUPPLY+EFFECTIVE_SUPPLY+GAP"
        });

        pushCandidate(out, row, {
          rule_id: "DRY_BLOCK_TIGHTENING_04",
          opportunity_node: "COMMERCIAL_RISK_CONTROL",
          role_family: "Commercial Risk / Planning",
          target_track: "行业公司职能岗",
          core_keywords: [
            "风控",
            "风险管理",
            "风险控制",
            "Commercial Risk",
            "commercial risk",
            "Risk Control",
            "risk control"
          ],
          support_keywords: ["风险", "计划", "经营", "商务"],
          exclude_keywords: [],
          upstream_priority: "B_PLUS",
          mechanism:
            "Higher freight sensitivity increases the value of exposure control, planning discipline and commercial-risk management.",
          inference_basis:
            "RULE_V0.2_FROM_DEMAND+NOMINAL_SUPPLY+EFFECTIVE_SUPPLY+GAP"
        });
      } else if (
        row.cycle_position === "BALANCED" &&
        nominalDisciplined &&
        gap !== null &&
        gap > -0.5 &&
        gap < 0.5
      ) {
        pushCandidate(out, row, {
          rule_id: "DRY_BLOCK_BALANCED_01",
          opportunity_node: "EXECUTION_EFFICIENCY",
          role_family: "Commercial / Voyage Operations",
          target_track: "航运运营/经营",
          core_keywords: ["船务", "航次", "Voyage", "voyage", "Operator", "operator"],
          support_keywords: ["运营", "操作", "调度", "成本"],
          exclude_keywords: ["Chartering", "chartering", "租船"],
          upstream_priority: "B_PLUS",
          mechanism:
            "Near-balanced conditions reduce pure cycle beta and shift value toward execution quality, utilization and controllable cost.",
          inference_basis:
            "RULE_V0.2_FROM_NEAR_ZERO_GAP+DISCIPLINED_NOMINAL_SUPPLY"
        });
      } else if (
        row.cycle_position === "LOOSENING" &&
        (nominal === "EXPANDING" || (gap !== null && gap <= -0.5))
      ) {
        pushCandidate(out, row, {
          rule_id: "DRY_BLOCK_LOOSENING_01",
          opportunity_node: "COST_AND_RISK_DEFENSE",
          role_family: "Commercial Risk / Cost Planning",
          target_track: "行业公司职能岗",
          core_keywords: ["风控", "风险管理", "成本控制", "成本管理", "risk control", "cost control"],
          support_keywords: ["风险", "成本", "计划", "经营"],
          exclude_keywords: [],
          upstream_priority: "B_PLUS",
          mechanism:
            "Supply pressure relative to demand increases the value of defensive commercial planning, cost control and exposure management.",
          inference_basis:
            "RULE_V0.2_FROM_EXPANDING_NOMINAL_SUPPLY_OR_NEGATIVE_GAP"
        });
      }
    }

    if (row.segment === "container") {
      const demandStrongish = inSet(demand, [
        "STRONG_GROWTH_OBSERVED",
        "MODERATE_GROWTH_OBSERVED"
      ]);
      const disruptionSupported = inSet(effective, [
        "DISRUPTION_DEPENDENT_TIGHTNESS",
        "MODERATE_ROUTE_SUPPORT"
      ]);

      if (
        row.cycle_position === "MIXED" &&
        demandStrongish &&
        nominal === "HEAVY_PIPELINE" &&
        disruptionSupported
      ) {
        pushCandidate(out, row, {
          rule_id: "CONTAINER_BLOCK_MIXED_01",
          opportunity_node: "CAPACITY_ALLOCATION",
          role_family: "Network / Capacity Planning",
          target_track: "航运运营/经营",
          core_keywords: [
            "航线",
            "运力",
            "箱管",
            "箱务",
            "Capacity",
            "capacity",
            "Network",
            "network"
          ],
          support_keywords: ["计划", "调度", "运营", "班轮"],
          exclude_keywords: ["船检", "轮机"],
          upstream_priority: "A",
          mechanism:
            "Observed cargo growth is supportive, but a heavy orderbook and disruption-dependent effective tightness make capacity allocation, network design and equipment planning high-leverage decisions.",
          inference_basis:
            "RULE_V0.2_FROM_STRONG_OR_MODERATE_DEMAND+HEAVY_PIPELINE+DISRUPTION_SUPPORTED_EFFECTIVE_SUPPLY"
        });

        pushCandidate(out, row, {
          rule_id: "CONTAINER_BLOCK_MIXED_02",
          opportunity_node: "REVENUE_OPTIMIZATION",
          role_family: "Revenue / Pricing / Commercial Planning",
          target_track: "航运运营/经营",
          core_keywords: [
            "收益",
            "定价",
            "运价",
            "Pricing",
            "pricing",
            "Revenue",
            "revenue",
            "Yield",
            "yield"
          ],
          support_keywords: ["商务", "市场", "经营", "销售"],
          exclude_keywords: [],
          upstream_priority: "A_MINUS",
          mechanism:
            "Strong/moderate demand alongside a heavy forward pipeline increases the value of pricing discipline, revenue quality and commercial allocation rather than simple volume expansion.",
          inference_basis:
            "RULE_V0.2_FROM_STRONG_OR_MODERATE_DEMAND+HEAVY_PIPELINE+DISRUPTION_SUPPORTED_EFFECTIVE_SUPPLY"
        });

        pushCandidate(out, row, {
          rule_id: "CONTAINER_BLOCK_MIXED_03",
          opportunity_node: "SCHEDULE_CONTROL",
          role_family: "Schedule Reliability / Operations Control",
          target_track: "航运运营/经营",
          core_keywords: [
            "船期",
            "班期",
            "航线调度",
            "班轮调度",
            "Schedule",
            "schedule",
            "Reliability",
            "reliability"
          ],
          support_keywords: ["运营", "调度", "操作", "航线", "恢复"],
          exclude_keywords: [
            "Chartering",
            "chartering",
            "租船",
            "Fixture",
            "fixture"
          ],
          upstream_priority: "A_MINUS",
          mechanism:
            "When effective tightness is materially supported by rerouting/disruption, schedule reliability, recovery and operational control have direct economic leverage.",
          inference_basis:
            "RULE_V0.2_FROM_STRONG_OR_MODERATE_DEMAND+HEAVY_PIPELINE+DISRUPTION_SUPPORTED_EFFECTIVE_SUPPLY"
        });

        pushCandidate(out, row, {
          rule_id: "CONTAINER_BLOCK_MIXED_04",
          opportunity_node: "COST_PERFORMANCE_CONTROL",
          role_family: "Commercial Operations / Cost & Performance",
          target_track: "行业公司职能岗",
          core_keywords: [
            "成本控制",
            "成本管理",
            "绩效",
            "Performance",
            "performance",
            "Cost Control",
            "cost control"
          ],
          support_keywords: ["成本", "经营", "商务", "计划"],
          exclude_keywords: [],
          upstream_priority: "B_PLUS",
          mechanism:
            "Heavy forward supply risk raises the importance of unit-cost, performance and commercial-control roles as disruption support normalizes.",
          inference_basis:
            "RULE_V0.2_FROM_STRONG_OR_MODERATE_DEMAND+HEAVY_PIPELINE+DISRUPTION_SUPPORTED_EFFECTIVE_SUPPLY"
        });
      } else if (
        row.cycle_position === "TIGHTENING" &&
        demand === "STRONG_GROWTH_OBSERVED" &&
        nominal === "MODERATE_PIPELINE" &&
        effective === "LIMITED_ROUTE_SUPPORT"
      ) {
        pushCandidate(out, row, {
          rule_id: "CONTAINER_BLOCK_TIGHTENING_01",
          opportunity_node: "REVENUE_CAPTURE",
          role_family: "Revenue / Pricing / Commercial Planning",
          target_track: "航运运营/经营",
          core_keywords: ["收益", "定价", "运价", "Pricing", "pricing", "Revenue", "revenue"],
          support_keywords: ["商务", "市场", "经营"],
          exclude_keywords: [],
          upstream_priority: "A",
          mechanism:
            "Observed strong demand with only moderate pipeline pressure and limited route-distortion support increases the value of revenue capture and commercial allocation.",
          inference_basis:
            "RULE_V0.2_FROM_STRONG_DEMAND+MODERATE_PIPELINE+LIMITED_ROUTE_SUPPORT"
        });

        pushCandidate(out, row, {
          rule_id: "CONTAINER_BLOCK_TIGHTENING_02",
          opportunity_node: "CAPACITY_ALLOCATION",
          role_family: "Network / Capacity Planning",
          target_track: "航运运营/经营",
          core_keywords: ["航线", "运力", "箱管", "箱务", "Capacity", "capacity", "Network", "network"],
          support_keywords: ["计划", "调度", "运营"],
          exclude_keywords: [],
          upstream_priority: "A_MINUS",
          mechanism:
            "Tighter underlying capacity makes network allocation and equipment/capacity planning more valuable.",
          inference_basis:
            "RULE_V0.2_FROM_STRONG_DEMAND+MODERATE_PIPELINE+LIMITED_ROUTE_SUPPORT"
        });
      } else if (
        row.cycle_position === "BALANCED" &&
        demand === "MODERATE_GROWTH_OBSERVED" &&
        inSet(nominal, ["MODERATE_PIPELINE", "ELEVATED_PIPELINE"]) &&
        effective === "LIMITED_ROUTE_SUPPORT"
      ) {
        pushCandidate(out, row, {
          rule_id: "CONTAINER_BLOCK_BALANCED_01",
          opportunity_node: "NETWORK_EFFICIENCY",
          role_family: "Network / Capacity Planning",
          target_track: "航运运营/经营",
          core_keywords: ["航线", "运力", "箱管", "箱务", "Capacity", "capacity", "Network", "network"],
          support_keywords: ["计划", "调度", "运营"],
          exclude_keywords: [],
          upstream_priority: "A_MINUS",
          mechanism:
            "Balanced conditions reward utilization, network efficiency and capacity discipline more than cycle chasing.",
          inference_basis:
            "RULE_V0.2_FROM_MODERATE_DEMAND+MODERATE_OR_ELEVATED_PIPELINE+LIMITED_ROUTE_SUPPORT"
        });
      } else if (
        row.cycle_position === "LOOSENING" &&
        inSet(demand, ["WEAK_GROWTH_OBSERVED", "CONTRACTION_OBSERVED"]) &&
        nominal === "HEAVY_PIPELINE"
      ) {
        pushCandidate(out, row, {
          rule_id: "CONTAINER_BLOCK_LOOSENING_01",
          opportunity_node: "COST_AND_CAPACITY_DEFENSE",
          role_family: "Capacity / Cost Control",
          target_track: "航运运营/经营",
          core_keywords: ["运力", "成本控制", "成本管理", "Capacity", "capacity", "Cost Control", "cost control"],
          support_keywords: ["航线", "计划", "箱管", "成本"],
          exclude_keywords: [],
          upstream_priority: "A_MINUS",
          mechanism:
            "Weak/contracting demand with a heavy pipeline increases the value of capacity discipline, unit-cost control and utilization defense.",
          inference_basis:
            "RULE_V0.2_FROM_WEAK_OR_CONTRACTING_DEMAND+HEAVY_PIPELINE"
        });
      }
    }
  }

  return out.sort(
    (a, b) => PRIORITY_ORDER[a.upstream_priority] - PRIORITY_ORDER[b.upstream_priority]
  );
}

function buildAnyLike(column: string, keywords: string[]) {
  if (!keywords.length) return { sql: "1=0", bindings: [] as string[] };
  return {
    sql: `(${keywords.map(() => `${column} LIKE ?`).join(" OR ")})`,
    bindings: keywords.map((k) => `%${k}%`)
  };
}

function buildNoneLike(column: string, keywords: string[]) {
  if (!keywords.length) return { sql: "1=1", bindings: [] as string[] };
  return {
    sql: `NOT (${keywords.map(() => `${column} LIKE ?`).join(" OR ")})`,
    bindings: keywords.map((k) => `%${k}%`)
  };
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

  const core = buildAnyLike("job_title", candidate.core_keywords);
  const support = buildAnyLike("job_title", candidate.support_keywords);
  const excludes = buildNoneLike("job_title", candidate.exclude_keywords);

  const coreSummary = await db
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
        AND ${core.sql}
        AND ${excludes.sql}
    `)
    .bind(
      candidate.target_track,
      jobNature,
      ...core.bindings,
      ...excludes.bindings
    )
    .first();

  const supportSummary = await db
    .prepare(`
      SELECT
        COUNT(*) AS job_count,
        COUNT(DISTINCT employer_name) AS employer_count
      FROM career_job_postings
      WHERE source = 'whut'
        AND is_active = 1
        AND target_track = ?
        AND job_nature = ?
        AND ${support.sql}
        AND ${excludes.sql}
        AND NOT ${core.sql}
    `)
    .bind(
      candidate.target_track,
      jobNature,
      ...support.bindings,
      ...excludes.bindings,
      ...core.bindings
    )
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
        AND ${core.sql}
        AND ${excludes.sql}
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
      ...core.bindings,
      ...excludes.bindings,
      limitPerFamily
    )
    .all();

  const coreCount = Number(coreSummary?.job_count ?? 0);
  const coreEmployers = Number(coreSummary?.employer_count ?? 0);
  const supportCount = Number(supportSummary?.job_count ?? 0);
  const trackCount = Number(trackSummary?.job_count ?? 0);

  let recruitmentStatus = "NO_RECRUITMENT_EVIDENCE";
  if (coreCount >= 2 && coreEmployers >= 2) {
    recruitmentStatus = "ROLE_CORE_CONFIRMED";
  } else if (coreCount >= 1) {
    recruitmentStatus = "ROLE_CORE_LIMITED";
  } else if (supportCount >= 1) {
    recruitmentStatus = "ROLE_SUPPORT_ONLY";
  } else if (trackCount >= 1) {
    recruitmentStatus = "TRACK_ONLY";
  }

  return {
    recruitment_status: recruitmentStatus,
    matching_policy: {
      core_keywords: candidate.core_keywords,
      support_keywords: candidate.support_keywords,
      exclude_keywords: candidate.exclude_keywords,
      rule:
        "Only core-keyword matches can confirm a Role Family. Support-only or broad target-track matches are not treated as confirmation."
    },
    track_summary: trackSummary,
    role_core_summary: coreSummary,
    support_only_summary: supportSummary,
    top_jobs: topJobs.results,
    personal_fit_governance:
      "personal_fit_score is downstream context only: it is not used to generate the role family, pass the cycle/opportunity gate, confirm recruitment demand, or sort external opportunity priority."
  };
}

function createServer(env: any) {
  const server = new McpServer({
    name: "Personal Shipping OS",
    version: "2.2.0-alpha"
  });

  server.registerTool(
    "get_system_status",
    {
      description:
        "检查 Personal Shipping OS 核心 D1 表/视图、Segment Cycle Engine 与 V2.2 自动岗位生成/严格招聘匹配链路。",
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
          "Evidence -> Canonical Metrics -> Segment Cycle Blocks -> Opportunity Node -> Role Family -> Strict Recruitment Validation -> Personal Fit",
        role_generation_policy:
          "Role families are generated from explicit Demand / Nominal Supply / Effective Supply block configurations, not from a cycle label alone.",
        recruitment_policy:
          "Only role-specific core-keyword matches can confirm a Role Family. Broad support-keyword or target-track matches cannot confirm it.",
        active_cycle_summary_view: cycleView,
        cycle_engine_status:
          cycleView === "v_segment_cycle_summary_v02"
            ? "V0.2 available"
            : cycleView === "v_segment_cycle_summary_v01"
              ? "V0.1.1 fallback"
              : "not installed",
        opportunity_role_engine_status: "V0.2 block-driven role engine available",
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
        "不给岗位名、不要求 target_track。系统直接从当前 Demand / Nominal Supply / Effective Supply block-state 组合生成 Opportunity Node / Role Family，再用严格 role-core keywords 验证 WHUT 招聘，最后附带 Personal Fit 作为下游上下文。",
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

        return (
          Number(b.recruitment.role_core_summary?.job_count ?? 0) -
          Number(a.recruitment.role_core_summary?.job_count ?? 0)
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
          "System-generated role recommendations. No role name or target_track is supplied by the user.",
        architecture:
          "Cycle block states -> Opportunity node -> Role family -> strict recruitment validation -> Personal Fit context",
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
          "Only role-specific core-keyword recruitment matches can confirm a Role Family; support-only or target-track-only matches are explicitly downgraded.",
          "UNKNOWN or unmapped block configurations produce no invented role recommendation.",
          "No unified [-1,1] career score is used. Ranking uses upstream opportunity tier first, strict recruitment validation second; Personal Fit is downstream context only."
        ]
      });
    }
  );

  server.registerTool(
    "validate_recruitment_market",
    {
      description:
        "兼容性工具：在上游已生成 target_track 后查询 WHUT 招聘市场。正常职业推荐优先调用 recommend_roles；不要让用户先给岗位来生成机会。",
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
        "Personal Shipping OS v2.2 alpha\nMCP endpoint: /mcp\nAuto role tool: recommend_roles\n",
        { headers: { "content-type": "text/plain; charset=utf-8" } }
      );
    }

    return createMcpHandler(() => createServer(env), {
      route: "/mcp",
      responseMode: "auto"
    })(request, env, ctx);
  }
} satisfies ExportedHandler;
