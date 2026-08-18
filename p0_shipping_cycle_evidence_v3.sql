PRAGMA foreign_keys = ON;

CREATE TABLE IF NOT EXISTS shipping_data_sources (
  source_id TEXT PRIMARY KEY,
  source_name TEXT NOT NULL,
  source_tier TEXT NOT NULL,
  access_mode TEXT NOT NULL,
  automation_status TEXT NOT NULL,
  primary_scope TEXT NOT NULL,
  source_url TEXT,
  licence_note TEXT,
  notes TEXT,
  updated_at TEXT DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS cycle_metric_evidence (
  evidence_id TEXT PRIMARY KEY,
  segment TEXT NOT NULL,
  subsegment TEXT,
  metric TEXT NOT NULL,
  value REAL,
  value_low REAL,
  value_high REAL,
  unit TEXT,
  qualifier TEXT DEFAULT '=',
  basis TEXT,
  observation_date TEXT,
  period_label TEXT,
  value_type TEXT NOT NULL,
  source_id TEXT NOT NULL,
  source_title TEXT,
  source_ref TEXT,
  source_tier TEXT NOT NULL,
  confidence TEXT NOT NULL,
  canonical_status TEXT NOT NULL,
  freshness_status TEXT NOT NULL,
  notes TEXT,
  created_at TEXT DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (source_id) REFERENCES shipping_data_sources(source_id)
);

INSERT OR REPLACE INTO shipping_data_sources
(source_id, source_name, source_tier, access_mode, automation_status, primary_scope, source_url, licence_note, notes)
VALUES
('BIMCO_DIRECT','BIMCO Market Analysis / official social releases','A-','mixed_public_member','semi_manual',
 'Dry bulk, tanker, container supply-demand outlook; orderbook/contracting; market structure',
 'https://www.bimco.org/news-insights/market-analysis/',
 'Full reports and delivery/recycling/contracting graphs are often members-only.',
 'Official public summaries and Number of the Week can be used as high-weight evidence.'),

('BIMCO_REPUBLISHED','BIMCO analysis republished verbatim by maritime trade press','B+','public','semi_manual',
 'Publicly reproduced BIMCO outlook details otherwise behind member login',
 'https://cyprusshippingnews.com/',
 'Use only when the article explicitly attributes figures to BIMCO.',
 'Preserve publisher and underlying source; do not silently upgrade to direct BIMCO.'),

('AFFINITY','Affinity Shipping Research','B+','public_reports','semi_automatable',
 'Dry bulk, tanker, gas, container orderbook/fleet/deliveries/demolition/freight snapshots',
 'https://www.affinityship.com/reports',
 'Public research pages and downloadable PDFs; definitions must be checked report-by-report.',
 'Useful current specialist evidence; do not mix vessel-count and capacity ratios.'),

('ALPHALINER','Alphaliner','B+','mixed_public_subscription','semi_manual',
 'Container fleet, orderbook, recycling, operator capacity, congestion',
 'https://alphaliner.axsmarine.com/PublicTop100/',
 'Full datasets are commercial; public Top 100 and official posts expose selected metrics.',
 'Container specialist; public posts are acceptable evidence if date/scope are preserved.'),

('DREWRY','Drewry Maritime Research','B+','mixed_public_subscription','semi_automatable',
 'Container, LNG, LPG, tanker, dry bulk, port throughput, freight indices',
 'https://www.drewry.co.uk/',
 'Many forecasters are paid; selected market opinions and trackers are public/free after registration.',
 'Forecasts must stay separate from observed values.'),

('BRS','BRS Shipbrokers','B+','public_reports','semi_automatable',
 'Dry bulk and tanker fleet/freight/orderbook/demolition/effective supply commentary',
 'https://www.brsshipbrokers.com/publications',
 'Public monthly/weekly reports are downloadable; publication format may require parser maintenance.',
 'Good candidate for recurring dry-bulk/tanker cross-validation.'),

('SPARK_LNG','Spark Commodities LNG Freight','A-/B+','licensed_api_with_limited_public','automatable_if_licensed',
 'LNG spot freight, routes, forward curves, congestion-adjusted route economics',
 'https://www.sparkcommodities.com/lng-freight/',
 'Latest and historical freight data require verified/premium access; unauthenticated API returns stale spot releases.',
 'Register source now; do not ingest undated indicative homepage prices as canonical current data.'),

('UNCTAD_MARITIME','UN Trade and Development maritime statistics','A','public','semi_automatable',
 'Historical fleet, seaborne trade, ports, connectivity, shipbuilding, recycling',
 'https://unctadstat.unctad.org/',
 'Public statistical source; keep dataset metadata and release dates.',
 'Historical structural backbone; not sufficient alone for forward-cycle positioning.');

-- GLOBAL / SHIPBUILDING
INSERT OR REPLACE INTO cycle_metric_evidence VALUES
('bimco_global_orderbook_cgt_2026q1','global_shipping',NULL,'orderbook_capacity',191,NULL,NULL,'million_cgt','=','global shipping orderbook','2026-03-31','2026Q1 end','observed','BIMCO_DIRECT',
 'Global order book hits 17-year high amid record crude tanker contracting',
 'https://www.bimco.org/news-insights/market-analysis/shipping-number-of-the-week/2026/0409-snow/',
 'A-','high','canonical_candidate','recent',
 'Equivalent to 17% of global fleet on BIMCO CGT basis.',CURRENT_TIMESTAMP);

INSERT OR REPLACE INTO cycle_metric_evidence VALUES
('bimco_global_orderbook_ratio_2026q1','global_shipping',NULL,'orderbook_to_fleet_ratio',17,NULL,NULL,'percent','=','CGT-equivalent orderbook/fleet','2026-03-31','2026Q1 end','observed','BIMCO_DIRECT',
 'Global order book hits 17-year high amid record crude tanker contracting',
 'https://www.bimco.org/news-insights/market-analysis/shipping-number-of-the-week/2026/0409-snow/',
 'A-','high','canonical_candidate','recent',
 'Do not compare directly with DWT/TEU/cbm/vessel-count ratios without basis normalization.',CURRENT_TIMESTAMP);

-- DRY BULK: CURRENT SUPPLY
INSERT OR REPLACE INTO cycle_metric_evidence VALUES
('affinity_dry_fleet_vessels_20260727','dry_bulk',NULL,'fleet_vessel_count',12308,NULL,NULL,'vessels','=','dry cargo fleet','2026-07-27','YTD 2026','observed','AFFINITY',
 'Dry Cargo Fleet Overview - July 2026','https://www.affinityship.com/reports/dry-cargo-fleet-overview-july-2026',
 'B+','high','canonical_candidate','current','Affinity July report.',CURRENT_TIMESTAMP);

INSERT OR REPLACE INTO cycle_metric_evidence VALUES
('affinity_dry_fleet_dwt_20260727','dry_bulk',NULL,'fleet_capacity',1013.6,NULL,NULL,'million_dwt','=','dry cargo fleet','2026-07-27','YTD 2026','observed','AFFINITY',
 'Dry Cargo Fleet Overview - July 2026','https://www.affinityship.com/reports/dry-cargo-fleet-overview-july-2026',
 'B+','high','canonical_candidate','current','Fleet capacity stated on Affinity research index.',CURRENT_TIMESTAMP);

INSERT OR REPLACE INTO cycle_metric_evidence VALUES
('affinity_dry_fleet_growth_ytd_20260727','dry_bulk',NULL,'fleet_growth_ytd',2.0,NULL,NULL,'percent','=','fleet growth during 2026','2026-07-27','YTD 2026','observed','AFFINITY',
 'Dry Cargo Fleet Overview - July 2026','https://www.affinityship.com/reports/dry-cargo-fleet-overview-july-2026',
 'B+','high','canonical_candidate','current',NULL,CURRENT_TIMESTAMP);

INSERT OR REPLACE INTO cycle_metric_evidence VALUES
('affinity_dry_deliveries_ytd_20260727','dry_bulk',NULL,'deliveries_ytd',281,NULL,NULL,'vessels','=','all dry cargo vessel deliveries','2026-07-27','YTD 2026','observed','AFFINITY',
 'Dry Cargo Fleet Overview - July 2026','https://www.affinityship.com/reports/dry-cargo-fleet-overview-july-2026',
 'B+','high','canonical_candidate','current',NULL,CURRENT_TIMESTAMP);

INSERT OR REPLACE INTO cycle_metric_evidence VALUES
('affinity_dry_orderbook_vessels_20260727','dry_bulk',NULL,'orderbook_vessel_count',1358,NULL,NULL,'vessels','=','all dry cargo vessel orderbook','2026-07-27','point in time','observed','AFFINITY',
 'Dry Cargo Fleet Overview - July 2026','https://www.affinityship.com/reports/dry-cargo-fleet-overview-july-2026',
 'B+','high','canonical_candidate','current',NULL,CURRENT_TIMESTAMP);

INSERT OR REPLACE INTO cycle_metric_evidence VALUES
('affinity_dry_orderbook_ratio_count_20260727','dry_bulk',NULL,'orderbook_to_fleet_ratio',11,NULL,NULL,'percent','=','vessel-count basis','2026-07-27','point in time','observed','AFFINITY',
 'Dry Cargo Fleet Overview - July 2026','https://www.affinityship.com/reports/dry-cargo-fleet-overview-july-2026',
 'B+','high','canonical_candidate','current',
 'Do not average with Affinity Orderbook Observer 13.4%; the latter does not expose the same denominator in page text.',CURRENT_TIMESTAMP);

INSERT OR REPLACE INTO cycle_metric_evidence VALUES
('affinity_dry_orderbook_ratio_source_defined_20260727','dry_bulk',NULL,'orderbook_to_fleet_ratio',13.4,NULL,NULL,'percent','=','source-defined ratio; denominator not explicit in public page','2026-07-27','Q3 2026 snapshot','observed','AFFINITY',
 'Affinity Orderbook Observer - Q3 2026','https://www.affinityship.com/reports/affinity-orderbook-observer-q3-2026',
 'B+','medium_high','evidence_only','current',
 'Keep separate from 11% vessel-count ratio until capacity denominator is confirmed.',CURRENT_TIMESTAMP);

INSERT OR REPLACE INTO cycle_metric_evidence VALUES
('affinity_dry_age20_share_20260727','dry_bulk',NULL,'fleet_age_20plus_share',15.4,NULL,NULL,'percent','=','vessel-count share','2026-07-27','point in time','observed','AFFINITY',
 'Dry Cargo Fleet Overview - July 2026','https://www.affinityship.com/reports/dry-cargo-fleet-overview-july-2026',
 'B+','high','canonical_candidate','current',NULL,CURRENT_TIMESTAMP);

INSERT OR REPLACE INTO cycle_metric_evidence VALUES
('affinity_dry_q2_demolition_2026','dry_bulk',NULL,'demolition',7,NULL,NULL,'vessels','=','all dry bulk','2026-06-30','2026Q2','observed','AFFINITY',
 'Affinity S&P Report - Q3 2026','https://www.affinityship.com/reports/affinity-sandp-report-q3-2026',
 'B+','high','canonical_candidate','current',
 'Quarter-only figure; not YTD.',CURRENT_TIMESTAMP);

INSERT OR REPLACE INTO cycle_metric_evidence VALUES
('affinity_dry_capesize_scrap_ytd_20260727','dry_bulk','capesize','demolition_ytd',2,NULL,NULL,'vessels','=','Capesize','2026-07-27','YTD 2026','observed','AFFINITY',
 'Dry Cargo Fleet Overview - July 2026','https://www.affinityship.com/reports/dry-cargo-fleet-overview-july-2026',
 'B+','high','evidence_only','current','Subsegment only.',CURRENT_TIMESTAMP);

-- DRY BULK: EFFECTIVE SUPPLY / TON-MILE SCENARIOS
INSERT OR REPLACE INTO cycle_metric_evidence VALUES
('bimco_dry_supply_growth_2026_july','dry_bulk',NULL,'effective_supply_growth',NULL,1.5,2.5,'percent_yoy','range','scenario-defined effective ship supply','2026-07-31','2026','scenario','BIMCO_REPUBLISHED',
 'BIMCO Dry Bulk Shipping Market Overview & Outlook - July 2026',
 'https://cyprusshippingnews.com/2026/07/31/bimco-dry-bulk-shipping-market-overview-outlook-2/',
 'B+','high','scenario_input','current',
 'Republished BIMCO figures; slower than nominal fleet growth because congestion and trapped tonnage reduce effective supply.',CURRENT_TIMESTAMP);

INSERT OR REPLACE INTO cycle_metric_evidence VALUES
('bimco_dry_demand_growth_closed_2026_july','dry_bulk',NULL,'ship_demand_growth',NULL,2.5,3.5,'percent_yoy','range','SoH closed scenario','2026-07-31','2026','scenario','BIMCO_REPUBLISHED',
 'BIMCO Dry Bulk Shipping Market Overview & Outlook - July 2026',
 'https://cyprusshippingnews.com/2026/07/31/bimco-dry-bulk-shipping-market-overview-outlook-2/',
 'B+','high','scenario_input','current',NULL,CURRENT_TIMESTAMP);

INSERT OR REPLACE INTO cycle_metric_evidence VALUES
('bimco_dry_demand_growth_open_2026_july','dry_bulk',NULL,'ship_demand_growth',NULL,3.5,4.5,'percent_yoy','range','SoH opens by end-Q3 scenario','2026-07-31','2026','scenario','BIMCO_REPUBLISHED',
 'BIMCO Dry Bulk Shipping Market Overview & Outlook - July 2026',
 'https://cyprusshippingnews.com/2026/07/31/bimco-dry-bulk-shipping-market-overview-outlook-2/',
 'B+','high','scenario_input','current','Public article says open scenario is 1 percentage point higher than closed.',CURRENT_TIMESTAMP);

INSERT OR REPLACE INTO cycle_metric_evidence VALUES
('bimco_dry_underutilized_hormuz_20260731','dry_bulk',NULL,'effective_capacity_underutilized_share',0.5,NULL,NULL,'percent_of_fleet','=','fleet trapped/underutilized in Persian Gulf','2026-07-31','point in time','observed_estimate','BIMCO_REPUBLISHED',
 'BIMCO Dry Bulk Shipping Market Overview & Outlook - July 2026',
 'https://cyprusshippingnews.com/2026/07/31/bimco-dry-bulk-shipping-market-overview-outlook-2/',
 'B+','medium_high','evidence_only','current',NULL,CURRENT_TIMESTAMP);

INSERT OR REPLACE INTO cycle_metric_evidence VALUES
('bimco_dry_redsea_normalization_tonmile_impact_20260731','dry_bulk',NULL,'ton_mile_demand_impact',-2,NULL,NULL,'percent','around','full return to normal Red Sea routing','2026-07-31','scenario shock','scenario','BIMCO_REPUBLISHED',
 'BIMCO Dry Bulk Shipping Market Overview & Outlook - July 2026',
 'https://cyprusshippingnews.com/2026/07/31/bimco-dry-bulk-shipping-market-overview-outlook-2/',
 'B+','medium_high','scenario_input','current',
 'Approximate impact; not a measured time series.',CURRENT_TIMESTAMP);

-- TANKER: CURRENT SUPPLY / FORWARD SUPPLY
INSERT OR REPLACE INTO cycle_metric_evidence VALUES
('affinity_tanker_deliveries_5m_2026','tanker','all_tankers','deliveries_ytd',143,NULL,NULL,'vessels','=','all tanker deliveries','2026-05-31','Jan-May 2026','observed','AFFINITY',
 'Tanker Fleet Overview - June 2026','https://www.affinityship.com/reports/tanker-fleet-overview-june-2026',
 'B+','high','canonical_candidate','recent','143 vs 70 in Jan-May 2025.',CURRENT_TIMESTAMP);

INSERT OR REPLACE INTO cycle_metric_evidence VALUES
('affinity_tanker_demolition_5m_2026','tanker','all_tankers','demolition_ytd',16,NULL,NULL,'vessels','=','all tanker demolition','2026-05-31','Jan-May 2026','observed','AFFINITY',
 'Tanker Fleet Overview - June 2026','https://www.affinityship.com/reports/tanker-fleet-overview-june-2026',
 'B+','high','canonical_candidate','recent',NULL,CURRENT_TIMESTAMP);

INSERT OR REPLACE INTO cycle_metric_evidence VALUES
('affinity_tanker_q2_demolition_2026','tanker','all_tankers','demolition',5,NULL,NULL,'vessels','=','all tankers','2026-06-30','2026Q2','observed','AFFINITY',
 'Affinity S&P Report - Q3 2026','https://www.affinityship.com/reports/affinity-sandp-report-q3-2026',
 'B+','high','canonical_candidate','current','Quarter-only figure.',CURRENT_TIMESTAMP);

INSERT OR REPLACE INTO cycle_metric_evidence VALUES
('bimco_crude_contracting_ytd_dwt_20260708','tanker','crude_tanker','newbuilding_contracting_ytd',60,NULL,NULL,'million_dwt','=','crude tankers','2026-07-08','YTD 2026','observed','BIMCO_REPUBLISHED',
 'Crude tanker newbuilding contracting hits record high at 60m DWT',
 'https://maritimemag.com/en/crude-tanker-newbuilding-contracting-hits-record-high-at-60m-dwt/',
 'B+','high','canonical_candidate','current','Underlying source explicitly BIMCO.',CURRENT_TIMESTAMP);

INSERT OR REPLACE INTO cycle_metric_evidence VALUES
('bimco_crude_contracting_ytd_ships_20260708','tanker','crude_tanker','newbuilding_contracting_ytd',234,NULL,NULL,'vessels','=','crude tankers','2026-07-08','YTD 2026','observed','BIMCO_REPUBLISHED',
 'Crude tanker newbuilding contracting hits record high at 60m DWT',
 'https://maritimemag.com/en/crude-tanker-newbuilding-contracting-hits-record-high-at-60m-dwt/',
 'B+','high','canonical_candidate','current',NULL,CURRENT_TIMESTAMP);

INSERT OR REPLACE INTO cycle_metric_evidence VALUES
('bimco_crude_orderbook_dwt_20260708','tanker','crude_tanker','orderbook_capacity',130,NULL,NULL,'million_dwt','=','crude tanker orderbook','2026-07-08','point in time','observed','BIMCO_REPUBLISHED',
 'Crude tanker newbuilding contracting hits record high at 60m DWT',
 'https://maritimemag.com/en/crude-tanker-newbuilding-contracting-hits-record-high-at-60m-dwt/',
 'B+','high','canonical_candidate','current','Underlying source BIMCO.',CURRENT_TIMESTAMP);

INSERT OR REPLACE INTO cycle_metric_evidence VALUES
('bimco_crude_orderbook_ratio_20260708','tanker','crude_tanker','orderbook_to_fleet_ratio',27,NULL,NULL,'percent','=','DWT capacity basis','2026-07-08','point in time','observed','BIMCO_REPUBLISHED',
 'Crude tanker newbuilding contracting hits record high at 60m DWT',
 'https://maritimemag.com/en/crude-tanker-newbuilding-contracting-hits-record-high-at-60m-dwt/',
 'B+','high','canonical_candidate','current',
 'Cross-check: Affinity Q3 report gives 28%; preserve both snapshots rather than averaging.',CURRENT_TIMESTAMP);

INSERT OR REPLACE INTO cycle_metric_evidence VALUES
('affinity_crude_orderbook_ratio_20260727','tanker','crude_tanker','orderbook_to_fleet_ratio',28,NULL,NULL,'percent','=','source-defined fleet ratio','2026-07-27','Q3 snapshot','observed','AFFINITY',
 'Affinity Orderbook Observer - Q3 2026','https://www.affinityship.com/reports/affinity-orderbook-observer-q3-2026',
 'B+','high','cross_validation','current','Consistent direction with BIMCO 27% on 8 July.',CURRENT_TIMESTAMP);

INSERT OR REPLACE INTO cycle_metric_evidence VALUES
('affinity_product_orderbook_ratio_20260727','tanker','product_tanker','orderbook_to_fleet_ratio',20,NULL,NULL,'percent','<','source-defined fleet ratio','2026-07-27','Q3 snapshot','observed','AFFINITY',
 'Affinity Orderbook Observer - Q3 2026','https://www.affinityship.com/reports/affinity-orderbook-observer-q3-2026',
 'B+','high','canonical_candidate','current','Source says just below 20%; qualifier is <.',CURRENT_TIMESTAMP);

INSERT OR REPLACE INTO cycle_metric_evidence VALUES
('affinity_bdti_q2_2026','tanker','crude_tanker','freight_index_average',2526,NULL,NULL,'index_points','=','BDTI Q2 average','2026-06-30','2026Q2','observed','AFFINITY',
 'Affinity Orderbook Observer - Q3 2026','https://www.affinityship.com/reports/affinity-orderbook-observer-q3-2026',
 'B+','high','evidence_only','current','Use as quarterly market-strength snapshot.',CURRENT_TIMESTAMP);

INSERT OR REPLACE INTO cycle_metric_evidence VALUES
('affinity_bcti_q2_2026','tanker','product_tanker','freight_index_average',1717,NULL,NULL,'index_points','=','BCTI Q2 average','2026-06-30','2026Q2','observed','AFFINITY',
 'Affinity Orderbook Observer - Q3 2026','https://www.affinityship.com/reports/affinity-orderbook-observer-q3-2026',
 'B+','high','evidence_only','current','Use as quarterly market-strength snapshot.',CURRENT_TIMESTAMP);

INSERT OR REPLACE INTO cycle_metric_evidence VALUES
('bimco_crude_age20_share_20260708','tanker','crude_tanker','fleet_age_20plus_share',22,NULL,NULL,'percent','=','DWT capacity share','2026-07-08','point in time','observed','BIMCO_REPUBLISHED',
 'Crude tanker newbuilding contracting hits record high at 60m DWT',
 'https://swzmaritime.nl/news/2026/07/14/crude-tanker-newbuilding-hits-record-high-at-60m-dwt/',
 'B+','high','canonical_candidate','current','105m DWT older than 20 years.',CURRENT_TIMESTAMP);

-- CONTAINER: CURRENT SUPPLY / DEMOLITION / RATES / EFFECTIVE CAPACITY
INSERT OR REPLACE INTO cycle_metric_evidence VALUES
('alphaliner_container_orderbook_teu_latejun2026','container',NULL,'orderbook_capacity',12.98,NULL,NULL,'million_teu','=','cellular containership orderbook',NULL,'late June 2026','observed','ALPHALINER',
 'Orderbook nears 13 Mteu, as owners turn to smaller tonnage',
 'https://www.linkedin.com/company/alphaliner',
 'B+','high','canonical_candidate','current','Official Alphaliner post; exact observation day not exposed in search output.',CURRENT_TIMESTAMP);

INSERT OR REPLACE INTO cycle_metric_evidence VALUES
('alphaliner_container_orderbook_ships_latejun2026','container',NULL,'orderbook_vessel_count',1592,NULL,NULL,'vessels','=','cellular containership orderbook',NULL,'late June 2026','observed','ALPHALINER',
 'Orderbook nears 13 Mteu, as owners turn to smaller tonnage',
 'https://www.linkedin.com/company/alphaliner',
 'B+','high','canonical_candidate','current',NULL,CURRENT_TIMESTAMP);

INSERT OR REPLACE INTO cycle_metric_evidence VALUES
('alphaliner_container_orderbook_ratio_latejun2026','container',NULL,'orderbook_to_fleet_ratio',38.3,NULL,NULL,'percent','=','TEU capacity basis',NULL,'late June 2026','observed','ALPHALINER',
 'Orderbook nears 13 Mteu, as owners turn to smaller tonnage',
 'https://www.linkedin.com/company/alphaliner',
 'B+','high','canonical_candidate','current',NULL,CURRENT_TIMESTAMP);

INSERT OR REPLACE INTO cycle_metric_evidence VALUES
('alphaliner_container_contracting_h1_2026_ships','container',NULL,'newbuilding_contracting',329,NULL,NULL,'vessels','=','cellular containership orders',NULL,'2026H1','observed','ALPHALINER',
 'Orderbook nears 13 Mteu, as owners turn to smaller tonnage',
 'https://www.linkedin.com/company/alphaliner',
 'B+','high','canonical_candidate','current',NULL,CURRENT_TIMESTAMP);

INSERT OR REPLACE INTO cycle_metric_evidence VALUES
('alphaliner_container_contracting_h1_2026_teu','container',NULL,'newbuilding_contracting',1.89,NULL,NULL,'million_teu','=','cellular containership orders',NULL,'2026H1','observed','ALPHALINER',
 'Orderbook nears 13 Mteu, as owners turn to smaller tonnage',
 'https://www.linkedin.com/company/alphaliner',
 'B+','high','canonical_candidate','current',NULL,CURRENT_TIMESTAMP);

INSERT OR REPLACE INTO cycle_metric_evidence VALUES
('alphaliner_container_fleet_growth_h1_2026','container',NULL,'fleet_growth',2.0,NULL,NULL,'percent','=','overall liner fleet','2026-06-30','2026H1','observed','ALPHALINER',
 'CMA CGM is the fastest growing carrier in H1 2026',
 'https://www.linkedin.com/company/alphaliner',
 'B+','high','canonical_candidate','current',NULL,CURRENT_TIMESTAMP);

INSERT OR REPLACE INTO cycle_metric_evidence VALUES
('alphaliner_container_recycling_h1_2026_ships','container',NULL,'demolition',11,NULL,NULL,'vessels','=','cellular vessels sold for recycling','2026-06-30','2026H1','observed','ALPHALINER',
 'Accidents and sanctions lift demolition sales in first half of year',
 'https://www.linkedin.com/company/alphaliner',
 'B+','high','canonical_candidate','current','Only 5 ships were commercially motivated recycling sales.',CURRENT_TIMESTAMP);

INSERT OR REPLACE INTO cycle_metric_evidence VALUES
('alphaliner_container_recycling_h1_2026_teu','container',NULL,'demolition_capacity',36700,NULL,NULL,'teu','=','cellular vessels sold for recycling','2026-06-30','2026H1','observed','ALPHALINER',
 'Accidents and sanctions lift demolition sales in first half of year',
 'https://www.linkedin.com/company/alphaliner',
 'B+','high','canonical_candidate','current','Nearly 32,000 TEU was accident/sanctions-related, not commercial.',CURRENT_TIMESTAMP);

INSERT OR REPLACE INTO cycle_metric_evidence VALUES
('drewry_wci_20260730','container',NULL,'freight_index',4255,NULL,NULL,'usd_per_40ft','=','Drewry WCI','2026-07-30','weekly assessment','observed','DREWRY',
 'World Container Index - 30 Jul','https://www.drewry.co.uk/maritime-research-opinion-browser/world-container-index-assessed-by-drewry',
 'B+','high','canonical_candidate','current','Down 3% week-on-week; third consecutive weekly decline.',CURRENT_TIMESTAMP);

INSERT OR REPLACE INTO cycle_metric_evidence VALUES
('drewry_container_port_throughput_yoy_may2026','container',NULL,'global_port_throughput_index_growth',2.0,NULL,NULL,'percent_yoy','=','Drewry Global Container Port Throughput Index','2026-05-31','May 2026','observed','DREWRY',
 'Latest Trackers and Indices - 30 Jul','https://www.drewry.co.uk/trackers-and-indices/latest-trackers-and-indices/world-container-index-assessed-by-drewry',
 'B+','high','canonical_candidate','recent','Index rose 1.5% MoM and 2.0% YoY in May.',CURRENT_TIMESTAMP);

INSERT OR REPLACE INTO cycle_metric_evidence VALUES
('drewry_container_blank_sailings_w32_36_2026','container',NULL,'announced_blank_sailings',58,NULL,NULL,'sailings','=','major East-West trades','2026-07-31','weeks 32-36 2026','forward_announced','DREWRY',
 'Cancelled Sailings Tracker - 31 Jul','https://www.drewry.co.uk/supply-chain-advisors/supply-chain-expertise/cancelled-sailings-tracker',
 'B+','high','effective_capacity_input','current','58 blank sailings out of 723 planned.',CURRENT_TIMESTAMP);

INSERT OR REPLACE INTO cycle_metric_evidence VALUES
('drewry_container_blank_sailing_share_w32_36_2026','container',NULL,'announced_blank_sailing_share',8.02,NULL,NULL,'percent','=','58/723 major East-West planned sailings','2026-07-31','weeks 32-36 2026','derived','DREWRY',
 'Cancelled Sailings Tracker - 31 Jul','https://www.drewry.co.uk/supply-chain-advisors/supply-chain-expertise/cancelled-sailings-tracker',
 'B+','high','effective_capacity_input','current','Derived from Drewry numerator/denominator; not actual realized cancellations.',CURRENT_TIMESTAMP);

INSERT OR REPLACE INTO cycle_metric_evidence VALUES
('bimco_container_global_volume_growth_4m2026','container',NULL,'container_volume_growth',5.1,NULL,NULL,'percent_yoy','=','global container volumes','2026-04-30','Jan-Apr 2026','observed','BIMCO_DIRECT',
 'A return to normal? Container market outlook','https://www.linkedin.com/posts/bimco_a-return-to-normal-despite-the-recent-us-activity-7475525223379898369-ZzxT',
 'A-','high','canonical_candidate','recent',NULL,CURRENT_TIMESTAMP);

INSERT OR REPLACE INTO cycle_metric_evidence VALUES
('bimco_container_demand_closed_2026','container',NULL,'ship_demand_growth',NULL,1.0,3.0,'percent_yoy','range','SoH closed scenario','2026-06-24','2026','scenario','BIMCO_DIRECT',
 'A return to normal? Container market outlook','https://www.linkedin.com/posts/bimco_a-return-to-normal-despite-the-recent-us-activity-7475525223379898369-ZzxT',
 'A-','high','scenario_input','recent','Transcript states 1-3% in 2026 and 2027 under SoH closed.',CURRENT_TIMESTAMP);

INSERT OR REPLACE INTO cycle_metric_evidence VALUES
('bimco_container_demand_open_2026','container',NULL,'ship_demand_growth',NULL,2.5,4.5,'percent_yoy','range','SoH open scenario','2026-06-24','2026','scenario','BIMCO_DIRECT',
 'A return to normal? Container market outlook','https://www.linkedin.com/posts/bimco_a-return-to-normal-despite-the-recent-us-activity-7475525223379898369-ZzxT',
 'A-','high','scenario_input','recent',NULL,CURRENT_TIMESTAMP);

INSERT OR REPLACE INTO cycle_metric_evidence VALUES
('bimco_container_suez_normalization_demand_impact_2026','container',NULL,'effective_ship_demand_impact',-10,NULL,NULL,'percent','around','return to normal Red Sea/Suez routing','2026-06-24','scenario shock','scenario','BIMCO_DIRECT',
 'A return to normal? Container market outlook','https://www.linkedin.com/posts/bimco_a-return-to-normal-despite-the-recent-us-activity-7475525223379898369-ZzxT',
 'A-','high','effective_capacity_input','recent','BIMCO says global ship demand could fall around 10% if normal Suez routing resumes.',CURRENT_TIMESTAMP);

-- LNG
INSERT OR REPLACE INTO cycle_metric_evidence VALUES
('drewry_lng_orderbook_mixed_20260120','gas','lng_shipping_mixed','orderbook_vessel_count',334,NULL,NULL,'vessels','=','282 LNGC + 41 LNGBV + 4 FSRU + 7 FLNG','2026-01-20','point in time','observed','DREWRY',
 'LNG shipping in 2026: road to recovery','https://www.drewry.co.uk/maritime-research-opinion-browser/maritime-research-opinions/lng-shipping-in-2026-lng-shipping-on-a-road-to-recovery-but-2026-marks-just-the-beginning',
 'B+','high','evidence_only','stale','Mixed vessel universe; do not use as pure LNGC count.',CURRENT_TIMESTAMP);

INSERT OR REPLACE INTO cycle_metric_evidence VALUES
('drewry_lngc_orderbook_20260120','gas','lng_carrier','orderbook_vessel_count',282,NULL,NULL,'vessels','=','LNG carriers only','2026-01-20','point in time','observed','DREWRY',
 'LNG shipping in 2026: road to recovery','https://www.drewry.co.uk/maritime-research-opinion-browser/maritime-research-opinions/lng-shipping-in-2026-lng-shipping-on-a-road-to-recovery-but-2026-marks-just-the-beginning',
 'B+','high','canonical_candidate','stale','Needs 2026H2 refresh before current-state scoring.',CURRENT_TIMESTAMP);

INSERT OR REPLACE INTO cycle_metric_evidence VALUES
('drewry_lng_mixed_orderbook_ratio_20260120','gas','lng_shipping_mixed','orderbook_to_fleet_ratio',40,NULL,NULL,'percent','=','Drewry-defined mixed LNG shipping universe','2026-01-20','point in time','observed','DREWRY',
 'LNG shipping in 2026: road to recovery','https://www.drewry.co.uk/maritime-research-opinion-browser/maritime-research-opinions/lng-shipping-in-2026-lng-shipping-on-a-road-to-recovery-but-2026-marks-just-the-beginning',
 'B+','high','evidence_only','stale','Do not assign 40% directly to pure LNGC fleet without denominator reconciliation.',CURRENT_TIMESTAMP);

INSERT OR REPLACE INTO cycle_metric_evidence VALUES
('drewry_lngc_deliveries_2026_forecast','gas','lng_carrier','scheduled_deliveries',85,NULL,NULL,'vessels','=','LNG carriers','2026-01-20','2026','forecast','DREWRY',
 'LNG shipping in 2026: road to recovery','https://www.drewry.co.uk/maritime-research-opinion-browser/maritime-research-opinions/lng-shipping-in-2026-lng-shipping-on-a-road-to-recovery-but-2026-marks-just-the-beginning',
 'B+','high','forecast_input','stale','Forecast/schedule, not actual YTD delivery count.',CURRENT_TIMESTAMP);

INSERT OR REPLACE INTO cycle_metric_evidence VALUES
('drewry_lngc_scrapping_2026_forecast','gas','lng_carrier','scrapping_forecast',NULL,18,20,'vessels','range','LNG carriers','2026-01-20','2026','forecast','DREWRY',
 'LNG shipping in 2026: road to recovery','https://www.drewry.co.uk/maritime-research-opinion-browser/maritime-research-opinions/lng-shipping-in-2026-lng-shipping-on-a-road-to-recovery-but-2026-marks-just-the-beginning',
 'B+','medium_high','forecast_input','stale','Forecast, not actual.',CURRENT_TIMESTAMP);

INSERT OR REPLACE INTO cycle_metric_evidence VALUES
('drewry_lngc_scrapping_2025_actual','gas','lng_carrier','demolition',15,NULL,NULL,'vessels','=','LNG carriers','2025-12-31','2025','observed','DREWRY',
 'LNG shipping in 2026: road to recovery','https://www.drewry.co.uk/maritime-research-opinion-browser/maritime-research-opinions/lng-shipping-in-2026-lng-shipping-on-a-road-to-recovery-but-2026-marks-just-the-beginning',
 'B+','high','historical_context','stale','Record 15 LNGCs scrapped in 2025.',CURRENT_TIMESTAMP);

-- LPG
INSERT OR REPLACE INTO cycle_metric_evidence VALUES
('affinity_lpg_orderbook_ratio_20260727','gas','lpg','orderbook_to_fleet_ratio',31,NULL,NULL,'percent','>','source-defined capacity ratio','2026-07-27','Q3 2026 snapshot','observed','AFFINITY',
 'Affinity Orderbook Observer - Q3 2026','https://www.affinityship.com/reports/affinity-orderbook-observer-q3-2026',
 'B+','high','canonical_candidate','current','Source says above 31%.',CURRENT_TIMESTAMP);

INSERT OR REPLACE INTO cycle_metric_evidence VALUES
('drewry_lpg_scheduled_deliveries_2026','gas','lpg','scheduled_deliveries',98,NULL,NULL,'vessels','=','LPG-related orderbook deliveries slated for 2026','2025-12-09','2026','forecast','DREWRY',
 'Trade policies and stronger fleet growth pose challenges for LPG shipping in 2026',
 'https://www.drewry.co.uk/maritime-research-opinion-browser/trade-policies-and-stronger-fleet-growth-pose-challenges-for-lpg-shipping-in-2026',
 'B+','high','forecast_input','stale','Includes 21 VLGCs and 10 VLACs; broad LPG vessel universe.',CURRENT_TIMESTAMP);

INSERT OR REPLACE INTO cycle_metric_evidence VALUES
('drewry_lpg_fleet_growth_2026_forecast','gas','lpg','fleet_growth',7,NULL,NULL,'percent_yoy','=','LPG shipping fleet','2025-12-09','2026','forecast','DREWRY',
 'Trade policies and stronger fleet growth pose challenges for LPG shipping in 2026',
 'https://www.drewry.co.uk/maritime-research-opinion-browser/trade-policies-and-stronger-fleet-growth-pose-challenges-for-lpg-shipping-in-2026',
 'B+','medium_high','forecast_input','stale','Forecast from Dec 2025; must be refreshed before current canonical use.',CURRENT_TIMESTAMP);

INSERT OR REPLACE INTO cycle_metric_evidence VALUES
('drewry_lpg_trade_growth_2026_forecast','gas','lpg','trade_volume_growth',6,NULL,NULL,'percent_yoy','=','global LPG trade','2025-12-09','2026','forecast','DREWRY',
 'Trade policies and stronger fleet growth pose challenges for LPG shipping in 2026',
 'https://www.drewry.co.uk/maritime-research-opinion-browser/trade-policies-and-stronger-fleet-growth-pose-challenges-for-lpg-shipping-in-2026',
 'B+','medium_high','forecast_input','stale','Trade pattern is explicitly identified by Drewry as a tonne-mile swing factor.',CURRENT_TIMESTAMP);

-- SOURCE CAPABILITY NOTE: SPARK IS NOT POPULATED WITH UNDATED CURRENT PRICE
-- No cycle_metric_evidence row is inserted for the homepage's indicative LNG freight price,
-- because the public page does not expose a reliable assessment date and latest API data is subscription-controlled.
