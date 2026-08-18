PRAGMA foreign_keys = ON;

-- ============================================================
-- Canonical Metric Layer V0.1
-- Purpose:
--   1) keep raw evidence untouched;
--   2) separate canonical observed metrics from cross-checks,
--      forecasts, scenarios and effective-capacity inputs;
--   3) never average incompatible bases/units;
--   4) choose a preferred current metric deterministically.
-- ============================================================

CREATE TABLE IF NOT EXISTS cycle_metric_definitions (
  metric TEXT PRIMARY KEY,
  cycle_block TEXT NOT NULL,
  interpretation TEXT NOT NULL,
  preferred_direction TEXT,
  freshness_days INTEGER,
  notes TEXT,
  updated_at TEXT DEFAULT CURRENT_TIMESTAMP
);

INSERT OR REPLACE INTO cycle_metric_definitions
(metric, cycle_block, interpretation, preferred_direction, freshness_days, notes)
VALUES
('fleet_vessel_count','nominal_supply','Current fleet size by vessel count',NULL,120,'Structural stock metric; compare only within the same vessel universe.'),
('fleet_capacity','nominal_supply','Current fleet capacity',NULL,120,'Keep DWT/TEU/CGT/cbm separate.'),
('fleet_growth','nominal_supply','Fleet growth over stated period','higher_supply',180,'Period must be preserved.'),
('fleet_growth_ytd','nominal_supply','Fleet growth year-to-date','higher_supply',120,'Observed YTD metric.'),
('orderbook_capacity','nominal_supply','Capacity currently on order','higher_supply',90,'Use with matching capacity unit.'),
('orderbook_vessel_count','nominal_supply','Vessels currently on order','higher_supply',90,'Do not convert to capacity ratio without denominator.'),
('orderbook_to_fleet_ratio','nominal_supply','Orderbook divided by active fleet under source-defined basis','higher_supply',90,'Basis is mandatory; do not mix vessel-count and capacity ratios.'),
('newbuilding_contracting','nominal_supply','New orders placed during stated period','higher_supply',120,'Flow metric, not stock orderbook.'),
('newbuilding_contracting_ytd','nominal_supply','New orders placed year-to-date','higher_supply',120,'Flow metric, not stock orderbook.'),
('deliveries_ytd','nominal_supply','Actual vessel deliveries year-to-date','higher_supply',90,'Observed delivery flow.'),
('demolition','nominal_supply','Actual scrapping/demolition during stated period','lower_supply',120,'Quarter/month/year must be preserved.'),
('demolition_ytd','nominal_supply','Actual scrapping/demolition year-to-date','lower_supply',90,'Observed YTD removal of supply.'),
('demolition_capacity','nominal_supply','Capacity scrapped during stated period','lower_supply',120,'Keep TEU/DWT/etc separate.'),
('fleet_age_20plus_share','structure','Share of fleet aged 20+','replacement_pressure',365,'Structural renewal pressure; not itself a cycle state.'),
('freight_index','market_confirmation','Freight benchmark/index','market_strength',14,'High-frequency confirmation metric.'),
('freight_index_average','market_confirmation','Average freight index over stated period','market_strength',120,'Quarter/month average, not current spot.'),
('container_volume_growth','demand','Container volume growth','higher_demand',120,'Observed demand proxy.'),
('global_port_throughput_index_growth','demand','Global port throughput growth','higher_demand',120,'Observed demand proxy.'),
('seaborne_trade_volume_growth','demand','Seaborne trade volume growth','higher_demand',365,'Structural demand metric.'),
('ton_mile_growth','demand','Ton-mile growth','higher_demand',365,'Preferred over tons alone when route distance changes materially.'),
('trade_volume_growth','demand','Trade volume growth','higher_demand',365,'Forecast and observed values must remain separate.'),
('ship_demand_growth','demand','Scenario/forecast growth in vessel demand','higher_demand',180,'Scenario input, not observed demand.'),
('effective_supply_growth','effective_supply','Growth in effective vessel supply after congestion/routing/utilisation effects','higher_supply',180,'Scenario/estimate input.'),
('effective_capacity_underutilized_share','effective_supply','Fleet capacity temporarily underutilised','lower_effective_supply',60,'Observed estimate.'),
('effective_ship_demand_impact','effective_supply','Change in effective ship demand from route normalisation/disruption','route_effect',180,'Scenario input.'),
('ton_mile_demand_impact','effective_supply','Scenario impact on ton-mile demand','route_effect',180,'Scenario input.'),
('announced_blank_sailings','effective_supply','Announced blank sailings','lower_effective_supply',30,'Forward announced, not realised.'),
('announced_blank_sailing_share','effective_supply','Share of announced blank sailings','lower_effective_supply',30,'Derived from announced schedule.'),
('scheduled_deliveries','nominal_supply','Scheduled/forecast deliveries','higher_supply',180,'Forecast/schedule, never treated as actual deliveries.'),
('scrapping_forecast','nominal_supply','Forecast scrapping','lower_supply',180,'Forecast only.'),
('forecast_scrapping_low','nominal_supply','Lower bound forecast scrapping','lower_supply',180,'Forecast only.'),
('forecast_scrapping_high','nominal_supply','Upper bound forecast scrapping','lower_supply',180,'Forecast only.');

DROP VIEW IF EXISTS v_cycle_evidence_classified;
CREATE VIEW v_cycle_evidence_classified AS
SELECT
  e.*,
  d.cycle_block,
  d.interpretation,
  d.preferred_direction,
  d.freshness_days,
  CASE e.source_tier
    WHEN 'A' THEN 100
    WHEN 'A-' THEN 95
    WHEN 'B+' THEN 85
    WHEN 'B' THEN 75
    WHEN 'B-' THEN 65
    WHEN 'C+' THEN 55
    WHEN 'C' THEN 50
    ELSE 40
  END AS source_score,
  CASE e.freshness_status
    WHEN 'current' THEN 100
    WHEN 'recent' THEN 80
    WHEN 'stale' THEN 20
    ELSE 50
  END AS freshness_score,
  CASE
    WHEN e.canonical_status = 'canonical_candidate'
         AND e.freshness_status IN ('current','recent')
         AND e.value_type IN ('observed','observed_estimate','derived')
      THEN 'CANONICAL_ELIGIBLE'
    WHEN e.canonical_status = 'cross_validation'
      THEN 'CROSS_VALIDATION'
    WHEN e.canonical_status IN ('scenario_input','effective_capacity_input')
      THEN 'SCENARIO_OR_EFFECTIVE'
    WHEN e.canonical_status = 'forecast_input'
         OR e.value_type IN ('forecast','forward_announced')
      THEN 'FORECAST_OR_FORWARD'
    WHEN e.freshness_status = 'stale'
      THEN 'STALE'
    ELSE 'EVIDENCE_ONLY'
  END AS evidence_role
FROM cycle_metric_evidence e
LEFT JOIN cycle_metric_definitions d
  ON e.metric = d.metric;

-- Preferred canonical observed metric.
-- IMPORTANT:
-- Partition includes unit + basis so incompatible definitions never compete.
DROP VIEW IF EXISTS v_cycle_metric_canonical;
CREATE VIEW v_cycle_metric_canonical AS
WITH ranked AS (
  SELECT
    c.*,
    ROW_NUMBER() OVER (
      PARTITION BY
        c.segment,
        COALESCE(c.subsegment,''),
        c.metric,
        COALESCE(c.unit,''),
        COALESCE(c.basis,'')
      ORDER BY
        c.source_score DESC,
        c.freshness_score DESC,
        CASE WHEN c.observation_date IS NULL THEN 1 ELSE 0 END,
        c.observation_date DESC,
        c.created_at DESC,
        c.evidence_id
    ) AS canonical_rank
  FROM v_cycle_evidence_classified c
  WHERE c.evidence_role = 'CANONICAL_ELIGIBLE'
)
SELECT *
FROM ranked
WHERE canonical_rank = 1;

DROP VIEW IF EXISTS v_cycle_metric_cross_validation;
CREATE VIEW v_cycle_metric_cross_validation AS
SELECT *
FROM v_cycle_evidence_classified
WHERE evidence_role = 'CROSS_VALIDATION';

DROP VIEW IF EXISTS v_cycle_metric_scenarios;
CREATE VIEW v_cycle_metric_scenarios AS
SELECT *
FROM v_cycle_evidence_classified
WHERE evidence_role = 'SCENARIO_OR_EFFECTIVE'
ORDER BY segment, subsegment, metric, observation_date DESC;

DROP VIEW IF EXISTS v_cycle_metric_forecasts;
CREATE VIEW v_cycle_metric_forecasts AS
SELECT *
FROM v_cycle_evidence_classified
WHERE evidence_role = 'FORECAST_OR_FORWARD'
ORDER BY segment, subsegment, metric, observation_date DESC;

DROP VIEW IF EXISTS v_cycle_metric_stale;
CREATE VIEW v_cycle_metric_stale AS
SELECT *
FROM v_cycle_evidence_classified
WHERE evidence_role = 'STALE'
ORDER BY segment, subsegment, metric, observation_date DESC;

DROP VIEW IF EXISTS v_cycle_metric_quality_summary;
CREATE VIEW v_cycle_metric_quality_summary AS
SELECT
  segment,
  SUM(CASE WHEN evidence_role='CANONICAL_ELIGIBLE' THEN 1 ELSE 0 END) AS canonical_eligible_count,
  SUM(CASE WHEN evidence_role='CROSS_VALIDATION' THEN 1 ELSE 0 END) AS cross_validation_count,
  SUM(CASE WHEN evidence_role='SCENARIO_OR_EFFECTIVE' THEN 1 ELSE 0 END) AS scenario_effective_count,
  SUM(CASE WHEN evidence_role='FORECAST_OR_FORWARD' THEN 1 ELSE 0 END) AS forecast_forward_count,
  SUM(CASE WHEN evidence_role='STALE' THEN 1 ELSE 0 END) AS stale_count,
  SUM(CASE WHEN cycle_block='demand' THEN 1 ELSE 0 END) AS demand_evidence_count,
  SUM(CASE WHEN cycle_block='nominal_supply' THEN 1 ELSE 0 END) AS nominal_supply_evidence_count,
  SUM(CASE WHEN cycle_block='effective_supply' THEN 1 ELSE 0 END) AS effective_supply_evidence_count,
  SUM(CASE WHEN cycle_block='market_confirmation' THEN 1 ELSE 0 END) AS market_confirmation_count
FROM v_cycle_evidence_classified
GROUP BY segment
ORDER BY segment;

-- Explicit conflict detector:
-- multiple current/recent values for the same segment/subsegment/metric/unit
-- but with different bases. These MUST NOT be averaged automatically.
DROP VIEW IF EXISTS v_cycle_metric_basis_conflicts;
CREATE VIEW v_cycle_metric_basis_conflicts AS
SELECT
  segment,
  COALESCE(subsegment,'') AS subsegment,
  metric,
  COALESCE(unit,'') AS unit,
  COUNT(DISTINCT COALESCE(basis,'')) AS basis_count,
  COUNT(*) AS evidence_count
FROM v_cycle_evidence_classified
WHERE freshness_status IN ('current','recent')
  AND canonical_status IN ('canonical_candidate','cross_validation','evidence_only')
GROUP BY segment, COALESCE(subsegment,''), metric, COALESCE(unit,'')
HAVING COUNT(DISTINCT COALESCE(basis,'')) > 1
ORDER BY segment, subsegment, metric;
