-- Personal Shipping OS
-- First immutable prospective-validation baseline
-- Baseline: V2.2 / 2026-08-19
-- Safe to rerun: INSERT OR IGNORE + unique baseline/role keys.

PRAGMA foreign_keys = ON;

INSERT OR IGNORE INTO decision_baseline_runs (
  baseline_key,
  baseline_time,
  system_version,
  cycle_engine_version,
  role_engine_version,
  recruitment_validator_version,
  evidence_as_of,
  recruitment_as_of,
  raw_recommendation_json,
  notes
) VALUES (
  'v2.2-2026-08-19',
  '2026-08-19T17:51:00+08:00',
  '2.2.0-alpha',
  'Segment Cycle Engine V0.2',
  'Role Generator V0.2 block-state rules',
  'Strict Recruitment Validator V0.2 core/support/exclude',
  NULL,
  NULL,
  '{"recommendation_count":8,"unresolved_segments":[{"segment":"gas","subsegment":"lng_carrier","cycle_position":"UNKNOWN","confidence":"LOW"},{"segment":"gas","subsegment":"lpg","cycle_position":"UNKNOWN","confidence":"LOW"},{"segment":"tanker","subsegment":"crude_tanker","cycle_position":"UNKNOWN","confidence":"LOW"},{"segment":"tanker","subsegment":"product_tanker","cycle_position":"UNKNOWN","confidence":"LOW"}],"unmapped_block_configurations":[]}',
  'First frozen V2.2 prospective-validation baseline. Exact source evidence/recruitment cutoff timestamps were not exposed by recommend_roles, so evidence_as_of and recruitment_as_of are intentionally NULL rather than inferred.'
);

-- 1. Container / Network & Capacity Planning
INSERT OR IGNORE INTO decision_baseline_roles (
  baseline_run_id, recommendation_order,
  segment, subsegment,
  cycle_position, cycle_confidence,
  demand_state, nominal_supply_state, effective_supply_state,
  market_confirmation_state, demand_effective_supply_gap_pp,
  opportunity_node, role_family, target_track, upstream_priority,
  recruitment_status,
  core_job_count, core_employer_count,
  support_job_count, support_employer_count,
  track_job_count, track_employer_count,
  avg_salary_midpoint, avg_personal_fit_score,
  core_keywords_json, support_keywords_json, exclude_keywords_json,
  mechanism, inference_basis, raw_role_json
)
SELECT
  id, 1,
  'container', '',
  'MIXED', 'MEDIUM_HIGH',
  'STRONG_GROWTH_OBSERVED', 'HEAVY_PIPELINE', 'DISRUPTION_DEPENDENT_TIGHTNESS',
  'OBSERVED_UNNORMALIZED', NULL,
  'CAPACITY_ALLOCATION', 'Network / Capacity Planning', '航运运营/经营', 'A',
  'ROLE_CORE_CONFIRMED',
  3, 2,
  1, 1,
  12, 6,
  11332.833333333334, 96,
  '["航线","运力","箱管","箱务","Capacity","capacity","Network","network"]',
  '["计划","调度","运营","班轮"]',
  '["船检","轮机"]',
  'Observed cargo growth is supportive, but a heavy orderbook and disruption-dependent effective tightness make capacity allocation, network design and equipment planning high-leverage decisions.',
  'RULE_V0.2_FROM_STRONG_OR_MODERATE_DEMAND+HEAVY_PIPELINE+DISRUPTION_SUPPORTED_EFFECTIVE_SUPPLY',
  '{"rule_id":"CONTAINER_BLOCK_MIXED_01"}'
FROM decision_baseline_runs
WHERE baseline_key = 'v2.2-2026-08-19';

-- 2. Container / Revenue, Pricing & Commercial Planning
INSERT OR IGNORE INTO decision_baseline_roles (
  baseline_run_id, recommendation_order,
  segment, subsegment,
  cycle_position, cycle_confidence,
  demand_state, nominal_supply_state, effective_supply_state,
  market_confirmation_state, demand_effective_supply_gap_pp,
  opportunity_node, role_family, target_track, upstream_priority,
  recruitment_status,
  core_job_count, core_employer_count,
  support_job_count, support_employer_count,
  track_job_count, track_employer_count,
  avg_salary_midpoint, avg_personal_fit_score,
  core_keywords_json, support_keywords_json, exclude_keywords_json,
  mechanism, inference_basis, raw_role_json
)
SELECT
  id, 2,
  'container', '',
  'MIXED', 'MEDIUM_HIGH',
  'STRONG_GROWTH_OBSERVED', 'HEAVY_PIPELINE', 'DISRUPTION_DEPENDENT_TIGHTNESS',
  'OBSERVED_UNNORMALIZED', NULL,
  'REVENUE_OPTIMIZATION', 'Revenue / Pricing / Commercial Planning', '航运运营/经营', 'A_MINUS',
  'ROLE_SUPPORT_ONLY',
  0, 0,
  5, 4,
  12, 6,
  NULL, NULL,
  '["收益","定价","运价","Pricing","pricing","Revenue","revenue","Yield","yield"]',
  '["商务","市场","经营","销售"]',
  '[]',
  'Strong/moderate demand alongside a heavy forward pipeline increases the value of pricing discipline, revenue quality and commercial allocation rather than simple volume expansion.',
  'RULE_V0.2_FROM_STRONG_OR_MODERATE_DEMAND+HEAVY_PIPELINE+DISRUPTION_SUPPORTED_EFFECTIVE_SUPPLY',
  '{"rule_id":"CONTAINER_BLOCK_MIXED_02"}'
FROM decision_baseline_runs
WHERE baseline_key = 'v2.2-2026-08-19';

-- 3. Container / Schedule Reliability & Operations Control
INSERT OR IGNORE INTO decision_baseline_roles (
  baseline_run_id, recommendation_order,
  segment, subsegment,
  cycle_position, cycle_confidence,
  demand_state, nominal_supply_state, effective_supply_state,
  market_confirmation_state, demand_effective_supply_gap_pp,
  opportunity_node, role_family, target_track, upstream_priority,
  recruitment_status,
  core_job_count, core_employer_count,
  support_job_count, support_employer_count,
  track_job_count, track_employer_count,
  avg_salary_midpoint, avg_personal_fit_score,
  core_keywords_json, support_keywords_json, exclude_keywords_json,
  mechanism, inference_basis, raw_role_json
)
SELECT
  id, 3,
  'container', '',
  'MIXED', 'MEDIUM_HIGH',
  'STRONG_GROWTH_OBSERVED', 'HEAVY_PIPELINE', 'DISRUPTION_DEPENDENT_TIGHTNESS',
  'OBSERVED_UNNORMALIZED', NULL,
  'SCHEDULE_CONTROL', 'Schedule Reliability / Operations Control', '航运运营/经营', 'A_MINUS',
  'ROLE_SUPPORT_ONLY',
  0, 0,
  4, 3,
  12, 6,
  NULL, NULL,
  '["船期","班期","航线调度","班轮调度","Schedule","schedule","Reliability","reliability"]',
  '["运营","调度","操作","航线","恢复"]',
  '["Chartering","chartering","租船","Fixture","fixture"]',
  'When effective tightness is materially supported by rerouting/disruption, schedule reliability, recovery and operational control have direct economic leverage.',
  'RULE_V0.2_FROM_STRONG_OR_MODERATE_DEMAND+HEAVY_PIPELINE+DISRUPTION_SUPPORTED_EFFECTIVE_SUPPLY',
  '{"rule_id":"CONTAINER_BLOCK_MIXED_03"}'
FROM decision_baseline_runs
WHERE baseline_key = 'v2.2-2026-08-19';

-- 4. Dry Bulk / Chartering & Freight Trading
INSERT OR IGNORE INTO decision_baseline_roles (
  baseline_run_id, recommendation_order,
  segment, subsegment,
  cycle_position, cycle_confidence,
  demand_state, nominal_supply_state, effective_supply_state,
  market_confirmation_state, demand_effective_supply_gap_pp,
  opportunity_node, role_family, target_track, upstream_priority,
  recruitment_status,
  core_job_count, core_employer_count,
  support_job_count, support_employer_count,
  track_job_count, track_employer_count,
  avg_salary_midpoint, avg_personal_fit_score,
  core_keywords_json, support_keywords_json, exclude_keywords_json,
  mechanism, inference_basis, raw_role_json
)
SELECT
  id, 4,
  'dry_bulk', '',
  'TIGHTENING', 'MEDIUM',
  'MODERATE_GROWTH_SCENARIO', 'DISCIPLINED', 'CONSTRAINED_GROWTH_SCENARIO',
  'UNKNOWN', 1.0,
  'FREIGHT_MARGIN_CAPTURE', 'Chartering / Freight Trading', '航运运营/经营', 'A_CONDITIONAL',
  'ROLE_CORE_LIMITED',
  1, 1,
  5, 4,
  12, 6,
  8999.5, 94,
  '["租船","Chartering","chartering","Fixture","fixture","Freight Trading","freight trading"]',
  '["运价","货运","经营","商务"]',
  '["船期","班期","schedule reliability"]',
  'Demand growth is above effective-supply growth while nominal supply remains disciplined/moderate, increasing the value of freight exposure, chartering and fixture quality.',
  'RULE_V0.2_FROM_DEMAND+NOMINAL_SUPPLY+EFFECTIVE_SUPPLY+GAP; conditional because dry-bulk demand/effective-supply evidence remains scenario-heavy.',
  '{"rule_id":"DRY_BLOCK_TIGHTENING_01"}'
FROM decision_baseline_runs
WHERE baseline_key = 'v2.2-2026-08-19';

-- 5. Dry Bulk / Commercial & Voyage Operations
INSERT OR IGNORE INTO decision_baseline_roles (
  baseline_run_id, recommendation_order,
  segment, subsegment,
  cycle_position, cycle_confidence,
  demand_state, nominal_supply_state, effective_supply_state,
  market_confirmation_state, demand_effective_supply_gap_pp,
  opportunity_node, role_family, target_track, upstream_priority,
  recruitment_status,
  core_job_count, core_employer_count,
  support_job_count, support_employer_count,
  track_job_count, track_employer_count,
  avg_salary_midpoint, avg_personal_fit_score,
  core_keywords_json, support_keywords_json, exclude_keywords_json,
  mechanism, inference_basis, raw_role_json
)
SELECT
  id, 5,
  'dry_bulk', '',
  'TIGHTENING', 'MEDIUM',
  'MODERATE_GROWTH_SCENARIO', 'DISCIPLINED', 'CONSTRAINED_GROWTH_SCENARIO',
  'UNKNOWN', 1.0,
  'VOYAGE_EXECUTION_LEVERAGE', 'Commercial / Voyage Operations', '航运运营/经营', 'A_CONDITIONAL',
  'ROLE_SUPPORT_ONLY',
  0, 0,
  5, 3,
  12, 6,
  NULL, NULL,
  '["船务","航次","Voyage","voyage","Operator","operator","运营调度"]',
  '["运营","操作","调度","航运","港口"]',
  '["Chartering","chartering","租船","Fixture","fixture"]',
  'Tighter dry-bulk conditions increase the economic value of voyage execution, port coordination and operational recovery decisions.',
  'RULE_V0.2_FROM_DEMAND+NOMINAL_SUPPLY+EFFECTIVE_SUPPLY+GAP; conditional until observed ton-mile/ship-demand history improves confidence.',
  '{"rule_id":"DRY_BLOCK_TIGHTENING_02"}'
FROM decision_baseline_runs
WHERE baseline_key = 'v2.2-2026-08-19';

-- 6. Container / Commercial Operations, Cost & Performance
INSERT OR IGNORE INTO decision_baseline_roles (
  baseline_run_id, recommendation_order,
  segment, subsegment,
  cycle_position, cycle_confidence,
  demand_state, nominal_supply_state, effective_supply_state,
  market_confirmation_state, demand_effective_supply_gap_pp,
  opportunity_node, role_family, target_track, upstream_priority,
  recruitment_status,
  core_job_count, core_employer_count,
  support_job_count, support_employer_count,
  track_job_count, track_employer_count,
  avg_salary_midpoint, avg_personal_fit_score,
  core_keywords_json, support_keywords_json, exclude_keywords_json,
  mechanism, inference_basis, raw_role_json
)
SELECT
  id, 6,
  'container', '',
  'MIXED', 'MEDIUM_HIGH',
  'STRONG_GROWTH_OBSERVED', 'HEAVY_PIPELINE', 'DISRUPTION_DEPENDENT_TIGHTNESS',
  'OBSERVED_UNNORMALIZED', NULL,
  'COST_PERFORMANCE_CONTROL', 'Commercial Operations / Cost & Performance', '行业公司职能岗', 'B_PLUS',
  'TRACK_ONLY',
  0, 0,
  0, 0,
  10, 8,
  NULL, NULL,
  '["成本控制","成本管理","绩效","Performance","performance","Cost Control","cost control"]',
  '["成本","经营","商务","计划"]',
  '[]',
  'Heavy forward supply risk raises the importance of unit-cost, performance and commercial-control roles as disruption support normalizes.',
  'RULE_V0.2_FROM_STRONG_OR_MODERATE_DEMAND+HEAVY_PIPELINE+DISRUPTION_SUPPORTED_EFFECTIVE_SUPPLY',
  '{"rule_id":"CONTAINER_BLOCK_MIXED_04"}'
FROM decision_baseline_runs
WHERE baseline_key = 'v2.2-2026-08-19';

-- 7. Dry Bulk / Market Intelligence & Freight Analysis
INSERT OR IGNORE INTO decision_baseline_roles (
  baseline_run_id, recommendation_order,
  segment, subsegment,
  cycle_position, cycle_confidence,
  demand_state, nominal_supply_state, effective_supply_state,
  market_confirmation_state, demand_effective_supply_gap_pp,
  opportunity_node, role_family, target_track, upstream_priority,
  recruitment_status,
  core_job_count, core_employer_count,
  support_job_count, support_employer_count,
  track_job_count, track_employer_count,
  avg_salary_midpoint, avg_personal_fit_score,
  core_keywords_json, support_keywords_json, exclude_keywords_json,
  mechanism, inference_basis, raw_role_json
)
SELECT
  id, 7,
  'dry_bulk', '',
  'TIGHTENING', 'MEDIUM',
  'MODERATE_GROWTH_SCENARIO', 'DISCIPLINED', 'CONSTRAINED_GROWTH_SCENARIO',
  'UNKNOWN', 1.0,
  'MARKET_SIGNALING', 'Market Intelligence / Freight Analysis', '行业公司职能岗', 'B_PLUS',
  'TRACK_ONLY',
  0, 0,
  0, 0,
  10, 8,
  NULL, NULL,
  '["市场分析","市场研究","运价分析","Freight Analysis","freight analysis","Market Intelligence","market intelligence"]',
  '["市场","分析","研究","运价","经营"]',
  '[]',
  'A tightening demand/effective-supply gap raises the decision value of freight-market monitoring, forward-supply interpretation and scenario analysis.',
  'RULE_V0.2_FROM_DEMAND+NOMINAL_SUPPLY+EFFECTIVE_SUPPLY+GAP',
  '{"rule_id":"DRY_BLOCK_TIGHTENING_03"}'
FROM decision_baseline_runs
WHERE baseline_key = 'v2.2-2026-08-19';

-- 8. Dry Bulk / Commercial Risk & Planning
INSERT OR IGNORE INTO decision_baseline_roles (
  baseline_run_id, recommendation_order,
  segment, subsegment,
  cycle_position, cycle_confidence,
  demand_state, nominal_supply_state, effective_supply_state,
  market_confirmation_state, demand_effective_supply_gap_pp,
  opportunity_node, role_family, target_track, upstream_priority,
  recruitment_status,
  core_job_count, core_employer_count,
  support_job_count, support_employer_count,
  track_job_count, track_employer_count,
  avg_salary_midpoint, avg_personal_fit_score,
  core_keywords_json, support_keywords_json, exclude_keywords_json,
  mechanism, inference_basis, raw_role_json
)
SELECT
  id, 8,
  'dry_bulk', '',
  'TIGHTENING', 'MEDIUM',
  'MODERATE_GROWTH_SCENARIO', 'DISCIPLINED', 'CONSTRAINED_GROWTH_SCENARIO',
  'UNKNOWN', 1.0,
  'COMMERCIAL_RISK_CONTROL', 'Commercial Risk / Planning', '行业公司职能岗', 'B_PLUS',
  'TRACK_ONLY',
  0, 0,
  0, 0,
  10, 8,
  NULL, NULL,
  '["风控","风险管理","风险控制","Commercial Risk","commercial risk","Risk Control","risk control"]',
  '["风险","计划","经营","商务"]',
  '[]',
  'Higher freight sensitivity increases the value of exposure control, planning discipline and commercial-risk management.',
  'RULE_V0.2_FROM_DEMAND+NOMINAL_SUPPLY+EFFECTIVE_SUPPLY+GAP',
  '{"rule_id":"DRY_BLOCK_TIGHTENING_04"}'
FROM decision_baseline_runs
WHERE baseline_key = 'v2.2-2026-08-19';

-- Acceptance checks
SELECT
  baseline_key,
  baseline_time,
  system_version,
  cycle_engine_version,
  role_engine_version,
  recruitment_validator_version
FROM decision_baseline_runs
WHERE baseline_key = 'v2.2-2026-08-19';

SELECT
  COUNT(*) AS frozen_role_count,
  CASE WHEN COUNT(*) = 8 THEN 'PASS' ELSE 'FAIL' END AS baseline_role_count_check
FROM decision_baseline_roles
WHERE baseline_run_id = (
  SELECT id FROM decision_baseline_runs WHERE baseline_key = 'v2.2-2026-08-19'
);

SELECT
  recommendation_order,
  segment,
  role_family,
  upstream_priority,
  recruitment_status,
  core_job_count,
  core_employer_count,
  support_job_count,
  track_job_count
FROM decision_baseline_roles
WHERE baseline_run_id = (
  SELECT id FROM decision_baseline_runs WHERE baseline_key = 'v2.2-2026-08-19'
)
ORDER BY recommendation_order;
