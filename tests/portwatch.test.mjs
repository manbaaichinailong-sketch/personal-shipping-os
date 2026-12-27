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
  getChokepointStatus,
  ingestPortWatch,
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
  // Server caps pages at 1 row although 2 requested: advance by actual
  // returned count and still read all 3.
  const allRows = [row("2026-12-20"), row("2026-12-19"), row("2026-12-18")];
  const capped = async (url) => {
    if (url.includes("returnCountOnly")) return { ok: true, status: 200, json: async () => ({ count: 3 }) };
    const offset = Number(new URL(url).searchParams.get("resultOffset"));
    const slice = allRows.slice(offset, offset + 1);
    return {
      ok: true,
      status: 200,
      json: async () => ({
        features: slice.map((attributes) => ({ attributes })),
        exceededTransferLimit: offset + slice.length < allRows.length
      })
    };
  };
  assert.equal((await fetchChokepointRows("2026-12-01", capped, 2)).length, 3);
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
          return { meta: { changes: 1 } };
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
    { ...row("2026-12-20", 52), run_id: "run-1", observed_at: "2026-12-23T00:00:00Z", change_type: "new", published_at: "2026-12-23T00:01:00Z" },
    { ...row("2026-12-20", 40), run_id: "run-2", observed_at: "2026-12-30T00:00:00Z", change_type: "revised", published_at: "2026-12-30T00:01:00Z" },
    { ...row("2026-12-21", 55), run_id: "run-2", observed_at: "2026-12-30T00:00:00Z", change_type: "new", published_at: "2026-12-30T00:01:00Z" },
    // Staged by a failed run: never published, must stay invisible.
    { ...row("2026-12-22", 99), run_id: "run-failed", observed_at: "2026-12-31T00:00:00Z", change_type: "new", published_at: null }
  ];
  const before = replayHistory(hist, "2026-12-29T00:00:00Z");
  assert.equal(before.length, 1);
  assert.equal(before[0].n_total, 52); // pre-revision value, later row absent
  const after = replayHistory(hist, "2027-01-01T00:00:00Z");
  assert.equal(after.length, 2); // failed run's staged row excluded
  assert.equal(after.find((r) => r.date === "2026-12-20").n_total, 40);
  assert.equal(replayHistory(hist, "2026-12-01T00:00:00Z").length, 0);
});

/** Real-SQLite D1 adapter for fault-injection tests. */
async function sqliteDb() {
  const { DatabaseSync } = await import("node:sqlite");
  const { readFileSync } = await import("node:fs");
  const raw = new DatabaseSync(":memory:");
  raw.exec(readFileSync(new URL("../portwatch_chokepoint_v01.sql", import.meta.url), "utf8"));
  const db = {
    raw,
    failOnBatch: -1,
    batchCalls: 0,
    prepare(sql) {
      return {
        sql,
        bindings: [],
        bind(...values) { this.bindings = values; return this; },
        async run() { const r = raw.prepare(sql).run(...this.bindings); return { meta: { changes: Number(r.changes) } }; },
        async all() { return { results: raw.prepare(sql).all(...this.bindings) }; },
        async first() { return raw.prepare(sql).get(...this.bindings) ?? null; }
      };
    },
    async batch(statements) {
      db.batchCalls += 1;
      if (db.batchCalls === db.failOnBatch) throw new Error("injected batch failure");
      raw.exec("BEGIN");
      try {
        for (const st of statements) raw.prepare(st.sql).run(...st.bindings);
        raw.exec("COMMIT");
      } catch (e) {
        raw.exec("ROLLBACK");
        throw e;
      }
      return statements.map(() => ({}));
    }
  };
  return db;
}

test("failed batch publishes nothing; retry records full history", async () => {
  const db = await sqliteDb();
  const rows = series("2026-12-20", 60, 50); // 60 history statements = 2 batches
  db.failOnBatch = 2;
  await assert.rejects(
    ingestRows(db, rows, "run-fail", new Date("2026-12-23T00:00:00Z"), () => new Date("2026-12-23T00:02:00Z")),
    /injected/
  );

  const during = await getChokepointStatus(db, { portid: "chokepoint1" }, new Date("2026-12-24T00:00:00Z"));
  assert.equal(during.ingest_status, "FETCH_FAILED");
  assert.equal(during.chokepoints[0].last28.observedDays, 0); // staged rows invisible

  db.failOnBatch = -1;
  const retry = await ingestRows(db, rows, "run-retry", new Date("2026-12-25T00:00:00Z"), () => new Date("2026-12-25T00:02:00Z"));
  assert.equal(retry.rowsChanged, 60); // baseline is published-only, nothing lost
  const published = db.raw
    .prepare(
      `SELECT COUNT(*) AS n FROM portwatch_chokepoint_history h
       JOIN portwatch_ingest_runs r ON r.run_id = h.run_id AND r.status = 'completed'`
    )
    .get();
  assert.equal(published.n, 60);

  const between = await getChokepointStatus(
    db,
    { portid: "chokepoint1", asOf: "2026-12-24T00:00:00Z" },
    new Date("2026-12-26T00:00:00Z")
  );
  assert.equal(between.chokepoints[0].last28.observedDays, 0); // no future leakage
  assert.equal(between.ingest_status, "FETCH_FAILED"); // status as it stood then
  assert.equal(between.last_ingest_run.run_id, "run-fail");

  const again = await ingestRows(db, rows, "run-again", new Date("2026-12-26T00:00:00Z"), () => new Date("2026-12-26T00:02:00Z"));
  assert.equal(again.rowsChanged, 0);
});

test("fetch failure is recorded and does not hide behind last success", async () => {
  const db = await sqliteDb();
  const okFetch = async (url) =>
    url.includes("returnCountOnly")
      ? { ok: true, status: 200, json: async () => ({ count: 1 }) }
      : { ok: true, status: 200, json: async () => ({ features: [{ attributes: row("2026-12-20", 52) }] }) };
  await ingestPortWatch(db, new Date("2026-12-23T00:00:00Z"), okFetch, () => new Date("2026-12-23T00:02:00Z"));
  const failFetch = async () => ({ ok: false, status: 503, json: async () => ({}) });
  await assert.rejects(
    ingestPortWatch(db, new Date("2026-12-30T00:00:00Z"), failFetch, () => new Date("2026-12-30T00:02:00Z")),
    /503/
  );
  const status = await getChokepointStatus(db, { portid: "chokepoint1" }, new Date("2026-12-30T01:00:00Z"));
  assert.equal(status.ingest_status, "FETCH_FAILED");
  assert.match(status.last_ingest_run.error, /fetch:/);
  assert.ok(status.last_successful_run.published_at);
  assert.equal(status.chokepoints[0].freshness.latestDate, "2026-12-20"); // old data retained
});

test("as_of during a run projects RUNNING, hiding the future outcome", async () => {
  const db = await sqliteDb();
  const failFetch = async () => ({ ok: false, status: 503, json: async () => ({}) });
  await assert.rejects(
    ingestPortWatch(db, new Date("2026-12-30T00:02:00Z"), failFetch, () => new Date("2026-12-30T00:04:00Z")),
    /503/
  );
  const duringFail = await getChokepointStatus(
    db, { portid: "chokepoint1", asOf: "2026-12-30T00:03:00Z" }, new Date("2026-12-31T00:00:00Z")
  );
  assert.equal(duringFail.ingest_status, "RUNNING");
  assert.equal(duringFail.last_ingest_run.error, null);
  assert.equal(duringFail.last_ingest_run.finished_at, null);
  const afterFail = await getChokepointStatus(
    db, { portid: "chokepoint1", asOf: "2026-12-30T00:05:00Z" }, new Date("2026-12-31T00:00:00Z")
  );
  assert.equal(afterFail.ingest_status, "FETCH_FAILED");

  const okFetch = async (url) =>
    url.includes("returnCountOnly")
      ? { ok: true, status: 200, json: async () => ({ count: 1 }) }
      : { ok: true, status: 200, json: async () => ({ features: [{ attributes: row("2026-12-20", 52) }] }) };
  await ingestPortWatch(db, new Date("2026-12-30T00:06:00Z"), okFetch, () => new Date("2026-12-30T00:08:00Z"));
  const duringOk = await getChokepointStatus(
    db, { portid: "chokepoint1", asOf: "2026-12-30T00:07:00Z" }, new Date("2026-12-31T00:00:00Z")
  );
  assert.equal(duringOk.ingest_status, "RUNNING");
  assert.equal(duringOk.chokepoints[0].last28.observedDays, 0); // not yet published
  const afterOk = await getChokepointStatus(
    db, { portid: "chokepoint1", asOf: "2026-12-30T00:09:00Z" }, new Date("2026-12-31T00:00:00Z")
  );
  assert.equal(afterOk.ingest_status, "OK");
  assert.equal(afterOk.chokepoints[0].freshness.latestDate, "2026-12-20");
});

test("delayed backfill import is invisible before import time", async () => {
  const { buildBackfillSql } = await import("../scripts/portwatch_backfill.mjs");
  const db = await sqliteDb();
  // Collected 14:00, imported now (real clock): replay at 14:05 must not see it.
  const sql = buildBackfillSql([row("2026-12-20", 52)], "pw-backfill-test", "2026-12-27T06:00:00.000Z", "2026-12-14");
  db.raw.exec(sql);
  const run = db.raw.prepare("SELECT started_at, collected_at, published_at FROM portwatch_ingest_runs").get();
  assert.equal(run.collected_at, "2026-12-27T06:00:00.000Z");
  assert.ok(run.published_at > "2026-12-27T06:05:00.000Z"); // import time, not collection
  const before = await getChokepointStatus(
    db, { portid: "chokepoint1", asOf: "2026-12-27T06:05:00Z" }, new Date()
  );
  assert.equal(before.chokepoints[0].last28.observedDays, 0);
  assert.equal(before.ingest_status, "NO_RUNS");
  const after = await getChokepointStatus(db, { portid: "chokepoint1" }, new Date());
  assert.equal(after.chokepoints[0].freshness.latestDate, "2026-12-20");
  // Replaying the same file must not rewrite the first published_at.
  db.raw.exec(sql);
  const run2 = db.raw.prepare("SELECT published_at FROM portwatch_ingest_runs").get();
  assert.equal(run2.published_at, run.published_at);
  assert.equal(db.raw.prepare("SELECT COUNT(*) AS n FROM portwatch_chokepoint_history").get().n, 1);
});

test("late-imported stale snapshot cannot roll back newer revision", async () => {
  const { buildBackfillSql } = await import("../scripts/portwatch_backfill.mjs");
  const db = await sqliteDb();
  // C collected 14:13 with revised 70, imported first.
  db.raw.exec(buildBackfillSql([row("2026-12-20", 70)], "run-c", "2026-12-27T06:13:00.000Z", "2026-12-14"));
  // D collected 14:12 with old 50, imported later: must be rejected for
  // the overlapping key, but its missing key (12-19) may fill in.
  db.raw.exec(
    buildBackfillSql([row("2026-12-20", 50), row("2026-12-19", 50)], "run-d", "2026-12-27T06:12:00.000Z", "2026-12-14")
  );
  const status = await getChokepointStatus(db, { portid: "chokepoint1" }, new Date());
  assert.equal(status.chokepoints[0].last7.meanNTotal, 60); // (70+50)/2, not rolled back to 50/50
  const daily = db.raw
    .prepare("SELECT n_total FROM portwatch_chokepoint_daily WHERE portid='chokepoint1' AND date='2026-12-20'")
    .get();
  assert.equal(daily.n_total, 70);
  // A genuinely newer revision still wins.
  db.raw.exec(buildBackfillSql([row("2026-12-20", 80)], "run-e", "2026-12-27T06:20:00.000Z", "2026-12-14"));
  const after = await getChokepointStatus(db, { portid: "chokepoint1" }, new Date());
  assert.equal(after.chokepoints[0].last7.meanNTotal, 65); // (80+50)/2
});

test("replaying a completed zero-change file appends no history", async () => {
  const { buildBackfillSql } = await import("../scripts/portwatch_backfill.mjs");
  const db = await sqliteDb();
  db.raw.exec(buildBackfillSql([row("2026-12-20", 40)], "run-a", "2026-12-27T06:00:00.000Z", "2026-12-14"));
  const sqlB = buildBackfillSql([row("2026-12-20", 40)], "run-b", "2026-12-27T06:01:00.000Z", "2026-12-14");
  db.raw.exec(sqlB); // zero change
  db.raw.exec(buildBackfillSql([row("2026-12-20", 70)], "run-c", "2026-12-27T06:02:00.000Z", "2026-12-14"));
  const before = db.raw.prepare("SELECT COUNT(*) AS n FROM portwatch_chokepoint_history").get().n;
  db.raw.exec(sqlB); // replay completed B
  const after = db.raw.prepare("SELECT COUNT(*) AS n FROM portwatch_chokepoint_history").get().n;
  assert.equal(after, before);
  const b = db.raw.prepare("SELECT rows_changed FROM portwatch_ingest_runs WHERE run_id='run-b'").get();
  assert.equal(b.rows_changed, 0);
  const status = await getChokepointStatus(db, { portid: "chokepoint1" }, new Date());
  assert.equal(status.chokepoints[0].last7.meanNTotal, 70);
});

test("worker ingest rejects stale snapshot and completed run reuse", async () => {
  const db = await sqliteDb();
  const clock = (iso) => () => new Date(iso);
  await ingestRows(db, [row("2026-12-20", 70)], "w-new", new Date("2026-12-27T06:14:00Z"), clock("2026-12-27T06:14:30Z"), {
    collectedAt: new Date("2026-12-27T06:13:00Z"),
    fetchFromDate: "2026-12-14"
  });
  const stale = await ingestRows(db, [row("2026-12-20", 50)], "w-old", new Date("2026-12-27T06:16:00Z"), clock("2026-12-27T06:16:30Z"), {
    collectedAt: new Date("2026-12-27T06:12:00Z"),
    fetchFromDate: "2026-12-14"
  });
  assert.equal(stale.rowsChanged, 0);
  assert.match(stale.warnings.join(" "), /stale-snapshot/);
  const status = await getChokepointStatus(db, { portid: "chokepoint1" }, new Date("2026-12-27T07:00:00Z"));
  assert.equal(status.chokepoints[0].last7.meanNTotal, 70);
  await assert.rejects(
    ingestRows(db, [row("2026-12-20", 99)], "w-new", new Date("2026-12-27T06:20:00Z"), clock("2026-12-27T06:20:30Z")),
    /sealed/
  );
});

test("zero-change confirmation blocks later stale value (backfill + worker)", async () => {
  const { buildBackfillSql } = await import("../scripts/portwatch_backfill.mjs");
  for (const mode of ["backfill", "worker"]) {
    const db = await sqliteDb();
    const apply = async (runId, collected, value) => {
      if (mode === "backfill") {
        db.raw.exec(buildBackfillSql([row("2026-12-20", value)], runId, collected, "2026-12-14"));
      } else {
        await ingestRows(
          db, [row("2026-12-20", value)], runId, new Date(collected),
          () => new Date(collected),
          { collectedAt: new Date(collected), fetchFromDate: "2026-12-14" }
        );
      }
    };
    await apply("a", "2026-12-27T06:10:00.000Z", 70);
    await apply("b", "2026-12-27T06:13:00.000Z", 70); // zero change, advances watermark
    await apply("c", "2026-12-27T06:12:00.000Z", 50); // stale, must be rejected
    let status = await getChokepointStatus(db, { portid: "chokepoint1" }, new Date("2026-12-27T07:00:00Z"));
    assert.equal(status.chokepoints[0].last7.meanNTotal, 70, mode);
    const daily = db.raw
      .prepare("SELECT n_total FROM portwatch_chokepoint_daily WHERE portid='chokepoint1' AND date='2026-12-20'")
      .get();
    assert.equal(daily.n_total, 70, mode);
    await apply("d", "2026-12-27T06:17:00.000Z", 80); // newer revision still wins
    status = await getChokepointStatus(db, { portid: "chokepoint1" }, new Date("2026-12-27T07:00:00Z"));
    assert.equal(status.chokepoints[0].last7.meanNTotal, 80, mode);
  }
});

test("failed run_id is sealed; retry must use a new id", async () => {
  const db = await sqliteDb();
  const rows40 = series("2026-12-20", 60, 40);
  db.failOnBatch = 2;
  await assert.rejects(
    ingestRows(db, rows40, "run-x", new Date("2026-12-23T00:00:00Z"), () => new Date("2026-12-23T00:02:00Z")),
    /injected/
  );
  db.failOnBatch = -1;
  const rows70 = series("2026-12-20", 60, 70);
  await assert.rejects(
    ingestRows(db, rows70, "run-x", new Date("2026-12-23T01:00:00Z"), () => new Date("2026-12-23T01:02:00Z")),
    /sealed/
  );
  const retry = await ingestRows(db, rows70, "run-y", new Date("2026-12-23T01:00:00Z"), () => new Date("2026-12-23T01:02:00Z"));
  assert.equal(retry.rowsChanged, 60);
  const status = await getChokepointStatus(db, { portid: "chokepoint1" }, new Date("2026-12-24T00:00:00Z"));
  assert.equal(status.chokepoints[0].last28.meanNTotal, 70); // no 40/70 mix
  const x = db.raw.prepare("SELECT status FROM portwatch_ingest_runs WHERE run_id='run-x'").get();
  assert.equal(x.status, "failed");
  const between = await getChokepointStatus(
    db, { portid: "chokepoint1", asOf: "2026-12-23T00:30:00Z" }, new Date("2026-12-24T00:00:00Z")
  );
  assert.equal(between.ingest_status, "FETCH_FAILED");
  assert.equal(between.chokepoints[0].last28.observedDays, 0);
});

test("ingestPortWatch same-millisecond retry cannot mix sealed rows", async () => {
  const db = await sqliteDb();
  const now = new Date("2026-12-30T00:00:00Z");
  const fetchRows = (value) => async (url) =>
    url.includes("returnCountOnly")
      ? { ok: true, status: 200, json: async () => ({ count: 60 }) }
      : {
          ok: true,
          status: 200,
          json: async () => ({
            features: series("2026-12-20", 60, value).map((attributes) => ({ attributes }))
          })
        };
  const clock = () => new Date("2026-12-30T00:02:00Z");
  db.failOnBatch = 2;
  await assert.rejects(ingestPortWatch(db, now, fetchRows(40), clock), /injected/);
  db.failOnBatch = -1;
  // Same `now` => same base run_id; must allocate a fresh id, not reopen.
  const retry = await ingestPortWatch(db, now, fetchRows(70), clock);
  assert.equal(retry.rowsChanged, 60);
  const runs = db.raw.prepare("SELECT run_id, status FROM portwatch_ingest_runs ORDER BY started_at, run_id").all();
  assert.equal(runs.length, 2);
  assert.equal(runs.filter((r) => r.status === "failed").length, 1);
  assert.equal(runs.filter((r) => r.status === "completed").length, 1);
  const status = await getChokepointStatus(db, { portid: "chokepoint1" }, new Date("2026-12-31T00:00:00Z"));
  assert.equal(status.chokepoints[0].last28.meanNTotal, 70); // no 40/70 mix
});
