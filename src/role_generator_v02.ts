export type Priority = "A" | "A_MINUS" | "A_CONDITIONAL" | "B_PLUS" | "B";

export type RoleCandidate = {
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

export const PRIORITY_ORDER: Record<Priority, number> = {
  A: 1,
  A_MINUS: 2,
  A_CONDITIONAL: 3,
  B_PLUS: 4,
  B: 5
};

export const RECRUITMENT_ORDER: Record<string, number> = {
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

export function generateRoleCandidates(cycleRows: any[]): RoleCandidate[] {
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
          core_keywords: ["租船", "租船经纪", "租船业务", "租船操作", "租船合同", "租约", "订租", "成交确认", "chartering", "charter party", "fixture", "freight trading", "freight trader"],
          support_keywords: ["运价", "货运", "经营", "商务", "航次", "船东", "租家", "broker", "freight"],
          exclude_keywords: ["船期可靠性", "班期管理", "schedule reliability"],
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
          core_keywords: ["航次运营", "航次操作", "航次管理", "船务操作", "船务运营", "船舶运营", "航次执行", "voyage operations", "voyage operator", "shipping operator", "vessel operations"],
          support_keywords: ["航次", "船务", "运营", "操作", "调度", "港口", "靠泊", "离泊", "代理", "成本"],
          exclude_keywords: ["租船", "Chartering", "chartering", "Fixture", "fixture"],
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
          core_keywords: ["航运市场分析", "航运市场研究", "运价分析", "市场分析", "市场研究", "市场情报", "freight analysis", "shipping market analysis", "market intelligence", "market research"],
          support_keywords: ["市场", "分析", "研究", "运价", "指数", "经营", "数据", "报告"],
          exclude_keywords: ["市场营销", "销售代表", "电话销售", "电销"],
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
          core_keywords: ["商务风险", "经营风险", "风险管理", "风险控制", "风险敞口", "敞口管理", "商业风险", "commercial risk", "risk management", "risk control", "exposure management"],
          support_keywords: ["风险", "计划", "经营", "商务", "敞口", "合同", "合规"],
          exclude_keywords: ["安全管理", "安全员", "安全生产", "HSE", "EHS", "职业健康", "船舶安全检查"],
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
          core_keywords: ["航次运营", "航次操作", "航次管理", "船务操作", "船务运营", "船舶运营", "航次执行", "voyage operations", "voyage operator", "shipping operator", "vessel operations"],
          support_keywords: ["航次", "船务", "运营", "操作", "调度", "港口", "靠泊", "离泊", "代理", "成本"],
          exclude_keywords: ["租船", "Chartering", "chartering", "Fixture", "fixture"],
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
          core_keywords: ["商务风险", "经营风险", "风险管理", "风险控制", "风险敞口", "敞口管理", "商业风险", "commercial risk", "risk management", "risk control", "exposure management"],
          support_keywords: ["风险", "计划", "经营", "商务", "敞口", "合同", "合规"],
          exclude_keywords: ["安全管理", "安全员", "安全生产", "HSE", "EHS", "职业健康", "船舶安全检查"],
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
          core_keywords: ["航线规划", "航线网络", "网络规划", "运力规划", "运力配置", "运力分配", "舱位配置", "舱位管理", "capacity planning", "capacity allocation", "network planning", "network design"],
          support_keywords: ["航线", "运力", "箱管", "箱务", "舱位", "班轮", "计划", "调度", "运营", "capacity", "network"],
          exclude_keywords: ["堆场作业", "码头作业计划", "机械调配", "进提箱", "移箱", "场桥", "桥吊"],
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
          core_keywords: ["收益管理", "收益优化", "运价管理", "运价定价", "价格策略", "定价策略", "舱位收益", "revenue management", "revenue optimization", "pricing strategy", "freight pricing", "yield management"],
          support_keywords: ["收益", "定价", "运价", "报价", "价格", "商务", "市场", "经营", "销售", "pricing", "revenue", "yield"],
          exclude_keywords: ["销售代表", "电话销售", "电销", "货代销售", "客户开发专员"],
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
          core_keywords: ["船期管理", "班期管理", "船期可靠性", "班期可靠性", "航线调度", "班轮调度", "船期恢复", "班期恢复", "schedule reliability", "schedule control", "schedule recovery", "liner scheduling"],
          support_keywords: ["船期", "班期", "调度", "运营", "操作", "航线", "恢复", "延误", "schedule", "reliability"],
          exclude_keywords: ["租船", "Chartering", "chartering", "Fixture", "fixture"],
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
          core_keywords: ["成本控制", "成本管理", "航次成本", "运营成本", "经营绩效", "运营绩效", "绩效管理", "cost control", "cost management", "voyage cost", "operating cost", "performance management"],
          support_keywords: ["成本", "绩效", "经营", "商务", "计划", "预算", "效率", "performance", "cost"],
          exclude_keywords: ["成本会计", "财务会计", "会计核算"],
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
          core_keywords: ["收益管理", "收益优化", "运价管理", "运价定价", "价格策略", "定价策略", "舱位收益", "revenue management", "revenue optimization", "pricing strategy", "freight pricing", "yield management"],
          support_keywords: ["收益", "定价", "运价", "报价", "价格", "商务", "市场", "经营", "销售", "pricing", "revenue", "yield"],
          exclude_keywords: ["销售代表", "电话销售", "电销", "货代销售", "客户开发专员"],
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
          core_keywords: ["航线规划", "航线网络", "网络规划", "运力规划", "运力配置", "运力分配", "舱位配置", "舱位管理", "capacity planning", "capacity allocation", "network planning", "network design"],
          support_keywords: ["航线", "运力", "箱管", "箱务", "舱位", "班轮", "计划", "调度", "运营", "capacity", "network"],
          exclude_keywords: ["堆场作业", "码头作业计划", "机械调配", "进提箱", "移箱", "场桥", "桥吊"],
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
          core_keywords: ["航线规划", "航线网络", "网络规划", "运力规划", "运力配置", "运力分配", "舱位配置", "舱位管理", "capacity planning", "capacity allocation", "network planning", "network design"],
          support_keywords: ["航线", "运力", "箱管", "箱务", "舱位", "班轮", "计划", "调度", "运营", "capacity", "network"],
          exclude_keywords: ["堆场作业", "码头作业计划", "机械调配", "进提箱", "移箱", "场桥", "桥吊"],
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
