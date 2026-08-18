PRAGMA foreign_keys = ON;

-- ============================================================
-- Segment Cycle Engine V0.1.1 patch
-- Fixes:
-- 1) preserve orderbook qualifier (<, >, =)
-- 2) preserve orderbook basis
-- 3) expose human-safe orderbook_display
-- 4) downgrade Dry Bulk confidence to MEDIUM because its demand
--    block currently relies mainly on scenario inputs, not a
--    reproducible observed segment ton-mile series
-- ============================================================

DROP VIEW IF EXISTS v_segment_cycle_summary_v01;
DROP VIEW IF EXISTS v_segment_cycle_position_v01;
DROP VIEW IF EXISTS v_segment_cycle_inputs_v01;
DROP TABLE IF EXISTS segment_cycle_inputs_v01;

CREATE TABLE segment_cycle_inputs_v01 (
  segment TEXT NOT NULL,
  subsegment TEXT NOT NULL DEFAULT '',
  canonical_count INTEGER,
  demand_count INTEGER,
  nominal_supply_count INTEGER,
  effective_supply_count INTEGER,
  market_confirmation_count INTEGER,
  orderbook_ratio REAL,
  orderbook_qualifier TEXT,
  orderbook_basis TEXT,
  fleet_growth REAL,
  demand_low REAL,
  demand_high REAL,
  effective_supply_low REAL,
  effective_supply_high REAL,
  route_normalization_impact REAL,
  observed_demand_growth REAL,
  freight_snapshot REAL,
  refreshed_at TEXT DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (segment, subsegment)
);

-- Dry Bulk
INSERT OR REPLACE INTO segment_cycle_inputs_v01
SELECT
  'dry_bulk','',
  (SELECT canonical_eligible_count FROM v_cycle_metric_quality_summary WHERE segment='dry_bulk'),
  (SELECT demand_evidence_count FROM v_cycle_metric_quality_summary WHERE segment='dry_bulk'),
  (SELECT nominal_supply_evidence_count FROM v_cycle_metric_quality_summary WHERE segment='dry_bulk'),
  (SELECT effective_supply_evidence_count FROM v_cycle_metric_quality_summary WHERE segment='dry_bulk'),
  (SELECT market_confirmation_count FROM v_cycle_metric_quality_summary WHERE segment='dry_bulk'),
  (SELECT value FROM v_cycle_metric_canonical
    WHERE segment='dry_bulk' AND metric='orderbook_to_fleet_ratio'
      AND basis='vessel-count basis' LIMIT 1),
  (SELECT qualifier FROM v_cycle_metric_canonical
    WHERE segment='dry_bulk' AND metric='orderbook_to_fleet_ratio'
      AND basis='vessel-count basis' LIMIT 1),
  (SELECT basis FROM v_cycle_metric_canonical
    WHERE segment='dry_bulk' AND metric='orderbook_to_fleet_ratio'
      AND basis='vessel-count basis' LIMIT 1),
  (SELECT value FROM v_cycle_metric_canonical
    WHERE segment='dry_bulk' AND metric='fleet_growth_ytd' LIMIT 1),
  (SELECT value_low FROM v_cycle_metric_scenarios
    WHERE segment='dry_bulk' AND metric='ship_demand_growth'
      AND basis='SoH closed scenario' LIMIT 1),
  (SELECT value_high FROM v_cycle_metric_scenarios
    WHERE segment='dry_bulk' AND metric='ship_demand_growth'
      AND basis='SoH closed scenario' LIMIT 1),
  (SELECT value_low FROM v_cycle_metric_scenarios
    WHERE segment='dry_bulk' AND metric='effective_supply_growth' LIMIT 1),
  (SELECT value_high FROM v_cycle_metric_scenarios
    WHERE segment='dry_bulk' AND metric='effective_supply_growth' LIMIT 1),
  (SELECT value FROM v_cycle_metric_scenarios
    WHERE segment='dry_bulk' AND metric='ton_mile_demand_impact' LIMIT 1),
  NULL,
  NULL,
  CURRENT_TIMESTAMP;

-- Container
INSERT OR REPLACE INTO segment_cycle_inputs_v01
SELECT
  'container','',
  (SELECT canonical_eligible_count FROM v_cycle_metric_quality_summary WHERE segment='container'),
  (SELECT demand_evidence_count FROM v_cycle_metric_quality_summary WHERE segment='container'),
  (SELECT nominal_supply_evidence_count FROM v_cycle_metric_quality_summary WHERE segment='container'),
  (SELECT effective_supply_evidence_count FROM v_cycle_metric_quality_summary WHERE segment='container'),
  (SELECT market_confirmation_count FROM v_cycle_metric_quality_summary WHERE segment='container'),
  (SELECT value FROM v_cycle_metric_canonical
    WHERE segment='container' AND metric='orderbook_to_fleet_ratio'
      AND basis='TEU capacity basis' LIMIT 1),
  (SELECT qualifier FROM v_cycle_metric_canonical
    WHERE segment='container' AND metric='orderbook_to_fleet_ratio'
      AND basis='TEU capacity basis' LIMIT 1),
  (SELECT basis FROM v_cycle_metric_canonical
    WHERE segment='container' AND metric='orderbook_to_fleet_ratio'
      AND basis='TEU capacity basis' LIMIT 1),
  (SELECT value FROM v_cycle_metric_canonical
    WHERE segment='container' AND metric='fleet_growth' LIMIT 1),
  (SELECT value_low FROM v_cycle_metric_scenarios
    WHERE segment='container' AND metric='ship_demand_growth'
      AND basis='SoH closed scenario' LIMIT 1),
  (SELECT value_high FROM v_cycle_metric_scenarios
    WHERE segment='container' AND metric='ship_demand_growth'
      AND basis='SoH closed scenario' LIMIT 1),
  NULL,NULL,
  (SELECT value FROM v_cycle_metric_scenarios
    WHERE segment='container' AND metric='effective_ship_demand_impact' LIMIT 1),
  (SELECT value FROM v_cycle_metric_canonical
    WHERE segment='container' AND metric='container_volume_growth' LIMIT 1),
  (SELECT value FROM v_cycle_metric_canonical
    WHERE segment='container' AND metric='freight_index' LIMIT 1),
  CURRENT_TIMESTAMP;

-- Crude Tanker
INSERT OR REPLACE INTO segment_cycle_inputs_v01
SELECT
  'tanker','crude_tanker',
  (SELECT canonical_eligible_count FROM v_cycle_metric_quality_summary WHERE segment='tanker'),
  (SELECT demand_evidence_count FROM v_cycle_metric_quality_summary WHERE segment='tanker'),
  (SELECT nominal_supply_evidence_count FROM v_cycle_metric_quality_summary WHERE segment='tanker'),
  (SELECT effective_supply_evidence_count FROM v_cycle_metric_quality_summary WHERE segment='tanker'),
  (SELECT market_confirmation_count FROM v_cycle_metric_quality_summary WHERE segment='tanker'),
  (SELECT value FROM v_cycle_metric_canonical
    WHERE segment='tanker' AND subsegment='crude_tanker'
      AND metric='orderbook_to_fleet_ratio' AND basis='DWT capacity basis' LIMIT 1),
  (SELECT qualifier FROM v_cycle_metric_canonical
    WHERE segment='tanker' AND subsegment='crude_tanker'
      AND metric='orderbook_to_fleet_ratio' AND basis='DWT capacity basis' LIMIT 1),
  (SELECT basis FROM v_cycle_metric_canonical
    WHERE segment='tanker' AND subsegment='crude_tanker'
      AND metric='orderbook_to_fleet_ratio' AND basis='DWT capacity basis' LIMIT 1),
  NULL,NULL,NULL,NULL,NULL,NULL,NULL,
  (SELECT value FROM v_cycle_metric_canonical
    WHERE segment='tanker' AND subsegment='crude_tanker'
      AND metric='freight_index_average' LIMIT 1),
  CURRENT_TIMESTAMP;

-- Product Tanker
INSERT OR REPLACE INTO segment_cycle_inputs_v01
SELECT
  'tanker','product_tanker',
  (SELECT canonical_eligible_count FROM v_cycle_metric_quality_summary WHERE segment='tanker'),
  (SELECT demand_evidence_count FROM v_cycle_metric_quality_summary WHERE segment='tanker'),
  (SELECT nominal_supply_evidence_count FROM v_cycle_metric_quality_summary WHERE segment='tanker'),
  (SELECT effective_supply_evidence_count FROM v_cycle_metric_quality_summary WHERE segment='tanker'),
  (SELECT market_confirmation_count FROM v_cycle_metric_quality_summary WHERE segment='tanker'),
  (SELECT value FROM v_cycle_metric_canonical
    WHERE segment='tanker' AND subsegment='product_tanker'
      AND metric='orderbook_to_fleet_ratio' LIMIT 1),
  (SELECT qualifier FROM v_cycle_metric_canonical
    WHERE segment='tanker' AND subsegment='product_tanker'
      AND metric='orderbook_to_fleet_ratio' LIMIT 1),
  (SELECT basis FROM v_cycle_metric_canonical
    WHERE segment='tanker' AND subsegment='product_tanker'
      AND metric='orderbook_to_fleet_ratio' LIMIT 1),
  NULL,NULL,NULL,NULL,NULL,NULL,NULL,
  (SELECT value FROM v_cycle_metric_canonical
    WHERE segment='tanker' AND subsegment='product_tanker'
      AND metric='freight_index_average' LIMIT 1),
  CURRENT_TIMESTAMP;

-- LNG Carrier
INSERT OR REPLACE INTO segment_cycle_inputs_v01
VALUES (
  'gas','lng_carrier',
  (SELECT canonical_eligible_count FROM v_cycle_metric_quality_summary WHERE segment='gas'),
  (SELECT demand_evidence_count FROM v_cycle_metric_quality_summary WHERE segment='gas'),
  (SELECT nominal_supply_evidence_count FROM v_cycle_metric_quality_summary WHERE segment='gas'),
  (SELECT effective_supply_evidence_count FROM v_cycle_metric_quality_summary WHERE segment='gas'),
  (SELECT market_confirmation_count FROM v_cycle_metric_quality_summary WHERE segment='gas'),
  NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,
  CURRENT_TIMESTAMP
);

-- LPG
INSERT OR REPLACE INTO segment_cycle_inputs_v01
SELECT
  'gas','lpg',
  (SELECT canonical_eligible_count FROM v_cycle_metric_quality_summary WHERE segment='gas'),
  (SELECT demand_evidence_count FROM v_cycle_metric_quality_summary WHERE segment='gas'),
  (SELECT nominal_supply_evidence_count FROM v_cycle_metric_quality_summary WHERE segment='gas'),
  (SELECT effective_supply_evidence_count FROM v_cycle_metric_quality_summary WHERE segment='gas'),
  (SELECT market_confirmation_count FROM v_cycle_metric_quality_summary WHERE segment='gas'),
  (SELECT value FROM v_cycle_metric_canonical
    WHERE segment='gas' AND subsegment='lpg'
      AND metric='orderbook_to_fleet_ratio' LIMIT 1),
  (SELECT qualifier FROM v_cycle_metric_canonical
    WHERE segment='gas' AND subsegment='lpg'
      AND metric='orderbook_to_fleet_ratio' LIMIT 1),
  (SELECT basis FROM v_cycle_metric_canonical
    WHERE segment='gas' AND subsegment='lpg'
      AND metric='orderbook_to_fleet_ratio' LIMIT 1),
  NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,
  CURRENT_TIMESTAMP;

CREATE VIEW v_segment_cycle_inputs_v01 AS
SELECT * FROM segment_cycle_inputs_v01;

CREATE VIEW v_segment_cycle_position_v01 AS
SELECT
  i.*,
  CASE
    WHEN segment='dry_bulk'
      AND canonical_count >= 5
      AND demand_count >= 1
      AND nominal_supply_count >= 5
      AND effective_supply_count >= 1
      AND demand_low IS NOT NULL
      AND demand_high IS NOT NULL
      AND effective_supply_low IS NOT NULL
      AND effective_supply_high IS NOT NULL
    THEN
      CASE
        WHEN ((demand_low+demand_high)/2.0)-((effective_supply_low+effective_supply_high)/2.0) >= 0.5
             AND COALESCE(orderbook_ratio,999) <= 15
          THEN 'TIGHTENING'
        WHEN ((effective_supply_low+effective_supply_high)/2.0)-((demand_low+demand_high)/2.0) >= 0.5
          THEN 'LOOSENING'
        ELSE 'BALANCED'
      END
    WHEN segment='container'
      AND canonical_count >= 5
      AND demand_count >= 2
      AND nominal_supply_count >= 5
      AND effective_supply_count >= 1
      THEN 'MIXED'
    WHEN segment='tanker' AND demand_count=0 THEN 'UNKNOWN'
    WHEN segment='gas' AND canonical_count<3 THEN 'UNKNOWN'
    ELSE 'UNKNOWN'
  END AS cycle_position,

  CASE
    WHEN segment='dry_bulk' THEN 'MEDIUM'
    WHEN segment='container'
      AND canonical_count >= 5
      AND demand_count >= 2
      AND nominal_supply_count >= 5
      AND effective_supply_count >= 1
      THEN 'MEDIUM_HIGH'
    WHEN segment='tanker' THEN 'LOW_MEDIUM'
    WHEN segment='gas' THEN 'LOW'
    ELSE 'LOW'
  END AS confidence,

  CASE
    WHEN segment='dry_bulk' THEN 'BASE_CASE_SCENARIO'
    WHEN segment='container' THEN 'OBSERVED_PLUS_SCENARIO'
    WHEN segment='tanker' THEN 'EVIDENCE_GATED_UNKNOWN'
    WHEN segment='gas' THEN 'EVIDENCE_GATED_UNKNOWN'
    ELSE 'UNKNOWN'
  END AS position_basis,

  CASE
    WHEN segment='dry_bulk'
      THEN 'Base case compares BIMCO scenario demand with effective-supply growth. A reproducible observed dry-bulk ton-mile series is still missing, so confidence is MEDIUM rather than MEDIUM_HIGH.'
    WHEN segment='container'
      THEN 'Positive observed demand coexists with a very large orderbook and large Suez-normalisation downside to ship demand.'
    WHEN segment='tanker'
      THEN 'Forward supply evidence exists, but current demand and effective-supply blocks are missing.'
    WHEN segment='gas'
      THEN 'Evidence is dominated by forecasts/stale snapshots and lacks effective-supply/market-confirmation blocks.'
    ELSE 'Evidence limited.'
  END AS rationale
FROM segment_cycle_inputs_v01 i;

CREATE VIEW v_segment_cycle_summary_v01 AS
SELECT
  segment,
  subsegment,
  cycle_position,
  confidence,
  position_basis,
  orderbook_ratio,
  COALESCE(orderbook_qualifier,'=') AS orderbook_qualifier,
  orderbook_basis,
  CASE
    WHEN orderbook_ratio IS NULL THEN NULL
    WHEN COALESCE(orderbook_qualifier,'=')='=' THEN printf('%.1f%%',orderbook_ratio)
    ELSE COALESCE(orderbook_qualifier,'') || printf('%.1f%%',orderbook_ratio)
  END AS orderbook_display,
  fleet_growth,
  demand_low,
  demand_high,
  effective_supply_low,
  effective_supply_high,
  observed_demand_growth,
  route_normalization_impact,
  freight_snapshot,
  rationale
FROM v_segment_cycle_position_v01;
