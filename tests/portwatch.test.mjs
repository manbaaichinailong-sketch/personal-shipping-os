/**
 * Offline PortWatch tests: node --test tests/portwatch.test.mjs
 * Uses synthetic rows and a fake D1; no network, no real market data.
 */
import assert from "node:assert/strict";
import test from "node:test";
import {
  assessFreshness,
  expectedLatestDate,
  fetchChokepointRows,
  ingestRows,
  parseFeature,
  replayHistory,
  rowWarnings,
  summarizeChokepoint
} from "../src/portwatch.ts";

function row(date, nTotal = 50, portid = "chokepoint1") {
  const n_tanker = 10;
  const n_container = nTotal - n_tanker;
  return {
    portid,
    date,
    portname: "Suez Canal",
    n_container,
    n_dry_bulk: 0,
    n_general_cargo: 0,
    n_roro: 0,
    n_tanker,
    n_cargo: n_container,
    n_total: nTotal,
    capacity_container: n_container * 1000,
    capacity_dry_bulk: 0,
    capacity_general_cargo: 0,
    capacity_roro: 0,
    capacity_tanker: n_tanker * 1000,
    capacity_cargo: n_container * 1000,
    capacity: nTotal * 1000
  };
}

function series(endIso, days, nTotal = 50) {
  const rows = [];
  const end = new Date(`${endIso}T00:00:00Z`);
  for (let i = days - 1; i >= 0; i -= 1) {
    const d = new Date(end);
    d.setUTCDate(d.getUTCDate() - i);
    rows.push(row(d.toISOString().slice(0, 10), nTotal));
  }
  return rows;
}

test("parseFeature validates and rowWarnings flags inconsistency", () => {
  const good = row("2026-12-20", 52);
  assert.equal(parseFeature({ ...good }).n_total, 52);
  assert.deepEqual(rowWarnings(good), []);
  assert.throws(() => parseFeature({ ...good, portid: "chokepoint99" }), /unknown portid/);
  assert.throws(() => parseFeature({ ...good, n_total: -1 }), /bad n_total/);
  assert.throws(() => parseFeature({ ...good, date: "20/12/2026" }), /bad date/);
  const bad = { ...good, n_total: 999 };
  assert.ok(rowWarnings(bad).some((w) => w.includes("n_total mismatch")));
});

test("fetchChokepointRows paginates and deduplicates", async () => {
  const page = (rows) => ({
    ok: true,
    status: 200,
    json: async () => ({ features: rows.map((attributes) => ({ attributes })) })
  });
  const pages = [
    page([row("2026-12-20"), row("2026-12-19")]),
    page([row("2026-12-19"), row("2026-12-18")]), // overlap duplicate
    page([])
  ];
  let call = 0;
  const fetchMock = async (url) =>
    url.includes("returnCountOnly")
      ? { ok: true, status: 200, json: async () => ({ count: 3 }) }
      : pages[call++];
  const rows = await fetchChokepointRows("2026-12-01", fetchMock, 2);
  assert.equal(rows.length, 3);
  await assert.rejects(
    fetchChokepointRows("2026-12-01", async () => ({ ok: false, status: 503, json: async () => ({}) })),
    /HTTP 503/
  );
  // Truncated pagination (source count says more) must fail, not ingest partial data.
  let call2 = 0;
  const truncated = async (url) =>
    url.includes("returnCountOnly")
      ? { ok: true, status: 200, json: async () => ({ count: 99 }) }
      : pages[call2++] ?? page([]);
  await assert.rejects(fetchChokepointRows("2026-12-01", truncated, 2), /pagination incomplete/);
});

test("freshness follows the Tuesday release window, not a fixed lag", () => {
  // Saturday 2026-12-26: latest Sunday 2026-12-20 is healthy (lag 6).
  assert.equal(expectedLatestDate(new Date("2026-12-26T12:00:00Z")), "2026-12-20");
  assert.equal(assessFreshness("2026-12-20", new Date("2026-12-26T12:00:00Z")).status, "CURRENT");
  // Monday 2026-12-28 (lag 8) and Tuesday before release (lag 9) stay CURRENT.
  assert.equal(assessFreshness("2026-12-20", new Date("2026-12-28T12:00:00Z")).status, "CURRENT");
  assert.equal(assessFreshness("2026-12-20", new Date("2026-12-29T10:00:00Z")).status, "CURRENT");
  // Wednesday after the release: still on the old vintage = one missed cycle.
  assert.equal(
    assessFreshness("2026-12-20", new Date("2026-12-30T12:00:00Z")).status,
    "SOURCE_NOT_UPDATED"
  );
  // Two missed cycles = stale UNKNOWN; no data = NO_DATA.
  assert.equal(assessFreshness("2026-12-20", new Date("2027-01-13T12:00:00Z")).status, "STALE_UNKNOWN");
  assert.equal(assessFreshness(null, new Date("2026-12-26T12:00:00Z")).status, "NO_DATA");
  // Future-dated latest is invalid, never CURRENT.
  assert.equal(assessFreshness("2027-01-05", new Date("2026-12-26T12:00:00Z")).status, "INVALID_FUTURE");
});

test("summary computes means, changes and split; sparse windows are null", () => {
  const now = new Date("2026-12-26T12:00:00Z");
  const rows = [
    ...series("2025-12-21", 28, 40), // year-ago window (anchor -364d)
    ...series("2026-11-22", 28, 50), // prior 28
    ...series("2026-12-20", 28, 60) // last 28
  ];
  const s = summarizeChokepoint("chokepoint1", rows, now);
  assert.equal(s.evidenceStatus, "CURRENT");
  assert.equal(s.last28.meanNTotal, 60);
  assert.equal(s.changeVsPrior28Pct.nTotal, 20);
  assert.equal(s.changeVsYearAgoPct.nTotal, 50);
  assert.equal(s.vesselSplit28.tanker, 10 / 60);
  assert.ok(s.warnings.some((w) => w.includes("AIS blind-spot")));

  const sparse = summarizeChokepoint("chokepoint1", series("2026-12-20", 5, 60), now);
  assert.equal(sparse.changeVsPrior28Pct.nTotal, null);
  assert.equal(sparse.last28.coverage, 5 / 28);
});

/** Minimal fake D1 recording statements; SELECT returns preset rows. */
function fakeDb(existingRows = []) {
  const calls = { run: [], batch: [] };
  const db = {
    calls,
    prepare(sql) {
      return {
        sql,
        bindings: [],
        bind(...values) {
          this.bindings = values;
          return this;
        },
        async run() {
          calls.run.push({ sql, bindings: this.bindings });
          return {};
        },
        async all() {
          return { results: existingRows };
        },
        async first() {
          return null;
        }
      };
    },
    async batch(statements) {
      calls.batch.push(statements.map((s) => ({ sql: s.sql, bindings: s.bindings })));
      return statements.map(() => ({}));
    }
  };
  return db;
}

test("ingest writes history only for new/revised rows and is idempotent", async () => {
  const now = new Date("2026-12-27T00:00:00Z");
  const rows = [row("2026-12-20", 52), row("2026-12-19", 55)];

  const fresh = fakeDb([]);
  const first = await ingestRows(fresh, rows, "run-1", now);
  assert.equal(first.rowsChanged, 2);
  const historyInserts = fresh.calls.batch.flat().filter((s) => s.sql.includes("portwatch_chokepoint_history"));
  assert.equal(historyInserts.length, 2);

  // Same values again: no history, no changes.
  const again = fakeDb(rows);
  const second = await ingestRows(again, rows, "run-2", now);
  assert.equal(second.rowsChanged, 0);
  assert.equal(
    again.calls.batch.flat().filter((s) => s.sql.includes("portwatch_chokepoint_history")).length,
    0
  );

  // One revised value: exactly one history row, marked revised.
  const revised = [row("2026-12-20", 40), row("2026-12-19", 55)];
  const third = fakeDb(rows);
  const result = await ingestRows(third, revised, "run-3", now);
  assert.equal(result.rowsChanged, 1);
  const revisedInserts = third.calls.batch
    .flat()
    .filter((s) => s.sql.includes("portwatch_chokepoint_history"));
  assert.equal(revisedInserts.length, 1);
  assert.ok(revisedInserts[0].bindings.includes("revised"));
});

test("replayHistory reconstructs the vintage known at asOf", () => {
  const hist = [
    { ...row("2026-12-20", 52), run_id: "run-1", observed_at: "2026-12-23T00:00:00Z", change_type: "new" },
    { ...row("2026-12-20", 40), run_id: "run-2", observed_at: "2026-12-30T00:00:00Z", change_type: "revised" },
    { ...row("2026-12-21", 55), run_id: "run-2", observed_at: "2026-12-30T00:00:00Z", change_type: "new" }
  ];
  const before = replayHistory(hist, "2026-12-29T00:00:00Z");
  assert.equal(before.length, 1);
  assert.equal(before[0].n_total, 52); // pre-revision value, later row absent
  const after = replayHistory(hist, "2027-01-01T00:00:00Z");
  assert.equal(after.length, 2);
  assert.equal(after.find((r) => r.date === "2026-12-20").n_total, 40);
  assert.equal(replayHistory(hist, "2026-12-01T00:00:00Z").length, 0);
});
