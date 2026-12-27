#!/usr/bin/env node
/**
 * Generate idempotent SQL to backfill PortWatch chokepoint history.
 *
 * Usage:
 *   node scripts/portwatch_backfill.mjs [--from 2019-01-01] [--out portwatch_backfill.sql]
 *   npx wrangler d1 execute shipping-career-history --remote --file=portwatch_chokepoint_v01.sql
 *   npx wrangler d1 execute shipping-career-history --remote --file=portwatch_backfill.sql
 *
 * The generated SQL upserts the latest table and records history rows
 * for observations not already present, mirroring ingestRows() in
 * src/portwatch.ts. Re-running it is safe. It never deletes data.
 * Source: Kpler; UN Global Platform; IMF PortWatch (portwatch.imf.org)
 */
import { writeFileSync } from "node:fs";

const QUERY_URL =
  "https://services9.arcgis.com/weJ1QsnbMYJlCHdG/arcgis/rest/services/Daily_Chokepoints_Data/FeatureServer/0/query";
const NUMERIC = [
  "n_container", "n_dry_bulk", "n_general_cargo", "n_roro", "n_tanker",
  "n_cargo", "n_total", "capacity_container", "capacity_dry_bulk",
  "capacity_general_cargo", "capacity_roro", "capacity_tanker",
  "capacity_cargo", "capacity"
];

const args = process.argv.slice(2);
const argValue = (name, fallback) => {
  const i = args.indexOf(name);
  return i >= 0 && args[i + 1] ? args[i + 1] : fallback;
};
const fromDate = argValue("--from", "2019-01-01");
const outPath = argValue("--out", "portwatch_backfill.sql");
if (!/^\d{4}-\d{2}-\d{2}$/.test(fromDate)) {
  console.error(`bad --from date: ${fromDate}`);
  process.exit(1);
}

async function fetchAll() {
  const where = `date >= DATE '${fromDate}'`;
  const countParams = new URLSearchParams({ where, returnCountOnly: "true", f: "json" });
  const countRes = await fetch(`${QUERY_URL}?${countParams}`);
  if (!countRes.ok) throw new Error(`PortWatch count HTTP ${countRes.status}`);
  const countData = await countRes.json();
  if (countData?.error || !Number.isInteger(countData?.count)) {
    throw new Error(`PortWatch count failed: ${JSON.stringify(countData)}`);
  }
  const expected = countData.count;
  const rows = [];
  const seen = new Set();
  const pageSize = 5000;
  for (let offset = 0; ; ) {
    const params = new URLSearchParams({
      where,
      outFields: "*",
      orderByFields: "date DESC, portid ASC, ObjectId ASC",
      resultRecordCount: String(pageSize),
      resultOffset: String(offset),
      maxRecordCountFactor: "5",
      f: "json"
    });
    const res = await fetch(`${QUERY_URL}?${params}`);
    if (!res.ok) throw new Error(`PortWatch HTTP ${res.status}`);
    const data = await res.json();
    if (data?.error) throw new Error(`PortWatch error: ${JSON.stringify(data.error)}`);
    const features = data?.features ?? [];
    for (const { attributes: a } of features) {
      const key = `${a.portid}|${a.date}`;
      if (seen.has(key)) continue;
      seen.add(key);
      for (const field of NUMERIC) {
        if (!Number.isInteger(a[field]) || a[field] < 0) {
          throw new Error(`bad ${field} for ${key}: ${a[field]}`);
        }
      }
      rows.push(a);
    }
    console.error(`fetched ${rows.length} rows...`);
    if (features.length === 0) break;
    if (features.length < pageSize && !data?.exceededTransferLimit) break;
    offset += features.length; // server may cap pages below requested size
    if (offset > expected + pageSize) break;
  }
  if (rows.length !== expected) {
    throw new Error(`pagination incomplete: fetched ${rows.length} unique rows, source count ${expected}`);
  }
  return rows;
}

const sqlString = (v) => `'${String(v).replaceAll("'", "''")}'`;

const rows = await fetchAll();
if (rows.length === 0) {
  console.error("no rows returned; refusing to write an empty backfill");
  process.exit(1);
}
const now = new Date();
const runId = `pw-backfill-${now.toISOString().slice(0, 10)}-${now.getTime()}`;
const nowIso = now.toISOString();
const latest = rows.map((r) => r.date).sort().at(-1);
const cols = NUMERIC.join(", ");

const lines = [
  `-- PortWatch backfill generated ${nowIso}, from ${fromDate}, ${rows.length} rows, latest ${latest}`,
  `-- Source: Kpler; UN Global Platform; IMF PortWatch (portwatch.imf.org)`,
  `INSERT INTO portwatch_ingest_runs (run_id, started_at, status, source_latest_date, rows_fetched, rows_changed)`,
  `VALUES (${sqlString(runId)}, ${sqlString(nowIso)}, 'running', ${sqlString(latest)}, ${rows.length}, 0)`,
  `ON CONFLICT(run_id) DO NOTHING;`
];

// Multi-row inserts, 100 rows per statement, keep statements modest.
for (let i = 0; i < rows.length; i += 100) {
  const chunk = rows.slice(i, i + 100);
  // Guarded history insert: re-running a backfill (new run_id each time)
  // must not duplicate history. A history row is written only when the
  // value is new or differs from the current latest, mirroring
  // ingestRows() in src/portwatch.ts.
  const historyValues = chunk
    .map(
      (r) =>
        `(${sqlString(r.portid)}, ${sqlString(r.date)}, ${sqlString(r.portname)}, ${NUMERIC.map((f) => r[f]).join(", ")})`
    )
    .join(",\n");
  // Baseline is the last *published* history version, never the daily
  // cache (which a failed run may have touched in older versions).
  const sameAsPublished = NUMERIC.map((f) => `h.${f} = v.${f}`).join(" AND ");
  const publishedJoin =
    `FROM portwatch_chokepoint_history h ` +
    `JOIN portwatch_ingest_runs r ON r.run_id = h.run_id AND r.status = 'completed' AND r.published_at IS NOT NULL `;
  lines.push(
    `WITH v(portid, date, portname, ${cols}) AS (VALUES\n${historyValues})\n` +
      `INSERT OR IGNORE INTO portwatch_chokepoint_history (portid, date, run_id, observed_at, change_type, portname, ${cols})\n` +
      `SELECT v.portid, v.date, ${sqlString(runId)}, ${sqlString(nowIso)}, ` +
      `CASE WHEN EXISTS (SELECT 1 ${publishedJoin}WHERE h.portid = v.portid AND h.date = v.date) THEN 'revised' ELSE 'new' END, ` +
      `v.portname, ${NUMERIC.map((f) => `v.${f}`).join(", ")} FROM v\n` +
      `WHERE NOT EXISTS (SELECT 1 ${publishedJoin}` +
      `WHERE h.portid = v.portid AND h.date = v.date AND h.portname = v.portname AND ${sameAsPublished} ` +
      `AND NOT EXISTS (SELECT 1 FROM portwatch_chokepoint_history h2 ` +
      `JOIN portwatch_ingest_runs r2 ON r2.run_id = h2.run_id AND r2.status = 'completed' AND r2.published_at IS NOT NULL ` +
      `WHERE h2.portid = h.portid AND h2.date = h.date ` +
      `AND (r2.published_at > r.published_at OR (r2.published_at = r.published_at AND h2.run_id > h.run_id))));`
  );
  const latestValues = chunk
    .map(
      (r) =>
        `(${sqlString(r.portid)}, ${sqlString(r.date)}, ${sqlString(r.portname)}, ${NUMERIC.map((f) => r[f]).join(", ")}, ${sqlString(nowIso)}, ${sqlString(nowIso)}, ${sqlString(runId)})`
    )
    .join(",\n");
  lines.push(
    `INSERT INTO portwatch_chokepoint_daily (portid, date, portname, ${cols}, first_seen_at, fetched_at, source_run_id) VALUES\n${latestValues}\n` +
      `ON CONFLICT(portid, date) DO UPDATE SET portname = excluded.portname, ` +
      NUMERIC.map((f) => `${f} = excluded.${f}`).join(", ") +
      `, fetched_at = excluded.fetched_at, source_run_id = excluded.source_run_id;`
  );
}

// Publish last: until this UPDATE, staged history is invisible. If the
// import dies midway the run stays 'running' and nothing was published.
lines.push(
  `UPDATE portwatch_ingest_runs SET status = 'completed', finished_at = ${sqlString(nowIso)}, published_at = ${sqlString(nowIso)}, ` +
    `rows_changed = (SELECT COUNT(*) FROM portwatch_chokepoint_history WHERE run_id = ${sqlString(runId)}) WHERE run_id = ${sqlString(runId)};`
);
writeFileSync(outPath, lines.join("\n") + "\n");
console.error(`wrote ${outPath}: ${rows.length} rows, latest ${latest}, run ${runId}`);
