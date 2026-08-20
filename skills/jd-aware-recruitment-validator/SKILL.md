# Personal Shipping OS — JD-Aware Recruitment Validator Skill V0.1

## Purpose

This skill upgrades recruitment validation from **job-title matching** to **real JD evidence matching**.

It does not generate Role Families. It validates Role Families that were already generated upstream by the cycle/opportunity engine.

Core flow:

`System-generated Role Family -> latest WHUT posting snapshot -> extract jobInfo.remarks -> title + JD evidence -> strict role validation -> recruitment status`

## When to use

Use this skill when:
- `career_job_snapshots.raw_payload` contains full job-detail payloads;
- a generated Role Family needs real recruitment-market validation;
- the user asks whether a recommended role is actually supported by WHUT job descriptions;
- a new full-JD collection has been imported and V2.2 recruitment evidence should be recalculated;
- title-only matches may be producing false positives.

Do not use this skill to:
- infer cycle position;
- generate Opportunity Nodes;
- generate Role Families;
- change upstream priority;
- change Personal Fit;
- treat the user's preferred role as upstream evidence.

## Non-negotiable architecture rule

Role Family is an **output of the upstream cycle/opportunity engine**.

Recruitment data is downstream validation only.

Never start with a user-supplied role, search for evidence, and then claim the system generated that role.

## Source of truth

### Posting identity

Use:

`career_job_postings.source_job_id`

For WHUT, this remains the source `job_id`.

Do not replace it with the WHUT detail-page record id.

### Full JD

Use the **latest** `career_job_snapshots` row for the same `(source, source_job_id)` where `raw_payload IS NOT NULL`.

Primary JD field:

`$.data.jobInfo.remarks`

Fallback only when the primary field is absent:

`$.data.remarks`

Do not match against the entire raw payload.

## Latest-snapshot rule

For every posting, only the newest full-detail snapshot is valid for current recruitment validation.

Older snapshots remain historical evidence but must not be double-counted as separate jobs.

Canonical selection logic:

```sql
SELECT s.*
FROM career_job_snapshots s
JOIN (
  SELECT source, source_job_id, MAX(snapshot_time) AS max_snapshot_time
  FROM career_job_snapshots
  WHERE raw_payload IS NOT NULL
  GROUP BY source, source_job_id
) latest
  ON latest.source = s.source
 AND latest.source_job_id = s.source_job_id
 AND latest.max_snapshot_time = s.snapshot_time;
```

If duplicate rows still share the exact latest timestamp, deduplicate by `(source, source_job_id)` before counting recruitment evidence.

## JD extraction rule

Extract only job-description content.

Allowed evidence text:
- `career_job_postings.job_title`;
- parsed text from `$.data.jobInfo.remarks`;
- fallback parsed text from `$.data.remarks` only if `jobInfo.remarks` is absent.

Do not use as role evidence:
- company introduction;
- `comInfo.content`;
- company industry tags;
- benefits;
- address;
- recruiter name;
- phone number;
- email address;
- unrelated `otherJobList` content;
- whole `raw_payload` string.

Reason: company descriptions often contain words such as 航运、运营、市场、集装箱 and can create false positives unrelated to the actual job.

## HTML normalization

Before matching JD keywords:
1. convert `<br>` and paragraph endings to line breaks;
2. remove remaining HTML tags;
3. HTML-decode entities;
4. normalize repeated whitespace;
5. preserve Chinese and English text;
6. do not paraphrase or infer missing duties.

Call the cleaned result:

`jd_text`

## Evidence channels

Every role candidate has:
- `core_keywords`;
- `support_keywords`;
- `exclude_keywords`.

Evaluate title and JD separately.

For each posting, record:
- `title_core_hits`;
- `jd_core_hits`;
- `title_support_hits`;
- `jd_support_hits`;
- `title_exclude_hits`;
- `jd_exclude_hits`;
- `jd_available`.

## Strict matching policy

### 1. Exclusion first

If any `exclude_keyword` appears in either `job_title` or `jd_text`, the posting cannot count as core or support evidence for that Role Family.

Mark:

`EXCLUDED_ROLE_CONFLICT`

Example:

A Chartering / 租船 posting must not confirm Schedule Reliability merely because its JD also contains words such as 运营 or 调度.

### 2. JD core is the only core confirmation channel

A posting counts as `JD_CORE` only when:
- full JD is available;
- at least one `core_keyword` appears in `jd_text`;
- no exclusion keyword is hit.

A title-only core keyword is **not enough** to confirm a Role Family.

If the title hits core but the JD does not, mark:

`TITLE_CORE_ONLY`

This is useful evidence but does not increase the core-JD count.

### 3. Support evidence

A posting counts as `JD_SUPPORT_ONLY` when:
- no JD core keyword is hit;
- at least one support keyword appears in `jd_text` or title;
- no exclusion keyword is hit.

Support-only evidence cannot confirm a Role Family.

### 4. Missing JD

If the posting has no valid full JD snapshot:

`JD_MISSING`

Do not silently fall back to title-only confirmation.

It may remain track-level or title-level evidence, but it cannot be counted as JD core evidence.

## Recruitment status

Calculate role-level status from deduplicated current postings.

### `ROLE_CORE_CONFIRMED`

Require:
- `jd_core_count >= 2`; and
- `jd_core_employer_count >= 2`.

### `ROLE_CORE_LIMITED`

Require:
- `jd_core_count >= 1`;
- but the confirmed threshold above is not met.

### `ROLE_SUPPORT_ONLY`

Require:
- `jd_core_count = 0`; and
- at least one `JD_SUPPORT_ONLY` or `TITLE_CORE_ONLY` posting exists.

### `TRACK_ONLY`

Use only when broader recruitment-market evidence exists but no role-specific JD/title evidence exists.

Do not invent a track classification from Personal Fit.

### `NO_RECRUITMENT_EVIDENCE`

No usable current evidence supports the Role Family.

## Required role-level metrics

Return at least:
- `recruitment_status`;
- `jd_coverage_count`;
- `jd_missing_count`;
- `jd_core_count`;
- `jd_core_employer_count`;
- `title_core_only_count`;
- `jd_support_only_count`;
- `excluded_role_conflict_count`;
- `top_jobs`;
- `matching_policy`.

`top_jobs` should include evidence provenance, not just job titles.

Recommended fields:
- `source_job_id`;
- `employer_name`;
- `job_title`;
- `city`;
- `education`;
- `salary_min`;
- `salary_max`;
- `publish_time`;
- `jd_evidence_class`;
- `matched_core_keywords`;
- `matched_support_keywords`;
- `matched_exclude_keywords`;
- short `jd_evidence_excerpt`.

## Evidence excerpt rule

An excerpt may be returned only to show why a role matched.

Keep it short and job-duty focused.

Do not expose:
- recruiter phone numbers;
- recruiter emails;
- personal names unless necessary;
- the entire raw payload.

If the JD contains contact details, strip them before producing an excerpt.

## Coverage governance

A strong role-level status requires both **match strength** and **coverage awareness**.

Always report how many relevant postings had full JD coverage.

Do not interpret:

`0 JD-core matches`

as strong negative evidence when JD coverage is poor.

If most candidate postings are `JD_MISSING`, state:

`INCOMPLETE_JD_COVERAGE`

and lower confidence in recruitment validation.

## Current-data compatibility

The current D1 schema already supports this skill through:
- `career_job_postings`;
- `career_job_snapshots.raw_payload`.

No new database table is required for V0.1.

The validator should join current postings to their latest full-detail snapshot at runtime.

## Personal Fit governance

Personal Fit stays downstream.

`personal_fit_score` may be displayed as user-context after recruitment validation, but it cannot:
- create a JD match;
- upgrade `ROLE_SUPPORT_ONLY` to `ROLE_CORE_LIMITED`;
- upgrade `ROLE_CORE_LIMITED` to `ROLE_CORE_CONFIRMED`;
- change cycle position;
- change upstream opportunity priority.

## Ranking governance

External opportunity ordering remains:

1. upstream opportunity priority;
2. JD-aware recruitment status;
3. evidence coverage / evidence quality;
4. Personal Fit only as downstream context.

Do not sort primarily by Personal Fit.

## Acceptance test

Before calling the skill operational, verify all of the following.

### A. Raw JD access

At least the currently imported WHUT detail rows must return non-empty `raw_payload` and non-empty `$.data.jobInfo.remarks`.

### B. No company-description contamination

A keyword appearing only in `$.data.comInfo.content` must not count as JD role evidence.

### C. Title-only downgrade

Construct or find a posting where the title contains a core keyword but the JD contains none.

Expected:

`TITLE_CORE_ONLY`

not `JD_CORE`.

### D. Exclusion protection

For Schedule Reliability, a posting containing Chartering / 租船 / Fixture exclusion terms must not count as role confirmation even if generic operations words also appear.

Expected:

`EXCLUDED_ROLE_CONFLICT`

### E. Full-JD positive test

A posting whose JD contains a Role Family core keyword and no exclusion keyword must count as:

`JD_CORE`.

### F. Deduplication

Multiple snapshots of the same `source_job_id` must count as one current posting.

### G. Missing-JD behavior

A posting with no full JD must never become core-confirmed from title alone.

### H. Status thresholds

Verify:
- one JD-core posting -> `ROLE_CORE_LIMITED`;
- two JD-core postings from two employers -> `ROLE_CORE_CONFIRMED`;
- only support/title-only evidence -> `ROLE_SUPPORT_ONLY`.

## Current WHUT smoke-test set

The current full-JD import includes four usable ordinary job-detail records that can be used as smoke tests:
- 江苏长扬船务有限公司 — 海运经理;
- 江苏长扬船务有限公司 — 海运商务;
- 上海津洋航运经纪有限公司 — 租船操作专员（CharteringOperator）;
- 宁波大榭信业码头有限公司 — 集箱管理.

Do not hard-code their expected Role Family outcomes into production logic.

They are test data, not rules.

## Output interpretation

Always separate:

### Facts
What the current JD text and recruitment counts directly show.

### Inference
What that evidence suggests about market demand for the generated Role Family.

### Unknown
What cannot be concluded because of missing JD coverage, small sample size, stale postings, or weak employer diversity.

## Final principle

The validator must answer:

> "Does the actual job description support this system-generated Role Family?"

not:

> "Can I find some words somewhere in the raw payload that make the recommendation look correct?"

The purpose is to make recruitment validation harder to game and easier to falsify.