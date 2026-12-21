PRAGMA foreign_keys = ON;

-- ============================================================
-- Segment Cycle Engine V0.2
--
-- Purpose
--   Replace evidence-count-driven / partially hard-coded cycle labels
--   with explicit block states:
--
--     Demand
--     + Nominal Supply
--     + Effective Supply
--     + Market Confirmation
--     -> Cycle Position
--
-- Current scope
--   - Dry Bulk
--   - Container
--
-- Tanker / Gas remain evidence-gated UNKNOWN until their demand and
-- effective-supply blocks are sufficiently populated.
--
-- Dependency
--   - canonical_metric_layer_v01.sql
--   - segment_cycle_engine_v011_patch.sql
--     (provides materialized segment_cycle_inputs_v01 so D1 does not
--      hit the compound-SELECT limit seen in the original V0.1 design)
--
-- Governance rules
--   1) UNKNOWN beats invention.
--   2) Scenario inputs never become observed facts.
--   3) Basis/qualifier are preserved upstream by the canonical layer.
--   4) Market confirmation is not directional until a reproducible
--      historical normalization is available.
-- ============================================================

DROP VIEW IF EXISTS v_segment_cycle_summary_v02;
DROP VIEW IF EXISTS v_segment_cycle_position_v02;
DROP VIEW IF EXISTS v_segment_cycle_blocks_v02;
DROP VIEW IF EXISTS v_segment_cycle_bounds_v02;

-- A bound is not a point estimate. Classify only when every feasible
-- non-negative ratio lies in the same existing policy bucket.
CREATE VIEW v_segment_cycle_bounds_v02 AS
SELECT i.*,
  CASE WHEN typeof(demand_low) IN ('real','integer')
         AND typeof(demand_high) IN ('real','integer')
         AND typeof(effective_supply_low) IN ('real','integer')
         AND typeof(effective_supply_high) IN ('real','integer')
         AND demand_low BETWEEN -1e308 AND demand_high AND demand_high <= 1e308
         AND effective_supply_low BETWEEN -1e308 AND effective_supply_high AND effective_supply_high <= 1e308
       THEN 1 ELSE 0 END AS valid_ranges,
  -- Materialization age only. Source publication dates require separate checks.
  CASE WHEN julianday(refreshed_at) IS NULL THEN 'INVALID'
       WHEN julianday(refreshed_at) > julianday('now') THEN 'FUTURE'
       WHEN julianday('now') - julianday(refreshed_at) > 45 THEN 'STALE'
       ELSE 'IN_WINDOW' END AS snapshot_status,
  CASE WHEN orderbook_qualifier IN ('=', '>', '>=')
    THEN orderbook_ratio ELSE 0.0 END AS orderbook_lower,
  CASE WHEN orderbook_qualifier IN ('=', '<', '<=')
    THEN orderbook_ratio ELSE NULL END AS orderbook_upper,
  CASE WHEN orderbook_qualifier = '>' THEN 1 ELSE 0 END AS lower_open,
  CASE WHEN orderbook_qualifier = '<' THEN 1 ELSE 0 END AS upper_open
FROM segment_cycle_inputs_v01 i;

-- ------------------------------------------------------------
-- 1. Independent block states
-- ------------------------------------------------------------

CREATE VIEW v_segment_cycle_blocks_v02 AS
SELECT
  i.*,

  -- -------------------------
  -- Demand Block
  -- -------------------------
  CASE
    WHEN i.segment = 'dry_bulk' THEN
      CASE
        WHEN typeof(i.demand_low) NOT IN ('real','integer') OR abs(i.demand_low) > 1e308 OR typeof(i.demand_high) NOT IN ('real','integer') OR abs(i.demand_high) > 1e308
          OR i.demand_low > i.demand_high
          THEN 'UNKNOWN'
        WHEN ((i.demand_low + i.demand_high) / 2.0) >= 4.0
          THEN 'STRONG_GROWTH_SCENARIO'
        WHEN ((i.demand_low + i.demand_high) / 2.0) >= 2.0
          THEN 'MODERATE_GROWTH_SCENARIO'
        WHEN ((i.demand_low + i.demand_high) / 2.0) > 0.0
          THEN 'WEAK_GROWTH_SCENARIO'
        ELSE 'CONTRACTION_SCENARIO'
      END

    WHEN i.segment = 'container' THEN
      CASE
        WHEN typeof(i.observed_demand_growth) NOT IN ('real','integer') OR abs(i.observed_demand_growth) > 1e308
          THEN 'UNKNOWN'
        WHEN i.observed_demand_growth >= 4.0
          THEN 'STRONG_GROWTH_OBSERVED'
        WHEN i.observed_demand_growth >= 2.0
          THEN 'MODERATE_GROWTH_OBSERVED'
        WHEN i.observed_demand_growth > 0.0
          THEN 'WEAK_GROWTH_OBSERVED'
        ELSE 'CONTRACTION_OBSERVED'
      END

    ELSE 'UNKNOWN'
  END AS demand_state,

  -- -------------------------
  -- Nominal Supply Block
  -- -------------------------
  CASE
    WHEN i.segment = 'dry_bulk' THEN
      CASE
        WHEN typeof(i.orderbook_ratio) NOT IN ('real','integer') OR abs(i.orderbook_ratio) > 1e308 OR typeof(i.fleet_growth) NOT IN ('real','integer') OR abs(i.fleet_growth) > 1e308
          OR i.orderbook_basis IS NOT 'vessel-count basis'
          OR i.orderbook_ratio < 0
          OR i.orderbook_qualifier IS NULL
          OR i.orderbook_qualifier NOT IN ('=', '<', '<=', '>', '>=')
          OR (i.orderbook_ratio = 0 AND i.orderbook_qualifier = '<')
          THEN 'UNKNOWN'
        WHEN i.orderbook_upper <= 12.0 AND i.fleet_growth <= 3.0
          THEN 'DISCIPLINED'
        WHEN i.orderbook_upper <= 18.0 AND i.fleet_growth <= 4.0
          AND (i.fleet_growth > 3.0 OR i.orderbook_lower > 12.0
            OR (i.orderbook_lower = 12.0 AND i.lower_open = 1))
          THEN 'MODERATE'
        WHEN i.fleet_growth > 4.0 OR i.orderbook_lower > 18.0
          OR (i.orderbook_lower = 18.0 AND i.lower_open = 1)
          THEN 'EXPANDING'
        ELSE 'UNKNOWN'
      END

    WHEN i.segment = 'container' THEN
      CASE
        WHEN typeof(i.orderbook_ratio) NOT IN ('real','integer') OR abs(i.orderbook_ratio) > 1e308
          OR i.orderbook_basis IS NOT 'TEU capacity basis'
          OR i.orderbook_ratio < 0
          OR i.orderbook_qualifier IS NULL
          OR i.orderbook_qualifier NOT IN ('=', '<', '<=', '>', '>=')
          OR (i.orderbook_ratio = 0 AND i.orderbook_qualifier = '<')
          THEN 'UNKNOWN'
        WHEN i.orderbook_lower >= 30.0
          THEN 'HEAVY_PIPELINE'
        WHEN i.orderbook_lower >= 20.0
          AND (i.orderbook_upper < 30.0
            OR (i.orderbook_upper = 30.0 AND i.upper_open = 1))
          THEN 'ELEVATED_PIPELINE'
        WHEN i.orderbook_upper < 20.0
          OR (i.orderbook_upper = 20.0 AND i.upper_open = 1)
          THEN 'MODERATE_PIPELINE'
        ELSE 'UNKNOWN'
      END

    ELSE 'UNKNOWN'
  END AS nominal_supply_state,

  -- -------------------------
  -- Effective Supply Block
  -- -------------------------
  CASE
    WHEN i.segment = 'dry_bulk' THEN
      CASE
        WHEN typeof(i.effective_supply_low) NOT IN ('real','integer') OR abs(i.effective_supply_low) > 1e308 OR typeof(i.effective_supply_high) NOT IN ('real','integer') OR abs(i.effective_supply_high) > 1e308
          OR i.effective_supply_low > i.effective_supply_high
          THEN 'UNKNOWN'
        WHEN ((i.effective_supply_low + i.effective_supply_high) / 2.0) <= 2.0
          THEN 'CONSTRAINED_GROWTH_SCENARIO'
        WHEN ((i.effective_supply_low + i.effective_supply_high) / 2.0) <= 3.5
          THEN 'MODERATE_GROWTH_SCENARIO'
        ELSE 'FAST_GROWTH_SCENARIO'
      END

    WHEN i.segment = 'container' THEN
      CASE
        WHEN typeof(i.route_normalization_impact) NOT IN ('real','integer') OR abs(i.route_normalization_impact) > 1e308
          THEN 'UNKNOWN'
        WHEN i.route_normalization_impact <= -8.0
          THEN 'DISRUPTION_DEPENDENT_TIGHTNESS'
        WHEN i.route_normalization_impact <= -3.0
          THEN 'MODERATE_ROUTE_SUPPORT'
        ELSE 'LIMITED_ROUTE_SUPPORT'
      END

    ELSE 'UNKNOWN'
  END AS effective_supply_state,

  -- -------------------------
  -- Market Confirmation Block
  -- -------------------------
  -- Important: an absolute freight-index level is not enough to call
  -- the market STRONG/WEAK across time. Until historical percentile /
  -- z-score normalization is implemented, this block only records
  -- whether a current market observation exists.
  CASE
    WHEN typeof(i.freight_snapshot) IN ('real','integer') AND i.freight_snapshot > 0 AND i.freight_snapshot <= 1e308
      THEN 'OBSERVED_UNNORMALIZED'
    ELSE 'UNKNOWN'
  END AS market_confirmation_state,

  -- -------------------------
  -- Comparable core gaps
  -- -------------------------
  CASE WHEN i.segment = 'dry_bulk' AND i.valid_ranges = 1
    THEN
      ((i.demand_low + i.demand_high) / 2.0)
      - ((i.effective_supply_low + i.effective_supply_high) / 2.0)
    ELSE NULL
  END AS demand_effective_supply_gap_pp,
  CASE WHEN i.segment='dry_bulk' AND i.valid_ranges=1
    THEN round(i.demand_low - i.effective_supply_high, 8) END AS gap_low_pp,
  CASE WHEN i.segment='dry_bulk' AND i.valid_ranges=1
    THEN round(i.demand_high - i.effective_supply_low, 8) END AS gap_high_pp,

  CASE
    WHEN i.segment IN ('dry_bulk','container') THEN 4
    ELSE 4
  END AS required_block_count,

  (
    CASE
      WHEN i.segment = 'dry_bulk' AND i.demand_low IS NOT NULL AND i.demand_high IS NOT NULL THEN 1
      WHEN i.segment = 'container' AND i.observed_demand_growth IS NOT NULL THEN 1
      ELSE 0
    END
    +
    CASE
      WHEN i.segment = 'dry_bulk' AND i.orderbook_ratio IS NOT NULL AND i.fleet_growth IS NOT NULL THEN 1
      WHEN i.segment = 'container' AND i.orderbook_ratio IS NOT NULL THEN 1
      ELSE 0
    END
    +
    CASE
      WHEN i.segment = 'dry_bulk' AND i.effective_supply_low IS NOT NULL AND i.effective_supply_high IS NOT NULL THEN 1
      WHEN i.segment = 'container' AND i.route_normalization_impact IS NOT NULL THEN 1
      ELSE 0
    END
    +
    CASE WHEN typeof(i.freight_snapshot) IN ('real','integer') AND i.freight_snapshot > 0 AND i.freight_snapshot <= 1e308 THEN 1 ELSE 0 END
  ) AS available_block_count

FROM v_segment_cycle_bounds_v02 i;

-- ------------------------------------------------------------
-- 2. State machine
-- ------------------------------------------------------------

CREATE VIEW v_segment_cycle_position_v02 AS
SELECT
  b.*,

  CASE
    WHEN b.snapshot_status <> 'IN_WINDOW' THEN 'UNKNOWN'
    -- ========================================================
    -- DRY BULK
    -- ========================================================
    WHEN b.segment = 'dry_bulk' THEN
      CASE
        -- Evidence gate: demand + nominal supply + effective supply
        -- are mandatory. Market confirmation may remain unavailable,
        -- but confidence is capped because demand is scenario-based.
        WHEN b.demand_state = 'UNKNOWN'
          OR b.nominal_supply_state = 'UNKNOWN'
          OR b.effective_supply_state = 'UNKNOWN'
          THEN 'UNKNOWN'

        -- Require agreement across the entire feasible gap interval.
        WHEN b.gap_low_pp >= 0.5 AND b.nominal_supply_state IN ('DISCIPLINED','MODERATE')
          THEN 'TIGHTENING'
        WHEN b.gap_high_pp <= -0.5
          OR (b.nominal_supply_state='EXPANDING' AND b.gap_high_pp < 0.5)
          THEN 'LOOSENING'
        WHEN b.gap_low_pp > -0.5 AND b.gap_high_pp < 0.5
          AND b.nominal_supply_state IN ('DISCIPLINED','MODERATE')
          THEN 'BALANCED'
        ELSE 'MIXED'
      END

    -- ========================================================
    -- CONTAINER
    -- ========================================================
    WHEN b.segment = 'container' THEN
      CASE
        WHEN b.demand_state = 'UNKNOWN'
          OR b.nominal_supply_state = 'UNKNOWN'
          OR b.effective_supply_state = 'UNKNOWN'
          THEN 'UNKNOWN'

        -- Tightening requires observed strong demand, no heavy orderbook
        -- pipeline, and no large dependence on route disruption.
        WHEN b.demand_state = 'STRONG_GROWTH_OBSERVED'
          AND b.nominal_supply_state = 'MODERATE_PIPELINE'
          AND b.effective_supply_state = 'LIMITED_ROUTE_SUPPORT'
          THEN 'TIGHTENING'

        -- Weak/contracting observed demand plus a heavy pipeline is a
        -- direct loosening configuration.
        WHEN b.demand_state IN ('WEAK_GROWTH_OBSERVED','CONTRACTION_OBSERVED')
          AND b.nominal_supply_state = 'HEAVY_PIPELINE'
          THEN 'LOOSENING'

        -- This is the current high-information MIXED configuration:
        -- observed demand is still growing, but the orderbook is heavy
        -- and current effective demand/tightness is materially supported
        -- by rerouting/disruption that could reverse.
        WHEN b.demand_state IN ('STRONG_GROWTH_OBSERVED','MODERATE_GROWTH_OBSERVED')
          AND b.nominal_supply_state = 'HEAVY_PIPELINE'
          AND b.effective_supply_state IN (
            'DISRUPTION_DEPENDENT_TIGHTNESS',
            'MODERATE_ROUTE_SUPPORT'
          )
          THEN 'MIXED'

        WHEN b.demand_state = 'MODERATE_GROWTH_OBSERVED'
          AND b.nominal_supply_state IN ('MODERATE_PIPELINE','ELEVATED_PIPELINE')
          AND b.effective_supply_state = 'LIMITED_ROUTE_SUPPORT'
          THEN 'BALANCED'

        ELSE 'MIXED'
      END

    -- ========================================================
    -- OTHER SEGMENTS
    -- ========================================================
    ELSE 'UNKNOWN'
  END AS cycle_position,

  -- ----------------------------------------------------------
  -- Confidence
  -- ----------------------------------------------------------
  CASE
    WHEN b.snapshot_status <> 'IN_WINDOW' THEN 'LOW'
    WHEN b.segment='dry_bulk' AND (
      (b.gap_low_pp < 0.5 AND b.gap_high_pp >= 0.5)
      OR (b.gap_low_pp <= -0.5 AND b.gap_high_pp > -0.5 AND b.nominal_supply_state <> 'EXPANDING')
    ) THEN 'LOW'
    WHEN b.segment = 'dry_bulk' THEN
      CASE
        WHEN b.demand_state = 'UNKNOWN'
          OR b.nominal_supply_state = 'UNKNOWN'
          OR b.effective_supply_state = 'UNKNOWN'
          THEN 'LOW'
        -- Dry-bulk demand/effective-supply inputs are still mainly
        -- scenario-based; do not promote above MEDIUM until a
        -- reproducible observed ton-mile/ship-demand series is present.
        ELSE 'MEDIUM'
      END

    WHEN b.segment = 'container' THEN
      CASE
        WHEN b.demand_state = 'UNKNOWN'
          OR b.nominal_supply_state = 'UNKNOWN'
          OR b.effective_supply_state = 'UNKNOWN'
          THEN 'LOW'
        ELSE 'MEDIUM'
      END

    ELSE 'LOW'
  END AS confidence,

  -- ----------------------------------------------------------
  -- Position basis
  -- ----------------------------------------------------------
  CASE
    WHEN b.segment = 'dry_bulk'
      THEN 'BLOCK_STATE_BASE_CASE_SCENARIO'
    WHEN b.segment = 'container'
      THEN 'BLOCK_STATE_OBSERVED_PLUS_SCENARIO'
    ELSE 'EVIDENCE_GATED_UNKNOWN'
  END AS position_basis,

  -- ----------------------------------------------------------
  -- Evidence gate status
  -- ----------------------------------------------------------
  CASE
    WHEN b.snapshot_status <> 'IN_WINDOW' THEN 'FAIL_SNAPSHOT_' || b.snapshot_status
    WHEN b.segment = 'dry_bulk'
      AND b.demand_state <> 'UNKNOWN'
      AND b.nominal_supply_state <> 'UNKNOWN'
      AND b.effective_supply_state <> 'UNKNOWN'
      THEN 'PASS_CORE_BLOCKS'

    WHEN b.segment = 'container'
      AND b.demand_state <> 'UNKNOWN'
      AND b.nominal_supply_state <> 'UNKNOWN'
      AND b.effective_supply_state <> 'UNKNOWN'
      THEN 'PASS_CORE_BLOCKS'

    ELSE 'FAIL_CORE_BLOCKS'
  END AS evidence_gate,

  -- ----------------------------------------------------------
  -- Human-readable rationale
  -- ----------------------------------------------------------
  CASE
    WHEN b.segment = 'dry_bulk' THEN
      CASE WHEN b.gap_low_pp IS NOT NULL THEN printf('Gap envelope [%.3f, %.3f] pp. ',b.gap_low_pp,b.gap_high_pp) ELSE '' END ||
      'Dry Bulk uses a scenario demand block, observed/current nominal-supply evidence and a scenario effective-supply block. '
      || 'Demand state=' || b.demand_state
      || '; nominal supply=' || b.nominal_supply_state
      || '; effective supply=' || b.effective_supply_state
      || '; market confirmation=' || b.market_confirmation_state
      || '. Confidence remains capped at MEDIUM until observed segment ton-mile/ship-demand history is reproducible.'

    WHEN b.segment = 'container' THEN
      'Container uses observed demand, current orderbook/pipeline evidence and route-normalisation risk. '
      || 'Demand state=' || b.demand_state
      || '; nominal supply=' || b.nominal_supply_state
      || '; effective supply=' || b.effective_supply_state
      || '; market confirmation=' || b.market_confirmation_state
      || '. MIXED is produced from conflicting block states rather than from evidence counts alone.'

    ELSE
      'Cycle position remains UNKNOWN because the required demand/effective-supply evidence is not yet sufficient.'
  END AS rationale

FROM v_segment_cycle_blocks_v02 b;

-- ------------------------------------------------------------
-- 3. Compact summary for MCP / downstream opportunity engine
-- ------------------------------------------------------------

CREATE VIEW v_segment_cycle_summary_v02 AS
SELECT
  segment,
  subsegment,
  cycle_position,
  confidence,
  position_basis,
  evidence_gate,

  demand_state,
  nominal_supply_state,
  effective_supply_state,
  market_confirmation_state,

  -- Count usable blocks, not merely non-null raw values.
  (CASE WHEN demand_state <> 'UNKNOWN' THEN 1 ELSE 0 END
   + CASE WHEN nominal_supply_state <> 'UNKNOWN' THEN 1 ELSE 0 END
   + CASE WHEN effective_supply_state <> 'UNKNOWN' THEN 1 ELSE 0 END
   + CASE WHEN market_confirmation_state <> 'UNKNOWN' THEN 1 ELSE 0 END
  ) AS available_block_count,
  required_block_count,

  orderbook_ratio,
  orderbook_qualifier,
  orderbook_basis,
  CASE
    WHEN orderbook_ratio IS NULL THEN NULL
    WHEN orderbook_qualifier IS NULL THEN printf('%.1f%% (qualifier unknown)', orderbook_ratio)
    WHEN orderbook_qualifier = '='
      THEN printf('%.1f%%', orderbook_ratio)
    ELSE COALESCE(orderbook_qualifier,'') || printf('%.1f%%', orderbook_ratio)
  END AS orderbook_display,

  fleet_growth,
  demand_low,
  demand_high,
  effective_supply_low,
  effective_supply_high,
  demand_effective_supply_gap_pp,
  observed_demand_growth,
  route_normalization_impact,
  freight_snapshot,

  CASE WHEN snapshot_status <> 'IN_WINDOW' THEN 'Snapshot ' || snapshot_status || '. Direction disabled.'
       ELSE rationale END AS rationale,
  gap_low_pp, gap_high_pp, refreshed_at, snapshot_status

FROM v_segment_cycle_position_v02;

-- ------------------------------------------------------------
