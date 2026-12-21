// Node 24. Execute the actual handler and SQL against in-memory SQLite without a Worker.
import { readFileSync } from 'node:fs';
import { stripTypeScriptTypes } from 'node:module';
import { DatabaseSync } from 'node:sqlite';
import assert from 'node:assert/strict';
import test from 'node:test';

const source = readFileSync(new URL('../src/server.ts', import.meta.url), 'utf8');
const start = source.indexOf('async ({ bdi_months })');
const end = source.indexOf('\n  );', start);
assert.ok(start > 0 && end > start);
const handler = stripTypeScriptTypes('const analyze = ' + source.slice(start, end));
const execute = Function('env', 'Date', handler + '\nreturn analyze;');
class Clock extends Date {
  constructor(stamp) { super(stamp ?? '2026-12-21T00:00:00Z'); }
}
async function run(change='', months=60) {
  const db = new DatabaseSync(':memory:');
  db.exec(`
    CREATE TABLE market_history(metric, value, date, source);
    CREATE TABLE merchant_fleet_history(economy, ship_type, dwt_thousand, date, source);
    CREATE TABLE seaborne_trade_history(economy, cargo_type, metric_tons_thousand, date, source);
    CREATE TABLE shipbuilding_history(economy, gross_tonnage, date, source);
    CREATE TABLE ship_recycling_history(economy, gross_tonnage, date, source);
    INSERT INTO merchant_fleet_history VALUES
      ('World','Bulk carriers',100,'2024-01-01','test'),('World','Bulk carriers',102,'2025-01-01','test');
    INSERT INTO seaborne_trade_history VALUES
      ('World','Dry cargo loaded',100,'2024-01-01','test'),('World','Dry cargo loaded',104,'2025-01-01','test');
    WITH RECURSIVE n(i) AS (SELECT 0 UNION ALL SELECT i+1 FROM n WHERE i<60)
    INSERT INTO market_history SELECT 'BDI_monthly',iif(i=0,120,100),date('2026-12-01','-'||i||' months'),'test' FROM n;
  `);
  if (change) db.exec(change);
  const shipping_career_history = {prepare(sql) {
    const statement = db.prepare(sql);
    let params = [];
    return {bind(...values){params=values;return this},all(){return {results:statement.all(...params)}}};
  }};
  try {
    const result = await execute({shipping_career_history}, Clock)({bdi_months:months});
    return JSON.parse(result.content[0].text);
  } finally {db.close()}
}
test('prior months exclude current, with separate percentile',async()=>{
  const r=await run();
  const b=r.short_term_market.bdi;
  assert.deepEqual([b.average_12m,b.average_60m,b.vs_12m_average_pct,b.historical_percentile_pct],[100,100,20,100]);
  assert.equal(r.medium_term_supply_demand.supply_demand_gap_pct_points,2);
  assert.equal((await run('',12)).short_term_market.bdi.average_60m,null);
});
test('missing month, duplicate and missing source block direction',async()=>{
  for(const sql of ["DELETE FROM market_history WHERE date='2026-10-01'",
    "INSERT INTO market_history SELECT * FROM market_history WHERE date='2026-09-01'",
    "UPDATE market_history SET source=NULL WHERE date='2026-10-01'"]){
    const r=await run(sql);
    assert.equal(r.short_term_market.bdi.average_12m,null);
    assert.equal(r.confidence.overall,'low');
  }
});
test('outdated snapshot is historical only',async()=>{
  const r=await run("DELETE FROM market_history WHERE date>'2026-08-01'");
  assert.equal(r.short_term_market.bdi.status,'data_stale');
  assert.equal(r.short_term_market.stage,'数据不足');
  assert.equal(r.overall_stage,r.inference.overall);
});
test('year gaps and misalignment block comparisons',async()=>{
  for(const table of ['seaborne_trade_history','merchant_fleet_history']){
    const r=await run("UPDATE "+table+" SET date='2023-01-01' WHERE date='2024-01-01'");
    assert.equal(r.medium_term_supply_demand.supply_demand_gap_pct_points,null);
  }
});
