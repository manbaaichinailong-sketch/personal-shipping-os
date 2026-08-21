#!/usr/bin/env node
import { spawnSync } from 'node:child_process';
import { writeFileSync, rmSync, mkdirSync } from 'node:fs';
import { resolve } from 'node:path';
import { fileURLToPath } from 'node:url';
import { createHash } from 'node:crypto';

export const VERSION = 'whut-jd-autofill-v0.1';
export const WHUT_BASE = 'https://scc.whut.edu.cn';
export const WHUT_SCHOOL_ID = 'b525083d-b83c-4c7e-892f-29909421d961';

export function commonWhutContext() {
  return {
    login_user_id: 1,
    login_admin_school_code: 10497,
    school_id: WHUT_SCHOOL_ID,
    login_admin_school_id: WHUT_SCHOOL_ID
  };
}

export function normalizeHtmlToText(html) {
  return String(html ?? '')
    .replace(/<br\s*\/?\s*>/gi, '\n')
    .replace(/<\/p\s*>/gi, '\n')
    .replace(/<[^>]+>/g, ' ')
    .replace(/&nbsp;/gi, ' ')
    .replace(/&amp;/gi, '&')
    .replace(/&lt;/gi, '<')
    .replace(/&gt;/gi, '>')
    .replace(/&quot;/gi, '"')
    .replace(/&#39;/gi, "'")
    .replace(/[\t ]+/g, ' ')
    .replace(/(\r?\n\s*){2,}/g, '\n')
    .trim();
}

export function unwrapJsonValue(value, maxDepth = 4) {
  let current = value;
  for (let i = 0; i < maxDepth; i++) {
    if (typeof current !== 'string') return current;
    const s = current.trim().replace(/^\uFEFF/, '');
    if (!s) return null;
    try { current = JSON.parse(s); } catch { return null; }
  }
  return current;
}

export function extractJD(payload) {
  const root = unwrapJsonValue(payload);
  if (!root || typeof root !== 'object') {
    return { valid: false, reason: 'invalid_json', root: null, jdHtml: '', jdText: '', jobInfo: null };
  }
  const data = root.data ?? null;
  const jobInfo = data?.jobInfo ?? null;
  const jdHtml = String(jobInfo?.remarks ?? data?.remarks ?? '').trim();
  const jdText = normalizeHtmlToText(jdHtml);
  if (!jdText) {
    return { valid: false, reason: 'missing_job_description', root, jdHtml, jdText, jobInfo };
  }
  return { valid: true, reason: 'ok', root, jdHtml, jdText, jobInfo };
}

export function chooseMissingJDPostings(postings, fullJdJobIds, limit = 30) {
  const existing = new Set(fullJdJobIds ?? []);
  return [...postings]
    .filter(r => String(r.source ?? 'whut') === 'whut')
    .filter(r => Number(r.is_active ?? 1) === 1)
    .filter(r => String(r.job_nature ?? 'shore_based') === 'shore_based')
    .filter(r => r.source_job_id && !existing.has(String(r.source_job_id)))
    .sort((a, b) => {
      const t = String(b.publish_time ?? '').localeCompare(String(a.publish_time ?? ''));
      if (t !== 0) return t;
      const e = String(a.employer_name ?? '').localeCompare(String(b.employer_name ?? ''));
      if (e !== 0) return e;
      return String(a.job_title ?? '').localeCompare(String(b.job_title ?? ''));
    })
    .slice(0, Math.max(1, limit));
}

export function discoverDetailEndpointCandidates(jsText) {
  const text = String(jsText ?? '');
  const found = new Set();
  for (const m of text.matchAll(/mobile\.php\/(job|Job)\/([A-Za-z0-9_-]+)/g)) {
    found.add(`${WHUT_BASE}/mobile.php/${m[1]}/${m[2]}`);
  }
  for (const m of text.matchAll(/["'`]\/?(job|Job)\/([A-Za-z0-9_-]+)["'`]/g)) {
    found.add(`${WHUT_BASE}/mobile.php/${m[1]}/${m[2]}`);
  }
  const fallback = [
    `${WHUT_BASE}/mobile.php/job/detail`,
    `${WHUT_BASE}/mobile.php/job/getdetail`,
    `${WHUT_BASE}/mobile.php/job/getinfo`,
    `${WHUT_BASE}/mobile.php/job/info`
  ];
  for (const u of fallback) found.add(u);
  const rank = u => {
    const x = u.toLowerCase();
    if (x.endsWith('/detail')) return 0;
    if (x.includes('getdetail')) return 1;
    if (x.includes('getinfo')) return 2;
    if (x.endsWith('/info')) return 3;
    if (x.includes('getlist')) return 99;
    return 20;
  };
  return [...found]
    .filter(u => !u.toLowerCase().endsWith('/getlist'))
    .sort((a,b) => rank(a)-rank(b));
}

function headersFromEnv() {
  const h = {
    accept: 'application/json, text/plain, */*',
    'content-type': 'application/json;charset=UTF-8',
    origin: WHUT_BASE,
    referer: `${WHUT_BASE}/`,
    'user-agent': process.env.WHUT_USER_AGENT || 'Mozilla/5.0 Personal-Shipping-OS-JD-Collector/0.1'
  };
  if (process.env.WHUT_AUTH) h.auth = process.env.WHUT_AUTH;
  if (process.env.WHUT_COOKIE) h.cookie = process.env.WHUT_COOKIE;
  if (process.env.WHUT_TOKEN) h.token = process.env.WHUT_TOKEN;
  return h;
}

async function fetchText(url, init = {}, timeoutMs = 15000) {
  const controller = new AbortController();
  const timer = setTimeout(() => controller.abort(), timeoutMs);
  try {
    const r = await fetch(url, { ...init, signal: controller.signal, redirect: 'follow' });
    const text = await r.text();
    return { ok: r.ok, status: r.status, url: r.url, text };
  } finally {
    clearTimeout(timer);
  }
}

export async function discoverFromFrontend() {
  const home = await fetchText(`${WHUT_BASE}/`, {
    headers: { 'user-agent': headersFromEnv()['user-agent'] }
  });
  if (!home.ok) return [];
  const scriptUrls = [...home.text.matchAll(/<script[^>]+src=["']([^"']+\.js)["']/gi)]
    .map(m => new URL(m[1], WHUT_BASE).href)
    .filter((v,i,a) => a.indexOf(v) === i)
    .slice(0, 20);
  const candidates = [];
  for (const url of scriptUrls) {
    try {
      const r = await fetchText(url, {
        headers: {
          'user-agent': headersFromEnv()['user-agent'],
          referer: `${WHUT_BASE}/`
        }
      });
      if (!r.ok) continue;
      candidates.push(...discoverDetailEndpointCandidates(r.text));
    } catch {}
  }
  return [...new Set(candidates)];
}

export function detailBodies(jobId) {
  const common = commonWhutContext();
  return [
    { id: jobId, ...common },
    { job_id: jobId, ...common },
    { jobid: jobId, ...common }
  ];
}

export async function fetchJobDetail(jobId, endpointCandidates = null) {
  const endpoints = endpointCandidates?.length
    ? endpointCandidates
    : await discoverFromFrontend();
  const tried = [];
  for (const endpoint of endpoints) {
    for (const body of detailBodies(jobId)) {
      try {
        const r = await fetchText(endpoint, {
          method: 'POST',
          headers: headersFromEnv(),
          body: JSON.stringify(body)
        });
        const parsed = unwrapJsonValue(r.text);
        const jd = extractJD(parsed);
        tried.push({ endpoint, body_key: Object.keys(body)[0], status: r.status, valid: jd.valid });
        if (r.ok && jd.valid) {
          return { ok: true, endpoint, payload: parsed, jd, tried };
        }
      } catch (e) {
        tried.push({ endpoint, body_key: Object.keys(body)[0], error: String(e?.message ?? e) });
      }
    }
  }
  return { ok: false, reason: 'no_valid_detail_response', tried };
}

function runWrangler(args, cwd = process.cwd()) {
  const cmd = process.platform === 'win32' ? 'npx.cmd' : 'npx';
  const r = spawnSync(cmd, ['-y', 'wrangler@4.124.0', ...args], {
    cwd,
    encoding: 'utf8',
    maxBuffer: 64 * 1024 * 1024,
    shell: false
  });
  if (r.error) throw r.error;
  if (r.status !== 0) {
    throw new Error(`wrangler failed (${r.status}): ${String(r.stderr || r.stdout).slice(-4000)}`);
  }
  return { stdout: r.stdout ?? '', stderr: r.stderr ?? '' };
}

function parseWranglerJson(stdout) {
  const text = String(stdout ?? '').trim();
  const starts = [text.indexOf('['), text.indexOf('{')]
    .filter(x => x >= 0)
    .sort((a,b)=>a-b);
  for (const s of starts) {
    try { return JSON.parse(text.slice(s)); } catch {}
  }
  throw new Error('Could not parse Wrangler JSON output');
}

export function extractD1Rows(wranglerJson) {
  const roots = Array.isArray(wranglerJson) ? wranglerJson : [wranglerJson];
  const rows = [];
  for (const root of roots) {
    if (Array.isArray(root?.results)) rows.push(...root.results);
    if (Array.isArray(root?.result)) {
      for (const item of root.result) {
        if (Array.isArray(item?.results)) rows.push(...item.results);
      }
    }
  }
  return rows;
}

export function buildMissingJDSql(limit) {
  const n = Math.max(1, Math.min(300, Number(limit) || 30));
  return `
SELECT
  p.source_job_id,
  p.source_employer_id,
  p.employer_name,
  p.job_title,
  p.publish_time,
  p.job_nature,
  p.target_track
FROM career_job_postings p
WHERE p.source='whut'
  AND p.is_active=1
  AND p.job_nature='shore_based'
  AND NOT EXISTS (
    SELECT 1
    FROM career_job_snapshots s
    WHERE s.source=p.source
      AND s.source_job_id=p.source_job_id
      AND s.raw_payload IS NOT NULL
      AND json_valid(s.raw_payload)
      AND length(trim(COALESCE(
        json_extract(s.raw_payload, '$.data.jobInfo.remarks'),
        json_extract(s.raw_payload, '$.data.remarks'),
        ''
      ))) > 0
  )
ORDER BY p.publish_time DESC, p.employer_name, p.job_title
LIMIT ${n};`.trim();
}

export function sqlQuote(value) {
  if (value === null || value === undefined) return 'NULL';
  return `'${String(value).replaceAll("'", "''")}'`;
}

export function buildSnapshotImportSql(successes, runStartedAt) {
  const ts = runStartedAt;
  const lines = [
    `-- ${VERSION} generated detail import`,
    '-- Raw payload can contain contact details. Do not commit this generated SQL.',
    'PRAGMA foreign_keys = ON;',
    ''
  ];
  let chunkCount = 0;
  for (const item of successes) {
    const id = sqlQuote(item.posting.source_job_id);
    lines.push(`DELETE FROM career_job_snapshots WHERE source='whut' AND source_job_id=${id} AND snapshot_time=${sqlQuote(ts)};`);
    lines.push(`INSERT INTO career_job_snapshots (source, source_job_id, snapshot_time, employer_name, job_title, target_track, job_nature, recommendation, market_relevance_score, personal_fit_score, city, education, salary_min, salary_max, headcount, benefits, publish_time, school_platform_listed, on_campus_verified, raw_payload) SELECT p.source,p.source_job_id,${sqlQuote(ts)},p.employer_name,p.job_title,p.target_track,p.job_nature,p.recommendation,p.market_relevance_score,p.personal_fit_score,p.city,p.education,p.salary_min,p.salary_max,p.headcount,p.benefits,p.publish_time,p.school_platform_listed,p.on_campus_verified,'' FROM career_job_postings p WHERE p.source='whut' AND p.source_job_id=${id};`);
    const raw = JSON.stringify(item.detail.payload);
    for (let i = 0; i < raw.length; i += 16000) {
      chunkCount++;
      lines.push(`UPDATE career_job_snapshots SET raw_payload=COALESCE(raw_payload,'')||${sqlQuote(raw.slice(i,i+16000))} WHERE source='whut' AND source_job_id=${id} AND snapshot_time=${sqlQuote(ts)};`);
    }
    lines.push('');
  }
  const status = successes.length ? 'success' : 'failed';
  lines.push(`INSERT INTO career_collection_runs (source,collector_version,started_at,finished_at,pages_requested,pages_succeeded,raw_records,candidate_records,inserted_records,updated_records,snapshot_records,status,error_summary,notes) VALUES ('whut',${sqlQuote(VERSION)},${sqlQuote(ts)},${sqlQuote(ts)},NULL,NULL,${successes.length},${successes.length},NULL,NULL,${successes.length},${sqlQuote(status)},NULL,'Automatic full-JD autofill; role generation remains upstream and target_track is not used for candidate selection');`);
  return { sql: lines.join('\n'), chunkCount };
}

function redactSummary(item) {
  return {
    source_job_id: item.posting.source_job_id,
    employer_name: item.posting.employer_name,
    job_title: item.posting.job_title,
    endpoint: item.detail.endpoint,
    jd_chars: item.detail.jd.jdText.length,
    payload_sha256: createHash('sha256')
      .update(JSON.stringify(item.detail.payload))
      .digest('hex')
  };
}

async function main() {
  const args = new Set(process.argv.slice(2));
  const getArg = (name, fallback) => {
    const prefix = `${name}=`;
    const v = process.argv.slice(2).find(x => x.startsWith(prefix));
    return v ? v.slice(prefix.length) : fallback;
  };
  const config = getArg('--config', './wrangler.v221.jsonc');
  const db = getArg('--db', 'shipping-career-history');
  const limit = Number(getArg('--limit', '30'));
  const apply = args.has('--apply');
  const cwd = process.cwd();

  const query = buildMissingJDSql(limit);
  const q = runWrangler([
    'd1','execute',db,'--remote','--json','--config',config,'--command',query
  ], cwd);
  const postings = extractD1Rows(parseWranglerJson(q.stdout));
  if (!postings.length) {
    console.log(JSON.stringify({
      version: VERSION,
      status: 'NO_MISSING_JD',
      candidate_count: 0
    }, null, 2));
    return;
  }

  const discovered = await discoverFromFrontend();
  const endpoints = discovered.length
    ? discovered
    : discoverDetailEndpointCandidates('');
  const successes = [];
  const failures = [];

  for (const posting of postings) {
    const detail = await fetchJobDetail(posting.source_job_id, endpoints);
    if (detail.ok) successes.push({ posting, detail });
    else failures.push({
      source_job_id: posting.source_job_id,
      employer_name: posting.employer_name,
      job_title: posting.job_title,
      reason: detail.reason
    });
    await new Promise(r => setTimeout(r, 350));
  }

  const runStartedAt = new Date()
    .toISOString()
    .replace('T',' ')
    .replace(/\.\d{3}Z$/, '');
  let applied = false;

  if (apply && successes.length) {
    const built = buildSnapshotImportSql(successes, runStartedAt);
    const tmpDir = resolve(cwd, '.whut_jd_autofill');
    mkdirSync(tmpDir, { recursive: true });
    const sqlPath = resolve(tmpDir, `import-${Date.now()}.sql`);
    writeFileSync(sqlPath, built.sql, 'utf8');
    try {
      runWrangler([
        'd1','execute',db,'--remote','--config',config,'--file',sqlPath
      ], cwd);
      applied = true;
    } finally {
      try { rmSync(sqlPath, { force: true }); } catch {}
    }
  }

  console.log(JSON.stringify({
    version: VERSION,
    candidate_count: postings.length,
    success_count: successes.length,
    failure_count: failures.length,
    applied,
    successful_jobs: successes.map(redactSummary),
    failures,
    governance: {
      user_supplied_role: false,
      user_supplied_target_track: false,
      selection_basis: 'active WHUT shore_based postings missing a valid full JD, ordered by recency',
      raw_payload_not_printed: true
    }
  }, null, 2));
}

const isMain = process.argv[1] &&
  resolve(process.argv[1]) === resolve(fileURLToPath(import.meta.url));

if (isMain) {
  main().catch(e => {
    console.error(String(e?.stack ?? e));
    process.exit(1);
  });
}
