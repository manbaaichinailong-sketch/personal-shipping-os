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
  const rows = [];
  const seen = new Set();
  const pageSize = 5000;
  for (let offset = 0; ; offset += pageSize) {
    const params = new URLSearchParams({
      where: `date >= DATE '${fromDate}'`,
      outFields: "*",
      orderByFields: "date DESC, portid ASC",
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
    if (features.length < pageSize) break;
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
  `INSERT INTO portwatch_ingest_runs (run_id, started_at, finished_at, status, source_latest_date, rows_fetched, rows_changed)`,
  `VALUES (${sqlString(runId)}, ${sqlString(nowIso)}, ${sqlString(nowIso)}, 'completed', ${sqlString(latest)}, ${rows.length}, ${rows.length})`,
  `ON CONFLICT(run_id) DO NOTHING;`
];

// Multi-row inserts, 100 rows per statement, keep statements modest.
for (let i = 0; i < rows.length; i += 100) {
  const chunk = rows.slice(i, i + 100);
  const historyValues = chunk
    .map(
      (r) =>
        `(${sqlString(r.portid)}, ${sqlString(r.date)}, ${sqlString(runId)}, ${sqlString(nowIso)}, 'new', ${sqlString(r.portname)}, ${NUMERIC.map((f) => r[f]).join(", ")})`
    )
    .join(",\n");
  lines.push(
    `INSERT OR IGNORE INTO portwatch_chokepoint_history (portid, date, run_id, observed_at, change_type, portname, ${cols}) VALUES\n${historyValues};`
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

writeFileSync(outPath, lines.join("\n") + "\n");
console.error(`wrote ${outPath}: ${rows.length} rows, latest ${latest}, run ${runId}`);
