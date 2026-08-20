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
          core_keywords: [
            "风控",
            "风险管理",
            "成本控制",
            "成本管理",
            "risk control",
            "cost control"
          ],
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
          core_keywords: [
            "收益",
            "定价",
            "运价",
            "Pricing",
            "pricing",
            "Revenue",
            "revenue"
          ],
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
          core_keywords: [
            "运力",
            "成本控制",
            "成本管理",
            "Capacity",
            "capacity",
            "Cost Control",
            "cost control"
          ],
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
