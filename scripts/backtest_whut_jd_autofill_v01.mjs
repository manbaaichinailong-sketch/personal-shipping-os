#!/usr/bin/env node
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import {
  VERSION,
  extractJD,
  chooseMissingJDPostings,
  discoverDetailEndpointCandidates,
  detailBodies,
  buildMissingJDSql,
  buildSnapshotImportSql,
  extractD1Rows
} from './whut_jd_autofill_v01.mjs';

const rawCandidates = readFileSync(
  new URL('../whut_job_candidates_v024_scored.json', import.meta.url),
  'utf8'
).replace(/^\uFEFF/, '');
const candidates = JSON.parse(rawCandidates);
const postings = candidates.map(x => ({
  source: 'whut',
  source_job_id: x.job_id,
  source_employer_id: x.com_id,
  employer_name: x.company,
  job_title: x.job_title,
  publish_time: x.publish_time,
  job_nature: x.job_nature,
  target_track: x.target_track,
  is_active: 1
}));

const existingFullJd = [
  '4aafc63a-ce6e-5c97-7bb2-386ba1efe291',
  '9d5562bf-d8be-253d-6028-54198b606613',
  '3a60ed64-5ef7-fa03-86f7-7287fd0a7f4a',
  'fa160e5b-2254-893c-afd9-4fb454a6718e'
];

assert.equal(postings.length, 129);
const shoreBased = postings.filter(x => x.job_nature === 'shore_based');
assert.equal(shoreBased.length, 106);

const missingAll = chooseMissingJDPostings(postings, existingFullJd, 300);
assert.equal(missingAll.length, 102);
assert.ok(missingAll.every(x => !existingFullJd.includes(x.source_job_id)));
assert.ok(
  new Set(missingAll.map(x => x.target_track)).size > 1,
  'collector must cross target_track and must not wait for a user-supplied role'
);

const samplePayloads = [
  {
    code: 0,
    data: {
      jobInfo: {
        work_name: '租船操作专员',
        remarks: '<p>负责租船业务、租船合同及租约执行；分析运价与航次。</p>'
      }
    }
  },
  {
    code: 0,
    data: {
      jobInfo: {
        work_name: '集箱管理',
        remarks: '<p>负责船舶作业和堆场作业计划，合理调配作业机械；协助值班调度。</p>'
      }
    }
  },
  {
    code: 0,
    data: {
      jobInfo: {
        work_name: '海运商务',
        remarks: '<p>海运商务岗位，协调项目执行和船舶代理。</p>'
      }
    }
  },
  {
    code: 0,
    data: {
      jobInfo: {
        work_name: '海运经理',
        remarks: '<p>项目操作，联系船舶代理；英语四级及以上。</p>'
      }
    }
  }
];

for (const payload of samplePayloads) {
  const jd = extractJD(payload);
  assert.equal(jd.valid, true);
  assert.ok(jd.jdText.length > 8);
  assert.equal(jd.jdText.includes('<p>'), false);
}
assert.equal(
  extractJD({ code: 0, data: { jobInfo: { remarks: '' } } }).valid,
  false
);
assert.equal(extractJD('not-json').valid, false);

const endpointFixture = `
  const a='/mobile.php/job/getlist';
  const b='/mobile.php/job/detail';
  const c='job/getinfo';
`;
const endpoints = discoverDetailEndpointCandidates(endpointFixture);
assert.ok(endpoints[0].endsWith('/job/detail'));
assert.ok(endpoints.some(x => x.endsWith('/job/getinfo')));
assert.ok(endpoints.every(x => !x.endsWith('/job/getlist')));

const bodies = detailBodies('abc-123');
assert.equal(bodies.length, 3);
assert.equal(bodies[0].id, 'abc-123');
assert.equal(bodies[1].job_id, 'abc-123');
assert.equal(bodies[2].jobid, 'abc-123');
assert.ok(bodies.every(x => x.login_admin_school_code === 10497));

const missingSql = buildMissingJDSql(30);
assert.ok(missingSql.includes("p.job_nature='shore_based'"));
assert.ok(missingSql.includes('NOT EXISTS'));
assert.ok(missingSql.includes('jobInfo.remarks'));
assert.equal(/target_track\s*=\s*\?/i.test(missingSql), false);

const mockDetail = {
  ok: true,
  endpoint: 'https://example.test/job/detail',
  payload: samplePayloads[0],
  jd: extractJD(samplePayloads[0])
};
const built = buildSnapshotImportSql(
  [{ posting: missingAll[0], detail: mockDetail }],
  '2026-08-21 08:00:00'
);
assert.ok(built.sql.includes('career_job_snapshots'));
assert.ok(built.sql.includes('career_collection_runs'));
assert.ok(built.sql.includes('Automatic full-JD autofill'));
assert.ok(!built.sql.includes('target_track=?'));
assert.ok(built.chunkCount >= 1);

assert.deepEqual(extractD1Rows([{ results: [{ a: 1 }] }]), [{ a: 1 }]);
assert.deepEqual(
  extractD1Rows({ result: [{ results: [{ a: 2 }] }] }),
  [{ a: 2 }]
);

console.log(`PASS: ${VERSION} offline backtest`);
console.log(`- WHUT postings fixture: ${postings.length}`);
console.log(`- shore-based postings: ${shoreBased.length}`);
console.log(`- existing full JD protected: ${existingFullJd.length}`);
console.log(`- automatically identified missing JD: ${missingAll.length}`);
console.log('- target_track eligibility gate: absent');
console.log(`- full-JD parser fixtures: ${samplePayloads.length}/4 PASS`);
console.log('- endpoint discovery/body variants/import SQL: PASS');
