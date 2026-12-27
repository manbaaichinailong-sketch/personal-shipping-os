import fs from "node:fs";

const path = process.argv[2] ?? "v221-recommend-output-final.txt";
const raw = fs.readFileSync(path, "utf8").trim();

let outer;
try {
  outer = JSON.parse(raw);
} catch (err) {
  console.error("FAIL: outer response is not valid JSON");
  console.error(err?.message ?? err);
  process.exit(1);
}

const text = outer?.result?.content?.[0]?.text;
if (typeof text !== "string") {
  console.error("FAIL: missing result.content[0].text");
  process.exit(1);
}

let inner;
try {
  inner = JSON.parse(text);
} catch (err) {
  console.error("FAIL: inner recommend_roles payload is not valid JSON");
  console.error(err?.message ?? err);
  process.exit(1);
}

const expectedRoles = [
  "Network / Capacity Planning",
  "Revenue / Pricing / Commercial Planning",
  "Schedule Reliability / Operations Control",
  "Chartering / Freight Trading",
  "Commercial / Voyage Operations",
  "Commercial Operations / Cost & Performance",
  "Market Intelligence / Freight Analysis",
  "Commercial Risk / Planning"
];

const failures = [];
const notes = [];

function fail(msg) {
  failures.push(msg);
}

function ok(condition, msg) {
  if (!condition) fail(msg);
}

const recs = Array.isArray(inner.recommendations) ? inner.recommendations : [];
ok(inner.recommendation_count === 8, `recommendation_count expected 8, got ${inner.recommendation_count}`);
ok(recs.length === 8, `recommendations length expected 8, got ${recs.length}`);

const byRole = new Map(recs.map((r) => [r.role_family, r]));
for (const role of expectedRoles) {
  ok(byRole.has(role), `missing role family: ${role}`);
}

function role(name) {
  const r = byRole.get(name);
  if (!r) fail(`cannot test missing role: ${name}`);
  return r;
}

function assertBlock(name, expected) {
  const r = role(name);
  if (!r) return;
  for (const [k, v] of Object.entries(expected)) {
    ok(r[k] === v, `${name}: ${k} expected ${v}, got ${r[k]}`);
  }
}

assertBlock("Network / Capacity Planning", {
  upstream_priority: "A",
  segment: "container",
  cycle_position: "MIXED",
  cycle_confidence: "MEDIUM_HIGH"
});
assertBlock("Revenue / Pricing / Commercial Planning", {
  upstream_priority: "A_MINUS",
  segment: "container",
  cycle_position: "MIXED",
  cycle_confidence: "MEDIUM_HIGH"
});
assertBlock("Schedule Reliability / Operations Control", {
  upstream_priority: "A_MINUS",
  segment: "container",
  cycle_position: "MIXED",
  cycle_confidence: "MEDIUM_HIGH"
});
assertBlock("Chartering / Freight Trading", {
  upstream_priority: "A_CONDITIONAL",
  segment: "dry_bulk",
  cycle_position: "TIGHTENING",
  cycle_confidence: "MEDIUM"
});
assertBlock("Commercial / Voyage Operations", {
  upstream_priority: "A_CONDITIONAL",
  segment: "dry_bulk",
  cycle_position: "TIGHTENING",
  cycle_confidence: "MEDIUM"
});

for (const name of expectedRoles) {
  const r = role(name);
  if (!r) continue;
  const b = r.block_snapshot ?? {};
  if (r.segment === "container") {
    ok(b.demand_state === "STRONG_GROWTH_OBSERVED", `${name}: container demand block changed`);
    ok(b.nominal_supply_state === "HEAVY_PIPELINE", `${name}: container nominal supply block changed`);
    ok(b.effective_supply_state === "DISRUPTION_DEPENDENT_TIGHTNESS", `${name}: container effective supply block changed`);
  }
  if (r.segment === "dry_bulk") {
    ok(b.demand_state === "MODERATE_GROWTH_SCENARIO", `${name}: dry demand block changed`);
    ok(b.nominal_supply_state === "DISCIPLINED", `${name}: dry nominal supply block changed`);
    ok(b.effective_supply_state === "CONSTRAINED_GROWTH_SCENARIO", `${name}: dry effective supply block changed`);
    ok(b.market_confirmation_state === "UNKNOWN", `${name}: dry market confirmation should remain UNKNOWN`);
  }

  const rec = r.recruitment ?? {};
  ok(rec.candidate_population_summary?.job_count >= 1, `${name}: missing candidate_population_summary`);
  ok(rec.track_summary?.usage?.includes("Weak fallback"), `${name}: target_track governance missing`);
  ok(rec.role_signal_summary?.job_count >= 0, `${name}: missing role_signal_summary`);
  ok(
    (rec.jd_coverage_count ?? 0) + (rec.jd_missing_count ?? 0) === (rec.role_signal_summary?.job_count ?? -1),
    `${name}: JD coverage denominator does not equal role_signal_summary`
  );
  ok(
    rec.matching_policy?.rule?.includes("role identity"),
    `${name}: Role Identity Gate policy missing`
  );
  ok(
    rec.personal_fit_governance?.includes("downstream context only"),
    `${name}: Personal Fit downstream governance missing`
  );
}

const chartering = role("Chartering / Freight Trading");
if (chartering) {
  const rr = chartering.recruitment;
  ok(rr.jd_core_count >= 1, "Chartering: expected at least one JD_CORE");
  ok(
    ["ROLE_CORE_LIMITED", "ROLE_CORE_CONFIRMED"].includes(rr.recruitment_status),
    `Chartering: unexpected status ${rr.recruitment_status}`
  );
  ok(
    (rr.top_jobs ?? []).some((j) =>
      j.jd_evidence_class === "JD_CORE" &&
      /租船|chartering/i.test(j.job_title ?? "") &&
      j.role_identity_confirmed === true
    ),
    "Chartering: no title-identity + full-JD core match found"
  );
}

for (const name of [
  "Schedule Reliability / Operations Control",
  "Commercial / Voyage Operations",
  "Commercial Operations / Cost & Performance",
  "Market Intelligence / Freight Analysis"
]) {
  const r = role(name);
  if (!r) continue;
  const falseCharteringCore = (r.recruitment?.top_jobs ?? []).some((j) =>
    j.jd_evidence_class === "JD_CORE" &&
    /租船|chartering/i.test(j.job_title ?? "")
  );
  ok(!falseCharteringCore, `${name}: Chartering job incorrectly promoted to JD_CORE`);
}

const cost = role("Commercial Operations / Cost & Performance");
if (cost) {
  ok(cost.recruitment.jd_core_count === 0, `Cost & Performance: expected 0 JD_CORE in current 4-JD sample, got ${cost.recruitment.jd_core_count}`);
}
const market = role("Market Intelligence / Freight Analysis");
if (market) {
  ok(market.recruitment.jd_core_count === 0, `Market Intelligence: expected 0 JD_CORE in current 4-JD sample, got ${market.recruitment.jd_core_count}`);
}
const network = role("Network / Capacity Planning");
if (network) {
  ok(network.recruitment.jd_core_count === 0, `Network: expected 0 JD_CORE in current sample, got ${network.recruitment.jd_core_count}`);
  const terminalCore = (network.recruitment.top_jobs ?? []).some((j) =>
    j.jd_evidence_class === "JD_CORE" &&
    /集箱管理|码头|堆场/.test(j.job_title ?? "")
  );
  ok(!terminalCore, "Network: terminal/yard role incorrectly promoted to JD_CORE");
}

const allTop = recs.flatMap((r) =>
  (r.recruitment?.top_jobs ?? []).map((j) => ({ role: r.role_family, ...j }))
);
const noise = allTop.filter((j) =>
  j.jd_evidence_class === "JD_MISSING" &&
  !(j.matched_role_identity_keywords?.length) &&
  !(j.matched_core_keywords?.length) &&
  !(j.matched_support_keywords?.length) &&
  !(j.matched_exclude_keywords?.length)
);
ok(noise.length === 0, `top_jobs contains ${noise.length} unrelated JD_MISSING rows`);

if (failures.length) {
  console.error(`FAIL (${failures.length})`);
  for (const f of failures) console.error(`- ${f}`);
  process.exit(1);
}

console.log("PASS: V2.2.1 final JD-aware recruitment regression");
console.log(`- recommendations: ${recs.length}`);
console.log(`- Chartering JD core: ${chartering?.recruitment?.jd_core_count ?? "n/a"}`);
console.log(`- Network JD core: ${network?.recruitment?.jd_core_count ?? "n/a"}`);
console.log(`- Cost JD core: ${cost?.recruitment?.jd_core_count ?? "n/a"}`);
console.log(`- Market JD core: ${market?.recruitment?.jd_core_count ?? "n/a"}`);
