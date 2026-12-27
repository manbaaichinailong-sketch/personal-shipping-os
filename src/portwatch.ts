/**
 * IMF PortWatch chokepoint evidence layer (MVP, Issue #3).
 *
 * Evidence only: nothing here feeds cycle scoring. Capacity figures are
 * draft-change estimates from satellite AIS, not customs data; use
 * relative changes and multi-day means, never single-day absolutes.
 * Counts are *observed* transits: AIS shutdown / GPS interference in
 * conflict areas (Hormuz, Red Sea, Kerch) can mimic a traffic drop.
 *
 * Source: Kpler; UN Global Platform; IMF PortWatch (portwatch.imf.org)
 */

export const PORTWATCH_QUERY_URL =
  "https://services9.arcgis.com/weJ1QsnbMYJlCHdG/arcgis/rest/services/Daily_Chokepoints_Data/FeatureServer/0/query";

export const PORTWATCH_CITATION =
  "Sources: Kpler; UN Global Platform; IMF PortWatch (portwatch.imf.org)";

export type Segment = "container" | "dry_bulk" | "tanker";

export interface ChokepointMeta {
  portid: string;
  portname: string;
  /** Segments this chokepoint is evidence for (not a scoring input). */
  segments: Segment[];
  aisBlindSpotRisk?: boolean;
}

export const CHOKEPOINTS: ChokepointMeta[] = [
  { portid: "chokepoint1", portname: "Suez Canal", segments: ["container", "dry_bulk", "tanker"], aisBlindSpotRisk: true },
  { portid: "chokepoint2", portname: "Panama Canal", segments: ["container", "dry_bulk", "tanker"] },
  { portid: "chokepoint3", portname: "Bosporus Strait", segments: ["dry_bulk", "tanker"] },
  { portid: "chokepoint4", portname: "Bab el-Mandeb Strait", segments: ["container", "dry_bulk", "tanker"], aisBlindSpotRisk: true },
  { portid: "chokepoint5", portname: "Malacca Strait", segments: ["container", "dry_bulk", "tanker"] },
  { portid: "chokepoint6", portname: "Strait of Hormuz", segments: ["tanker", "container"], aisBlindSpotRisk: true },
  { portid: "chokepoint7", portname: "Cape of Good Hope", segments: ["container", "dry_bulk", "tanker"] },
  { portid: "chokepoint8", portname: "Gibraltar Strait", segments: ["container", "tanker"] },
  { portid: "chokepoint9", portname: "Dover Strait", segments: ["container", "dry_bulk", "tanker"] },
  { portid: "chokepoint10", portname: "Oresund Strait", segments: ["dry_bulk", "tanker"] },
  { portid: "chokepoint11", portname: "Taiwan Strait", segments: ["container", "dry_bulk"] },
  { portid: "chokepoint12", portname: "Korea Strait", segments: ["container", "dry_bulk"] },
  { portid: "chokepoint13", portname: "Tsugaru Strait", segments: ["dry_bulk"] },
  { portid: "chokepoint14", portname: "Luzon Strait", segments: ["container", "dry_bulk"] },
  { portid: "chokepoint15", portname: "Lombok Strait", segments: ["dry_bulk", "tanker"] },
  { portid: "chokepoint16", portname: "Ombai Strait", segments: ["dry_bulk", "tanker"] },
  { portid: "chokepoint17", portname: "Bohai Strait", segments: ["dry_bulk", "container"] },
  { portid: "chokepoint18", portname: "Torres Strait", segments: ["dry_bulk"] },
  { portid: "chokepoint19", portname: "Sunda Strait", segments: ["dry_bulk", "container"] },
  { portid: "chokepoint20", portname: "Makassar Strait", segments: ["dry_bulk", "tanker"] },
  { portid: "chokepoint21", portname: "Magellan Strait", segments: ["dry_bulk", "tanker"] },
  { portid: "chokepoint22", portname: "Yucatan Channel", segments: ["tanker", "container"] },
  { portid: "chokepoint23", portname: "Windward Passage", segments: ["container", "tanker"] },
  { portid: "chokepoint24", portname: "Mona Passage", segments: ["container", "tanker"] },
  { portid: "chokepoint25", portname: "Balabac Strait", segments: ["dry_bulk", "tanker"] },
  { portid: "chokepoint26", portname: "Bering Strait", segments: ["tanker", "dry_bulk"] },
  { portid: "chokepoint27", portname: "Mindoro Strait", segments: ["dry_bulk", "container"] },
  { portid: "chokepoint28", portname: "Kerch Strait", segments: ["dry_bulk", "tanker"], aisBlindSpotRisk: true }
];

const META_BY_ID = new Map(CHOKEPOINTS.map((c) => [c.portid, c]));

/** Known coverage break: receiver coverage expansion (false jump). */
const COVERAGE_BREAKS: Record<string, string> = {
  chokepoint5: "2021-11-01" // Malacca Strait
};

export interface ChokepointRow {
  portid: string;
  date: string; // YYYY-MM-DD
  portname: string;
  n_container: number;
  n_dry_bulk: number;
  n_general_cargo: number;
  n_roro: number;
  n_tanker: number;
  n_cargo: number;
  n_total: number;
  capacity_container: number;
  capacity_dry_bulk: number;
  capacity_general_cargo: number;
  capacity_roro: number;
  capacity_tanker: number;
  capacity_cargo: number;
  capacity: number;
}

const NUMERIC_FIELDS = [
  "n_container", "n_dry_bulk", "n_general_cargo", "n_roro", "n_tanker",
  "n_cargo", "n_total", "capacity_container", "capacity_dry_bulk",
  "capacity_general_cargo", "capacity_roro", "capacity_tanker",
  "capacity_cargo", "capacity"
] as const;

export function parseFeature(attributes: Record<string, unknown>): ChokepointRow {
  const portid = attributes.portid;
  const date = attributes.date;
  const portname = attributes.portname;
  if (typeof portid !== "string" || !META_BY_ID.has(portid)) {
    throw new Error(`unknown portid: ${String(portid)}`);
  }
  if (typeof date !== "string" || !/^\d{4}-\d{2}-\d{2}$/.test(date)) {
    throw new Error(`bad date for ${portid}: ${String(date)}`);
  }
  if (typeof portname !== "string" || portname.length === 0) {
    throw new Error(`bad portname for ${portid}`);
  }
  const row: Record<string, unknown> = { portid, date, portname };
  for (const field of NUMERIC_FIELDS) {
    const value = attributes[field];
    if (typeof value !== "number" || !Number.isInteger(value) || value < 0) {
      throw new Error(`bad ${field} for ${portid} ${date}: ${String(value)}`);
    }
    row[field] = value;
  }
  return row as unknown as ChokepointRow;
}

/** Consistency warnings; a mismatch is flagged, never silently "fixed". */
export function rowWarnings(row: ChokepointRow): string[] {
  const warnings: string[] = [];
  const cargo = row.n_container + row.n_dry_bulk + row.n_general_cargo + row.n_roro;
  if (cargo !== row.n_cargo) warnings.push(`n_cargo mismatch: parts sum ${cargo} != ${row.n_cargo}`);
  if (row.n_cargo + row.n_tanker !== row.n_total) {
    warnings.push(`n_total mismatch: n_cargo+n_tanker ${row.n_cargo + row.n_tanker} != ${row.n_total}`);
  }
  const capacityCargo =
    row.capacity_container + row.capacity_dry_bulk + row.capacity_general_cargo + row.capacity_roro;
  if (capacityCargo !== row.capacity_cargo) {
    warnings.push(`capacity_cargo mismatch: parts sum ${capacityCargo} != ${row.capacity_cargo}`);
  }
  if (row.capacity_cargo + row.capacity_tanker !== row.capacity) {
    warnings.push(`capacity mismatch: cargo+tanker ${row.capacity_cargo + row.capacity_tanker} != ${row.capacity}`);
  }
  return warnings;
}

type FetchFn = (url: string) => Promise<{ ok: boolean; status: number; json: () => Promise<any> }>;

/**
 * Fetch rows with date >= fromDate (inclusive), paginating until the
 * source stops returning full pages. Order is date DESC, portid ASC so
 * pagination is deterministic (default upstream order is not).
 */
export async function fetchChokepointRows(
  fromDate: string,
  fetchFn: FetchFn = fetch as unknown as FetchFn,
  pageSize = 5000
): Promise<ChokepointRow[]> {
  if (!/^\d{4}-\d{2}-\d{2}$/.test(fromDate)) throw new Error(`bad fromDate: ${fromDate}`);
  const where = `date >= DATE '${fromDate}'`;
  // Integrity anchor: a short page alone does not prove completeness
  // (the server may cap a page below the requested size), so verify the
  // unique rows fetched against the source's own count.
  const countParams = new URLSearchParams({ where, returnCountOnly: "true", f: "json" });
  const countRes = await fetchFn(`${PORTWATCH_QUERY_URL}?${countParams}`);
  if (!countRes.ok) throw new Error(`PortWatch count HTTP ${countRes.status}`);
  const countData = await countRes.json();
  if (countData?.error) throw new Error(`PortWatch count error: ${JSON.stringify(countData.error)}`);
  const expected = countData?.count;
  if (!Number.isInteger(expected) || expected < 0) {
    throw new Error(`PortWatch count missing: ${JSON.stringify(countData)}`);
  }
  const rows: ChokepointRow[] = [];
  const seen = new Set<string>();
  for (let offset = 0; ; ) {
    const params = new URLSearchParams({
      where,
      outFields: "*",
      // ObjectId tiebreak keeps pagination stable if upstream ever
      // contains duplicate (portid, date) rows.
      orderByFields: "date DESC, portid ASC, ObjectId ASC",
      resultRecordCount: String(pageSize),
      resultOffset: String(offset),
      maxRecordCountFactor: "5",
      f: "json"
    });
    const res = await fetchFn(`${PORTWATCH_QUERY_URL}?${params}`);
    if (!res.ok) throw new Error(`PortWatch HTTP ${res.status}`);
    const data = await res.json();
    if (data?.error) throw new Error(`PortWatch error: ${JSON.stringify(data.error)}`);
    const features: any[] = data?.features ?? [];
    for (const feature of features) {
      const row = parseFeature(feature.attributes ?? {});
      const key = `${row.portid}|${row.date}`;
      if (seen.has(key)) continue; // pagination overlap / upstream duplicates
      seen.add(key);
      rows.push(row);
    }
    if (features.length === 0) break;
    if (features.length < pageSize && !data?.exceededTransferLimit) break;
    // Advance by what the server actually returned: it may cap a page
    // below the requested size, and stepping by pageSize would skip rows.
    offset += features.length;
    if (offset > expected + pageSize) break; // safety net; count check below decides
  }
  if (rows.length !== expected) {
    throw new Error(
      `PortWatch pagination incomplete: fetched ${rows.length} unique rows, source count ${expected}; keeping previous data`
    );
  }
  return rows;
}

// ---------------------------------------------------------------------------
// Freshness: PortWatch publishes Tuesdays ~09:00 ET with data through the
// preceding Sunday, so a healthy latest date lags 3-9 days depending on
// the weekday. Judge missed releases, not a fixed lag threshold.
// ---------------------------------------------------------------------------

export type FreshnessStatus =
  | "CURRENT"
  | "SOURCE_NOT_UPDATED"
  | "STALE_UNKNOWN"
  | "NO_DATA"
  | "INVALID_FUTURE";

export interface Freshness {
  status: FreshnessStatus;
  latestDate: string | null;
  lagDays: number | null;
  expectedLatestDate: string;
}

function toUtcDate(iso: string): Date {
  return new Date(`${iso}T00:00:00Z`);
}

function toIso(date: Date): string {
  return date.toISOString().slice(0, 10);
}

function addDays(iso: string, days: number): string {
  const d = toUtcDate(iso);
  d.setUTCDate(d.getUTCDate() + days);
  return toIso(d);
}

/** Latest data date the most recent Tuesday release should contain. */
export function expectedLatestDate(now: Date): string {
  const cursor = new Date(Date.UTC(now.getUTCFullYear(), now.getUTCMonth(), now.getUTCDate()));
  // Release happens Tuesday ~14:00 UTC (09:00 ET, DST ignored; the
  // Wednesday ingest slot keeps a full day of margin either way).
  const releasePassedToday =
    cursor.getUTCDay() !== 2 || now.getUTCHours() >= 14;
  while (cursor.getUTCDay() !== 2 || !releasePassedToday) {
    cursor.setUTCDate(cursor.getUTCDate() - 1);
    if (cursor.getUTCDay() === 2) break;
  }
  // Tuesday release carries data through the preceding Sunday.
  cursor.setUTCDate(cursor.getUTCDate() - 2);
  return toIso(cursor);
}

export function assessFreshness(latestDate: string | null, now: Date): Freshness {
  const expected = expectedLatestDate(now);
  if (!latestDate) {
    return { status: "NO_DATA", latestDate: null, lagDays: null, expectedLatestDate: expected };
  }
  const lagDays = Math.round((toUtcDate(toIso(now)).getTime() - toUtcDate(latestDate).getTime()) / 86400000);
  if (lagDays < 0) {
    // Future-dated observations are a data error, never "current".
    return { status: "INVALID_FUTURE", latestDate, lagDays, expectedLatestDate: expected };
  }
  if (latestDate >= expected) {
    return { status: "CURRENT", latestDate, lagDays, expectedLatestDate: expected };
  }
  if (latestDate >= addDays(expected, -7)) {
    return { status: "SOURCE_NOT_UPDATED", latestDate, lagDays, expectedLatestDate: expected };
  }
  return { status: "STALE_UNKNOWN", latestDate, lagDays, expectedLatestDate: expected };
}

// ---------------------------------------------------------------------------
// Summary statistics over stored rows (evidence presentation only)
// ---------------------------------------------------------------------------

export interface WindowStat {
  days: number;
  observedDays: number;
  coverage: number; // observedDays / days, 0..1
  meanNTotal: number | null;
  meanCapacity: number | null;
}

function windowStat(rows: ChokepointRow[], endDate: string, days: number): WindowStat {
  const start = addDays(endDate, -(days - 1));
  const inWindow = rows.filter((r) => r.date >= start && r.date <= endDate);
  const mean = (pick: (r: ChokepointRow) => number) =>
    inWindow.length === 0 ? null : inWindow.reduce((s, r) => s + pick(r), 0) / inWindow.length;
  return {
    days,
    observedDays: inWindow.length,
    coverage: inWindow.length / days,
    meanNTotal: mean((r) => r.n_total),
    meanCapacity: mean((r) => r.capacity)
  };
}

function pctChange(current: number | null, base: number | null): number | null {
  if (current === null || base === null || base === 0) return null;
  return ((current - base) / base) * 100;
}

export interface ChokepointSummary {
  portid: string;
  portname: string;
  segments: Segment[];
  evidenceStatus: FreshnessStatus;
  freshness: Freshness;
  last7: WindowStat;
  last28: WindowStat;
  prior28: WindowStat;
  yearAgo28: WindowStat;
  changeVsPrior28Pct: { nTotal: number | null; capacity: number | null };
  changeVsYearAgoPct: { nTotal: number | null; capacity: number | null };
  vesselSplit28: Record<string, number | null>;
  warnings: string[];
}

export function summarizeChokepoint(
  portid: string,
  rows: ChokepointRow[],
  now: Date
): ChokepointSummary {
  const meta = META_BY_ID.get(portid);
  if (!meta) throw new Error(`unknown portid: ${portid}`);
  const sorted = [...rows].filter((r) => r.portid === portid).sort((a, b) => a.date.localeCompare(b.date));
  const latest = sorted.length ? sorted[sorted.length - 1].date : null;
  const freshness = assessFreshness(latest, now);
  const anchor = latest ?? toIso(now);

  const last7 = windowStat(sorted, anchor, 7);
  const last28 = windowStat(sorted, anchor, 28);
  const prior28 = windowStat(sorted, addDays(anchor, -28), 28);
  const yearAgo28 = windowStat(sorted, addDays(anchor, -364), 28);

  // Changes are UNKNOWN (null) when either window is mostly missing:
  // a mean over a handful of days is not evidence.
  const usable = (w: WindowStat) => w.coverage >= 0.75;
  const change = (base: WindowStat) => ({
    nTotal: usable(last28) && usable(base) ? pctChange(last28.meanNTotal, base.meanNTotal) : null,
    capacity: usable(last28) && usable(base) ? pctChange(last28.meanCapacity, base.meanCapacity) : null
  });

  const splitStart = addDays(anchor, -27);
  const splitRows = sorted.filter((r) => r.date >= splitStart && r.date <= anchor);
  const splitTotal = splitRows.reduce((s, r) => s + r.n_total, 0);
  const share = (pick: (r: ChokepointRow) => number) =>
    splitRows.length === 0 || splitTotal === 0
      ? null
      : splitRows.reduce((s, r) => s + pick(r), 0) / splitTotal;
  const vesselSplit28 = {
    container: share((r) => r.n_container),
    dry_bulk: share((r) => r.n_dry_bulk),
    general_cargo: share((r) => r.n_general_cargo),
    roro: share((r) => r.n_roro),
    tanker: share((r) => r.n_tanker)
  };

  const warnings: string[] = [
    "Observed transits from satellite AIS; capacity is a draft-change estimate. Use relative changes and 7/28-day means, not single-day absolutes."
  ];
  if (meta.aisBlindSpotRisk) {
    warnings.push(
      "AIS blind-spot risk area: a drop may reflect AIS shutdown / GPS interference, not only fewer ships. Do not attribute to closure without corroboration."
    );
  }
  const breakDate = COVERAGE_BREAKS[portid];
  if (breakDate && addDays(anchor, -364 - 27) < breakDate && anchor >= breakDate) {
    warnings.push(
      `Coverage break around ${breakDate}: year-ago comparison may cross a receiver-coverage change and show a false jump.`
    );
  }
  if (freshness.status === "SOURCE_NOT_UPDATED") {
    warnings.push("Latest release has not arrived yet; figures are one publication cycle old.");
  }
  if (
    freshness.status === "STALE_UNKNOWN" ||
    freshness.status === "NO_DATA" ||
    freshness.status === "INVALID_FUTURE"
  ) {
    warnings.push("Data is stale, missing or future-dated: treat as UNKNOWN evidence, do not infer current conditions.");
  }

  return {
    portid,
    portname: meta.portname,
    segments: meta.segments,
    evidenceStatus: freshness.status,
    freshness,
    last7,
    last28,
    prior28,
    yearAgo28,
    changeVsPrior28Pct: change(prior28),
    changeVsYearAgoPct: change(yearAgo28),
    vesselSplit28,
    warnings
  };
}

export function resolvePortids(portid?: string, segment?: Segment): string[] {
  if (portid) {
    if (!META_BY_ID.has(portid)) throw new Error(`unknown portid: ${portid}`);
    return [portid];
  }
  if (segment) return CHOKEPOINTS.filter((c) => c.segments.includes(segment)).map((c) => c.portid);
  // Default: the systemically watched set, not all 28.
  return ["chokepoint1", "chokepoint4", "chokepoint7", "chokepoint2", "chokepoint6", "chokepoint5"];
}

// ---------------------------------------------------------------------------
// D1 ingest + read (db is the D1 binding; typed loosely like the server)
//
// Publish model (review fix 2026-12-27): history is the source of truth,
// gated by run publication. Ingest stages history rows under a running
// run; they are invisible to readers until one atomic UPDATE marks the
// run completed with published_at. A mid-batch failure therefore never
// pollutes the readable vintage, and the comparison baseline is always
// the last *published* version, so a retry re-records everything the
// failed run staged. The daily table is a best-effort cache refreshed
// after publish; nothing reads it for evidence.
// ---------------------------------------------------------------------------

const VALUE_COLUMNS = NUMERIC_FIELDS.join(", ");

function sameValues(a: ChokepointRow, b: Record<string, unknown>): boolean {
  return NUMERIC_FIELDS.every((f) => a[f] === b[f]) && a.portname === b.portname;
}

export interface IngestResult {
  runId: string;
  rowsFetched: number;
  rowsChanged: number;
  sourceLatestDate: string | null;
  warnings: string[];
}

async function createRun(db: any, runId: string, now: Date): Promise<boolean> {
  // Runs are never reopened: a failed run is sealed with its staged
  // rows, a completed run stays published. Retries use a new run_id,
  // so old and new staged data can never mix under one publication.
  const result = await db
    .prepare(
      `INSERT INTO portwatch_ingest_runs (run_id, started_at, status)
       VALUES (?, ?, 'running')
       ON CONFLICT(run_id) DO NOTHING`
    )
    .bind(runId, now.toISOString())
    .run();
  return (result?.meta?.changes ?? 0) > 0;
}

async function failRun(
  db: any,
  runId: string,
  stage: string,
  error: unknown,
  clock: () => Date = () => new Date()
): Promise<void> {
  const message = error instanceof Error ? error.message : String(error);
  await db
    .prepare(
      `UPDATE portwatch_ingest_runs SET status = 'failed', finished_at = ?, error = ?
       WHERE run_id = ? AND status = 'running'`
    )
    .bind(clock().toISOString(), `${stage}: ${message}`, runId)
    .run()
    .catch(() => undefined);
}

/** Latest published history row per (portid, date) at or before asOf. */
function publishedLatestSql(extraWhere: string): string {
  return `SELECT portid, date, portname, ${VALUE_COLUMNS}, run_id, observed_at, change_type, published_at, run_collected_at
    FROM (
      SELECT h.*, r.published_at, r.collected_at AS run_collected_at,
             ROW_NUMBER() OVER (
               PARTITION BY h.portid, h.date
               ORDER BY r.published_at DESC, h.run_id DESC
             ) AS rn
      FROM portwatch_chokepoint_history h
      JOIN portwatch_ingest_runs r
        ON r.run_id = h.run_id AND r.status = 'completed' AND r.published_at IS NOT NULL
      ${extraWhere}
    ) WHERE rn = 1`;
}

/**
 * Stage + publish one fetched batch. Idempotent: re-running the same
 * fetch after a successful publish changes nothing; re-running after a
 * failed attempt records the full change set against the last published
 * baseline.
 */
export async function ingestRows(
  db: any,
  rows: ChokepointRow[],
  runId: string,
  now: Date,
  clock: () => Date = () => new Date(),
  coverage?: { collectedAt: Date; fetchFromDate: string },
  preCreated = false
): Promise<IngestResult> {
  const nowIso = now.toISOString();
  const collectedIso = (coverage?.collectedAt ?? now).toISOString();
  const sourceLatestDate = rows.length ? rows.map((r) => r.date).sort().at(-1)! : null;
  const warnings = rows.flatMap((r) => rowWarnings(r).map((w) => `${r.portid} ${r.date}: ${w}`));
  const created = await createRun(db, runId, now);
  try {
    if (!created && !preCreated) {
      const runState = await db
        .prepare(`SELECT status FROM portwatch_ingest_runs WHERE run_id = ?`)
        .bind(runId)
        .first();
      throw new Error(
        `run ${runId} already exists (${runState?.status ?? "unknown"}) and is sealed; retry with a new run_id`
      );
    }
    await db
      .prepare(
        `UPDATE portwatch_ingest_runs
         SET source_latest_date = ?, rows_fetched = ?, collected_at = ?, fetch_from_date = ?
         WHERE run_id = ?`
      )
      .bind(sourceLatestDate, rows.length, collectedIso, coverage?.fetchFromDate ?? null, runId)
      .run();

    const minDate = rows.length ? rows.map((r) => r.date).sort()[0] : null;
    const baseline = new Map<string, Record<string, unknown>>();
    if (minDate) {
      const found = await db
        .prepare(publishedLatestSql(`WHERE h.date >= ?`))
        .bind(minDate)
        .all();
      for (const row of found.results ?? []) baseline.set(`${row.portid}|${row.date}`, row);
    }

    // Stale-snapshot rejection: a snapshot collected earlier than the
    // published baseline for a key must not roll that key back.
    // Missing keys still fill in.
    const confirmations = new Map<string, string>();
    if (minDate) {
      const found = await db
        .prepare(
          `SELECT c.portid, c.date, MAX(c.collected_at) AS confirmed_at
           FROM portwatch_run_confirmations c
           JOIN portwatch_ingest_runs r ON r.run_id = c.run_id AND r.status = 'completed'
           WHERE c.date >= ?
           GROUP BY c.portid, c.date`
        )
        .bind(minDate)
        .all()
        .catch(() => ({ results: [] }));
      for (const row of found.results ?? []) {
        confirmations.set(`${row.portid}|${row.date}`, row.confirmed_at);
      }
    }

    const historyStatements: any[] = [];
    const dailyStatements: any[] = [];
    let rowsChanged = 0;
    let rowsSkippedStale = 0;
    for (const row of rows) {
      const prev = baseline.get(`${row.portid}|${row.date}`);
      const prevCollected = [prev?.run_collected_at, confirmations.get(`${row.portid}|${row.date}`)]
        .filter(Boolean)
        .sort()
        .at(-1) as string | undefined;
      if (prevCollected && collectedIso < prevCollected) {
        rowsSkippedStale += 1;
        continue;
      }
      const changeType = !prev ? "new" : sameValues(row, prev) ? null : "revised";
      const values = NUMERIC_FIELDS.map((f) => row[f]);
      if (changeType) {
        rowsChanged += 1;
        historyStatements.push(
          db
            .prepare(
              `INSERT OR IGNORE INTO portwatch_chokepoint_history
               (portid, date, run_id, observed_at, change_type, portname, ${VALUE_COLUMNS})
               VALUES (?, ?, ?, ?, ?, ?, ${NUMERIC_FIELDS.map(() => "?").join(", ")})`
            )
            .bind(row.portid, row.date, runId, nowIso, changeType, row.portname, ...values)
        );
      }
      historyStatements.push(
        db
          .prepare(
            `INSERT OR IGNORE INTO portwatch_run_confirmations (run_id, portid, date, collected_at)
             VALUES (?, ?, ?, ?)`
          )
          .bind(runId, row.portid, row.date, collectedIso)
      );
      dailyStatements.push(
        db
          .prepare(
            `INSERT INTO portwatch_chokepoint_daily
             (portid, date, portname, ${VALUE_COLUMNS}, first_seen_at, fetched_at, source_run_id)
             VALUES (?, ?, ?, ${NUMERIC_FIELDS.map(() => "?").join(", ")}, ?, ?, ?)
             ON CONFLICT(portid, date) DO UPDATE SET
               portname = excluded.portname,
               ${NUMERIC_FIELDS.map((f) => `${f} = excluded.${f}`).join(", ")},
               fetched_at = excluded.fetched_at,
               source_run_id = excluded.source_run_id`
          )
          .bind(row.portid, row.date, row.portname, ...values, nowIso, nowIso, runId)
      );
    }

    // Stage (invisible), then publish with one atomic UPDATE.
    for (let i = 0; i < historyStatements.length; i += 50) {
      await db.batch(historyStatements.slice(i, i + 50));
    }
    if (rowsSkippedStale > 0) {
      warnings.push(`skipped ${rowsSkippedStale} stale-snapshot rows collected at ${collectedIso}`);
    }
    const publishedAt = clock().toISOString();
    const publishResult = await db
      .prepare(
        `UPDATE portwatch_ingest_runs
         SET status = 'completed', finished_at = ?, published_at = ?, rows_changed = ?, warnings = ?
         WHERE run_id = ? AND status = 'running'`
      )
      .bind(
        publishedAt,
        publishedAt,
        rowsChanged,
        warnings.length ? warnings.slice(0, 20).join("; ") : null,
        runId
      )
      .run();
    if ((publishResult?.meta?.changes ?? 0) !== 1) {
      throw new Error(`run ${runId} was not running at publish time; refusing to publish`);
    }

    // Cache refresh after publish; failure here cannot corrupt evidence.
    try {
      for (let i = 0; i < dailyStatements.length; i += 50) {
        await db.batch(dailyStatements.slice(i, i + 50));
      }
    } catch (cacheError) {
      console.error("PortWatch daily cache refresh failed (evidence already published)", cacheError);
    }
    return { runId, rowsFetched: rows.length, rowsChanged, sourceLatestDate, warnings };
  } catch (error) {
    await failRun(db, runId, "ingest", error, clock);
    throw error;
  }
}

/**
 * Weekly incremental ingest: re-fetch 60 days to absorb revisions.
 * The run row is created before any network request, so fetch failures
 * (HTTP, count mismatch, empty) are recorded and visible, never masked
 * by the previous success.
 */
export async function ingestPortWatch(
  db: any,
  now: Date = new Date(),
  fetchFn?: Parameters<typeof fetchChokepointRows>[1],
  clock: () => Date = () => new Date()
): Promise<IngestResult> {
  let runId = `pw-${now.toISOString().slice(0, 10)}-${now.getTime()}`;
  if (!(await createRun(db, runId, now))) {
    // Same-millisecond collision with an existing (possibly sealed) run:
    // take a fresh id instead of entering its pre-created path and
    // mixing staged rows. The existing run is left untouched.
    runId = `${runId}-${Math.random().toString(36).slice(2, 10)}`;
    if (!(await createRun(db, runId, now))) {
      throw new Error(`could not allocate a fresh ingest run id near ${now.toISOString()}`);
    }
  }
  const fetchFromDate = addDays(toIso(now), -60);
  let rows: ChokepointRow[];
  try {
    rows = await fetchChokepointRows(fetchFromDate, fetchFn);
    if (rows.length === 0) throw new Error("PortWatch returned no rows; keeping previous data");
  } catch (error) {
    await failRun(db, runId, "fetch", error, clock);
    throw error;
  }
  // ingestRows reuses the same run row (createRun upserts it back to
  // running) and records its own failures.
  return ingestRows(db, rows, runId, now, clock, { collectedAt: clock(), fetchFromDate }, true);
}

export interface HistoryRow extends ChokepointRow {
  run_id: string;
  observed_at: string;
  change_type: string;
  published_at?: string | null;
}

/**
 * Vintage replay: reconstruct what was *published* at `asOf`. Only rows
 * from runs published at or before asOf count; staged rows from failed
 * or still-running runs are invisible, exactly as they were then.
 */
export function replayHistory(history: HistoryRow[], asOf: string): ChokepointRow[] {
  const sorted = [...history]
    .filter((h) => h.published_at != null && h.published_at <= asOf)
    .sort(
      (a, b) =>
        (a.published_at as string).localeCompare(b.published_at as string) ||
        a.run_id.localeCompare(b.run_id)
    );
  const latest = new Map<string, HistoryRow>();
  for (const h of sorted) latest.set(`${h.portid}|${h.date}`, h);
  return [...latest.values()].map(({ run_id, observed_at, change_type, published_at, ...row }) => row);
}

export async function getChokepointStatus(
  db: any,
  options: { portid?: string; segment?: Segment; asOf?: string } = {},
  now: Date = new Date()
) {
  const portids = resolvePortids(options.portid, options.segment);
  const table = await db
    .prepare(`SELECT name FROM sqlite_master WHERE type = 'table' AND name = 'portwatch_chokepoint_history' LIMIT 1`)
    .first();
  if (!table) {
    return {
      evidence_status: "UNKNOWN",
      reason: "PortWatch tables are not installed; run portwatch_chokepoint_v01.sql and a backfill first",
      citation: PORTWATCH_CITATION
    };
  }
  const effectiveNow = options.asOf ? new Date(options.asOf) : now;
  if (Number.isNaN(effectiveNow.getTime())) throw new Error(`bad asOf: ${options.asOf}`);
  const asOfIso = effectiveNow.toISOString();
  const since = addDays(toIso(effectiveNow), -400);
  const placeholders = portids.map(() => "?").join(", ");
  const found = await db
    .prepare(
      publishedLatestSql(
        `WHERE h.portid IN (${placeholders}) AND h.date >= ? AND r.published_at <= ?`
      )
    )
    .bind(...portids, since, asOfIso)
    .all();
  const rows = (found.results ?? []) as ChokepointRow[];
  const summaries = portids.map((id) => summarizeChokepoint(id, rows, effectiveNow));

  // Ingest health as it stood at asOf: only runs started by then count,
  // so a later success never rewrites an earlier failure (or vice versa).
  const lastRun = await db
    .prepare(
      `SELECT run_id, started_at, finished_at, published_at, status, source_latest_date, error
       FROM portwatch_ingest_runs WHERE started_at <= ? ORDER BY started_at DESC LIMIT 1`
    )
    .bind(asOfIso)
    .first()
    .catch(() => null);
  const lastSuccess = await db
    .prepare(
      `SELECT run_id, published_at, source_latest_date FROM portwatch_ingest_runs
       WHERE status = 'completed' AND published_at IS NOT NULL AND published_at <= ?
       ORDER BY published_at DESC LIMIT 1`
    )
    .bind(asOfIso)
    .first()
    .catch(() => null);
  // Project the run as it stood at asOf: before its terminal moment it
  // was still running, and its outcome fields were not yet known.
  const projectedRun =
    lastRun && (!lastRun.finished_at || asOfIso < lastRun.finished_at)
      ? {
          ...lastRun,
          status: "running",
          finished_at: null,
          published_at: null,
          source_latest_date: null,
          error: null
        }
      : lastRun;
  const ingestStatus = !projectedRun
    ? "NO_RUNS"
    : projectedRun.status === "completed"
      ? "OK"
      : projectedRun.status === "failed"
        ? "FETCH_FAILED"
        : "RUNNING";
  return {
    evidence_status: summaries.every((s) => s.evidenceStatus === "CURRENT")
      ? ingestStatus === "FETCH_FAILED"
        ? "FETCH_FAILED"
        : "CURRENT"
      : summaries.some(
            (s) =>
              s.evidenceStatus === "STALE_UNKNOWN" ||
              s.evidenceStatus === "NO_DATA" ||
              s.evidenceStatus === "INVALID_FUTURE"
          )
        ? "UNKNOWN"
        : "SOURCE_NOT_UPDATED",
    ingest_status: ingestStatus,
    last_ingest_run: projectedRun ?? null,
    last_successful_run: lastSuccess ?? null,
    as_of: options.asOf ?? null,
    scope_note:
      "Evidence layer only; not an input to cycle scoring. Do not sum transits across chokepoints: the same ship passing Suez and Bab el-Mandeb is one voyage, not two independent volumes.",
    citation: PORTWATCH_CITATION,
    chokepoints: summaries
  };
}
