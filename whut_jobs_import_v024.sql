-- WHUT job import generated from WHUT Job Filter v0.2.4
-- Generated at: 2026-08-14 15:52:23
PRAGMA foreign_keys = ON;
BEGIN TRANSACTION;

DELETE FROM career_job_snapshots WHERE source='whut' AND snapshot_time='2026-08-14 15:52:23';
DELETE FROM career_collection_runs WHERE source='whut' AND collector_version='v0.2.4-import' AND started_at='2026-08-14 15:52:23';

INSERT INTO career_employers
(source_employer_id, canonical_name, raw_name, company_size, source, first_seen_at, last_seen_at)
SELECT
'ee2ee687-ffc1-3d92-3425-3c20bb43761f', '中谷海运集团有限公司', '中谷海运集团有限公司', '1000人以上', 'whut', '2026-08-14 15:52:23', '2026-08-14 15:52:23'
WHERE NOT EXISTS (
    SELECT 1 FROM career_employers
    WHERE source='whut' AND source_employer_id='ee2ee687-ffc1-3d92-3425-3c20bb43761f'
);
UPDATE career_employers
SET canonical_name='中谷海运集团有限公司',
    raw_name='中谷海运集团有限公司',
    company_size='1000人以上',
    last_seen_at='2026-08-14 15:52:23',
    updated_at=CURRENT_TIMESTAMP
WHERE source='whut' AND source_employer_id='ee2ee687-ffc1-3d92-3425-3c20bb43761f';
INSERT INTO career_job_postings (
    source, source_job_id, source_employer_id,
    employer_name, job_title,
    target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    province, city, headcount, education,
    salary_min, salary_max, company_size, benefits,
    publish_time,
    school_name, school_platform_listed, on_campus_verified,
    market_reason, personal_fit_reason,
    first_seen_at, last_seen_at, is_active
) VALUES (
    'whut', 'd5a2492b-c2c3-ff89-e484-fc31cd518b58', 'ee2ee687-ffc1-3d92-3425-3c20bb43761f',
    '中谷海运集团有限公司', '集装箱管理管培生',
    '航运运营/经营', 'shore_based', 'A-重点关注',
    9, 100,
    NULL, '市辖区', '10人', '本科及以上',
    10000, 14999, '1000人以上', '上市公司、公司福利、全国及海外、五星办公环境、国内外旅游',
    '2026-03-31 16:06:28',
    '武汉理工大学', 1, 0,
    '岗位:集装箱 | 公司:海运', '核心目标:航运运营/经营 | 目标城市 | 学历门槛可匹配 | 薪资区间与目标有交集 | 平台/行业资源加分',
    '2026-08-14 15:52:23', '2026-08-14 15:52:23', 1
)
ON CONFLICT(source, source_job_id) DO UPDATE SET
    source_employer_id=excluded.source_employer_id,
    employer_name=excluded.employer_name,
    job_title=excluded.job_title,
    target_track=excluded.target_track,
    job_nature=excluded.job_nature,
    recommendation=excluded.recommendation,
    market_relevance_score=excluded.market_relevance_score,
    personal_fit_score=excluded.personal_fit_score,
    province=excluded.province,
    city=excluded.city,
    headcount=excluded.headcount,
    education=excluded.education,
    salary_min=excluded.salary_min,
    salary_max=excluded.salary_max,
    company_size=excluded.company_size,
    benefits=excluded.benefits,
    publish_time=excluded.publish_time,
    school_name=excluded.school_name,
    school_platform_listed=excluded.school_platform_listed,
    on_campus_verified=excluded.on_campus_verified,
    market_reason=excluded.market_reason,
    personal_fit_reason=excluded.personal_fit_reason,
    last_seen_at=excluded.last_seen_at,
    is_active=1,
    updated_at=CURRENT_TIMESTAMP;
INSERT INTO career_job_snapshots (
    source, source_job_id, snapshot_time,
    employer_name, job_title, target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    city, education, salary_min, salary_max, headcount, benefits,
    publish_time, school_platform_listed, on_campus_verified
) VALUES (
    'whut', 'd5a2492b-c2c3-ff89-e484-fc31cd518b58', '2026-08-14 15:52:23',
    '中谷海运集团有限公司', '集装箱管理管培生', '航运运营/经营', 'shore_based', 'A-重点关注',
    9, 100,
    '市辖区', '本科及以上', 10000, 14999, '10人', '上市公司、公司福利、全国及海外、五星办公环境、国内外旅游',
    '2026-03-31 16:06:28', 1, 0
);
INSERT INTO career_employers
(source_employer_id, canonical_name, raw_name, company_size, source, first_seen_at, last_seen_at)
SELECT
'ee2ee687-ffc1-3d92-3425-3c20bb43761f', '中谷海运集团有限公司', '中谷海运集团有限公司', '1000人以上', 'whut', '2026-08-14 15:52:23', '2026-08-14 15:52:23'
WHERE NOT EXISTS (
    SELECT 1 FROM career_employers
    WHERE source='whut' AND source_employer_id='ee2ee687-ffc1-3d92-3425-3c20bb43761f'
);
UPDATE career_employers
SET canonical_name='中谷海运集团有限公司',
    raw_name='中谷海运集团有限公司',
    company_size='1000人以上',
    last_seen_at='2026-08-14 15:52:23',
    updated_at=CURRENT_TIMESTAMP
WHERE source='whut' AND source_employer_id='ee2ee687-ffc1-3d92-3425-3c20bb43761f';
INSERT INTO career_job_postings (
    source, source_job_id, source_employer_id,
    employer_name, job_title,
    target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    province, city, headcount, education,
    salary_min, salary_max, company_size, benefits,
    publish_time,
    school_name, school_platform_listed, on_campus_verified,
    market_reason, personal_fit_reason,
    first_seen_at, last_seen_at, is_active
) VALUES (
    'whut', '87a24cb4-05d5-0d9f-5269-f39af351a67a', 'ee2ee687-ffc1-3d92-3425-3c20bb43761f',
    '中谷海运集团有限公司', '航运管理管培生',
    '航运运营/经营', 'shore_based', 'A-重点关注',
    9, 100,
    NULL, '市辖区', '10人', '本科及以上',
    10000, 14999, '1000人以上', '上市公司、公司福利、全国及海外、五星办公环境、国内外旅游',
    '2026-03-31 16:06:28',
    '武汉理工大学', 1, 0,
    '岗位:航运 | 公司:海运', '核心目标:航运运营/经营 | 目标城市 | 学历门槛可匹配 | 薪资区间与目标有交集 | 平台/行业资源加分',
    '2026-08-14 15:52:23', '2026-08-14 15:52:23', 1
)
ON CONFLICT(source, source_job_id) DO UPDATE SET
    source_employer_id=excluded.source_employer_id,
    employer_name=excluded.employer_name,
    job_title=excluded.job_title,
    target_track=excluded.target_track,
    job_nature=excluded.job_nature,
    recommendation=excluded.recommendation,
    market_relevance_score=excluded.market_relevance_score,
    personal_fit_score=excluded.personal_fit_score,
    province=excluded.province,
    city=excluded.city,
    headcount=excluded.headcount,
    education=excluded.education,
    salary_min=excluded.salary_min,
    salary_max=excluded.salary_max,
    company_size=excluded.company_size,
    benefits=excluded.benefits,
    publish_time=excluded.publish_time,
    school_name=excluded.school_name,
    school_platform_listed=excluded.school_platform_listed,
    on_campus_verified=excluded.on_campus_verified,
    market_reason=excluded.market_reason,
    personal_fit_reason=excluded.personal_fit_reason,
    last_seen_at=excluded.last_seen_at,
    is_active=1,
    updated_at=CURRENT_TIMESTAMP;
INSERT INTO career_job_snapshots (
    source, source_job_id, snapshot_time,
    employer_name, job_title, target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    city, education, salary_min, salary_max, headcount, benefits,
    publish_time, school_platform_listed, on_campus_verified
) VALUES (
    'whut', '87a24cb4-05d5-0d9f-5269-f39af351a67a', '2026-08-14 15:52:23',
    '中谷海运集团有限公司', '航运管理管培生', '航运运营/经营', 'shore_based', 'A-重点关注',
    9, 100,
    '市辖区', '本科及以上', 10000, 14999, '10人', '上市公司、公司福利、全国及海外、五星办公环境、国内外旅游',
    '2026-03-31 16:06:28', 1, 0
);
INSERT INTO career_employers
(source_employer_id, canonical_name, raw_name, company_size, source, first_seen_at, last_seen_at)
SELECT
'ee2ee687-ffc1-3d92-3425-3c20bb43761f', '中谷海运集团有限公司', '中谷海运集团有限公司', '1000人以上', 'whut', '2026-08-14 15:52:23', '2026-08-14 15:52:23'
WHERE NOT EXISTS (
    SELECT 1 FROM career_employers
    WHERE source='whut' AND source_employer_id='ee2ee687-ffc1-3d92-3425-3c20bb43761f'
);
UPDATE career_employers
SET canonical_name='中谷海运集团有限公司',
    raw_name='中谷海运集团有限公司',
    company_size='1000人以上',
    last_seen_at='2026-08-14 15:52:23',
    updated_at=CURRENT_TIMESTAMP
WHERE source='whut' AND source_employer_id='ee2ee687-ffc1-3d92-3425-3c20bb43761f';
INSERT INTO career_job_postings (
    source, source_job_id, source_employer_id,
    employer_name, job_title,
    target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    province, city, headcount, education,
    salary_min, salary_max, company_size, benefits,
    publish_time,
    school_name, school_platform_listed, on_campus_verified,
    market_reason, personal_fit_reason,
    first_seen_at, last_seen_at, is_active
) VALUES (
    'whut', '0ec1f3d1-6d7d-425b-72e3-39b64b829a54', 'ee2ee687-ffc1-3d92-3425-3c20bb43761f',
    '中谷海运集团有限公司', '外贸操作',
    '航运运营/经营', 'shore_based', 'A-重点关注',
    6, 100,
    NULL, '市辖区', '10人', '本科及以上',
    10000, 14999, '1000人以上', '上市公司、公司福利、全国及海外、五星办公环境、国内外旅游',
    '2026-03-31 16:06:28',
    '武汉理工大学', 1, 0,
    '岗位广义:外贸 | 公司:海运', '核心目标:航运运营/经营 | 目标城市 | 学历门槛可匹配 | 薪资区间与目标有交集 | 平台/行业资源加分',
    '2026-08-14 15:52:23', '2026-08-14 15:52:23', 1
)
ON CONFLICT(source, source_job_id) DO UPDATE SET
    source_employer_id=excluded.source_employer_id,
    employer_name=excluded.employer_name,
    job_title=excluded.job_title,
    target_track=excluded.target_track,
    job_nature=excluded.job_nature,
    recommendation=excluded.recommendation,
    market_relevance_score=excluded.market_relevance_score,
    personal_fit_score=excluded.personal_fit_score,
    province=excluded.province,
    city=excluded.city,
    headcount=excluded.headcount,
    education=excluded.education,
    salary_min=excluded.salary_min,
    salary_max=excluded.salary_max,
    company_size=excluded.company_size,
    benefits=excluded.benefits,
    publish_time=excluded.publish_time,
    school_name=excluded.school_name,
    school_platform_listed=excluded.school_platform_listed,
    on_campus_verified=excluded.on_campus_verified,
    market_reason=excluded.market_reason,
    personal_fit_reason=excluded.personal_fit_reason,
    last_seen_at=excluded.last_seen_at,
    is_active=1,
    updated_at=CURRENT_TIMESTAMP;
INSERT INTO career_job_snapshots (
    source, source_job_id, snapshot_time,
    employer_name, job_title, target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    city, education, salary_min, salary_max, headcount, benefits,
    publish_time, school_platform_listed, on_campus_verified
) VALUES (
    'whut', '0ec1f3d1-6d7d-425b-72e3-39b64b829a54', '2026-08-14 15:52:23',
    '中谷海运集团有限公司', '外贸操作', '航运运营/经营', 'shore_based', 'A-重点关注',
    6, 100,
    '市辖区', '本科及以上', 10000, 14999, '10人', '上市公司、公司福利、全国及海外、五星办公环境、国内外旅游',
    '2026-03-31 16:06:28', 1, 0
);
INSERT INTO career_employers
(source_employer_id, canonical_name, raw_name, company_size, source, first_seen_at, last_seen_at)
SELECT
'ee2ee687-ffc1-3d92-3425-3c20bb43761f', '中谷海运集团有限公司', '中谷海运集团有限公司', '1000人以上', 'whut', '2026-08-14 15:52:23', '2026-08-14 15:52:23'
WHERE NOT EXISTS (
    SELECT 1 FROM career_employers
    WHERE source='whut' AND source_employer_id='ee2ee687-ffc1-3d92-3425-3c20bb43761f'
);
UPDATE career_employers
SET canonical_name='中谷海运集团有限公司',
    raw_name='中谷海运集团有限公司',
    company_size='1000人以上',
    last_seen_at='2026-08-14 15:52:23',
    updated_at=CURRENT_TIMESTAMP
WHERE source='whut' AND source_employer_id='ee2ee687-ffc1-3d92-3425-3c20bb43761f';
INSERT INTO career_job_postings (
    source, source_job_id, source_employer_id,
    employer_name, job_title,
    target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    province, city, headcount, education,
    salary_min, salary_max, company_size, benefits,
    publish_time,
    school_name, school_platform_listed, on_campus_verified,
    market_reason, personal_fit_reason,
    first_seen_at, last_seen_at, is_active
) VALUES (
    'whut', '401353f2-7146-9e36-f18d-c829da72eb9f', 'ee2ee687-ffc1-3d92-3425-3c20bb43761f',
    '中谷海运集团有限公司', '外贸市场商务',
    '航运运营/经营', 'shore_based', 'A-重点关注',
    6, 100,
    NULL, '市辖区', '10人', '本科及以上',
    10000, 14999, '1000人以上', '上市公司、公司福利、全国及海外、五星办公环境、国内外旅游',
    '2026-03-31 16:06:28',
    '武汉理工大学', 1, 0,
    '岗位广义:外贸 | 公司:海运', '核心目标:航运运营/经营 | 目标城市 | 学历门槛可匹配 | 薪资区间与目标有交集 | 平台/行业资源加分',
    '2026-08-14 15:52:23', '2026-08-14 15:52:23', 1
)
ON CONFLICT(source, source_job_id) DO UPDATE SET
    source_employer_id=excluded.source_employer_id,
    employer_name=excluded.employer_name,
    job_title=excluded.job_title,
    target_track=excluded.target_track,
    job_nature=excluded.job_nature,
    recommendation=excluded.recommendation,
    market_relevance_score=excluded.market_relevance_score,
    personal_fit_score=excluded.personal_fit_score,
    province=excluded.province,
    city=excluded.city,
    headcount=excluded.headcount,
    education=excluded.education,
    salary_min=excluded.salary_min,
    salary_max=excluded.salary_max,
    company_size=excluded.company_size,
    benefits=excluded.benefits,
    publish_time=excluded.publish_time,
    school_name=excluded.school_name,
    school_platform_listed=excluded.school_platform_listed,
    on_campus_verified=excluded.on_campus_verified,
    market_reason=excluded.market_reason,
    personal_fit_reason=excluded.personal_fit_reason,
    last_seen_at=excluded.last_seen_at,
    is_active=1,
    updated_at=CURRENT_TIMESTAMP;
INSERT INTO career_job_snapshots (
    source, source_job_id, snapshot_time,
    employer_name, job_title, target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    city, education, salary_min, salary_max, headcount, benefits,
    publish_time, school_platform_listed, on_campus_verified
) VALUES (
    'whut', '401353f2-7146-9e36-f18d-c829da72eb9f', '2026-08-14 15:52:23',
    '中谷海运集团有限公司', '外贸市场商务', '航运运营/经营', 'shore_based', 'A-重点关注',
    6, 100,
    '市辖区', '本科及以上', 10000, 14999, '10人', '上市公司、公司福利、全国及海外、五星办公环境、国内外旅游',
    '2026-03-31 16:06:28', 1, 0
);
INSERT INTO career_employers
(source_employer_id, canonical_name, raw_name, company_size, source, first_seen_at, last_seen_at)
SELECT
'ee2ee687-ffc1-3d92-3425-3c20bb43761f', '中谷海运集团有限公司', '中谷海运集团有限公司', '1000人以上', 'whut', '2026-08-14 15:52:23', '2026-08-14 15:52:23'
WHERE NOT EXISTS (
    SELECT 1 FROM career_employers
    WHERE source='whut' AND source_employer_id='ee2ee687-ffc1-3d92-3425-3c20bb43761f'
);
UPDATE career_employers
SET canonical_name='中谷海运集团有限公司',
    raw_name='中谷海运集团有限公司',
    company_size='1000人以上',
    last_seen_at='2026-08-14 15:52:23',
    updated_at=CURRENT_TIMESTAMP
WHERE source='whut' AND source_employer_id='ee2ee687-ffc1-3d92-3425-3c20bb43761f';
INSERT INTO career_job_postings (
    source, source_job_id, source_employer_id,
    employer_name, job_title,
    target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    province, city, headcount, education,
    salary_min, salary_max, company_size, benefits,
    publish_time,
    school_name, school_platform_listed, on_campus_verified,
    market_reason, personal_fit_reason,
    first_seen_at, last_seen_at, is_active
) VALUES (
    'whut', 'f2456daf-bcb0-9dd6-54c5-ff419e574309', 'ee2ee687-ffc1-3d92-3425-3c20bb43761f',
    '中谷海运集团有限公司', '商务管理管培生',
    '航运运营/经营', 'shore_based', 'A-重点关注',
    4, 100,
    NULL, NULL, '5人', '本科及以上',
    10000, 14999, '1000人以上', '上市公司、公司福利、全国及海外、五星办公环境、国内外旅游',
    '2026-03-31 16:06:28',
    '武汉理工大学', 1, 0,
    '公司:海运', '核心目标:航运运营/经营 | 学历门槛可匹配 | 薪资区间与目标有交集 | 平台/行业资源加分',
    '2026-08-14 15:52:23', '2026-08-14 15:52:23', 1
)
ON CONFLICT(source, source_job_id) DO UPDATE SET
    source_employer_id=excluded.source_employer_id,
    employer_name=excluded.employer_name,
    job_title=excluded.job_title,
    target_track=excluded.target_track,
    job_nature=excluded.job_nature,
    recommendation=excluded.recommendation,
    market_relevance_score=excluded.market_relevance_score,
    personal_fit_score=excluded.personal_fit_score,
    province=excluded.province,
    city=excluded.city,
    headcount=excluded.headcount,
    education=excluded.education,
    salary_min=excluded.salary_min,
    salary_max=excluded.salary_max,
    company_size=excluded.company_size,
    benefits=excluded.benefits,
    publish_time=excluded.publish_time,
    school_name=excluded.school_name,
    school_platform_listed=excluded.school_platform_listed,
    on_campus_verified=excluded.on_campus_verified,
    market_reason=excluded.market_reason,
    personal_fit_reason=excluded.personal_fit_reason,
    last_seen_at=excluded.last_seen_at,
    is_active=1,
    updated_at=CURRENT_TIMESTAMP;
INSERT INTO career_job_snapshots (
    source, source_job_id, snapshot_time,
    employer_name, job_title, target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    city, education, salary_min, salary_max, headcount, benefits,
    publish_time, school_platform_listed, on_campus_verified
) VALUES (
    'whut', 'f2456daf-bcb0-9dd6-54c5-ff419e574309', '2026-08-14 15:52:23',
    '中谷海运集团有限公司', '商务管理管培生', '航运运营/经营', 'shore_based', 'A-重点关注',
    4, 100,
    NULL, '本科及以上', 10000, 14999, '5人', '上市公司、公司福利、全国及海外、五星办公环境、国内外旅游',
    '2026-03-31 16:06:28', 1, 0
);
INSERT INTO career_employers
(source_employer_id, canonical_name, raw_name, company_size, source, first_seen_at, last_seen_at)
SELECT
'55e981b8-2df5-7036-78f4-50490f699157', '宁波大榭信业码头有限公司', '宁波大榭信业码头有限公司', '50-99人', 'whut', '2026-08-14 15:52:23', '2026-08-14 15:52:23'
WHERE NOT EXISTS (
    SELECT 1 FROM career_employers
    WHERE source='whut' AND source_employer_id='55e981b8-2df5-7036-78f4-50490f699157'
);
UPDATE career_employers
SET canonical_name='宁波大榭信业码头有限公司',
    raw_name='宁波大榭信业码头有限公司',
    company_size='50-99人',
    last_seen_at='2026-08-14 15:52:23',
    updated_at=CURRENT_TIMESTAMP
WHERE source='whut' AND source_employer_id='55e981b8-2df5-7036-78f4-50490f699157';
INSERT INTO career_job_postings (
    source, source_job_id, source_employer_id,
    employer_name, job_title,
    target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    province, city, headcount, education,
    salary_min, salary_max, company_size, benefits,
    publish_time,
    school_name, school_platform_listed, on_campus_verified,
    market_reason, personal_fit_reason,
    first_seen_at, last_seen_at, is_active
) VALUES (
    'whut', 'fa160e5b-2254-893c-afd9-4fb454a6718e', '55e981b8-2df5-7036-78f4-50490f699157',
    '宁波大榭信业码头有限公司', '集箱管理',
    '港口运营/业务', 'shore_based', 'A-重点关注',
    5, 96,
    NULL, '宁波市', '5人', '本科及以上',
    8000, 9999, '50-99人', '节假日福利、国有企业、带薪年假、工作服装、高温补贴',
    '2026-04-28 15:31:59',
    '武汉理工大学', 1, 0,
    '公司:码头 | 类别:生产和运输设备操作人员', '核心目标:港口运营/业务 | 目标城市 | 学历门槛可匹配 | 薪资区间与目标有交集',
    '2026-08-14 15:52:23', '2026-08-14 15:52:23', 1
)
ON CONFLICT(source, source_job_id) DO UPDATE SET
    source_employer_id=excluded.source_employer_id,
    employer_name=excluded.employer_name,
    job_title=excluded.job_title,
    target_track=excluded.target_track,
    job_nature=excluded.job_nature,
    recommendation=excluded.recommendation,
    market_relevance_score=excluded.market_relevance_score,
    personal_fit_score=excluded.personal_fit_score,
    province=excluded.province,
    city=excluded.city,
    headcount=excluded.headcount,
    education=excluded.education,
    salary_min=excluded.salary_min,
    salary_max=excluded.salary_max,
    company_size=excluded.company_size,
    benefits=excluded.benefits,
    publish_time=excluded.publish_time,
    school_name=excluded.school_name,
    school_platform_listed=excluded.school_platform_listed,
    on_campus_verified=excluded.on_campus_verified,
    market_reason=excluded.market_reason,
    personal_fit_reason=excluded.personal_fit_reason,
    last_seen_at=excluded.last_seen_at,
    is_active=1,
    updated_at=CURRENT_TIMESTAMP;
INSERT INTO career_job_snapshots (
    source, source_job_id, snapshot_time,
    employer_name, job_title, target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    city, education, salary_min, salary_max, headcount, benefits,
    publish_time, school_platform_listed, on_campus_verified
) VALUES (
    'whut', 'fa160e5b-2254-893c-afd9-4fb454a6718e', '2026-08-14 15:52:23',
    '宁波大榭信业码头有限公司', '集箱管理', '港口运营/业务', 'shore_based', 'A-重点关注',
    5, 96,
    '宁波市', '本科及以上', 8000, 9999, '5人', '节假日福利、国有企业、带薪年假、工作服装、高温补贴',
    '2026-04-28 15:31:59', 1, 0
);
INSERT INTO career_employers
(source_employer_id, canonical_name, raw_name, company_size, source, first_seen_at, last_seen_at)
SELECT
'dfbbff41-bb9e-af2e-f4ac-6f19dc2a3f06', '江苏长扬船务有限公司', '江苏长扬船务有限公司', '50-99人', 'whut', '2026-08-14 15:52:23', '2026-08-14 15:52:23'
WHERE NOT EXISTS (
    SELECT 1 FROM career_employers
    WHERE source='whut' AND source_employer_id='dfbbff41-bb9e-af2e-f4ac-6f19dc2a3f06'
);
UPDATE career_employers
SET canonical_name='江苏长扬船务有限公司',
    raw_name='江苏长扬船务有限公司',
    company_size='50-99人',
    last_seen_at='2026-08-14 15:52:23',
    updated_at=CURRENT_TIMESTAMP
WHERE source='whut' AND source_employer_id='dfbbff41-bb9e-af2e-f4ac-6f19dc2a3f06';
INSERT INTO career_job_postings (
    source, source_job_id, source_employer_id,
    employer_name, job_title,
    target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    province, city, headcount, education,
    salary_min, salary_max, company_size, benefits,
    publish_time,
    school_name, school_platform_listed, on_campus_verified,
    market_reason, personal_fit_reason,
    first_seen_at, last_seen_at, is_active
) VALUES (
    'whut', '3a60ed64-5ef7-fa03-86f7-7287fd0a7f4a', 'dfbbff41-bb9e-af2e-f4ac-6f19dc2a3f06',
    '江苏长扬船务有限公司', '海运商务',
    '航运运营/经营', 'shore_based', 'A-重点关注',
    9, 94,
    NULL, '南京市', '2人', '本科及以上',
    10000, 14999, '50-99人', '节假日福利、六险一金双休、五星办公环境、国内外旅游、包食宿',
    '2026-04-28 11:07:02',
    '武汉理工大学', 1, 0,
    '岗位:海运 | 公司:船务', '核心目标:航运运营/经营 | 学历门槛可匹配 | 薪资区间与目标有交集',
    '2026-08-14 15:52:23', '2026-08-14 15:52:23', 1
)
ON CONFLICT(source, source_job_id) DO UPDATE SET
    source_employer_id=excluded.source_employer_id,
    employer_name=excluded.employer_name,
    job_title=excluded.job_title,
    target_track=excluded.target_track,
    job_nature=excluded.job_nature,
    recommendation=excluded.recommendation,
    market_relevance_score=excluded.market_relevance_score,
    personal_fit_score=excluded.personal_fit_score,
    province=excluded.province,
    city=excluded.city,
    headcount=excluded.headcount,
    education=excluded.education,
    salary_min=excluded.salary_min,
    salary_max=excluded.salary_max,
    company_size=excluded.company_size,
    benefits=excluded.benefits,
    publish_time=excluded.publish_time,
    school_name=excluded.school_name,
    school_platform_listed=excluded.school_platform_listed,
    on_campus_verified=excluded.on_campus_verified,
    market_reason=excluded.market_reason,
    personal_fit_reason=excluded.personal_fit_reason,
    last_seen_at=excluded.last_seen_at,
    is_active=1,
    updated_at=CURRENT_TIMESTAMP;
INSERT INTO career_job_snapshots (
    source, source_job_id, snapshot_time,
    employer_name, job_title, target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    city, education, salary_min, salary_max, headcount, benefits,
    publish_time, school_platform_listed, on_campus_verified
) VALUES (
    'whut', '3a60ed64-5ef7-fa03-86f7-7287fd0a7f4a', '2026-08-14 15:52:23',
    '江苏长扬船务有限公司', '海运商务', '航运运营/经营', 'shore_based', 'A-重点关注',
    9, 94,
    '南京市', '本科及以上', 10000, 14999, '2人', '节假日福利、六险一金双休、五星办公环境、国内外旅游、包食宿',
    '2026-04-28 11:07:02', 1, 0
);
INSERT INTO career_employers
(source_employer_id, canonical_name, raw_name, company_size, source, first_seen_at, last_seen_at)
SELECT
'bbe4e453-ea47-7180-9dc0-74f2480fc71d', '钦实集团有限公司', '钦实集团有限公司', '1000人以上', 'whut', '2026-08-14 15:52:23', '2026-08-14 15:52:23'
WHERE NOT EXISTS (
    SELECT 1 FROM career_employers
    WHERE source='whut' AND source_employer_id='bbe4e453-ea47-7180-9dc0-74f2480fc71d'
);
UPDATE career_employers
SET canonical_name='钦实集团有限公司',
    raw_name='钦实集团有限公司',
    company_size='1000人以上',
    last_seen_at='2026-08-14 15:52:23',
    updated_at=CURRENT_TIMESTAMP
WHERE source='whut' AND source_employer_id='bbe4e453-ea47-7180-9dc0-74f2480fc71d';
INSERT INTO career_job_postings (
    source, source_job_id, source_employer_id,
    employer_name, job_title,
    target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    province, city, headcount, education,
    salary_min, salary_max, company_size, benefits,
    publish_time,
    school_name, school_platform_listed, on_campus_verified,
    market_reason, personal_fit_reason,
    first_seen_at, last_seen_at, is_active
) VALUES (
    'whut', 'b433da1c-9624-0128-2ddf-ef957f7bd979', 'bbe4e453-ea47-7180-9dc0-74f2480fc71d',
    '钦实集团有限公司', '航运调度/商务/运营',
    '航运运营/经营', 'shore_based', 'A-重点关注',
    9, 94,
    NULL, '九江市', '2人', '本科及以上',
    8000, 9999, '1000人以上', '五险一金 ',
    '2026-04-06 13:56:14',
    '武汉理工大学', 1, 0,
    '岗位:航运 | 岗位广义:运营 | 岗位广义:调度', '核心目标:航运运营/经营 | 学历门槛可匹配 | 薪资区间与目标有交集',
    '2026-08-14 15:52:23', '2026-08-14 15:52:23', 1
)
ON CONFLICT(source, source_job_id) DO UPDATE SET
    source_employer_id=excluded.source_employer_id,
    employer_name=excluded.employer_name,
    job_title=excluded.job_title,
    target_track=excluded.target_track,
    job_nature=excluded.job_nature,
    recommendation=excluded.recommendation,
    market_relevance_score=excluded.market_relevance_score,
    personal_fit_score=excluded.personal_fit_score,
    province=excluded.province,
    city=excluded.city,
    headcount=excluded.headcount,
    education=excluded.education,
    salary_min=excluded.salary_min,
    salary_max=excluded.salary_max,
    company_size=excluded.company_size,
    benefits=excluded.benefits,
    publish_time=excluded.publish_time,
    school_name=excluded.school_name,
    school_platform_listed=excluded.school_platform_listed,
    on_campus_verified=excluded.on_campus_verified,
    market_reason=excluded.market_reason,
    personal_fit_reason=excluded.personal_fit_reason,
    last_seen_at=excluded.last_seen_at,
    is_active=1,
    updated_at=CURRENT_TIMESTAMP;
INSERT INTO career_job_snapshots (
    source, source_job_id, snapshot_time,
    employer_name, job_title, target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    city, education, salary_min, salary_max, headcount, benefits,
    publish_time, school_platform_listed, on_campus_verified
) VALUES (
    'whut', 'b433da1c-9624-0128-2ddf-ef957f7bd979', '2026-08-14 15:52:23',
    '钦实集团有限公司', '航运调度/商务/运营', '航运运营/经营', 'shore_based', 'A-重点关注',
    9, 94,
    '九江市', '本科及以上', 8000, 9999, '2人', '五险一金 ',
    '2026-04-06 13:56:14', 1, 0
);
INSERT INTO career_employers
(source_employer_id, canonical_name, raw_name, company_size, source, first_seen_at, last_seen_at)
SELECT
'5d8618fe-4851-3924-ef6c-436094b5899b', '上港集团九江港务有限公司', '上港集团九江港务有限公司', '100-499人', 'whut', '2026-08-14 15:52:23', '2026-08-14 15:52:23'
WHERE NOT EXISTS (
    SELECT 1 FROM career_employers
    WHERE source='whut' AND source_employer_id='5d8618fe-4851-3924-ef6c-436094b5899b'
);
UPDATE career_employers
SET canonical_name='上港集团九江港务有限公司',
    raw_name='上港集团九江港务有限公司',
    company_size='100-499人',
    last_seen_at='2026-08-14 15:52:23',
    updated_at=CURRENT_TIMESTAMP
WHERE source='whut' AND source_employer_id='5d8618fe-4851-3924-ef6c-436094b5899b';
INSERT INTO career_job_postings (
    source, source_job_id, source_employer_id,
    employer_name, job_title,
    target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    province, city, headcount, education,
    salary_min, salary_max, company_size, benefits,
    publish_time,
    school_name, school_platform_listed, on_campus_verified,
    market_reason, personal_fit_reason,
    first_seen_at, last_seen_at, is_active
) VALUES (
    'whut', '32563103-ce99-fd73-3f58-4c886c0a135f', '5d8618fe-4851-3924-ef6c-436094b5899b',
    '上港集团九江港务有限公司', '管培生（市场业务）',
    '港口运营/业务', 'shore_based', 'A-重点关注',
    8, 94,
    NULL, '九江市', '1人', '本科及以上',
    8000, 9999, '100-499人', '节假日福利、公司福利、工龄工资、高温补贴、无责任底薪',
    '2026-04-03 08:29:18',
    '武汉理工大学', 1, 0,
    '公司:港务 | 公司:上港', '核心目标:港口运营/业务 | 学历门槛可匹配 | 薪资区间与目标有交集 | 平台/行业资源加分',
    '2026-08-14 15:52:23', '2026-08-14 15:52:23', 1
)
ON CONFLICT(source, source_job_id) DO UPDATE SET
    source_employer_id=excluded.source_employer_id,
    employer_name=excluded.employer_name,
    job_title=excluded.job_title,
    target_track=excluded.target_track,
    job_nature=excluded.job_nature,
    recommendation=excluded.recommendation,
    market_relevance_score=excluded.market_relevance_score,
    personal_fit_score=excluded.personal_fit_score,
    province=excluded.province,
    city=excluded.city,
    headcount=excluded.headcount,
    education=excluded.education,
    salary_min=excluded.salary_min,
    salary_max=excluded.salary_max,
    company_size=excluded.company_size,
    benefits=excluded.benefits,
    publish_time=excluded.publish_time,
    school_name=excluded.school_name,
    school_platform_listed=excluded.school_platform_listed,
    on_campus_verified=excluded.on_campus_verified,
    market_reason=excluded.market_reason,
    personal_fit_reason=excluded.personal_fit_reason,
    last_seen_at=excluded.last_seen_at,
    is_active=1,
    updated_at=CURRENT_TIMESTAMP;
INSERT INTO career_job_snapshots (
    source, source_job_id, snapshot_time,
    employer_name, job_title, target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    city, education, salary_min, salary_max, headcount, benefits,
    publish_time, school_platform_listed, on_campus_verified
) VALUES (
    'whut', '32563103-ce99-fd73-3f58-4c886c0a135f', '2026-08-14 15:52:23',
    '上港集团九江港务有限公司', '管培生（市场业务）', '港口运营/业务', 'shore_based', 'A-重点关注',
    8, 94,
    '九江市', '本科及以上', 8000, 9999, '1人', '节假日福利、公司福利、工龄工资、高温补贴、无责任底薪',
    '2026-04-03 08:29:18', 1, 0
);
INSERT INTO career_employers
(source_employer_id, canonical_name, raw_name, company_size, source, first_seen_at, last_seen_at)
SELECT
'd8241bfc-ac92-caa0-64de-8122d011c21b', '江苏港口集装箱集团有限公司', '江苏港口集装箱集团有限公司', '500-999人', 'whut', '2026-08-14 15:52:23', '2026-08-14 15:52:23'
WHERE NOT EXISTS (
    SELECT 1 FROM career_employers
    WHERE source='whut' AND source_employer_id='d8241bfc-ac92-caa0-64de-8122d011c21b'
);
UPDATE career_employers
SET canonical_name='江苏港口集装箱集团有限公司',
    raw_name='江苏港口集装箱集团有限公司',
    company_size='500-999人',
    last_seen_at='2026-08-14 15:52:23',
    updated_at=CURRENT_TIMESTAMP
WHERE source='whut' AND source_employer_id='d8241bfc-ac92-caa0-64de-8122d011c21b';
INSERT INTO career_job_postings (
    source, source_job_id, source_employer_id,
    employer_name, job_title,
    target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    province, city, headcount, education,
    salary_min, salary_max, company_size, benefits,
    publish_time,
    school_name, school_platform_listed, on_campus_verified,
    market_reason, personal_fit_reason,
    first_seen_at, last_seen_at, is_active
) VALUES (
    'whut', '2a2d2dec-82b7-e075-752e-195ebf90574e', 'd8241bfc-ac92-caa0-64de-8122d011c21b',
    '江苏港口集装箱集团有限公司', '市场业务岗',
    '港口运营/业务', 'shore_based', 'A-重点关注',
    8, 94,
    NULL, '苏州市', '2人', '本科及以上',
    6000, 7999, '500-999人', '出差补贴、节假日福利、公司福利、七险一金、高温补贴',
    '2026-03-31 16:06:29',
    '武汉理工大学', 1, 0,
    '公司:港口 | 公司:集装箱', '核心目标:港口运营/业务 | 学历门槛可匹配 | 薪资区间与目标有交集 | 平台/行业资源加分',
    '2026-08-14 15:52:23', '2026-08-14 15:52:23', 1
)
ON CONFLICT(source, source_job_id) DO UPDATE SET
    source_employer_id=excluded.source_employer_id,
    employer_name=excluded.employer_name,
    job_title=excluded.job_title,
    target_track=excluded.target_track,
    job_nature=excluded.job_nature,
    recommendation=excluded.recommendation,
    market_relevance_score=excluded.market_relevance_score,
    personal_fit_score=excluded.personal_fit_score,
    province=excluded.province,
    city=excluded.city,
    headcount=excluded.headcount,
    education=excluded.education,
    salary_min=excluded.salary_min,
    salary_max=excluded.salary_max,
    company_size=excluded.company_size,
    benefits=excluded.benefits,
    publish_time=excluded.publish_time,
    school_name=excluded.school_name,
    school_platform_listed=excluded.school_platform_listed,
    on_campus_verified=excluded.on_campus_verified,
    market_reason=excluded.market_reason,
    personal_fit_reason=excluded.personal_fit_reason,
    last_seen_at=excluded.last_seen_at,
    is_active=1,
    updated_at=CURRENT_TIMESTAMP;
INSERT INTO career_job_snapshots (
    source, source_job_id, snapshot_time,
    employer_name, job_title, target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    city, education, salary_min, salary_max, headcount, benefits,
    publish_time, school_platform_listed, on_campus_verified
) VALUES (
    'whut', '2a2d2dec-82b7-e075-752e-195ebf90574e', '2026-08-14 15:52:23',
    '江苏港口集装箱集团有限公司', '市场业务岗', '港口运营/业务', 'shore_based', 'A-重点关注',
    8, 94,
    '苏州市', '本科及以上', 6000, 7999, '2人', '出差补贴、节假日福利、公司福利、七险一金、高温补贴',
    '2026-03-31 16:06:29', 1, 0
);
INSERT INTO career_employers
(source_employer_id, canonical_name, raw_name, company_size, source, first_seen_at, last_seen_at)
SELECT
'cac884ee-f79f-0700-c67b-cc81c96d1b30', '宁德港务集团有限公司', '宁德港务集团有限公司', '100-499人', 'whut', '2026-08-14 15:52:23', '2026-08-14 15:52:23'
WHERE NOT EXISTS (
    SELECT 1 FROM career_employers
    WHERE source='whut' AND source_employer_id='cac884ee-f79f-0700-c67b-cc81c96d1b30'
);
UPDATE career_employers
SET canonical_name='宁德港务集团有限公司',
    raw_name='宁德港务集团有限公司',
    company_size='100-499人',
    last_seen_at='2026-08-14 15:52:23',
    updated_at=CURRENT_TIMESTAMP
WHERE source='whut' AND source_employer_id='cac884ee-f79f-0700-c67b-cc81c96d1b30';
INSERT INTO career_job_postings (
    source, source_job_id, source_employer_id,
    employer_name, job_title,
    target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    province, city, headcount, education,
    salary_min, salary_max, company_size, benefits,
    publish_time,
    school_name, school_platform_listed, on_campus_verified,
    market_reason, personal_fit_reason,
    first_seen_at, last_seen_at, is_active
) VALUES (
    'whut', '1fb780fe-95ab-d3f4-be65-971817396088', 'cac884ee-f79f-0700-c67b-cc81c96d1b30',
    '宁德港务集团有限公司', '调度员',
    '港口运营/业务', 'shore_based', 'A-重点关注',
    6, 94,
    NULL, '宁德市', '5人', '本科及以上',
    8000, 9999, '100-499人', '六险一金、公司福利、高温补贴、包食宿',
    '2026-04-02 12:12:25',
    '武汉理工大学', 1, 0,
    '岗位广义:调度 | 公司:港务', '核心目标:港口运营/业务 | 学历门槛可匹配 | 薪资区间与目标有交集 | 平台/行业资源加分',
    '2026-08-14 15:52:23', '2026-08-14 15:52:23', 1
)
ON CONFLICT(source, source_job_id) DO UPDATE SET
    source_employer_id=excluded.source_employer_id,
    employer_name=excluded.employer_name,
    job_title=excluded.job_title,
    target_track=excluded.target_track,
    job_nature=excluded.job_nature,
    recommendation=excluded.recommendation,
    market_relevance_score=excluded.market_relevance_score,
    personal_fit_score=excluded.personal_fit_score,
    province=excluded.province,
    city=excluded.city,
    headcount=excluded.headcount,
    education=excluded.education,
    salary_min=excluded.salary_min,
    salary_max=excluded.salary_max,
    company_size=excluded.company_size,
    benefits=excluded.benefits,
    publish_time=excluded.publish_time,
    school_name=excluded.school_name,
    school_platform_listed=excluded.school_platform_listed,
    on_campus_verified=excluded.on_campus_verified,
    market_reason=excluded.market_reason,
    personal_fit_reason=excluded.personal_fit_reason,
    last_seen_at=excluded.last_seen_at,
    is_active=1,
    updated_at=CURRENT_TIMESTAMP;
INSERT INTO career_job_snapshots (
    source, source_job_id, snapshot_time,
    employer_name, job_title, target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    city, education, salary_min, salary_max, headcount, benefits,
    publish_time, school_platform_listed, on_campus_verified
) VALUES (
    'whut', '1fb780fe-95ab-d3f4-be65-971817396088', '2026-08-14 15:52:23',
    '宁德港务集团有限公司', '调度员', '港口运营/业务', 'shore_based', 'A-重点关注',
    6, 94,
    '宁德市', '本科及以上', 8000, 9999, '5人', '六险一金、公司福利、高温补贴、包食宿',
    '2026-04-02 12:12:25', 1, 0
);
INSERT INTO career_employers
(source_employer_id, canonical_name, raw_name, company_size, source, first_seen_at, last_seen_at)
SELECT
'45facb29-c59a-ec2c-5f0d-00cd24e483a3', '江苏新合路航运有限公司', '江苏新合路航运有限公司', '1-49人', 'whut', '2026-08-14 15:52:23', '2026-08-14 15:52:23'
WHERE NOT EXISTS (
    SELECT 1 FROM career_employers
    WHERE source='whut' AND source_employer_id='45facb29-c59a-ec2c-5f0d-00cd24e483a3'
);
UPDATE career_employers
SET canonical_name='江苏新合路航运有限公司',
    raw_name='江苏新合路航运有限公司',
    company_size='1-49人',
    last_seen_at='2026-08-14 15:52:23',
    updated_at=CURRENT_TIMESTAMP
WHERE source='whut' AND source_employer_id='45facb29-c59a-ec2c-5f0d-00cd24e483a3';
INSERT INTO career_job_postings (
    source, source_job_id, source_employer_id,
    employer_name, job_title,
    target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    province, city, headcount, education,
    salary_min, salary_max, company_size, benefits,
    publish_time,
    school_name, school_platform_listed, on_campus_verified,
    market_reason, personal_fit_reason,
    first_seen_at, last_seen_at, is_active
) VALUES (
    'whut', 'b434677e-cbff-7bea-29a7-bc0c1856c7de', '45facb29-c59a-ec2c-5f0d-00cd24e483a3',
    '江苏新合路航运有限公司', '商务',
    '航运运营/经营', 'shore_based', 'A-重点关注',
    4, 94,
    NULL, NULL, '1人', '本科及以上',
    10000, 14999, '1-49人', '节假日福利、公司福利、七险一金、高温补贴、租房补贴',
    '2026-04-02 12:12:25',
    '武汉理工大学', 1, 0,
    '公司:航运', '核心目标:航运运营/经营 | 学历门槛可匹配 | 薪资区间与目标有交集',
    '2026-08-14 15:52:23', '2026-08-14 15:52:23', 1
)
ON CONFLICT(source, source_job_id) DO UPDATE SET
    source_employer_id=excluded.source_employer_id,
    employer_name=excluded.employer_name,
    job_title=excluded.job_title,
    target_track=excluded.target_track,
    job_nature=excluded.job_nature,
    recommendation=excluded.recommendation,
    market_relevance_score=excluded.market_relevance_score,
    personal_fit_score=excluded.personal_fit_score,
    province=excluded.province,
    city=excluded.city,
    headcount=excluded.headcount,
    education=excluded.education,
    salary_min=excluded.salary_min,
    salary_max=excluded.salary_max,
    company_size=excluded.company_size,
    benefits=excluded.benefits,
    publish_time=excluded.publish_time,
    school_name=excluded.school_name,
    school_platform_listed=excluded.school_platform_listed,
    on_campus_verified=excluded.on_campus_verified,
    market_reason=excluded.market_reason,
    personal_fit_reason=excluded.personal_fit_reason,
    last_seen_at=excluded.last_seen_at,
    is_active=1,
    updated_at=CURRENT_TIMESTAMP;
INSERT INTO career_job_snapshots (
    source, source_job_id, snapshot_time,
    employer_name, job_title, target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    city, education, salary_min, salary_max, headcount, benefits,
    publish_time, school_platform_listed, on_campus_verified
) VALUES (
    'whut', 'b434677e-cbff-7bea-29a7-bc0c1856c7de', '2026-08-14 15:52:23',
    '江苏新合路航运有限公司', '商务', '航运运营/经营', 'shore_based', 'A-重点关注',
    4, 94,
    NULL, '本科及以上', 10000, 14999, '1人', '节假日福利、公司福利、七险一金、高温补贴、租房补贴',
    '2026-04-02 12:12:25', 1, 0
);
INSERT INTO career_employers
(source_employer_id, canonical_name, raw_name, company_size, source, first_seen_at, last_seen_at)
SELECT
'603341cc-f654-2a37-0287-06aed32f32b8', '南通通海港口有限公司', '南通通海港口有限公司', '100-499人', 'whut', '2026-08-14 15:52:23', '2026-08-14 15:52:23'
WHERE NOT EXISTS (
    SELECT 1 FROM career_employers
    WHERE source='whut' AND source_employer_id='603341cc-f654-2a37-0287-06aed32f32b8'
);
UPDATE career_employers
SET canonical_name='南通通海港口有限公司',
    raw_name='南通通海港口有限公司',
    company_size='100-499人',
    last_seen_at='2026-08-14 15:52:23',
    updated_at=CURRENT_TIMESTAMP
WHERE source='whut' AND source_employer_id='603341cc-f654-2a37-0287-06aed32f32b8';
INSERT INTO career_job_postings (
    source, source_job_id, source_employer_id,
    employer_name, job_title,
    target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    province, city, headcount, education,
    salary_min, salary_max, company_size, benefits,
    publish_time,
    school_name, school_platform_listed, on_campus_verified,
    market_reason, personal_fit_reason,
    first_seen_at, last_seen_at, is_active
) VALUES (
    'whut', '4c13a29c-e2ee-cae2-714d-c6e67195df84', '603341cc-f654-2a37-0287-06aed32f32b8',
    '南通通海港口有限公司', '码头运营管理岗',
    '港口运营/业务', 'shore_based', 'A-重点关注',
    12, 94,
    NULL, '南通市', '4人', '本科及以上',
    6000, 7999, '100-499人', '节假日福利、带薪年假、公司福利、年底十三薪、高温补贴',
    '2026-04-07 17:27:35',
    '武汉理工大学', 1, 0,
    '岗位:码头 | 岗位广义:运营 | 公司:港口 | 类别:生产和运输设备操作人员', '核心目标:港口运营/业务 | 学历门槛可匹配 | 薪资区间与目标有交集 | 平台/行业资源加分',
    '2026-08-14 15:52:23', '2026-08-14 15:52:23', 1
)
ON CONFLICT(source, source_job_id) DO UPDATE SET
    source_employer_id=excluded.source_employer_id,
    employer_name=excluded.employer_name,
    job_title=excluded.job_title,
    target_track=excluded.target_track,
    job_nature=excluded.job_nature,
    recommendation=excluded.recommendation,
    market_relevance_score=excluded.market_relevance_score,
    personal_fit_score=excluded.personal_fit_score,
    province=excluded.province,
    city=excluded.city,
    headcount=excluded.headcount,
    education=excluded.education,
    salary_min=excluded.salary_min,
    salary_max=excluded.salary_max,
    company_size=excluded.company_size,
    benefits=excluded.benefits,
    publish_time=excluded.publish_time,
    school_name=excluded.school_name,
    school_platform_listed=excluded.school_platform_listed,
    on_campus_verified=excluded.on_campus_verified,
    market_reason=excluded.market_reason,
    personal_fit_reason=excluded.personal_fit_reason,
    last_seen_at=excluded.last_seen_at,
    is_active=1,
    updated_at=CURRENT_TIMESTAMP;
INSERT INTO career_job_snapshots (
    source, source_job_id, snapshot_time,
    employer_name, job_title, target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    city, education, salary_min, salary_max, headcount, benefits,
    publish_time, school_platform_listed, on_campus_verified
) VALUES (
    'whut', '4c13a29c-e2ee-cae2-714d-c6e67195df84', '2026-08-14 15:52:23',
    '南通通海港口有限公司', '码头运营管理岗', '港口运营/业务', 'shore_based', 'A-重点关注',
    12, 94,
    '南通市', '本科及以上', 6000, 7999, '4人', '节假日福利、带薪年假、公司福利、年底十三薪、高温补贴',
    '2026-04-07 17:27:35', 1, 0
);
INSERT INTO career_employers
(source_employer_id, canonical_name, raw_name, company_size, source, first_seen_at, last_seen_at)
SELECT
'dfbbff41-bb9e-af2e-f4ac-6f19dc2a3f06', '江苏长扬船务有限公司', '江苏长扬船务有限公司', '50-99人', 'whut', '2026-08-14 15:52:23', '2026-08-14 15:52:23'
WHERE NOT EXISTS (
    SELECT 1 FROM career_employers
    WHERE source='whut' AND source_employer_id='dfbbff41-bb9e-af2e-f4ac-6f19dc2a3f06'
);
UPDATE career_employers
SET canonical_name='江苏长扬船务有限公司',
    raw_name='江苏长扬船务有限公司',
    company_size='50-99人',
    last_seen_at='2026-08-14 15:52:23',
    updated_at=CURRENT_TIMESTAMP
WHERE source='whut' AND source_employer_id='dfbbff41-bb9e-af2e-f4ac-6f19dc2a3f06';
INSERT INTO career_job_postings (
    source, source_job_id, source_employer_id,
    employer_name, job_title,
    target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    province, city, headcount, education,
    salary_min, salary_max, company_size, benefits,
    publish_time,
    school_name, school_platform_listed, on_campus_verified,
    market_reason, personal_fit_reason,
    first_seen_at, last_seen_at, is_active
) VALUES (
    'whut', '4aafc63a-ce6e-5c97-7bb2-386ba1efe291', 'dfbbff41-bb9e-af2e-f4ac-6f19dc2a3f06',
    '江苏长扬船务有限公司', '海运经理',
    '航运运营/经营', 'shore_based', 'A-重点关注',
    10, 94,
    NULL, '南京市', '2人', '本科及以上',
    10000, 14999, '50-99人', '节假日福利、六险一金双休、五星办公环境、国内外旅游、包食宿',
    '2026-04-28 11:05:46',
    '武汉理工大学', 1, 0,
    '岗位:海运 | 公司:船务 | 类别:其他专业技术人员', '核心目标:航运运营/经营 | 学历门槛可匹配 | 薪资区间与目标有交集',
    '2026-08-14 15:52:23', '2026-08-14 15:52:23', 1
)
ON CONFLICT(source, source_job_id) DO UPDATE SET
    source_employer_id=excluded.source_employer_id,
    employer_name=excluded.employer_name,
    job_title=excluded.job_title,
    target_track=excluded.target_track,
    job_nature=excluded.job_nature,
    recommendation=excluded.recommendation,
    market_relevance_score=excluded.market_relevance_score,
    personal_fit_score=excluded.personal_fit_score,
    province=excluded.province,
    city=excluded.city,
    headcount=excluded.headcount,
    education=excluded.education,
    salary_min=excluded.salary_min,
    salary_max=excluded.salary_max,
    company_size=excluded.company_size,
    benefits=excluded.benefits,
    publish_time=excluded.publish_time,
    school_name=excluded.school_name,
    school_platform_listed=excluded.school_platform_listed,
    on_campus_verified=excluded.on_campus_verified,
    market_reason=excluded.market_reason,
    personal_fit_reason=excluded.personal_fit_reason,
    last_seen_at=excluded.last_seen_at,
    is_active=1,
    updated_at=CURRENT_TIMESTAMP;
INSERT INTO career_job_snapshots (
    source, source_job_id, snapshot_time,
    employer_name, job_title, target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    city, education, salary_min, salary_max, headcount, benefits,
    publish_time, school_platform_listed, on_campus_verified
) VALUES (
    'whut', '4aafc63a-ce6e-5c97-7bb2-386ba1efe291', '2026-08-14 15:52:23',
    '江苏长扬船务有限公司', '海运经理', '航运运营/经营', 'shore_based', 'A-重点关注',
    10, 94,
    '南京市', '本科及以上', 10000, 14999, '2人', '节假日福利、六险一金双休、五星办公环境、国内外旅游、包食宿',
    '2026-04-28 11:05:46', 1, 0
);
INSERT INTO career_employers
(source_employer_id, canonical_name, raw_name, company_size, source, first_seen_at, last_seen_at)
SELECT
'5e42fc8c-c906-d7a7-778c-b008e3e8b8b5', '上海津洋航运经纪有限公司', '上海津洋航运经纪有限公司', '1-49人', 'whut', '2026-08-14 15:52:23', '2026-08-14 15:52:23'
WHERE NOT EXISTS (
    SELECT 1 FROM career_employers
    WHERE source='whut' AND source_employer_id='5e42fc8c-c906-d7a7-778c-b008e3e8b8b5'
);
UPDATE career_employers
SET canonical_name='上海津洋航运经纪有限公司',
    raw_name='上海津洋航运经纪有限公司',
    company_size='1-49人',
    last_seen_at='2026-08-14 15:52:23',
    updated_at=CURRENT_TIMESTAMP
WHERE source='whut' AND source_employer_id='5e42fc8c-c906-d7a7-778c-b008e3e8b8b5';
INSERT INTO career_job_postings (
    source, source_job_id, source_employer_id,
    employer_name, job_title,
    target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    province, city, headcount, education,
    salary_min, salary_max, company_size, benefits,
    publish_time,
    school_name, school_platform_listed, on_campus_verified,
    market_reason, personal_fit_reason,
    first_seen_at, last_seen_at, is_active
) VALUES (
    'whut', '9d5562bf-d8be-253d-6028-54198b606613', '5e42fc8c-c906-d7a7-778c-b008e3e8b8b5',
    '上海津洋航运经纪有限公司', '租船操作专员（CharteringOperator',
    '航运运营/经营', 'shore_based', 'A-重点关注',
    10, 94,
    NULL, NULL, '5人', '本科及以上',
    8000, 9999, '1-49人', '五险一金、一线城市',
    '2026-04-21 22:16:11',
    '武汉理工大学', 1, 0,
    '岗位:租船 | 公司:航运 | 类别:生产和运输设备操作人员', '核心目标:航运运营/经营 | 学历门槛可匹配 | 薪资区间与目标有交集',
    '2026-08-14 15:52:23', '2026-08-14 15:52:23', 1
)
ON CONFLICT(source, source_job_id) DO UPDATE SET
    source_employer_id=excluded.source_employer_id,
    employer_name=excluded.employer_name,
    job_title=excluded.job_title,
    target_track=excluded.target_track,
    job_nature=excluded.job_nature,
    recommendation=excluded.recommendation,
    market_relevance_score=excluded.market_relevance_score,
    personal_fit_score=excluded.personal_fit_score,
    province=excluded.province,
    city=excluded.city,
    headcount=excluded.headcount,
    education=excluded.education,
    salary_min=excluded.salary_min,
    salary_max=excluded.salary_max,
    company_size=excluded.company_size,
    benefits=excluded.benefits,
    publish_time=excluded.publish_time,
    school_name=excluded.school_name,
    school_platform_listed=excluded.school_platform_listed,
    on_campus_verified=excluded.on_campus_verified,
    market_reason=excluded.market_reason,
    personal_fit_reason=excluded.personal_fit_reason,
    last_seen_at=excluded.last_seen_at,
    is_active=1,
    updated_at=CURRENT_TIMESTAMP;
INSERT INTO career_job_snapshots (
    source, source_job_id, snapshot_time,
    employer_name, job_title, target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    city, education, salary_min, salary_max, headcount, benefits,
    publish_time, school_platform_listed, on_campus_verified
) VALUES (
    'whut', '9d5562bf-d8be-253d-6028-54198b606613', '2026-08-14 15:52:23',
    '上海津洋航运经纪有限公司', '租船操作专员（CharteringOperator', '航运运营/经营', 'shore_based', 'A-重点关注',
    10, 94,
    NULL, '本科及以上', 8000, 9999, '5人', '五险一金、一线城市',
    '2026-04-21 22:16:11', 1, 0
);
INSERT INTO career_employers
(source_employer_id, canonical_name, raw_name, company_size, source, first_seen_at, last_seen_at)
SELECT
'50d2b25b-0f8f-a15a-0040-b2b948d80793', '信风（宁波）海运物流有限公司', '信风（宁波）海运物流有限公司', '500-999人', 'whut', '2026-08-14 15:52:23', '2026-08-14 15:52:23'
WHERE NOT EXISTS (
    SELECT 1 FROM career_employers
    WHERE source='whut' AND source_employer_id='50d2b25b-0f8f-a15a-0040-b2b948d80793'
);
UPDATE career_employers
SET canonical_name='信风（宁波）海运物流有限公司',
    raw_name='信风（宁波）海运物流有限公司',
    company_size='500-999人',
    last_seen_at='2026-08-14 15:52:23',
    updated_at=CURRENT_TIMESTAMP
WHERE source='whut' AND source_employer_id='50d2b25b-0f8f-a15a-0040-b2b948d80793';
INSERT INTO career_job_postings (
    source, source_job_id, source_employer_id,
    employer_name, job_title,
    target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    province, city, headcount, education,
    salary_min, salary_max, company_size, benefits,
    publish_time,
    school_name, school_platform_listed, on_campus_verified,
    market_reason, personal_fit_reason,
    first_seen_at, last_seen_at, is_active
) VALUES (
    'whut', 'b948acc7-207a-47e4-7f32-96b0baadcacb', '50d2b25b-0f8f-a15a-0040-b2b948d80793',
    '信风（宁波）海运物流有限公司', '航线运营管培生',
    '航运运营/经营', 'shore_based', 'A-重点关注',
    10, 94,
    NULL, '营口市', '10人', '本科及以上',
    10000, 14999, '500-999人', '岗位补贴、带薪探亲假、热点城市、无责任底薪、包食宿',
    '2026-04-02 12:12:26',
    '武汉理工大学', 1, 0,
    '岗位广义:运营 | 公司:海运 | 公司:物流', '核心目标:航运运营/经营 | 学历门槛可匹配 | 薪资区间与目标有交集',
    '2026-08-14 15:52:23', '2026-08-14 15:52:23', 1
)
ON CONFLICT(source, source_job_id) DO UPDATE SET
    source_employer_id=excluded.source_employer_id,
    employer_name=excluded.employer_name,
    job_title=excluded.job_title,
    target_track=excluded.target_track,
    job_nature=excluded.job_nature,
    recommendation=excluded.recommendation,
    market_relevance_score=excluded.market_relevance_score,
    personal_fit_score=excluded.personal_fit_score,
    province=excluded.province,
    city=excluded.city,
    headcount=excluded.headcount,
    education=excluded.education,
    salary_min=excluded.salary_min,
    salary_max=excluded.salary_max,
    company_size=excluded.company_size,
    benefits=excluded.benefits,
    publish_time=excluded.publish_time,
    school_name=excluded.school_name,
    school_platform_listed=excluded.school_platform_listed,
    on_campus_verified=excluded.on_campus_verified,
    market_reason=excluded.market_reason,
    personal_fit_reason=excluded.personal_fit_reason,
    last_seen_at=excluded.last_seen_at,
    is_active=1,
    updated_at=CURRENT_TIMESTAMP;
INSERT INTO career_job_snapshots (
    source, source_job_id, snapshot_time,
    employer_name, job_title, target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    city, education, salary_min, salary_max, headcount, benefits,
    publish_time, school_platform_listed, on_campus_verified
) VALUES (
    'whut', 'b948acc7-207a-47e4-7f32-96b0baadcacb', '2026-08-14 15:52:23',
    '信风（宁波）海运物流有限公司', '航线运营管培生', '航运运营/经营', 'shore_based', 'A-重点关注',
    10, 94,
    '营口市', '本科及以上', 10000, 14999, '10人', '岗位补贴、带薪探亲假、热点城市、无责任底薪、包食宿',
    '2026-04-02 12:12:26', 1, 0
);
INSERT INTO career_employers
(source_employer_id, canonical_name, raw_name, company_size, source, first_seen_at, last_seen_at)
SELECT
'50d2b25b-0f8f-a15a-0040-b2b948d80793', '信风（宁波）海运物流有限公司', '信风（宁波）海运物流有限公司', '500-999人', 'whut', '2026-08-14 15:52:23', '2026-08-14 15:52:23'
WHERE NOT EXISTS (
    SELECT 1 FROM career_employers
    WHERE source='whut' AND source_employer_id='50d2b25b-0f8f-a15a-0040-b2b948d80793'
);
UPDATE career_employers
SET canonical_name='信风（宁波）海运物流有限公司',
    raw_name='信风（宁波）海运物流有限公司',
    company_size='500-999人',
    last_seen_at='2026-08-14 15:52:23',
    updated_at=CURRENT_TIMESTAMP
WHERE source='whut' AND source_employer_id='50d2b25b-0f8f-a15a-0040-b2b948d80793';
INSERT INTO career_job_postings (
    source, source_job_id, source_employer_id,
    employer_name, job_title,
    target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    province, city, headcount, education,
    salary_min, salary_max, company_size, benefits,
    publish_time,
    school_name, school_platform_listed, on_campus_verified,
    market_reason, personal_fit_reason,
    first_seen_at, last_seen_at, is_active
) VALUES (
    'whut', '10e96f4f-dedc-3f7c-24fc-61a3d748fa9e', '50d2b25b-0f8f-a15a-0040-b2b948d80793',
    '信风（宁波）海运物流有限公司', '航线运营管培生',
    '航运运营/经营', 'shore_based', 'A-重点关注',
    10, 94,
    NULL, '营口市', '5人', '本科及以上',
    8000, 9999, '500-999人', '岗位补贴、带薪探亲假、热点城市、无责任底薪、包食宿',
    '2026-04-02 12:12:26',
    '武汉理工大学', 1, 0,
    '岗位广义:运营 | 公司:海运 | 公司:物流', '核心目标:航运运营/经营 | 学历门槛可匹配 | 薪资区间与目标有交集',
    '2026-08-14 15:52:23', '2026-08-14 15:52:23', 1
)
ON CONFLICT(source, source_job_id) DO UPDATE SET
    source_employer_id=excluded.source_employer_id,
    employer_name=excluded.employer_name,
    job_title=excluded.job_title,
    target_track=excluded.target_track,
    job_nature=excluded.job_nature,
    recommendation=excluded.recommendation,
    market_relevance_score=excluded.market_relevance_score,
    personal_fit_score=excluded.personal_fit_score,
    province=excluded.province,
    city=excluded.city,
    headcount=excluded.headcount,
    education=excluded.education,
    salary_min=excluded.salary_min,
    salary_max=excluded.salary_max,
    company_size=excluded.company_size,
    benefits=excluded.benefits,
    publish_time=excluded.publish_time,
    school_name=excluded.school_name,
    school_platform_listed=excluded.school_platform_listed,
    on_campus_verified=excluded.on_campus_verified,
    market_reason=excluded.market_reason,
    personal_fit_reason=excluded.personal_fit_reason,
    last_seen_at=excluded.last_seen_at,
    is_active=1,
    updated_at=CURRENT_TIMESTAMP;
INSERT INTO career_job_snapshots (
    source, source_job_id, snapshot_time,
    employer_name, job_title, target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    city, education, salary_min, salary_max, headcount, benefits,
    publish_time, school_platform_listed, on_campus_verified
) VALUES (
    'whut', '10e96f4f-dedc-3f7c-24fc-61a3d748fa9e', '2026-08-14 15:52:23',
    '信风（宁波）海运物流有限公司', '航线运营管培生', '航运运营/经营', 'shore_based', 'A-重点关注',
    10, 94,
    '营口市', '本科及以上', 8000, 9999, '5人', '岗位补贴、带薪探亲假、热点城市、无责任底薪、包食宿',
    '2026-04-02 12:12:26', 1, 0
);
INSERT INTO career_employers
(source_employer_id, canonical_name, raw_name, company_size, source, first_seen_at, last_seen_at)
SELECT
'd8241bfc-ac92-caa0-64de-8122d011c21b', '江苏港口集装箱集团有限公司', '江苏港口集装箱集团有限公司', '500-999人', 'whut', '2026-08-14 15:52:23', '2026-08-14 15:52:23'
WHERE NOT EXISTS (
    SELECT 1 FROM career_employers
    WHERE source='whut' AND source_employer_id='d8241bfc-ac92-caa0-64de-8122d011c21b'
);
UPDATE career_employers
SET canonical_name='江苏港口集装箱集团有限公司',
    raw_name='江苏港口集装箱集团有限公司',
    company_size='500-999人',
    last_seen_at='2026-08-14 15:52:23',
    updated_at=CURRENT_TIMESTAMP
WHERE source='whut' AND source_employer_id='d8241bfc-ac92-caa0-64de-8122d011c21b';
INSERT INTO career_job_postings (
    source, source_job_id, source_employer_id,
    employer_name, job_title,
    target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    province, city, headcount, education,
    salary_min, salary_max, company_size, benefits,
    publish_time,
    school_name, school_platform_listed, on_campus_verified,
    market_reason, personal_fit_reason,
    first_seen_at, last_seen_at, is_active
) VALUES (
    'whut', '1e62db31-0b9e-8237-c359-434dd21c536b', 'd8241bfc-ac92-caa0-64de-8122d011c21b',
    '江苏港口集装箱集团有限公司', '现场调度员',
    '港口运营/业务', 'shore_based', 'A-重点关注',
    10, 94,
    NULL, '苏州市', '2人', '本科及以上',
    6000, 7999, '500-999人', '出差补贴、节假日福利、七险一金、工龄工资、高温补贴',
    '2026-03-31 16:06:29',
    '武汉理工大学', 1, 0,
    '岗位广义:调度 | 公司:港口 | 公司:集装箱', '核心目标:港口运营/业务 | 学历门槛可匹配 | 薪资区间与目标有交集 | 平台/行业资源加分',
    '2026-08-14 15:52:23', '2026-08-14 15:52:23', 1
)
ON CONFLICT(source, source_job_id) DO UPDATE SET
    source_employer_id=excluded.source_employer_id,
    employer_name=excluded.employer_name,
    job_title=excluded.job_title,
    target_track=excluded.target_track,
    job_nature=excluded.job_nature,
    recommendation=excluded.recommendation,
    market_relevance_score=excluded.market_relevance_score,
    personal_fit_score=excluded.personal_fit_score,
    province=excluded.province,
    city=excluded.city,
    headcount=excluded.headcount,
    education=excluded.education,
    salary_min=excluded.salary_min,
    salary_max=excluded.salary_max,
    company_size=excluded.company_size,
    benefits=excluded.benefits,
    publish_time=excluded.publish_time,
    school_name=excluded.school_name,
    school_platform_listed=excluded.school_platform_listed,
    on_campus_verified=excluded.on_campus_verified,
    market_reason=excluded.market_reason,
    personal_fit_reason=excluded.personal_fit_reason,
    last_seen_at=excluded.last_seen_at,
    is_active=1,
    updated_at=CURRENT_TIMESTAMP;
INSERT INTO career_job_snapshots (
    source, source_job_id, snapshot_time,
    employer_name, job_title, target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    city, education, salary_min, salary_max, headcount, benefits,
    publish_time, school_platform_listed, on_campus_verified
) VALUES (
    'whut', '1e62db31-0b9e-8237-c359-434dd21c536b', '2026-08-14 15:52:23',
    '江苏港口集装箱集团有限公司', '现场调度员', '港口运营/业务', 'shore_based', 'A-重点关注',
    10, 94,
    '苏州市', '本科及以上', 6000, 7999, '2人', '出差补贴、节假日福利、七险一金、工龄工资、高温补贴',
    '2026-03-31 16:06:29', 1, 0
);
INSERT INTO career_employers
(source_employer_id, canonical_name, raw_name, company_size, source, first_seen_at, last_seen_at)
SELECT
'2f4eaac9-221f-845e-073a-59e605de1833', '启东中远海运海洋工程有限公司', '启东中远海运海洋工程有限公司', '1000人以上', 'whut', '2026-08-14 15:52:23', '2026-08-14 15:52:23'
WHERE NOT EXISTS (
    SELECT 1 FROM career_employers
    WHERE source='whut' AND source_employer_id='2f4eaac9-221f-845e-073a-59e605de1833'
);
UPDATE career_employers
SET canonical_name='启东中远海运海洋工程有限公司',
    raw_name='启东中远海运海洋工程有限公司',
    company_size='1000人以上',
    last_seen_at='2026-08-14 15:52:23',
    updated_at=CURRENT_TIMESTAMP
WHERE source='whut' AND source_employer_id='2f4eaac9-221f-845e-073a-59e605de1833';
INSERT INTO career_job_postings (
    source, source_job_id, source_employer_id,
    employer_name, job_title,
    target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    province, city, headcount, education,
    salary_min, salary_max, company_size, benefits,
    publish_time,
    school_name, school_platform_listed, on_campus_verified,
    market_reason, personal_fit_reason,
    first_seen_at, last_seen_at, is_active
) VALUES (
    'whut', 'a2abd745-fddf-5e1b-2afa-fec62c488553', '2f4eaac9-221f-845e-073a-59e605de1833',
    '启东中远海运海洋工程有限公司', '项目管理',
    '船厂/海工经营项目', 'shore_based', 'A-重点关注',
    9, 92,
    NULL, '南通市', '30人', '本科及以上',
    10000, 14999, '1000人以上', '节假日福利、六险一金、公司福利、工龄工资、高温补贴',
    '2026-04-07 17:27:36',
    '武汉理工大学', 1, 0,
    '公司:海运 | 公司:中远海运 | 类别:工程技术人员', '核心目标:船厂经营/项目 | 学历门槛可匹配 | 薪资区间与目标有交集 | 平台/行业资源加分',
    '2026-08-14 15:52:23', '2026-08-14 15:52:23', 1
)
ON CONFLICT(source, source_job_id) DO UPDATE SET
    source_employer_id=excluded.source_employer_id,
    employer_name=excluded.employer_name,
    job_title=excluded.job_title,
    target_track=excluded.target_track,
    job_nature=excluded.job_nature,
    recommendation=excluded.recommendation,
    market_relevance_score=excluded.market_relevance_score,
    personal_fit_score=excluded.personal_fit_score,
    province=excluded.province,
    city=excluded.city,
    headcount=excluded.headcount,
    education=excluded.education,
    salary_min=excluded.salary_min,
    salary_max=excluded.salary_max,
    company_size=excluded.company_size,
    benefits=excluded.benefits,
    publish_time=excluded.publish_time,
    school_name=excluded.school_name,
    school_platform_listed=excluded.school_platform_listed,
    on_campus_verified=excluded.on_campus_verified,
    market_reason=excluded.market_reason,
    personal_fit_reason=excluded.personal_fit_reason,
    last_seen_at=excluded.last_seen_at,
    is_active=1,
    updated_at=CURRENT_TIMESTAMP;
INSERT INTO career_job_snapshots (
    source, source_job_id, snapshot_time,
    employer_name, job_title, target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    city, education, salary_min, salary_max, headcount, benefits,
    publish_time, school_platform_listed, on_campus_verified
) VALUES (
    'whut', 'a2abd745-fddf-5e1b-2afa-fec62c488553', '2026-08-14 15:52:23',
    '启东中远海运海洋工程有限公司', '项目管理', '船厂/海工经营项目', 'shore_based', 'A-重点关注',
    9, 92,
    '南通市', '本科及以上', 10000, 14999, '30人', '节假日福利、六险一金、公司福利、工龄工资、高温补贴',
    '2026-04-07 17:27:36', 1, 0
);
INSERT INTO career_employers
(source_employer_id, canonical_name, raw_name, company_size, source, first_seen_at, last_seen_at)
SELECT
'caa6ac9f-28b8-441e-3224-4d78650fada3', '武汉泛和船舶管理有限公司', '武汉泛和船舶管理有限公司', '50-99人', 'whut', '2026-08-14 15:52:23', '2026-08-14 15:52:23'
WHERE NOT EXISTS (
    SELECT 1 FROM career_employers
    WHERE source='whut' AND source_employer_id='caa6ac9f-28b8-441e-3224-4d78650fada3'
);
UPDATE career_employers
SET canonical_name='武汉泛和船舶管理有限公司',
    raw_name='武汉泛和船舶管理有限公司',
    company_size='50-99人',
    last_seen_at='2026-08-14 15:52:23',
    updated_at=CURRENT_TIMESTAMP
WHERE source='whut' AND source_employer_id='caa6ac9f-28b8-441e-3224-4d78650fada3';
INSERT INTO career_job_postings (
    source, source_job_id, source_employer_id,
    employer_name, job_title,
    target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    province, city, headcount, education,
    salary_min, salary_max, company_size, benefits,
    publish_time,
    school_name, school_platform_listed, on_campus_verified,
    market_reason, personal_fit_reason,
    first_seen_at, last_seen_at, is_active
) VALUES (
    'whut', '76abe1af-c25c-228c-ac6e-c0b1aeb21e4f', 'caa6ac9f-28b8-441e-3224-4d78650fada3',
    '武汉泛和船舶管理有限公司', '船员操作主管',
    '船舶管理岸基', 'shore_based', 'A-重点关注',
    4, 88,
    NULL, NULL, '3人', '本科及以上',
    6000, 7999, '50-99人', '出差补贴、节假日福利、公司福利、年底十三薪、租房补贴',
    '2026-04-07 17:27:34',
    '武汉理工大学', 1, 0,
    '公司:船舶', '核心目标:船舶管理岸基 | 学历门槛可匹配 | 薪资区间与目标有交集',
    '2026-08-14 15:52:23', '2026-08-14 15:52:23', 1
)
ON CONFLICT(source, source_job_id) DO UPDATE SET
    source_employer_id=excluded.source_employer_id,
    employer_name=excluded.employer_name,
    job_title=excluded.job_title,
    target_track=excluded.target_track,
    job_nature=excluded.job_nature,
    recommendation=excluded.recommendation,
    market_relevance_score=excluded.market_relevance_score,
    personal_fit_score=excluded.personal_fit_score,
    province=excluded.province,
    city=excluded.city,
    headcount=excluded.headcount,
    education=excluded.education,
    salary_min=excluded.salary_min,
    salary_max=excluded.salary_max,
    company_size=excluded.company_size,
    benefits=excluded.benefits,
    publish_time=excluded.publish_time,
    school_name=excluded.school_name,
    school_platform_listed=excluded.school_platform_listed,
    on_campus_verified=excluded.on_campus_verified,
    market_reason=excluded.market_reason,
    personal_fit_reason=excluded.personal_fit_reason,
    last_seen_at=excluded.last_seen_at,
    is_active=1,
    updated_at=CURRENT_TIMESTAMP;
INSERT INTO career_job_snapshots (
    source, source_job_id, snapshot_time,
    employer_name, job_title, target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    city, education, salary_min, salary_max, headcount, benefits,
    publish_time, school_platform_listed, on_campus_verified
) VALUES (
    'whut', '76abe1af-c25c-228c-ac6e-c0b1aeb21e4f', '2026-08-14 15:52:23',
    '武汉泛和船舶管理有限公司', '船员操作主管', '船舶管理岸基', 'shore_based', 'A-重点关注',
    4, 88,
    NULL, '本科及以上', 6000, 7999, '3人', '出差补贴、节假日福利、公司福利、年底十三薪、租房补贴',
    '2026-04-07 17:27:34', 1, 0
);
INSERT INTO career_employers
(source_employer_id, canonical_name, raw_name, company_size, source, first_seen_at, last_seen_at)
SELECT
'5f61033d-8b44-b87a-fee1-f382511862f5', '中国船级社实业有限公司上海分公司', '中国船级社实业有限公司上海分公司', '100-499人', 'whut', '2026-08-14 15:52:23', '2026-08-14 15:52:23'
WHERE NOT EXISTS (
    SELECT 1 FROM career_employers
    WHERE source='whut' AND source_employer_id='5f61033d-8b44-b87a-fee1-f382511862f5'
);
UPDATE career_employers
SET canonical_name='中国船级社实业有限公司上海分公司',
    raw_name='中国船级社实业有限公司上海分公司',
    company_size='100-499人',
    last_seen_at='2026-08-14 15:52:23',
    updated_at=CURRENT_TIMESTAMP
WHERE source='whut' AND source_employer_id='5f61033d-8b44-b87a-fee1-f382511862f5';
INSERT INTO career_job_postings (
    source, source_job_id, source_employer_id,
    employer_name, job_title,
    target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    province, city, headcount, education,
    salary_min, salary_max, company_size, benefits,
    publish_time,
    school_name, school_platform_listed, on_campus_verified,
    market_reason, personal_fit_reason,
    first_seen_at, last_seen_at, is_active
) VALUES (
    'whut', 'c4a5ca13-65d4-32b9-68f9-f191f92616ec', '5f61033d-8b44-b87a-fee1-f382511862f5',
    '中国船级社实业有限公司上海分公司', '船舶检验、监理',
    '船级社/检验', 'shore_based', 'A-重点关注',
    10, 88,
    NULL, NULL, '4人', '本科及以上',
    6000, 7999, '100-499人', '国有企业、一线城市',
    '2026-04-06 13:56:09',
    '武汉理工大学', 1, 0,
    '岗位:船舶 | 公司:船级社 | 类别:工程技术人员', '重点方向:船级社/检验 | 学历门槛可匹配 | 薪资区间与目标有交集 | 平台/行业资源加分',
    '2026-08-14 15:52:23', '2026-08-14 15:52:23', 1
)
ON CONFLICT(source, source_job_id) DO UPDATE SET
    source_employer_id=excluded.source_employer_id,
    employer_name=excluded.employer_name,
    job_title=excluded.job_title,
    target_track=excluded.target_track,
    job_nature=excluded.job_nature,
    recommendation=excluded.recommendation,
    market_relevance_score=excluded.market_relevance_score,
    personal_fit_score=excluded.personal_fit_score,
    province=excluded.province,
    city=excluded.city,
    headcount=excluded.headcount,
    education=excluded.education,
    salary_min=excluded.salary_min,
    salary_max=excluded.salary_max,
    company_size=excluded.company_size,
    benefits=excluded.benefits,
    publish_time=excluded.publish_time,
    school_name=excluded.school_name,
    school_platform_listed=excluded.school_platform_listed,
    on_campus_verified=excluded.on_campus_verified,
    market_reason=excluded.market_reason,
    personal_fit_reason=excluded.personal_fit_reason,
    last_seen_at=excluded.last_seen_at,
    is_active=1,
    updated_at=CURRENT_TIMESTAMP;
INSERT INTO career_job_snapshots (
    source, source_job_id, snapshot_time,
    employer_name, job_title, target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    city, education, salary_min, salary_max, headcount, benefits,
    publish_time, school_platform_listed, on_campus_verified
) VALUES (
    'whut', 'c4a5ca13-65d4-32b9-68f9-f191f92616ec', '2026-08-14 15:52:23',
    '中国船级社实业有限公司上海分公司', '船舶检验、监理', '船级社/检验', 'shore_based', 'A-重点关注',
    10, 88,
    NULL, '本科及以上', 6000, 7999, '4人', '国有企业、一线城市',
    '2026-04-06 13:56:09', 1, 0
);
INSERT INTO career_employers
(source_employer_id, canonical_name, raw_name, company_size, source, first_seen_at, last_seen_at)
SELECT
'be9d8f38-28cb-da21-7235-9b8c461149b5', '浙江友联修造船有限公司', '浙江友联修造船有限公司', '500-999人', 'whut', '2026-08-14 15:52:23', '2026-08-14 15:52:23'
WHERE NOT EXISTS (
    SELECT 1 FROM career_employers
    WHERE source='whut' AND source_employer_id='be9d8f38-28cb-da21-7235-9b8c461149b5'
);
UPDATE career_employers
SET canonical_name='浙江友联修造船有限公司',
    raw_name='浙江友联修造船有限公司',
    company_size='500-999人',
    last_seen_at='2026-08-14 15:52:23',
    updated_at=CURRENT_TIMESTAMP
WHERE source='whut' AND source_employer_id='be9d8f38-28cb-da21-7235-9b8c461149b5';
INSERT INTO career_job_postings (
    source, source_job_id, source_employer_id,
    employer_name, job_title,
    target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    province, city, headcount, education,
    salary_min, salary_max, company_size, benefits,
    publish_time,
    school_name, school_platform_listed, on_campus_verified,
    market_reason, personal_fit_reason,
    first_seen_at, last_seen_at, is_active
) VALUES (
    'whut', 'a6590e31-285d-7ba3-e4bb-19249d210ae1', 'be9d8f38-28cb-da21-7235-9b8c461149b5',
    '浙江友联修造船有限公司', '生产管理类',
    '船厂生产管理', 'shore_based', 'B-值得跟踪',
    5, 84,
    NULL, '舟山市', '5人', '本科及以上',
    6000, 7999, '500-999人', '六险一金、交通补贴、公司福利、法定假日、高温补贴',
    '2026-04-06 13:56:11',
    '武汉理工大学', 1, 0,
    '公司:造船 | 类别:工程技术人员', '相邻方向:船厂生产管理 | 目标城市 | 学历门槛可匹配 | 薪资区间与目标有交集',
    '2026-08-14 15:52:23', '2026-08-14 15:52:23', 1
)
ON CONFLICT(source, source_job_id) DO UPDATE SET
    source_employer_id=excluded.source_employer_id,
    employer_name=excluded.employer_name,
    job_title=excluded.job_title,
    target_track=excluded.target_track,
    job_nature=excluded.job_nature,
    recommendation=excluded.recommendation,
    market_relevance_score=excluded.market_relevance_score,
    personal_fit_score=excluded.personal_fit_score,
    province=excluded.province,
    city=excluded.city,
    headcount=excluded.headcount,
    education=excluded.education,
    salary_min=excluded.salary_min,
    salary_max=excluded.salary_max,
    company_size=excluded.company_size,
    benefits=excluded.benefits,
    publish_time=excluded.publish_time,
    school_name=excluded.school_name,
    school_platform_listed=excluded.school_platform_listed,
    on_campus_verified=excluded.on_campus_verified,
    market_reason=excluded.market_reason,
    personal_fit_reason=excluded.personal_fit_reason,
    last_seen_at=excluded.last_seen_at,
    is_active=1,
    updated_at=CURRENT_TIMESTAMP;
INSERT INTO career_job_snapshots (
    source, source_job_id, snapshot_time,
    employer_name, job_title, target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    city, education, salary_min, salary_max, headcount, benefits,
    publish_time, school_platform_listed, on_campus_verified
) VALUES (
    'whut', 'a6590e31-285d-7ba3-e4bb-19249d210ae1', '2026-08-14 15:52:23',
    '浙江友联修造船有限公司', '生产管理类', '船厂生产管理', 'shore_based', 'B-值得跟踪',
    5, 84,
    '舟山市', '本科及以上', 6000, 7999, '5人', '六险一金、交通补贴、公司福利、法定假日、高温补贴',
    '2026-04-06 13:56:11', 1, 0
);
INSERT INTO career_employers
(source_employer_id, canonical_name, raw_name, company_size, source, first_seen_at, last_seen_at)
SELECT
'de0ae8cf-9915-c7f5-d318-bf3d1c78b2ed', '天津港集装箱码头有限公司', '天津港集装箱码头有限公司', '500-999人', 'whut', '2026-08-14 15:52:23', '2026-08-14 15:52:23'
WHERE NOT EXISTS (
    SELECT 1 FROM career_employers
    WHERE source='whut' AND source_employer_id='de0ae8cf-9915-c7f5-d318-bf3d1c78b2ed'
);
UPDATE career_employers
SET canonical_name='天津港集装箱码头有限公司',
    raw_name='天津港集装箱码头有限公司',
    company_size='500-999人',
    last_seen_at='2026-08-14 15:52:23',
    updated_at=CURRENT_TIMESTAMP
WHERE source='whut' AND source_employer_id='de0ae8cf-9915-c7f5-d318-bf3d1c78b2ed';
INSERT INTO career_job_postings (
    source, source_job_id, source_employer_id,
    employer_name, job_title,
    target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    province, city, headcount, education,
    salary_min, salary_max, company_size, benefits,
    publish_time,
    school_name, school_platform_listed, on_campus_verified,
    market_reason, personal_fit_reason,
    first_seen_at, last_seen_at, is_active
) VALUES (
    'whut', '1e090e9b-f892-ea03-3c7d-b97db7206d0d', 'de0ae8cf-9915-c7f5-d318-bf3d1c78b2ed',
    '天津港集装箱码头有限公司', '交通运输管理业务员',
    '港口运营/业务', 'shore_based', 'B-值得跟踪',
    9, 83,
    NULL, NULL, '2人', '本科及以上',
    15000, 19999, '500-999人', '出差补贴、带薪探亲假、六险一金双休、国内外旅游、生日礼金',
    '2026-04-07 17:27:38',
    '武汉理工大学', 1, 0,
    '公司:码头 | 公司:集装箱 | 类别:其他专业技术人员', '核心目标:港口运营/业务 | 学历门槛可匹配',
    '2026-08-14 15:52:23', '2026-08-14 15:52:23', 1
)
ON CONFLICT(source, source_job_id) DO UPDATE SET
    source_employer_id=excluded.source_employer_id,
    employer_name=excluded.employer_name,
    job_title=excluded.job_title,
    target_track=excluded.target_track,
    job_nature=excluded.job_nature,
    recommendation=excluded.recommendation,
    market_relevance_score=excluded.market_relevance_score,
    personal_fit_score=excluded.personal_fit_score,
    province=excluded.province,
    city=excluded.city,
    headcount=excluded.headcount,
    education=excluded.education,
    salary_min=excluded.salary_min,
    salary_max=excluded.salary_max,
    company_size=excluded.company_size,
    benefits=excluded.benefits,
    publish_time=excluded.publish_time,
    school_name=excluded.school_name,
    school_platform_listed=excluded.school_platform_listed,
    on_campus_verified=excluded.on_campus_verified,
    market_reason=excluded.market_reason,
    personal_fit_reason=excluded.personal_fit_reason,
    last_seen_at=excluded.last_seen_at,
    is_active=1,
    updated_at=CURRENT_TIMESTAMP;
INSERT INTO career_job_snapshots (
    source, source_job_id, snapshot_time,
    employer_name, job_title, target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    city, education, salary_min, salary_max, headcount, benefits,
    publish_time, school_platform_listed, on_campus_verified
) VALUES (
    'whut', '1e090e9b-f892-ea03-3c7d-b97db7206d0d', '2026-08-14 15:52:23',
    '天津港集装箱码头有限公司', '交通运输管理业务员', '港口运营/业务', 'shore_based', 'B-值得跟踪',
    9, 83,
    NULL, '本科及以上', 15000, 19999, '2人', '出差补贴、带薪探亲假、六险一金双休、国内外旅游、生日礼金',
    '2026-04-07 17:27:38', 1, 0
);
INSERT INTO career_employers
(source_employer_id, canonical_name, raw_name, company_size, source, first_seen_at, last_seen_at)
SELECT
'4b24a533-73a9-d76f-a013-0e8bd47af34b', '中船澄西船舶修造有限公司', '中船澄西船舶修造有限公司', '1000人以上', 'whut', '2026-08-14 15:52:23', '2026-08-14 15:52:23'
WHERE NOT EXISTS (
    SELECT 1 FROM career_employers
    WHERE source='whut' AND source_employer_id='4b24a533-73a9-d76f-a013-0e8bd47af34b'
);
UPDATE career_employers
SET canonical_name='中船澄西船舶修造有限公司',
    raw_name='中船澄西船舶修造有限公司',
    company_size='1000人以上',
    last_seen_at='2026-08-14 15:52:23',
    updated_at=CURRENT_TIMESTAMP
WHERE source='whut' AND source_employer_id='4b24a533-73a9-d76f-a013-0e8bd47af34b';
INSERT INTO career_job_postings (
    source, source_job_id, source_employer_id,
    employer_name, job_title,
    target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    province, city, headcount, education,
    salary_min, salary_max, company_size, benefits,
    publish_time,
    school_name, school_platform_listed, on_campus_verified,
    market_reason, personal_fit_reason,
    first_seen_at, last_seen_at, is_active
) VALUES (
    'whut', 'ec033a8b-6eec-48d1-aafc-69a9b5c4255c', '4b24a533-73a9-d76f-a013-0e8bd47af34b',
    '中船澄西船舶修造有限公司', '生产管理岗位',
    '船厂生产管理', 'shore_based', 'B-值得跟踪',
    9, 82,
    NULL, '无锡市', '5人', '本科及以上',
    8000, 9999, '1000人以上', '国有央企、带薪年假、产假、法定假日、周末双休',
    '2026-04-02 12:12:38',
    '武汉理工大学', 1, 0,
    '公司:船舶 | 公司:中船 | 类别:工程技术人员', '相邻方向:船厂生产管理 | 学历门槛可匹配 | 薪资区间与目标有交集 | 平台/行业资源加分',
    '2026-08-14 15:52:23', '2026-08-14 15:52:23', 1
)
ON CONFLICT(source, source_job_id) DO UPDATE SET
    source_employer_id=excluded.source_employer_id,
    employer_name=excluded.employer_name,
    job_title=excluded.job_title,
    target_track=excluded.target_track,
    job_nature=excluded.job_nature,
    recommendation=excluded.recommendation,
    market_relevance_score=excluded.market_relevance_score,
    personal_fit_score=excluded.personal_fit_score,
    province=excluded.province,
    city=excluded.city,
    headcount=excluded.headcount,
    education=excluded.education,
    salary_min=excluded.salary_min,
    salary_max=excluded.salary_max,
    company_size=excluded.company_size,
    benefits=excluded.benefits,
    publish_time=excluded.publish_time,
    school_name=excluded.school_name,
    school_platform_listed=excluded.school_platform_listed,
    on_campus_verified=excluded.on_campus_verified,
    market_reason=excluded.market_reason,
    personal_fit_reason=excluded.personal_fit_reason,
    last_seen_at=excluded.last_seen_at,
    is_active=1,
    updated_at=CURRENT_TIMESTAMP;
INSERT INTO career_job_snapshots (
    source, source_job_id, snapshot_time,
    employer_name, job_title, target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    city, education, salary_min, salary_max, headcount, benefits,
    publish_time, school_platform_listed, on_campus_verified
) VALUES (
    'whut', 'ec033a8b-6eec-48d1-aafc-69a9b5c4255c', '2026-08-14 15:52:23',
    '中船澄西船舶修造有限公司', '生产管理岗位', '船厂生产管理', 'shore_based', 'B-值得跟踪',
    9, 82,
    '无锡市', '本科及以上', 8000, 9999, '5人', '国有央企、带薪年假、产假、法定假日、周末双休',
    '2026-04-02 12:12:38', 1, 0
);
INSERT INTO career_employers
(source_employer_id, canonical_name, raw_name, company_size, source, first_seen_at, last_seen_at)
SELECT
'b953fc46-ccaa-f911-a354-0462315aba25', '宁波舟山港舟山港务有限公司', '宁波舟山港舟山港务有限公司', '1000人以上', 'whut', '2026-08-14 15:52:23', '2026-08-14 15:52:23'
WHERE NOT EXISTS (
    SELECT 1 FROM career_employers
    WHERE source='whut' AND source_employer_id='b953fc46-ccaa-f911-a354-0462315aba25'
);
UPDATE career_employers
SET canonical_name='宁波舟山港舟山港务有限公司',
    raw_name='宁波舟山港舟山港务有限公司',
    company_size='1000人以上',
    last_seen_at='2026-08-14 15:52:23',
    updated_at=CURRENT_TIMESTAMP
WHERE source='whut' AND source_employer_id='b953fc46-ccaa-f911-a354-0462315aba25';
INSERT INTO career_job_postings (
    source, source_job_id, source_employer_id,
    employer_name, job_title,
    target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    province, city, headcount, education,
    salary_min, salary_max, company_size, benefits,
    publish_time,
    school_name, school_platform_listed, on_campus_verified,
    market_reason, personal_fit_reason,
    first_seen_at, last_seen_at, is_active
) VALUES (
    'whut', '44c60238-adb8-6c46-b0fd-078e2961d85c', 'b953fc46-ccaa-f911-a354-0462315aba25',
    '宁波舟山港舟山港务有限公司', '设备管理管理（电气、自动化、机械专业）',
    '港口技术/设备支持', 'shore_based', 'B-值得跟踪',
    9, 80,
    NULL, '舟山市', '4人', '本科及以上',
    8000, 9999, '1000人以上', '节假日福利、国有企业、六险一金、公司福利、高温补贴',
    '2026-04-02 12:12:36',
    '武汉理工大学', 1, 0,
    '公司:港务 | 公司:宁波舟山港 | 类别:工程技术人员', '相邻方向:港口技术/设备支持 | 目标城市 | 学历门槛可匹配 | 薪资区间与目标有交集 | 平台/行业资源加分',
    '2026-08-14 15:52:23', '2026-08-14 15:52:23', 1
)
ON CONFLICT(source, source_job_id) DO UPDATE SET
    source_employer_id=excluded.source_employer_id,
    employer_name=excluded.employer_name,
    job_title=excluded.job_title,
    target_track=excluded.target_track,
    job_nature=excluded.job_nature,
    recommendation=excluded.recommendation,
    market_relevance_score=excluded.market_relevance_score,
    personal_fit_score=excluded.personal_fit_score,
    province=excluded.province,
    city=excluded.city,
    headcount=excluded.headcount,
    education=excluded.education,
    salary_min=excluded.salary_min,
    salary_max=excluded.salary_max,
    company_size=excluded.company_size,
    benefits=excluded.benefits,
    publish_time=excluded.publish_time,
    school_name=excluded.school_name,
    school_platform_listed=excluded.school_platform_listed,
    on_campus_verified=excluded.on_campus_verified,
    market_reason=excluded.market_reason,
    personal_fit_reason=excluded.personal_fit_reason,
    last_seen_at=excluded.last_seen_at,
    is_active=1,
    updated_at=CURRENT_TIMESTAMP;
INSERT INTO career_job_snapshots (
    source, source_job_id, snapshot_time,
    employer_name, job_title, target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    city, education, salary_min, salary_max, headcount, benefits,
    publish_time, school_platform_listed, on_campus_verified
) VALUES (
    'whut', '44c60238-adb8-6c46-b0fd-078e2961d85c', '2026-08-14 15:52:23',
    '宁波舟山港舟山港务有限公司', '设备管理管理（电气、自动化、机械专业）', '港口技术/设备支持', 'shore_based', 'B-值得跟踪',
    9, 80,
    '舟山市', '本科及以上', 8000, 9999, '4人', '节假日福利、国有企业、六险一金、公司福利、高温补贴',
    '2026-04-02 12:12:36', 1, 0
);
INSERT INTO career_employers
(source_employer_id, canonical_name, raw_name, company_size, source, first_seen_at, last_seen_at)
SELECT
'94b2401b-e48b-bbea-0199-2c3924a9c3b3', '武汉中铁伊通物流有限公司', '武汉中铁伊通物流有限公司', '100-499人', 'whut', '2026-08-14 15:52:23', '2026-08-14 15:52:23'
WHERE NOT EXISTS (
    SELECT 1 FROM career_employers
    WHERE source='whut' AND source_employer_id='94b2401b-e48b-bbea-0199-2c3924a9c3b3'
);
UPDATE career_employers
SET canonical_name='武汉中铁伊通物流有限公司',
    raw_name='武汉中铁伊通物流有限公司',
    company_size='100-499人',
    last_seen_at='2026-08-14 15:52:23',
    updated_at=CURRENT_TIMESTAMP
WHERE source='whut' AND source_employer_id='94b2401b-e48b-bbea-0199-2c3924a9c3b3';
INSERT INTO career_job_postings (
    source, source_job_id, source_employer_id,
    employer_name, job_title,
    target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    province, city, headcount, education,
    salary_min, salary_max, company_size, benefits,
    publish_time,
    school_name, school_platform_listed, on_campus_verified,
    market_reason, personal_fit_reason,
    first_seen_at, last_seen_at, is_active
) VALUES (
    'whut', '8ddb115f-3f06-153d-5fc2-8d67ce909893', '94b2401b-e48b-bbea-0199-2c3924a9c3b3',
    '武汉中铁伊通物流有限公司', '储备干部（物流业务方向）',
    '物流/供应链', 'shore_based', 'B-值得跟踪',
    6, 80,
    NULL, '武汉市', '5人', '本科及以上',
    6000, 7999, '100-499人', '国企央企、节假日福利、五险一金 、带薪年假',
    '2026-04-02 12:12:28',
    '武汉理工大学', 1, 0,
    '岗位广义:物流 | 公司:物流', '相邻方向:物流/供应链 | 目标城市 | 学历门槛可匹配 | 薪资区间与目标有交集',
    '2026-08-14 15:52:23', '2026-08-14 15:52:23', 1
)
ON CONFLICT(source, source_job_id) DO UPDATE SET
    source_employer_id=excluded.source_employer_id,
    employer_name=excluded.employer_name,
    job_title=excluded.job_title,
    target_track=excluded.target_track,
    job_nature=excluded.job_nature,
    recommendation=excluded.recommendation,
    market_relevance_score=excluded.market_relevance_score,
    personal_fit_score=excluded.personal_fit_score,
    province=excluded.province,
    city=excluded.city,
    headcount=excluded.headcount,
    education=excluded.education,
    salary_min=excluded.salary_min,
    salary_max=excluded.salary_max,
    company_size=excluded.company_size,
    benefits=excluded.benefits,
    publish_time=excluded.publish_time,
    school_name=excluded.school_name,
    school_platform_listed=excluded.school_platform_listed,
    on_campus_verified=excluded.on_campus_verified,
    market_reason=excluded.market_reason,
    personal_fit_reason=excluded.personal_fit_reason,
    last_seen_at=excluded.last_seen_at,
    is_active=1,
    updated_at=CURRENT_TIMESTAMP;
INSERT INTO career_job_snapshots (
    source, source_job_id, snapshot_time,
    employer_name, job_title, target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    city, education, salary_min, salary_max, headcount, benefits,
    publish_time, school_platform_listed, on_campus_verified
) VALUES (
    'whut', '8ddb115f-3f06-153d-5fc2-8d67ce909893', '2026-08-14 15:52:23',
    '武汉中铁伊通物流有限公司', '储备干部（物流业务方向）', '物流/供应链', 'shore_based', 'B-值得跟踪',
    6, 80,
    '武汉市', '本科及以上', 6000, 7999, '5人', '国企央企、节假日福利、五险一金 、带薪年假',
    '2026-04-02 12:12:28', 1, 0
);
INSERT INTO career_employers
(source_employer_id, canonical_name, raw_name, company_size, source, first_seen_at, last_seen_at)
SELECT
'ee2ee687-ffc1-3d92-3425-3c20bb43761f', '中谷海运集团有限公司', '中谷海运集团有限公司', '1000人以上', 'whut', '2026-08-14 15:52:23', '2026-08-14 15:52:23'
WHERE NOT EXISTS (
    SELECT 1 FROM career_employers
    WHERE source='whut' AND source_employer_id='ee2ee687-ffc1-3d92-3425-3c20bb43761f'
);
UPDATE career_employers
SET canonical_name='中谷海运集团有限公司',
    raw_name='中谷海运集团有限公司',
    company_size='1000人以上',
    last_seen_at='2026-08-14 15:52:23',
    updated_at=CURRENT_TIMESTAMP
WHERE source='whut' AND source_employer_id='ee2ee687-ffc1-3d92-3425-3c20bb43761f';
INSERT INTO career_job_postings (
    source, source_job_id, source_employer_id,
    employer_name, job_title,
    target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    province, city, headcount, education,
    salary_min, salary_max, company_size, benefits,
    publish_time,
    school_name, school_platform_listed, on_campus_verified,
    market_reason, personal_fit_reason,
    first_seen_at, last_seen_at, is_active
) VALUES (
    'whut', 'e49ecea5-f538-cdf6-c9c9-38cde6a47fed', 'ee2ee687-ffc1-3d92-3425-3c20bb43761f',
    '中谷海运集团有限公司', '外贸销售',
    '航运相关销售', 'shore_based', 'B-值得跟踪',
    6, 74,
    NULL, '市辖区', '8人', '本科及以上',
    10000, 14999, '1000人以上', '上市公司、公司福利、全国及海外、五星办公环境、国内外旅游',
    '2026-03-31 16:06:28',
    '武汉理工大学', 1, 0,
    '岗位广义:外贸 | 公司:海运', '相关但偏销售 | 目标城市 | 学历门槛可匹配 | 薪资区间与目标有交集 | 平台/行业资源加分',
    '2026-08-14 15:52:23', '2026-08-14 15:52:23', 1
)
ON CONFLICT(source, source_job_id) DO UPDATE SET
    source_employer_id=excluded.source_employer_id,
    employer_name=excluded.employer_name,
    job_title=excluded.job_title,
    target_track=excluded.target_track,
    job_nature=excluded.job_nature,
    recommendation=excluded.recommendation,
    market_relevance_score=excluded.market_relevance_score,
    personal_fit_score=excluded.personal_fit_score,
    province=excluded.province,
    city=excluded.city,
    headcount=excluded.headcount,
    education=excluded.education,
    salary_min=excluded.salary_min,
    salary_max=excluded.salary_max,
    company_size=excluded.company_size,
    benefits=excluded.benefits,
    publish_time=excluded.publish_time,
    school_name=excluded.school_name,
    school_platform_listed=excluded.school_platform_listed,
    on_campus_verified=excluded.on_campus_verified,
    market_reason=excluded.market_reason,
    personal_fit_reason=excluded.personal_fit_reason,
    last_seen_at=excluded.last_seen_at,
    is_active=1,
    updated_at=CURRENT_TIMESTAMP;
INSERT INTO career_job_snapshots (
    source, source_job_id, snapshot_time,
    employer_name, job_title, target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    city, education, salary_min, salary_max, headcount, benefits,
    publish_time, school_platform_listed, on_campus_verified
) VALUES (
    'whut', 'e49ecea5-f538-cdf6-c9c9-38cde6a47fed', '2026-08-14 15:52:23',
    '中谷海运集团有限公司', '外贸销售', '航运相关销售', 'shore_based', 'B-值得跟踪',
    6, 74,
    '市辖区', '本科及以上', 10000, 14999, '8人', '上市公司、公司福利、全国及海外、五星办公环境、国内外旅游',
    '2026-03-31 16:06:28', 1, 0
);
INSERT INTO career_employers
(source_employer_id, canonical_name, raw_name, company_size, source, first_seen_at, last_seen_at)
SELECT
'50d2b25b-0f8f-a15a-0040-b2b948d80793', '信风（宁波）海运物流有限公司', '信风（宁波）海运物流有限公司', '500-999人', 'whut', '2026-08-14 15:52:23', '2026-08-14 15:52:23'
WHERE NOT EXISTS (
    SELECT 1 FROM career_employers
    WHERE source='whut' AND source_employer_id='50d2b25b-0f8f-a15a-0040-b2b948d80793'
);
UPDATE career_employers
SET canonical_name='信风（宁波）海运物流有限公司',
    raw_name='信风（宁波）海运物流有限公司',
    company_size='500-999人',
    last_seen_at='2026-08-14 15:52:23',
    updated_at=CURRENT_TIMESTAMP
WHERE source='whut' AND source_employer_id='50d2b25b-0f8f-a15a-0040-b2b948d80793';
INSERT INTO career_job_postings (
    source, source_job_id, source_employer_id,
    employer_name, job_title,
    target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    province, city, headcount, education,
    salary_min, salary_max, company_size, benefits,
    publish_time,
    school_name, school_platform_listed, on_campus_verified,
    market_reason, personal_fit_reason,
    first_seen_at, last_seen_at, is_active
) VALUES (
    'whut', 'e4c3404e-fbda-7636-7975-16de958cfc15', '50d2b25b-0f8f-a15a-0040-b2b948d80793',
    '信风（宁波）海运物流有限公司', '国际物流管培生',
    '物流/供应链', 'shore_based', 'B-值得跟踪',
    10, 72,
    NULL, '营口市', '5人', '本科及以上',
    6000, 7999, '500-999人', '岗位补贴、带薪探亲假、热点城市、无责任底薪、包食宿',
    '2026-04-02 12:12:26',
    '武汉理工大学', 1, 0,
    '岗位广义:物流 | 公司:海运 | 公司:物流', '相邻方向:物流/供应链 | 学历门槛可匹配 | 薪资区间与目标有交集',
    '2026-08-14 15:52:23', '2026-08-14 15:52:23', 1
)
ON CONFLICT(source, source_job_id) DO UPDATE SET
    source_employer_id=excluded.source_employer_id,
    employer_name=excluded.employer_name,
    job_title=excluded.job_title,
    target_track=excluded.target_track,
    job_nature=excluded.job_nature,
    recommendation=excluded.recommendation,
    market_relevance_score=excluded.market_relevance_score,
    personal_fit_score=excluded.personal_fit_score,
    province=excluded.province,
    city=excluded.city,
    headcount=excluded.headcount,
    education=excluded.education,
    salary_min=excluded.salary_min,
    salary_max=excluded.salary_max,
    company_size=excluded.company_size,
    benefits=excluded.benefits,
    publish_time=excluded.publish_time,
    school_name=excluded.school_name,
    school_platform_listed=excluded.school_platform_listed,
    on_campus_verified=excluded.on_campus_verified,
    market_reason=excluded.market_reason,
    personal_fit_reason=excluded.personal_fit_reason,
    last_seen_at=excluded.last_seen_at,
    is_active=1,
    updated_at=CURRENT_TIMESTAMP;
INSERT INTO career_job_snapshots (
    source, source_job_id, snapshot_time,
    employer_name, job_title, target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    city, education, salary_min, salary_max, headcount, benefits,
    publish_time, school_platform_listed, on_campus_verified
) VALUES (
    'whut', 'e4c3404e-fbda-7636-7975-16de958cfc15', '2026-08-14 15:52:23',
    '信风（宁波）海运物流有限公司', '国际物流管培生', '物流/供应链', 'shore_based', 'B-值得跟踪',
    10, 72,
    '营口市', '本科及以上', 6000, 7999, '5人', '岗位补贴、带薪探亲假、热点城市、无责任底薪、包食宿',
    '2026-04-02 12:12:26', 1, 0
);
INSERT INTO career_employers
(source_employer_id, canonical_name, raw_name, company_size, source, first_seen_at, last_seen_at)
SELECT
'de0ae8cf-9915-c7f5-d318-bf3d1c78b2ed', '天津港集装箱码头有限公司', '天津港集装箱码头有限公司', '500-999人', 'whut', '2026-08-14 15:52:23', '2026-08-14 15:52:23'
WHERE NOT EXISTS (
    SELECT 1 FROM career_employers
    WHERE source='whut' AND source_employer_id='de0ae8cf-9915-c7f5-d318-bf3d1c78b2ed'
);
UPDATE career_employers
SET canonical_name='天津港集装箱码头有限公司',
    raw_name='天津港集装箱码头有限公司',
    company_size='500-999人',
    last_seen_at='2026-08-14 15:52:23',
    updated_at=CURRENT_TIMESTAMP
WHERE source='whut' AND source_employer_id='de0ae8cf-9915-c7f5-d318-bf3d1c78b2ed';
INSERT INTO career_job_postings (
    source, source_job_id, source_employer_id,
    employer_name, job_title,
    target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    province, city, headcount, education,
    salary_min, salary_max, company_size, benefits,
    publish_time,
    school_name, school_platform_listed, on_campus_verified,
    market_reason, personal_fit_reason,
    first_seen_at, last_seen_at, is_active
) VALUES (
    'whut', '9f4315ed-7a28-cc00-a6cc-fa7a87c4c03a', 'de0ae8cf-9915-c7f5-d318-bf3d1c78b2ed',
    '天津港集装箱码头有限公司', '工程技术管理业务员',
    '港口技术/设备支持', 'shore_based', 'B-值得跟踪',
    9, 71,
    NULL, '市辖区', '2人', '硕士及以上',
    10000, 14999, '500-999人', '出差补贴、带薪探亲假、六险一金双休、国内外旅游、生日礼金',
    '2026-04-07 17:27:38',
    '武汉理工大学', 1, 0,
    '公司:码头 | 公司:集装箱 | 类别:工程技术人员', '相邻方向:港口技术/设备支持 | 目标城市 | 薪资区间与目标有交集',
    '2026-08-14 15:52:23', '2026-08-14 15:52:23', 1
)
ON CONFLICT(source, source_job_id) DO UPDATE SET
    source_employer_id=excluded.source_employer_id,
    employer_name=excluded.employer_name,
    job_title=excluded.job_title,
    target_track=excluded.target_track,
    job_nature=excluded.job_nature,
    recommendation=excluded.recommendation,
    market_relevance_score=excluded.market_relevance_score,
    personal_fit_score=excluded.personal_fit_score,
    province=excluded.province,
    city=excluded.city,
    headcount=excluded.headcount,
    education=excluded.education,
    salary_min=excluded.salary_min,
    salary_max=excluded.salary_max,
    company_size=excluded.company_size,
    benefits=excluded.benefits,
    publish_time=excluded.publish_time,
    school_name=excluded.school_name,
    school_platform_listed=excluded.school_platform_listed,
    on_campus_verified=excluded.on_campus_verified,
    market_reason=excluded.market_reason,
    personal_fit_reason=excluded.personal_fit_reason,
    last_seen_at=excluded.last_seen_at,
    is_active=1,
    updated_at=CURRENT_TIMESTAMP;
INSERT INTO career_job_snapshots (
    source, source_job_id, snapshot_time,
    employer_name, job_title, target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    city, education, salary_min, salary_max, headcount, benefits,
    publish_time, school_platform_listed, on_campus_verified
) VALUES (
    'whut', '9f4315ed-7a28-cc00-a6cc-fa7a87c4c03a', '2026-08-14 15:52:23',
    '天津港集装箱码头有限公司', '工程技术管理业务员', '港口技术/设备支持', 'shore_based', 'B-值得跟踪',
    9, 71,
    '市辖区', '硕士及以上', 10000, 14999, '2人', '出差补贴、带薪探亲假、六险一金双休、国内外旅游、生日礼金',
    '2026-04-07 17:27:38', 1, 0
);
INSERT INTO career_employers
(source_employer_id, canonical_name, raw_name, company_size, source, first_seen_at, last_seen_at)
SELECT
'3cb6c668-5499-6029-93e9-9fce38489d84', '中国船舶集团公司第七一七研究所', '中国船舶集团公司第七一七研究所', '1000人以上', 'whut', '2026-08-14 15:52:23', '2026-08-14 15:52:23'
WHERE NOT EXISTS (
    SELECT 1 FROM career_employers
    WHERE source='whut' AND source_employer_id='3cb6c668-5499-6029-93e9-9fce38489d84'
);
UPDATE career_employers
SET canonical_name='中国船舶集团公司第七一七研究所',
    raw_name='中国船舶集团公司第七一七研究所',
    company_size='1000人以上',
    last_seen_at='2026-08-14 15:52:23',
    updated_at=CURRENT_TIMESTAMP
WHERE source='whut' AND source_employer_id='3cb6c668-5499-6029-93e9-9fce38489d84';
INSERT INTO career_job_postings (
    source, source_job_id, source_employer_id,
    employer_name, job_title,
    target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    province, city, headcount, education,
    salary_min, salary_max, company_size, benefits,
    publish_time,
    school_name, school_platform_listed, on_campus_verified,
    market_reason, personal_fit_reason,
    first_seen_at, last_seen_at, is_active
) VALUES (
    'whut', '33c060f7-c30a-4ef5-a4bc-50d7df86b726', '3cb6c668-5499-6029-93e9-9fce38489d84',
    '中国船舶集团公司第七一七研究所', '科研技术人员',
    '其他相关', 'shore_based', 'C-相邻方向',
    8, 69,
    NULL, '武汉市', '8人', '硕士及以上',
    10000, 14999, '1000人以上', '国企央企、节假日福利、五险一金 、带薪休假、世界500强',
    '2026-04-02 12:12:35',
    '武汉理工大学', 1, 0,
    '公司:船舶 | 公司:中国船舶', '目标城市 | 薪资区间与目标有交集 | 平台/行业资源加分',
    '2026-08-14 15:52:23', '2026-08-14 15:52:23', 1
)
ON CONFLICT(source, source_job_id) DO UPDATE SET
    source_employer_id=excluded.source_employer_id,
    employer_name=excluded.employer_name,
    job_title=excluded.job_title,
    target_track=excluded.target_track,
    job_nature=excluded.job_nature,
    recommendation=excluded.recommendation,
    market_relevance_score=excluded.market_relevance_score,
    personal_fit_score=excluded.personal_fit_score,
    province=excluded.province,
    city=excluded.city,
    headcount=excluded.headcount,
    education=excluded.education,
    salary_min=excluded.salary_min,
    salary_max=excluded.salary_max,
    company_size=excluded.company_size,
    benefits=excluded.benefits,
    publish_time=excluded.publish_time,
    school_name=excluded.school_name,
    school_platform_listed=excluded.school_platform_listed,
    on_campus_verified=excluded.on_campus_verified,
    market_reason=excluded.market_reason,
    personal_fit_reason=excluded.personal_fit_reason,
    last_seen_at=excluded.last_seen_at,
    is_active=1,
    updated_at=CURRENT_TIMESTAMP;
INSERT INTO career_job_snapshots (
    source, source_job_id, snapshot_time,
    employer_name, job_title, target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    city, education, salary_min, salary_max, headcount, benefits,
    publish_time, school_platform_listed, on_campus_verified
) VALUES (
    'whut', '33c060f7-c30a-4ef5-a4bc-50d7df86b726', '2026-08-14 15:52:23',
    '中国船舶集团公司第七一七研究所', '科研技术人员', '其他相关', 'shore_based', 'C-相邻方向',
    8, 69,
    '武汉市', '硕士及以上', 10000, 14999, '8人', '国企央企、节假日福利、五险一金 、带薪休假、世界500强',
    '2026-04-02 12:12:35', 1, 0
);
INSERT INTO career_employers
(source_employer_id, canonical_name, raw_name, company_size, source, first_seen_at, last_seen_at)
SELECT
'd8241bfc-ac92-caa0-64de-8122d011c21b', '江苏港口集装箱集团有限公司', '江苏港口集装箱集团有限公司', '500-999人', 'whut', '2026-08-14 15:52:23', '2026-08-14 15:52:23'
WHERE NOT EXISTS (
    SELECT 1 FROM career_employers
    WHERE source='whut' AND source_employer_id='d8241bfc-ac92-caa0-64de-8122d011c21b'
);
UPDATE career_employers
SET canonical_name='江苏港口集装箱集团有限公司',
    raw_name='江苏港口集装箱集团有限公司',
    company_size='500-999人',
    last_seen_at='2026-08-14 15:52:23',
    updated_at=CURRENT_TIMESTAMP
WHERE source='whut' AND source_employer_id='d8241bfc-ac92-caa0-64de-8122d011c21b';
INSERT INTO career_job_postings (
    source, source_job_id, source_employer_id,
    employer_name, job_title,
    target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    province, city, headcount, education,
    salary_min, salary_max, company_size, benefits,
    publish_time,
    school_name, school_platform_listed, on_campus_verified,
    market_reason, personal_fit_reason,
    first_seen_at, last_seen_at, is_active
) VALUES (
    'whut', '47eeaf06-4d61-6b8a-dbd8-e05ff7d84405', 'd8241bfc-ac92-caa0-64de-8122d011c21b',
    '江苏港口集装箱集团有限公司', '维修工(电气抢修）',
    '港口技术/设备支持', 'shore_based', 'C-相邻方向',
    8, 69,
    NULL, '苏州市', '1人', '专科及以上',
    6000, 7999, '500-999人', '出差补贴、节假日福利、七险一金、工龄工资、高温补贴',
    '2026-03-31 16:06:29',
    '武汉理工大学', 1, 0,
    '公司:港口 | 公司:集装箱', '相邻方向:港口技术/设备支持 | 薪资区间与目标有交集 | 平台/行业资源加分',
    '2026-08-14 15:52:23', '2026-08-14 15:52:23', 1
)
ON CONFLICT(source, source_job_id) DO UPDATE SET
    source_employer_id=excluded.source_employer_id,
    employer_name=excluded.employer_name,
    job_title=excluded.job_title,
    target_track=excluded.target_track,
    job_nature=excluded.job_nature,
    recommendation=excluded.recommendation,
    market_relevance_score=excluded.market_relevance_score,
    personal_fit_score=excluded.personal_fit_score,
    province=excluded.province,
    city=excluded.city,
    headcount=excluded.headcount,
    education=excluded.education,
    salary_min=excluded.salary_min,
    salary_max=excluded.salary_max,
    company_size=excluded.company_size,
    benefits=excluded.benefits,
    publish_time=excluded.publish_time,
    school_name=excluded.school_name,
    school_platform_listed=excluded.school_platform_listed,
    on_campus_verified=excluded.on_campus_verified,
    market_reason=excluded.market_reason,
    personal_fit_reason=excluded.personal_fit_reason,
    last_seen_at=excluded.last_seen_at,
    is_active=1,
    updated_at=CURRENT_TIMESTAMP;
INSERT INTO career_job_snapshots (
    source, source_job_id, snapshot_time,
    employer_name, job_title, target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    city, education, salary_min, salary_max, headcount, benefits,
    publish_time, school_platform_listed, on_campus_verified
) VALUES (
    'whut', '47eeaf06-4d61-6b8a-dbd8-e05ff7d84405', '2026-08-14 15:52:23',
    '江苏港口集装箱集团有限公司', '维修工(电气抢修）', '港口技术/设备支持', 'shore_based', 'C-相邻方向',
    8, 69,
    '苏州市', '专科及以上', 6000, 7999, '1人', '出差补贴、节假日福利、七险一金、工龄工资、高温补贴',
    '2026-03-31 16:06:29', 1, 0
);
INSERT INTO career_employers
(source_employer_id, canonical_name, raw_name, company_size, source, first_seen_at, last_seen_at)
SELECT
'8dd40ee7-7074-dcb7-c741-13c667db3506', '长航集团武汉青山船厂有限公司', '长航集团武汉青山船厂有限公司', '100-499人', 'whut', '2026-08-14 15:52:23', '2026-08-14 15:52:23'
WHERE NOT EXISTS (
    SELECT 1 FROM career_employers
    WHERE source='whut' AND source_employer_id='8dd40ee7-7074-dcb7-c741-13c667db3506'
);
UPDATE career_employers
SET canonical_name='长航集团武汉青山船厂有限公司',
    raw_name='长航集团武汉青山船厂有限公司',
    company_size='100-499人',
    last_seen_at='2026-08-14 15:52:23',
    updated_at=CURRENT_TIMESTAMP
WHERE source='whut' AND source_employer_id='8dd40ee7-7074-dcb7-c741-13c667db3506';
INSERT INTO career_job_postings (
    source, source_job_id, source_employer_id,
    employer_name, job_title,
    target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    province, city, headcount, education,
    salary_min, salary_max, company_size, benefits,
    publish_time,
    school_name, school_platform_listed, on_campus_verified,
    market_reason, personal_fit_reason,
    first_seen_at, last_seen_at, is_active
) VALUES (
    'whut', '51d6db98-ee3a-27f7-fd53-f8a88df1a3b5', '8dd40ee7-7074-dcb7-c741-13c667db3506',
    '长航集团武汉青山船厂有限公司', '电气工程师',
    '其他相关', 'shore_based', 'C-相邻方向',
    5, 66,
    NULL, '武汉市', '8人', '本科及以上',
    8000, 9999, '100-499人', '国企央企、五险一金 、公司福利、热点城市、法定假日',
    '2026-04-07 17:27:44',
    '武汉理工大学', 1, 0,
    '公司:船厂 | 类别:工程技术人员', '目标城市 | 学历门槛可匹配 | 薪资区间与目标有交集',
    '2026-08-14 15:52:23', '2026-08-14 15:52:23', 1
)
ON CONFLICT(source, source_job_id) DO UPDATE SET
    source_employer_id=excluded.source_employer_id,
    employer_name=excluded.employer_name,
    job_title=excluded.job_title,
    target_track=excluded.target_track,
    job_nature=excluded.job_nature,
    recommendation=excluded.recommendation,
    market_relevance_score=excluded.market_relevance_score,
    personal_fit_score=excluded.personal_fit_score,
    province=excluded.province,
    city=excluded.city,
    headcount=excluded.headcount,
    education=excluded.education,
    salary_min=excluded.salary_min,
    salary_max=excluded.salary_max,
    company_size=excluded.company_size,
    benefits=excluded.benefits,
    publish_time=excluded.publish_time,
    school_name=excluded.school_name,
    school_platform_listed=excluded.school_platform_listed,
    on_campus_verified=excluded.on_campus_verified,
    market_reason=excluded.market_reason,
    personal_fit_reason=excluded.personal_fit_reason,
    last_seen_at=excluded.last_seen_at,
    is_active=1,
    updated_at=CURRENT_TIMESTAMP;
INSERT INTO career_job_snapshots (
    source, source_job_id, snapshot_time,
    employer_name, job_title, target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    city, education, salary_min, salary_max, headcount, benefits,
    publish_time, school_platform_listed, on_campus_verified
) VALUES (
    'whut', '51d6db98-ee3a-27f7-fd53-f8a88df1a3b5', '2026-08-14 15:52:23',
    '长航集团武汉青山船厂有限公司', '电气工程师', '其他相关', 'shore_based', 'C-相邻方向',
    5, 66,
    '武汉市', '本科及以上', 8000, 9999, '8人', '国企央企、五险一金 、公司福利、热点城市、法定假日',
    '2026-04-07 17:27:44', 1, 0
);
INSERT INTO career_employers
(source_employer_id, canonical_name, raw_name, company_size, source, first_seen_at, last_seen_at)
SELECT
'55e981b8-2df5-7036-78f4-50490f699157', '宁波大榭信业码头有限公司', '宁波大榭信业码头有限公司', '50-99人', 'whut', '2026-08-14 15:52:23', '2026-08-14 15:52:23'
WHERE NOT EXISTS (
    SELECT 1 FROM career_employers
    WHERE source='whut' AND source_employer_id='55e981b8-2df5-7036-78f4-50490f699157'
);
UPDATE career_employers
SET canonical_name='宁波大榭信业码头有限公司',
    raw_name='宁波大榭信业码头有限公司',
    company_size='50-99人',
    last_seen_at='2026-08-14 15:52:23',
    updated_at=CURRENT_TIMESTAMP
WHERE source='whut' AND source_employer_id='55e981b8-2df5-7036-78f4-50490f699157';
INSERT INTO career_job_postings (
    source, source_job_id, source_employer_id,
    employer_name, job_title,
    target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    province, city, headcount, education,
    salary_min, salary_max, company_size, benefits,
    publish_time,
    school_name, school_platform_listed, on_campus_verified,
    market_reason, personal_fit_reason,
    first_seen_at, last_seen_at, is_active
) VALUES (
    'whut', 'd096eee2-4c81-7277-f4e3-9523f562d1f8', '55e981b8-2df5-7036-78f4-50490f699157',
    '宁波大榭信业码头有限公司', '机械技术员',
    '其他相关', 'shore_based', 'C-相邻方向',
    5, 66,
    NULL, '宁波市', '5人', '本科及以上',
    8000, 9999, '50-99人', '节假日福利、国有企业、带薪年假、工作服装、高温补贴',
    '2026-03-30 11:57:43',
    '武汉理工大学', 1, 0,
    '公司:码头 | 类别:工程技术人员', '目标城市 | 学历门槛可匹配 | 薪资区间与目标有交集',
    '2026-08-14 15:52:23', '2026-08-14 15:52:23', 1
)
ON CONFLICT(source, source_job_id) DO UPDATE SET
    source_employer_id=excluded.source_employer_id,
    employer_name=excluded.employer_name,
    job_title=excluded.job_title,
    target_track=excluded.target_track,
    job_nature=excluded.job_nature,
    recommendation=excluded.recommendation,
    market_relevance_score=excluded.market_relevance_score,
    personal_fit_score=excluded.personal_fit_score,
    province=excluded.province,
    city=excluded.city,
    headcount=excluded.headcount,
    education=excluded.education,
    salary_min=excluded.salary_min,
    salary_max=excluded.salary_max,
    company_size=excluded.company_size,
    benefits=excluded.benefits,
    publish_time=excluded.publish_time,
    school_name=excluded.school_name,
    school_platform_listed=excluded.school_platform_listed,
    on_campus_verified=excluded.on_campus_verified,
    market_reason=excluded.market_reason,
    personal_fit_reason=excluded.personal_fit_reason,
    last_seen_at=excluded.last_seen_at,
    is_active=1,
    updated_at=CURRENT_TIMESTAMP;
INSERT INTO career_job_snapshots (
    source, source_job_id, snapshot_time,
    employer_name, job_title, target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    city, education, salary_min, salary_max, headcount, benefits,
    publish_time, school_platform_listed, on_campus_verified
) VALUES (
    'whut', 'd096eee2-4c81-7277-f4e3-9523f562d1f8', '2026-08-14 15:52:23',
    '宁波大榭信业码头有限公司', '机械技术员', '其他相关', 'shore_based', 'C-相邻方向',
    5, 66,
    '宁波市', '本科及以上', 8000, 9999, '5人', '节假日福利、国有企业、带薪年假、工作服装、高温补贴',
    '2026-03-30 11:57:43', 1, 0
);
INSERT INTO career_employers
(source_employer_id, canonical_name, raw_name, company_size, source, first_seen_at, last_seen_at)
SELECT
'ce917d0e-ef70-d512-0930-709ba02349e9', '舟山宁兴船舶修造有限公司', '舟山宁兴船舶修造有限公司', '500-999人', 'whut', '2026-08-14 15:52:23', '2026-08-14 15:52:23'
WHERE NOT EXISTS (
    SELECT 1 FROM career_employers
    WHERE source='whut' AND source_employer_id='ce917d0e-ef70-d512-0930-709ba02349e9'
);
UPDATE career_employers
SET canonical_name='舟山宁兴船舶修造有限公司',
    raw_name='舟山宁兴船舶修造有限公司',
    company_size='500-999人',
    last_seen_at='2026-08-14 15:52:23',
    updated_at=CURRENT_TIMESTAMP
WHERE source='whut' AND source_employer_id='ce917d0e-ef70-d512-0930-709ba02349e9';
INSERT INTO career_job_postings (
    source, source_job_id, source_employer_id,
    employer_name, job_title,
    target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    province, city, headcount, education,
    salary_min, salary_max, company_size, benefits,
    publish_time,
    school_name, school_platform_listed, on_campus_verified,
    market_reason, personal_fit_reason,
    first_seen_at, last_seen_at, is_active
) VALUES (
    'whut', '59291450-4d8e-b462-0ef5-64c043962407', 'ce917d0e-ef70-d512-0930-709ba02349e9',
    '舟山宁兴船舶修造有限公司', '技术员',
    '其他相关', 'shore_based', 'C-相邻方向',
    5, 66,
    NULL, '舟山市', '6人', '本科及以上',
    6000, 7999, '500-999人', '节假日福利、公司福利、高温补贴、包食宿',
    '2026-03-25 08:55:28',
    '武汉理工大学', 1, 0,
    '公司:船舶 | 类别:工程技术人员', '目标城市 | 学历门槛可匹配 | 薪资区间与目标有交集',
    '2026-08-14 15:52:23', '2026-08-14 15:52:23', 1
)
ON CONFLICT(source, source_job_id) DO UPDATE SET
    source_employer_id=excluded.source_employer_id,
    employer_name=excluded.employer_name,
    job_title=excluded.job_title,
    target_track=excluded.target_track,
    job_nature=excluded.job_nature,
    recommendation=excluded.recommendation,
    market_relevance_score=excluded.market_relevance_score,
    personal_fit_score=excluded.personal_fit_score,
    province=excluded.province,
    city=excluded.city,
    headcount=excluded.headcount,
    education=excluded.education,
    salary_min=excluded.salary_min,
    salary_max=excluded.salary_max,
    company_size=excluded.company_size,
    benefits=excluded.benefits,
    publish_time=excluded.publish_time,
    school_name=excluded.school_name,
    school_platform_listed=excluded.school_platform_listed,
    on_campus_verified=excluded.on_campus_verified,
    market_reason=excluded.market_reason,
    personal_fit_reason=excluded.personal_fit_reason,
    last_seen_at=excluded.last_seen_at,
    is_active=1,
    updated_at=CURRENT_TIMESTAMP;
INSERT INTO career_job_snapshots (
    source, source_job_id, snapshot_time,
    employer_name, job_title, target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    city, education, salary_min, salary_max, headcount, benefits,
    publish_time, school_platform_listed, on_campus_verified
) VALUES (
    'whut', '59291450-4d8e-b462-0ef5-64c043962407', '2026-08-14 15:52:23',
    '舟山宁兴船舶修造有限公司', '技术员', '其他相关', 'shore_based', 'C-相邻方向',
    5, 66,
    '舟山市', '本科及以上', 6000, 7999, '6人', '节假日福利、公司福利、高温补贴、包食宿',
    '2026-03-25 08:55:28', 1, 0
);
INSERT INTO career_employers
(source_employer_id, canonical_name, raw_name, company_size, source, first_seen_at, last_seen_at)
SELECT
'ce917d0e-ef70-d512-0930-709ba02349e9', '舟山宁兴船舶修造有限公司', '舟山宁兴船舶修造有限公司', '500-999人', 'whut', '2026-08-14 15:52:23', '2026-08-14 15:52:23'
WHERE NOT EXISTS (
    SELECT 1 FROM career_employers
    WHERE source='whut' AND source_employer_id='ce917d0e-ef70-d512-0930-709ba02349e9'
);
UPDATE career_employers
SET canonical_name='舟山宁兴船舶修造有限公司',
    raw_name='舟山宁兴船舶修造有限公司',
    company_size='500-999人',
    last_seen_at='2026-08-14 15:52:23',
    updated_at=CURRENT_TIMESTAMP
WHERE source='whut' AND source_employer_id='ce917d0e-ef70-d512-0930-709ba02349e9';
INSERT INTO career_job_postings (
    source, source_job_id, source_employer_id,
    employer_name, job_title,
    target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    province, city, headcount, education,
    salary_min, salary_max, company_size, benefits,
    publish_time,
    school_name, school_platform_listed, on_campus_verified,
    market_reason, personal_fit_reason,
    first_seen_at, last_seen_at, is_active
) VALUES (
    'whut', '0c594005-4677-cce3-030d-9faaeaa28208', 'ce917d0e-ef70-d512-0930-709ba02349e9',
    '舟山宁兴船舶修造有限公司', '计划管理员',
    '其他相关', 'shore_based', 'C-相邻方向',
    4, 66,
    NULL, '舟山市', '2人', '本科及以上',
    6000, 7999, '500-999人', '节假日福利、公司福利、高温补贴、包食宿',
    '2026-03-25 08:55:28',
    '武汉理工大学', 1, 0,
    '公司:船舶', '目标城市 | 学历门槛可匹配 | 薪资区间与目标有交集',
    '2026-08-14 15:52:23', '2026-08-14 15:52:23', 1
)
ON CONFLICT(source, source_job_id) DO UPDATE SET
    source_employer_id=excluded.source_employer_id,
    employer_name=excluded.employer_name,
    job_title=excluded.job_title,
    target_track=excluded.target_track,
    job_nature=excluded.job_nature,
    recommendation=excluded.recommendation,
    market_relevance_score=excluded.market_relevance_score,
    personal_fit_score=excluded.personal_fit_score,
    province=excluded.province,
    city=excluded.city,
    headcount=excluded.headcount,
    education=excluded.education,
    salary_min=excluded.salary_min,
    salary_max=excluded.salary_max,
    company_size=excluded.company_size,
    benefits=excluded.benefits,
    publish_time=excluded.publish_time,
    school_name=excluded.school_name,
    school_platform_listed=excluded.school_platform_listed,
    on_campus_verified=excluded.on_campus_verified,
    market_reason=excluded.market_reason,
    personal_fit_reason=excluded.personal_fit_reason,
    last_seen_at=excluded.last_seen_at,
    is_active=1,
    updated_at=CURRENT_TIMESTAMP;
INSERT INTO career_job_snapshots (
    source, source_job_id, snapshot_time,
    employer_name, job_title, target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    city, education, salary_min, salary_max, headcount, benefits,
    publish_time, school_platform_listed, on_campus_verified
) VALUES (
    'whut', '0c594005-4677-cce3-030d-9faaeaa28208', '2026-08-14 15:52:23',
    '舟山宁兴船舶修造有限公司', '计划管理员', '其他相关', 'shore_based', 'C-相邻方向',
    4, 66,
    '舟山市', '本科及以上', 6000, 7999, '2人', '节假日福利、公司福利、高温补贴、包食宿',
    '2026-03-25 08:55:28', 1, 0
);
INSERT INTO career_employers
(source_employer_id, canonical_name, raw_name, company_size, source, first_seen_at, last_seen_at)
SELECT
'ce917d0e-ef70-d512-0930-709ba02349e9', '舟山宁兴船舶修造有限公司', '舟山宁兴船舶修造有限公司', '500-999人', 'whut', '2026-08-14 15:52:23', '2026-08-14 15:52:23'
WHERE NOT EXISTS (
    SELECT 1 FROM career_employers
    WHERE source='whut' AND source_employer_id='ce917d0e-ef70-d512-0930-709ba02349e9'
);
UPDATE career_employers
SET canonical_name='舟山宁兴船舶修造有限公司',
    raw_name='舟山宁兴船舶修造有限公司',
    company_size='500-999人',
    last_seen_at='2026-08-14 15:52:23',
    updated_at=CURRENT_TIMESTAMP
WHERE source='whut' AND source_employer_id='ce917d0e-ef70-d512-0930-709ba02349e9';
INSERT INTO career_job_postings (
    source, source_job_id, source_employer_id,
    employer_name, job_title,
    target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    province, city, headcount, education,
    salary_min, salary_max, company_size, benefits,
    publish_time,
    school_name, school_platform_listed, on_campus_verified,
    market_reason, personal_fit_reason,
    first_seen_at, last_seen_at, is_active
) VALUES (
    'whut', 'ef60bbf2-3642-86a7-ea6a-1da3eea0c891', 'ce917d0e-ef70-d512-0930-709ba02349e9',
    '舟山宁兴船舶修造有限公司', '涂装现场管理员',
    '其他相关', 'shore_based', 'C-相邻方向',
    4, 66,
    NULL, '舟山市', '2人', '本科及以上',
    6000, 7999, '500-999人', '节假日福利、公司福利、高温补贴、包食宿',
    '2026-03-25 08:55:28',
    '武汉理工大学', 1, 0,
    '公司:船舶', '目标城市 | 学历门槛可匹配 | 薪资区间与目标有交集',
    '2026-08-14 15:52:23', '2026-08-14 15:52:23', 1
)
ON CONFLICT(source, source_job_id) DO UPDATE SET
    source_employer_id=excluded.source_employer_id,
    employer_name=excluded.employer_name,
    job_title=excluded.job_title,
    target_track=excluded.target_track,
    job_nature=excluded.job_nature,
    recommendation=excluded.recommendation,
    market_relevance_score=excluded.market_relevance_score,
    personal_fit_score=excluded.personal_fit_score,
    province=excluded.province,
    city=excluded.city,
    headcount=excluded.headcount,
    education=excluded.education,
    salary_min=excluded.salary_min,
    salary_max=excluded.salary_max,
    company_size=excluded.company_size,
    benefits=excluded.benefits,
    publish_time=excluded.publish_time,
    school_name=excluded.school_name,
    school_platform_listed=excluded.school_platform_listed,
    on_campus_verified=excluded.on_campus_verified,
    market_reason=excluded.market_reason,
    personal_fit_reason=excluded.personal_fit_reason,
    last_seen_at=excluded.last_seen_at,
    is_active=1,
    updated_at=CURRENT_TIMESTAMP;
INSERT INTO career_job_snapshots (
    source, source_job_id, snapshot_time,
    employer_name, job_title, target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    city, education, salary_min, salary_max, headcount, benefits,
    publish_time, school_platform_listed, on_campus_verified
) VALUES (
    'whut', 'ef60bbf2-3642-86a7-ea6a-1da3eea0c891', '2026-08-14 15:52:23',
    '舟山宁兴船舶修造有限公司', '涂装现场管理员', '其他相关', 'shore_based', 'C-相邻方向',
    4, 66,
    '舟山市', '本科及以上', 6000, 7999, '2人', '节假日福利、公司福利、高温补贴、包食宿',
    '2026-03-25 08:55:28', 1, 0
);
INSERT INTO career_employers
(source_employer_id, canonical_name, raw_name, company_size, source, first_seen_at, last_seen_at)
SELECT
'ce917d0e-ef70-d512-0930-709ba02349e9', '舟山宁兴船舶修造有限公司', '舟山宁兴船舶修造有限公司', '500-999人', 'whut', '2026-08-14 15:52:23', '2026-08-14 15:52:23'
WHERE NOT EXISTS (
    SELECT 1 FROM career_employers
    WHERE source='whut' AND source_employer_id='ce917d0e-ef70-d512-0930-709ba02349e9'
);
UPDATE career_employers
SET canonical_name='舟山宁兴船舶修造有限公司',
    raw_name='舟山宁兴船舶修造有限公司',
    company_size='500-999人',
    last_seen_at='2026-08-14 15:52:23',
    updated_at=CURRENT_TIMESTAMP
WHERE source='whut' AND source_employer_id='ce917d0e-ef70-d512-0930-709ba02349e9';
INSERT INTO career_job_postings (
    source, source_job_id, source_employer_id,
    employer_name, job_title,
    target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    province, city, headcount, education,
    salary_min, salary_max, company_size, benefits,
    publish_time,
    school_name, school_platform_listed, on_campus_verified,
    market_reason, personal_fit_reason,
    first_seen_at, last_seen_at, is_active
) VALUES (
    'whut', '10e06ad1-1058-777a-6acc-f6a3024e7a02', 'ce917d0e-ef70-d512-0930-709ba02349e9',
    '舟山宁兴船舶修造有限公司', '综合文员',
    '其他相关', 'shore_based', 'C-相邻方向',
    4, 66,
    NULL, '舟山市', '3人', '本科及以上',
    6000, 7999, '500-999人', '节假日福利、公司福利、高温补贴、包食宿',
    '2026-03-25 08:55:28',
    '武汉理工大学', 1, 0,
    '公司:船舶', '目标城市 | 学历门槛可匹配 | 薪资区间与目标有交集',
    '2026-08-14 15:52:23', '2026-08-14 15:52:23', 1
)
ON CONFLICT(source, source_job_id) DO UPDATE SET
    source_employer_id=excluded.source_employer_id,
    employer_name=excluded.employer_name,
    job_title=excluded.job_title,
    target_track=excluded.target_track,
    job_nature=excluded.job_nature,
    recommendation=excluded.recommendation,
    market_relevance_score=excluded.market_relevance_score,
    personal_fit_score=excluded.personal_fit_score,
    province=excluded.province,
    city=excluded.city,
    headcount=excluded.headcount,
    education=excluded.education,
    salary_min=excluded.salary_min,
    salary_max=excluded.salary_max,
    company_size=excluded.company_size,
    benefits=excluded.benefits,
    publish_time=excluded.publish_time,
    school_name=excluded.school_name,
    school_platform_listed=excluded.school_platform_listed,
    on_campus_verified=excluded.on_campus_verified,
    market_reason=excluded.market_reason,
    personal_fit_reason=excluded.personal_fit_reason,
    last_seen_at=excluded.last_seen_at,
    is_active=1,
    updated_at=CURRENT_TIMESTAMP;
INSERT INTO career_job_snapshots (
    source, source_job_id, snapshot_time,
    employer_name, job_title, target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    city, education, salary_min, salary_max, headcount, benefits,
    publish_time, school_platform_listed, on_campus_verified
) VALUES (
    'whut', '10e06ad1-1058-777a-6acc-f6a3024e7a02', '2026-08-14 15:52:23',
    '舟山宁兴船舶修造有限公司', '综合文员', '其他相关', 'shore_based', 'C-相邻方向',
    4, 66,
    '舟山市', '本科及以上', 6000, 7999, '3人', '节假日福利、公司福利、高温补贴、包食宿',
    '2026-03-25 08:55:28', 1, 0
);
INSERT INTO career_employers
(source_employer_id, canonical_name, raw_name, company_size, source, first_seen_at, last_seen_at)
SELECT
'ce917d0e-ef70-d512-0930-709ba02349e9', '舟山宁兴船舶修造有限公司', '舟山宁兴船舶修造有限公司', '500-999人', 'whut', '2026-08-14 15:52:23', '2026-08-14 15:52:23'
WHERE NOT EXISTS (
    SELECT 1 FROM career_employers
    WHERE source='whut' AND source_employer_id='ce917d0e-ef70-d512-0930-709ba02349e9'
);
UPDATE career_employers
SET canonical_name='舟山宁兴船舶修造有限公司',
    raw_name='舟山宁兴船舶修造有限公司',
    company_size='500-999人',
    last_seen_at='2026-08-14 15:52:23',
    updated_at=CURRENT_TIMESTAMP
WHERE source='whut' AND source_employer_id='ce917d0e-ef70-d512-0930-709ba02349e9';
INSERT INTO career_job_postings (
    source, source_job_id, source_employer_id,
    employer_name, job_title,
    target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    province, city, headcount, education,
    salary_min, salary_max, company_size, benefits,
    publish_time,
    school_name, school_platform_listed, on_campus_verified,
    market_reason, personal_fit_reason,
    first_seen_at, last_seen_at, is_active
) VALUES (
    'whut', '55c45d49-de09-8585-6c54-3fa85345d59b', 'ce917d0e-ef70-d512-0930-709ba02349e9',
    '舟山宁兴船舶修造有限公司', '安全员',
    '其他相关', 'shore_based', 'C-相邻方向',
    4, 66,
    NULL, '舟山市', '3人', '本科及以上',
    6000, 7999, '500-999人', '节假日福利、公司福利、高温补贴、包食宿',
    '2026-03-25 08:55:28',
    '武汉理工大学', 1, 0,
    '公司:船舶', '目标城市 | 学历门槛可匹配 | 薪资区间与目标有交集',
    '2026-08-14 15:52:23', '2026-08-14 15:52:23', 1
)
ON CONFLICT(source, source_job_id) DO UPDATE SET
    source_employer_id=excluded.source_employer_id,
    employer_name=excluded.employer_name,
    job_title=excluded.job_title,
    target_track=excluded.target_track,
    job_nature=excluded.job_nature,
    recommendation=excluded.recommendation,
    market_relevance_score=excluded.market_relevance_score,
    personal_fit_score=excluded.personal_fit_score,
    province=excluded.province,
    city=excluded.city,
    headcount=excluded.headcount,
    education=excluded.education,
    salary_min=excluded.salary_min,
    salary_max=excluded.salary_max,
    company_size=excluded.company_size,
    benefits=excluded.benefits,
    publish_time=excluded.publish_time,
    school_name=excluded.school_name,
    school_platform_listed=excluded.school_platform_listed,
    on_campus_verified=excluded.on_campus_verified,
    market_reason=excluded.market_reason,
    personal_fit_reason=excluded.personal_fit_reason,
    last_seen_at=excluded.last_seen_at,
    is_active=1,
    updated_at=CURRENT_TIMESTAMP;
INSERT INTO career_job_snapshots (
    source, source_job_id, snapshot_time,
    employer_name, job_title, target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    city, education, salary_min, salary_max, headcount, benefits,
    publish_time, school_platform_listed, on_campus_verified
) VALUES (
    'whut', '55c45d49-de09-8585-6c54-3fa85345d59b', '2026-08-14 15:52:23',
    '舟山宁兴船舶修造有限公司', '安全员', '其他相关', 'shore_based', 'C-相邻方向',
    4, 66,
    '舟山市', '本科及以上', 6000, 7999, '3人', '节假日福利、公司福利、高温补贴、包食宿',
    '2026-03-25 08:55:28', 1, 0
);
INSERT INTO career_employers
(source_employer_id, canonical_name, raw_name, company_size, source, first_seen_at, last_seen_at)
SELECT
'ce917d0e-ef70-d512-0930-709ba02349e9', '舟山宁兴船舶修造有限公司', '舟山宁兴船舶修造有限公司', '500-999人', 'whut', '2026-08-14 15:52:23', '2026-08-14 15:52:23'
WHERE NOT EXISTS (
    SELECT 1 FROM career_employers
    WHERE source='whut' AND source_employer_id='ce917d0e-ef70-d512-0930-709ba02349e9'
);
UPDATE career_employers
SET canonical_name='舟山宁兴船舶修造有限公司',
    raw_name='舟山宁兴船舶修造有限公司',
    company_size='500-999人',
    last_seen_at='2026-08-14 15:52:23',
    updated_at=CURRENT_TIMESTAMP
WHERE source='whut' AND source_employer_id='ce917d0e-ef70-d512-0930-709ba02349e9';
INSERT INTO career_job_postings (
    source, source_job_id, source_employer_id,
    employer_name, job_title,
    target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    province, city, headcount, education,
    salary_min, salary_max, company_size, benefits,
    publish_time,
    school_name, school_platform_listed, on_campus_verified,
    market_reason, personal_fit_reason,
    first_seen_at, last_seen_at, is_active
) VALUES (
    'whut', 'dc4fb55a-0b5c-6306-9148-3729b3f41fd6', 'ce917d0e-ef70-d512-0930-709ba02349e9',
    '舟山宁兴船舶修造有限公司', '采购员',
    '其他相关', 'shore_based', 'C-相邻方向',
    4, 66,
    NULL, '舟山市', '2人', '本科及以上',
    6000, 7999, '500-999人', '节假日福利、公司福利、高温补贴、包食宿',
    '2026-03-25 08:55:28',
    '武汉理工大学', 1, 0,
    '公司:船舶', '目标城市 | 学历门槛可匹配 | 薪资区间与目标有交集',
    '2026-08-14 15:52:23', '2026-08-14 15:52:23', 1
)
ON CONFLICT(source, source_job_id) DO UPDATE SET
    source_employer_id=excluded.source_employer_id,
    employer_name=excluded.employer_name,
    job_title=excluded.job_title,
    target_track=excluded.target_track,
    job_nature=excluded.job_nature,
    recommendation=excluded.recommendation,
    market_relevance_score=excluded.market_relevance_score,
    personal_fit_score=excluded.personal_fit_score,
    province=excluded.province,
    city=excluded.city,
    headcount=excluded.headcount,
    education=excluded.education,
    salary_min=excluded.salary_min,
    salary_max=excluded.salary_max,
    company_size=excluded.company_size,
    benefits=excluded.benefits,
    publish_time=excluded.publish_time,
    school_name=excluded.school_name,
    school_platform_listed=excluded.school_platform_listed,
    on_campus_verified=excluded.on_campus_verified,
    market_reason=excluded.market_reason,
    personal_fit_reason=excluded.personal_fit_reason,
    last_seen_at=excluded.last_seen_at,
    is_active=1,
    updated_at=CURRENT_TIMESTAMP;
INSERT INTO career_job_snapshots (
    source, source_job_id, snapshot_time,
    employer_name, job_title, target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    city, education, salary_min, salary_max, headcount, benefits,
    publish_time, school_platform_listed, on_campus_verified
) VALUES (
    'whut', 'dc4fb55a-0b5c-6306-9148-3729b3f41fd6', '2026-08-14 15:52:23',
    '舟山宁兴船舶修造有限公司', '采购员', '其他相关', 'shore_based', 'C-相邻方向',
    4, 66,
    '舟山市', '本科及以上', 6000, 7999, '2人', '节假日福利、公司福利、高温补贴、包食宿',
    '2026-03-25 08:55:28', 1, 0
);
INSERT INTO career_employers
(source_employer_id, canonical_name, raw_name, company_size, source, first_seen_at, last_seen_at)
SELECT
'ce917d0e-ef70-d512-0930-709ba02349e9', '舟山宁兴船舶修造有限公司', '舟山宁兴船舶修造有限公司', '500-999人', 'whut', '2026-08-14 15:52:23', '2026-08-14 15:52:23'
WHERE NOT EXISTS (
    SELECT 1 FROM career_employers
    WHERE source='whut' AND source_employer_id='ce917d0e-ef70-d512-0930-709ba02349e9'
);
UPDATE career_employers
SET canonical_name='舟山宁兴船舶修造有限公司',
    raw_name='舟山宁兴船舶修造有限公司',
    company_size='500-999人',
    last_seen_at='2026-08-14 15:52:23',
    updated_at=CURRENT_TIMESTAMP
WHERE source='whut' AND source_employer_id='ce917d0e-ef70-d512-0930-709ba02349e9';
INSERT INTO career_job_postings (
    source, source_job_id, source_employer_id,
    employer_name, job_title,
    target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    province, city, headcount, education,
    salary_min, salary_max, company_size, benefits,
    publish_time,
    school_name, school_platform_listed, on_campus_verified,
    market_reason, personal_fit_reason,
    first_seen_at, last_seen_at, is_active
) VALUES (
    'whut', '4cbd0570-a4b4-3a64-9079-66126db0fe13', 'ce917d0e-ef70-d512-0930-709ba02349e9',
    '舟山宁兴船舶修造有限公司', '机电建造师',
    '其他相关', 'shore_based', 'C-相邻方向',
    4, 66,
    NULL, '舟山市', '3人', '本科及以上',
    6000, 7999, '500-999人', '节假日福利、公司福利、高温补贴、包食宿',
    '2026-03-25 08:55:28',
    '武汉理工大学', 1, 0,
    '公司:船舶', '目标城市 | 学历门槛可匹配 | 薪资区间与目标有交集',
    '2026-08-14 15:52:23', '2026-08-14 15:52:23', 1
)
ON CONFLICT(source, source_job_id) DO UPDATE SET
    source_employer_id=excluded.source_employer_id,
    employer_name=excluded.employer_name,
    job_title=excluded.job_title,
    target_track=excluded.target_track,
    job_nature=excluded.job_nature,
    recommendation=excluded.recommendation,
    market_relevance_score=excluded.market_relevance_score,
    personal_fit_score=excluded.personal_fit_score,
    province=excluded.province,
    city=excluded.city,
    headcount=excluded.headcount,
    education=excluded.education,
    salary_min=excluded.salary_min,
    salary_max=excluded.salary_max,
    company_size=excluded.company_size,
    benefits=excluded.benefits,
    publish_time=excluded.publish_time,
    school_name=excluded.school_name,
    school_platform_listed=excluded.school_platform_listed,
    on_campus_verified=excluded.on_campus_verified,
    market_reason=excluded.market_reason,
    personal_fit_reason=excluded.personal_fit_reason,
    last_seen_at=excluded.last_seen_at,
    is_active=1,
    updated_at=CURRENT_TIMESTAMP;
INSERT INTO career_job_snapshots (
    source, source_job_id, snapshot_time,
    employer_name, job_title, target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    city, education, salary_min, salary_max, headcount, benefits,
    publish_time, school_platform_listed, on_campus_verified
) VALUES (
    'whut', '4cbd0570-a4b4-3a64-9079-66126db0fe13', '2026-08-14 15:52:23',
    '舟山宁兴船舶修造有限公司', '机电建造师', '其他相关', 'shore_based', 'C-相邻方向',
    4, 66,
    '舟山市', '本科及以上', 6000, 7999, '3人', '节假日福利、公司福利、高温补贴、包食宿',
    '2026-03-25 08:55:28', 1, 0
);
INSERT INTO career_employers
(source_employer_id, canonical_name, raw_name, company_size, source, first_seen_at, last_seen_at)
SELECT
'ce917d0e-ef70-d512-0930-709ba02349e9', '舟山宁兴船舶修造有限公司', '舟山宁兴船舶修造有限公司', '500-999人', 'whut', '2026-08-14 15:52:23', '2026-08-14 15:52:23'
WHERE NOT EXISTS (
    SELECT 1 FROM career_employers
    WHERE source='whut' AND source_employer_id='ce917d0e-ef70-d512-0930-709ba02349e9'
);
UPDATE career_employers
SET canonical_name='舟山宁兴船舶修造有限公司',
    raw_name='舟山宁兴船舶修造有限公司',
    company_size='500-999人',
    last_seen_at='2026-08-14 15:52:23',
    updated_at=CURRENT_TIMESTAMP
WHERE source='whut' AND source_employer_id='ce917d0e-ef70-d512-0930-709ba02349e9';
INSERT INTO career_job_postings (
    source, source_job_id, source_employer_id,
    employer_name, job_title,
    target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    province, city, headcount, education,
    salary_min, salary_max, company_size, benefits,
    publish_time,
    school_name, school_platform_listed, on_campus_verified,
    market_reason, personal_fit_reason,
    first_seen_at, last_seen_at, is_active
) VALUES (
    'whut', '71f992e7-f56b-1266-1c76-7f56c8ec4be1', 'ce917d0e-ef70-d512-0930-709ba02349e9',
    '舟山宁兴船舶修造有限公司', '舾装建造师',
    '其他相关', 'shore_based', 'C-相邻方向',
    4, 66,
    NULL, '舟山市', '3人', '本科及以上',
    6000, 7999, '500-999人', '节假日福利、公司福利、高温补贴、包食宿',
    '2026-03-25 08:55:28',
    '武汉理工大学', 1, 0,
    '公司:船舶', '目标城市 | 学历门槛可匹配 | 薪资区间与目标有交集',
    '2026-08-14 15:52:23', '2026-08-14 15:52:23', 1
)
ON CONFLICT(source, source_job_id) DO UPDATE SET
    source_employer_id=excluded.source_employer_id,
    employer_name=excluded.employer_name,
    job_title=excluded.job_title,
    target_track=excluded.target_track,
    job_nature=excluded.job_nature,
    recommendation=excluded.recommendation,
    market_relevance_score=excluded.market_relevance_score,
    personal_fit_score=excluded.personal_fit_score,
    province=excluded.province,
    city=excluded.city,
    headcount=excluded.headcount,
    education=excluded.education,
    salary_min=excluded.salary_min,
    salary_max=excluded.salary_max,
    company_size=excluded.company_size,
    benefits=excluded.benefits,
    publish_time=excluded.publish_time,
    school_name=excluded.school_name,
    school_platform_listed=excluded.school_platform_listed,
    on_campus_verified=excluded.on_campus_verified,
    market_reason=excluded.market_reason,
    personal_fit_reason=excluded.personal_fit_reason,
    last_seen_at=excluded.last_seen_at,
    is_active=1,
    updated_at=CURRENT_TIMESTAMP;
INSERT INTO career_job_snapshots (
    source, source_job_id, snapshot_time,
    employer_name, job_title, target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    city, education, salary_min, salary_max, headcount, benefits,
    publish_time, school_platform_listed, on_campus_verified
) VALUES (
    'whut', '71f992e7-f56b-1266-1c76-7f56c8ec4be1', '2026-08-14 15:52:23',
    '舟山宁兴船舶修造有限公司', '舾装建造师', '其他相关', 'shore_based', 'C-相邻方向',
    4, 66,
    '舟山市', '本科及以上', 6000, 7999, '3人', '节假日福利、公司福利、高温补贴、包食宿',
    '2026-03-25 08:55:28', 1, 0
);
INSERT INTO career_employers
(source_employer_id, canonical_name, raw_name, company_size, source, first_seen_at, last_seen_at)
SELECT
'ce917d0e-ef70-d512-0930-709ba02349e9', '舟山宁兴船舶修造有限公司', '舟山宁兴船舶修造有限公司', '500-999人', 'whut', '2026-08-14 15:52:23', '2026-08-14 15:52:23'
WHERE NOT EXISTS (
    SELECT 1 FROM career_employers
    WHERE source='whut' AND source_employer_id='ce917d0e-ef70-d512-0930-709ba02349e9'
);
UPDATE career_employers
SET canonical_name='舟山宁兴船舶修造有限公司',
    raw_name='舟山宁兴船舶修造有限公司',
    company_size='500-999人',
    last_seen_at='2026-08-14 15:52:23',
    updated_at=CURRENT_TIMESTAMP
WHERE source='whut' AND source_employer_id='ce917d0e-ef70-d512-0930-709ba02349e9';
INSERT INTO career_job_postings (
    source, source_job_id, source_employer_id,
    employer_name, job_title,
    target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    province, city, headcount, education,
    salary_min, salary_max, company_size, benefits,
    publish_time,
    school_name, school_platform_listed, on_campus_verified,
    market_reason, personal_fit_reason,
    first_seen_at, last_seen_at, is_active
) VALUES (
    'whut', '5bbe1e84-8ed2-dc01-fd71-c6539c2897ba', 'ce917d0e-ef70-d512-0930-709ba02349e9',
    '舟山宁兴船舶修造有限公司', '现场管理员',
    '其他相关', 'shore_based', 'C-相邻方向',
    4, 66,
    NULL, '舟山市', '2人', '本科及以上',
    6000, 7999, '500-999人', '节假日福利、公司福利、高温补贴、包食宿',
    '2026-03-25 08:55:28',
    '武汉理工大学', 1, 0,
    '公司:船舶', '目标城市 | 学历门槛可匹配 | 薪资区间与目标有交集',
    '2026-08-14 15:52:23', '2026-08-14 15:52:23', 1
)
ON CONFLICT(source, source_job_id) DO UPDATE SET
    source_employer_id=excluded.source_employer_id,
    employer_name=excluded.employer_name,
    job_title=excluded.job_title,
    target_track=excluded.target_track,
    job_nature=excluded.job_nature,
    recommendation=excluded.recommendation,
    market_relevance_score=excluded.market_relevance_score,
    personal_fit_score=excluded.personal_fit_score,
    province=excluded.province,
    city=excluded.city,
    headcount=excluded.headcount,
    education=excluded.education,
    salary_min=excluded.salary_min,
    salary_max=excluded.salary_max,
    company_size=excluded.company_size,
    benefits=excluded.benefits,
    publish_time=excluded.publish_time,
    school_name=excluded.school_name,
    school_platform_listed=excluded.school_platform_listed,
    on_campus_verified=excluded.on_campus_verified,
    market_reason=excluded.market_reason,
    personal_fit_reason=excluded.personal_fit_reason,
    last_seen_at=excluded.last_seen_at,
    is_active=1,
    updated_at=CURRENT_TIMESTAMP;
INSERT INTO career_job_snapshots (
    source, source_job_id, snapshot_time,
    employer_name, job_title, target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    city, education, salary_min, salary_max, headcount, benefits,
    publish_time, school_platform_listed, on_campus_verified
) VALUES (
    'whut', '5bbe1e84-8ed2-dc01-fd71-c6539c2897ba', '2026-08-14 15:52:23',
    '舟山宁兴船舶修造有限公司', '现场管理员', '其他相关', 'shore_based', 'C-相邻方向',
    4, 66,
    '舟山市', '本科及以上', 6000, 7999, '2人', '节假日福利、公司福利、高温补贴、包食宿',
    '2026-03-25 08:55:28', 1, 0
);
INSERT INTO career_employers
(source_employer_id, canonical_name, raw_name, company_size, source, first_seen_at, last_seen_at)
SELECT
'ce917d0e-ef70-d512-0930-709ba02349e9', '舟山宁兴船舶修造有限公司', '舟山宁兴船舶修造有限公司', '500-999人', 'whut', '2026-08-14 15:52:23', '2026-08-14 15:52:23'
WHERE NOT EXISTS (
    SELECT 1 FROM career_employers
    WHERE source='whut' AND source_employer_id='ce917d0e-ef70-d512-0930-709ba02349e9'
);
UPDATE career_employers
SET canonical_name='舟山宁兴船舶修造有限公司',
    raw_name='舟山宁兴船舶修造有限公司',
    company_size='500-999人',
    last_seen_at='2026-08-14 15:52:23',
    updated_at=CURRENT_TIMESTAMP
WHERE source='whut' AND source_employer_id='ce917d0e-ef70-d512-0930-709ba02349e9';
INSERT INTO career_job_postings (
    source, source_job_id, source_employer_id,
    employer_name, job_title,
    target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    province, city, headcount, education,
    salary_min, salary_max, company_size, benefits,
    publish_time,
    school_name, school_platform_listed, on_campus_verified,
    market_reason, personal_fit_reason,
    first_seen_at, last_seen_at, is_active
) VALUES (
    'whut', '52f17b1c-f37a-0d92-1328-f2da0e28f2a7', 'ce917d0e-ef70-d512-0930-709ba02349e9',
    '舟山宁兴船舶修造有限公司', '管系建造师',
    '其他相关', 'shore_based', 'C-相邻方向',
    4, 66,
    NULL, '舟山市', '3人', '本科及以上',
    6000, 7999, '500-999人', '节假日福利、公司福利、高温补贴、包食宿',
    '2026-03-25 08:55:28',
    '武汉理工大学', 1, 0,
    '公司:船舶', '目标城市 | 学历门槛可匹配 | 薪资区间与目标有交集',
    '2026-08-14 15:52:23', '2026-08-14 15:52:23', 1
)
ON CONFLICT(source, source_job_id) DO UPDATE SET
    source_employer_id=excluded.source_employer_id,
    employer_name=excluded.employer_name,
    job_title=excluded.job_title,
    target_track=excluded.target_track,
    job_nature=excluded.job_nature,
    recommendation=excluded.recommendation,
    market_relevance_score=excluded.market_relevance_score,
    personal_fit_score=excluded.personal_fit_score,
    province=excluded.province,
    city=excluded.city,
    headcount=excluded.headcount,
    education=excluded.education,
    salary_min=excluded.salary_min,
    salary_max=excluded.salary_max,
    company_size=excluded.company_size,
    benefits=excluded.benefits,
    publish_time=excluded.publish_time,
    school_name=excluded.school_name,
    school_platform_listed=excluded.school_platform_listed,
    on_campus_verified=excluded.on_campus_verified,
    market_reason=excluded.market_reason,
    personal_fit_reason=excluded.personal_fit_reason,
    last_seen_at=excluded.last_seen_at,
    is_active=1,
    updated_at=CURRENT_TIMESTAMP;
INSERT INTO career_job_snapshots (
    source, source_job_id, snapshot_time,
    employer_name, job_title, target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    city, education, salary_min, salary_max, headcount, benefits,
    publish_time, school_platform_listed, on_campus_verified
) VALUES (
    'whut', '52f17b1c-f37a-0d92-1328-f2da0e28f2a7', '2026-08-14 15:52:23',
    '舟山宁兴船舶修造有限公司', '管系建造师', '其他相关', 'shore_based', 'C-相邻方向',
    4, 66,
    '舟山市', '本科及以上', 6000, 7999, '3人', '节假日福利、公司福利、高温补贴、包食宿',
    '2026-03-25 08:55:28', 1, 0
);
INSERT INTO career_employers
(source_employer_id, canonical_name, raw_name, company_size, source, first_seen_at, last_seen_at)
SELECT
'd2c6ab03-17c6-389c-5e0c-2e45ea1b7efb', '常石（上海）船舶设计有限公司', '常石（上海）船舶设计有限公司', '50-99人', 'whut', '2026-08-14 15:52:23', '2026-08-14 15:52:23'
WHERE NOT EXISTS (
    SELECT 1 FROM career_employers
    WHERE source='whut' AND source_employer_id='d2c6ab03-17c6-389c-5e0c-2e45ea1b7efb'
);
UPDATE career_employers
SET canonical_name='常石（上海）船舶设计有限公司',
    raw_name='常石（上海）船舶设计有限公司',
    company_size='50-99人',
    last_seen_at='2026-08-14 15:52:23',
    updated_at=CURRENT_TIMESTAMP
WHERE source='whut' AND source_employer_id='d2c6ab03-17c6-389c-5e0c-2e45ea1b7efb';
INSERT INTO career_job_postings (
    source, source_job_id, source_employer_id,
    employer_name, job_title,
    target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    province, city, headcount, education,
    salary_min, salary_max, company_size, benefits,
    publish_time,
    school_name, school_platform_listed, on_campus_verified,
    market_reason, personal_fit_reason,
    first_seen_at, last_seen_at, is_active
) VALUES (
    'whut', '27945f69-f3b3-78f9-8d8f-b24481437af8', 'd2c6ab03-17c6-389c-5e0c-2e45ea1b7efb',
    '常石（上海）船舶设计有限公司', '船舶机舱设计师',
    '其他相关', 'shore_based', 'C-相邻方向',
    10, 66,
    NULL, '市辖区', '5人', '本科及以上',
    8000, 9999, '50-99人', '交通补贴、重大疾病保险、一线城市、周末双休、租房补贴',
    '2026-03-31 16:06:32',
    '武汉理工大学', 1, 0,
    '岗位:船舶 | 公司:船舶 | 类别:工程技术人员', '目标城市 | 学历门槛可匹配 | 薪资区间与目标有交集',
    '2026-08-14 15:52:23', '2026-08-14 15:52:23', 1
)
ON CONFLICT(source, source_job_id) DO UPDATE SET
    source_employer_id=excluded.source_employer_id,
    employer_name=excluded.employer_name,
    job_title=excluded.job_title,
    target_track=excluded.target_track,
    job_nature=excluded.job_nature,
    recommendation=excluded.recommendation,
    market_relevance_score=excluded.market_relevance_score,
    personal_fit_score=excluded.personal_fit_score,
    province=excluded.province,
    city=excluded.city,
    headcount=excluded.headcount,
    education=excluded.education,
    salary_min=excluded.salary_min,
    salary_max=excluded.salary_max,
    company_size=excluded.company_size,
    benefits=excluded.benefits,
    publish_time=excluded.publish_time,
    school_name=excluded.school_name,
    school_platform_listed=excluded.school_platform_listed,
    on_campus_verified=excluded.on_campus_verified,
    market_reason=excluded.market_reason,
    personal_fit_reason=excluded.personal_fit_reason,
    last_seen_at=excluded.last_seen_at,
    is_active=1,
    updated_at=CURRENT_TIMESTAMP;
INSERT INTO career_job_snapshots (
    source, source_job_id, snapshot_time,
    employer_name, job_title, target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    city, education, salary_min, salary_max, headcount, benefits,
    publish_time, school_platform_listed, on_campus_verified
) VALUES (
    'whut', '27945f69-f3b3-78f9-8d8f-b24481437af8', '2026-08-14 15:52:23',
    '常石（上海）船舶设计有限公司', '船舶机舱设计师', '其他相关', 'shore_based', 'C-相邻方向',
    10, 66,
    '市辖区', '本科及以上', 8000, 9999, '5人', '交通补贴、重大疾病保险、一线城市、周末双休、租房补贴',
    '2026-03-31 16:06:32', 1, 0
);
INSERT INTO career_employers
(source_employer_id, canonical_name, raw_name, company_size, source, first_seen_at, last_seen_at)
SELECT
'5d8618fe-4851-3924-ef6c-436094b5899b', '上港集团九江港务有限公司', '上港集团九江港务有限公司', '100-499人', 'whut', '2026-08-14 15:52:23', '2026-08-14 15:52:23'
WHERE NOT EXISTS (
    SELECT 1 FROM career_employers
    WHERE source='whut' AND source_employer_id='5d8618fe-4851-3924-ef6c-436094b5899b'
);
UPDATE career_employers
SET canonical_name='上港集团九江港务有限公司',
    raw_name='上港集团九江港务有限公司',
    company_size='100-499人',
    last_seen_at='2026-08-14 15:52:23',
    updated_at=CURRENT_TIMESTAMP
WHERE source='whut' AND source_employer_id='5d8618fe-4851-3924-ef6c-436094b5899b';
INSERT INTO career_job_postings (
    source, source_job_id, source_employer_id,
    employer_name, job_title,
    target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    province, city, headcount, education,
    salary_min, salary_max, company_size, benefits,
    publish_time,
    school_name, school_platform_listed, on_campus_verified,
    market_reason, personal_fit_reason,
    first_seen_at, last_seen_at, is_active
) VALUES (
    'whut', '8180aae6-2b4f-6cc6-49ec-0e2af78c3ae0', '5d8618fe-4851-3924-ef6c-436094b5899b',
    '上港集团九江港务有限公司', '管培生（工程设备）',
    '其他相关', 'shore_based', 'C-相邻方向',
    9, 64,
    NULL, '九江市', '1人', '本科及以上',
    8000, 9999, '100-499人', '节假日福利、公司福利、工龄工资、高温补贴、无责任底薪',
    '2026-04-03 08:29:18',
    '武汉理工大学', 1, 0,
    '公司:港务 | 公司:上港 | 类别:工程技术人员', '学历门槛可匹配 | 薪资区间与目标有交集 | 平台/行业资源加分',
    '2026-08-14 15:52:23', '2026-08-14 15:52:23', 1
)
ON CONFLICT(source, source_job_id) DO UPDATE SET
    source_employer_id=excluded.source_employer_id,
    employer_name=excluded.employer_name,
    job_title=excluded.job_title,
    target_track=excluded.target_track,
    job_nature=excluded.job_nature,
    recommendation=excluded.recommendation,
    market_relevance_score=excluded.market_relevance_score,
    personal_fit_score=excluded.personal_fit_score,
    province=excluded.province,
    city=excluded.city,
    headcount=excluded.headcount,
    education=excluded.education,
    salary_min=excluded.salary_min,
    salary_max=excluded.salary_max,
    company_size=excluded.company_size,
    benefits=excluded.benefits,
    publish_time=excluded.publish_time,
    school_name=excluded.school_name,
    school_platform_listed=excluded.school_platform_listed,
    on_campus_verified=excluded.on_campus_verified,
    market_reason=excluded.market_reason,
    personal_fit_reason=excluded.personal_fit_reason,
    last_seen_at=excluded.last_seen_at,
    is_active=1,
    updated_at=CURRENT_TIMESTAMP;
INSERT INTO career_job_snapshots (
    source, source_job_id, snapshot_time,
    employer_name, job_title, target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    city, education, salary_min, salary_max, headcount, benefits,
    publish_time, school_platform_listed, on_campus_verified
) VALUES (
    'whut', '8180aae6-2b4f-6cc6-49ec-0e2af78c3ae0', '2026-08-14 15:52:23',
    '上港集团九江港务有限公司', '管培生（工程设备）', '其他相关', 'shore_based', 'C-相邻方向',
    9, 64,
    '九江市', '本科及以上', 8000, 9999, '1人', '节假日福利、公司福利、工龄工资、高温补贴、无责任底薪',
    '2026-04-03 08:29:18', 1, 0
);
INSERT INTO career_employers
(source_employer_id, canonical_name, raw_name, company_size, source, first_seen_at, last_seen_at)
SELECT
'4b24a533-73a9-d76f-a013-0e8bd47af34b', '中船澄西船舶修造有限公司', '中船澄西船舶修造有限公司', '1000人以上', 'whut', '2026-08-14 15:52:23', '2026-08-14 15:52:23'
WHERE NOT EXISTS (
    SELECT 1 FROM career_employers
    WHERE source='whut' AND source_employer_id='4b24a533-73a9-d76f-a013-0e8bd47af34b'
);
UPDATE career_employers
SET canonical_name='中船澄西船舶修造有限公司',
    raw_name='中船澄西船舶修造有限公司',
    company_size='1000人以上',
    last_seen_at='2026-08-14 15:52:23',
    updated_at=CURRENT_TIMESTAMP
WHERE source='whut' AND source_employer_id='4b24a533-73a9-d76f-a013-0e8bd47af34b';
INSERT INTO career_job_postings (
    source, source_job_id, source_employer_id,
    employer_name, job_title,
    target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    province, city, headcount, education,
    salary_min, salary_max, company_size, benefits,
    publish_time,
    school_name, school_platform_listed, on_campus_verified,
    market_reason, personal_fit_reason,
    first_seen_at, last_seen_at, is_active
) VALUES (
    'whut', '5701b721-2cb4-f659-a7fd-8760b4adeb7b', '4b24a533-73a9-d76f-a013-0e8bd47af34b',
    '中船澄西船舶修造有限公司', '技术工艺岗位',
    '其他相关', 'shore_based', 'C-相邻方向',
    9, 64,
    NULL, '无锡市', '10人', '本科及以上',
    8000, 9999, '1000人以上', '国有央企、带薪年假、产假、法定假日、周末双休',
    '2026-04-02 12:12:38',
    '武汉理工大学', 1, 0,
    '公司:船舶 | 公司:中船 | 类别:工程技术人员', '学历门槛可匹配 | 薪资区间与目标有交集 | 平台/行业资源加分',
    '2026-08-14 15:52:23', '2026-08-14 15:52:23', 1
)
ON CONFLICT(source, source_job_id) DO UPDATE SET
    source_employer_id=excluded.source_employer_id,
    employer_name=excluded.employer_name,
    job_title=excluded.job_title,
    target_track=excluded.target_track,
    job_nature=excluded.job_nature,
    recommendation=excluded.recommendation,
    market_relevance_score=excluded.market_relevance_score,
    personal_fit_score=excluded.personal_fit_score,
    province=excluded.province,
    city=excluded.city,
    headcount=excluded.headcount,
    education=excluded.education,
    salary_min=excluded.salary_min,
    salary_max=excluded.salary_max,
    company_size=excluded.company_size,
    benefits=excluded.benefits,
    publish_time=excluded.publish_time,
    school_name=excluded.school_name,
    school_platform_listed=excluded.school_platform_listed,
    on_campus_verified=excluded.on_campus_verified,
    market_reason=excluded.market_reason,
    personal_fit_reason=excluded.personal_fit_reason,
    last_seen_at=excluded.last_seen_at,
    is_active=1,
    updated_at=CURRENT_TIMESTAMP;
INSERT INTO career_job_snapshots (
    source, source_job_id, snapshot_time,
    employer_name, job_title, target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    city, education, salary_min, salary_max, headcount, benefits,
    publish_time, school_platform_listed, on_campus_verified
) VALUES (
    'whut', '5701b721-2cb4-f659-a7fd-8760b4adeb7b', '2026-08-14 15:52:23',
    '中船澄西船舶修造有限公司', '技术工艺岗位', '其他相关', 'shore_based', 'C-相邻方向',
    9, 64,
    '无锡市', '本科及以上', 8000, 9999, '10人', '国有央企、带薪年假、产假、法定假日、周末双休',
    '2026-04-02 12:12:38', 1, 0
);
INSERT INTO career_employers
(source_employer_id, canonical_name, raw_name, company_size, source, first_seen_at, last_seen_at)
SELECT
'9a08388f-48b8-e40e-4c63-2957b54cd28b', '深圳市招商国际船舶代理有限公司', '深圳市招商国际船舶代理有限公司', '100-499人', 'whut', '2026-08-14 15:52:23', '2026-08-14 15:52:23'
WHERE NOT EXISTS (
    SELECT 1 FROM career_employers
    WHERE source='whut' AND source_employer_id='9a08388f-48b8-e40e-4c63-2957b54cd28b'
);
UPDATE career_employers
SET canonical_name='深圳市招商国际船舶代理有限公司',
    raw_name='深圳市招商国际船舶代理有限公司',
    company_size='100-499人',
    last_seen_at='2026-08-14 15:52:23',
    updated_at=CURRENT_TIMESTAMP
WHERE source='whut' AND source_employer_id='9a08388f-48b8-e40e-4c63-2957b54cd28b';
INSERT INTO career_job_postings (
    source, source_job_id, source_employer_id,
    employer_name, job_title,
    target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    province, city, headcount, education,
    salary_min, salary_max, company_size, benefits,
    publish_time,
    school_name, school_platform_listed, on_campus_verified,
    market_reason, personal_fit_reason,
    first_seen_at, last_seen_at, is_active
) VALUES (
    'whut', 'da5cf1c6-fc92-3079-ae52-7470a7021a93', '9a08388f-48b8-e40e-4c63-2957b54cd28b',
    '深圳市招商国际船舶代理有限公司', '船务综合操作岗',
    '其他相关', 'shore_based', 'C-相邻方向',
    9, 64,
    NULL, '深圳市', '10人', '本科及以上',
    8000, 9999, '100-499人', '国有企业、带薪年假、公司福利、七险一金、上升期，发展空间大',
    '2026-03-24 16:10:36',
    '武汉理工大学', 1, 0,
    '岗位:船务 | 公司:船舶', '学历门槛可匹配 | 薪资区间与目标有交集 | 平台/行业资源加分',
    '2026-08-14 15:52:23', '2026-08-14 15:52:23', 1
)
ON CONFLICT(source, source_job_id) DO UPDATE SET
    source_employer_id=excluded.source_employer_id,
    employer_name=excluded.employer_name,
    job_title=excluded.job_title,
    target_track=excluded.target_track,
    job_nature=excluded.job_nature,
    recommendation=excluded.recommendation,
    market_relevance_score=excluded.market_relevance_score,
    personal_fit_score=excluded.personal_fit_score,
    province=excluded.province,
    city=excluded.city,
    headcount=excluded.headcount,
    education=excluded.education,
    salary_min=excluded.salary_min,
    salary_max=excluded.salary_max,
    company_size=excluded.company_size,
    benefits=excluded.benefits,
    publish_time=excluded.publish_time,
    school_name=excluded.school_name,
    school_platform_listed=excluded.school_platform_listed,
    on_campus_verified=excluded.on_campus_verified,
    market_reason=excluded.market_reason,
    personal_fit_reason=excluded.personal_fit_reason,
    last_seen_at=excluded.last_seen_at,
    is_active=1,
    updated_at=CURRENT_TIMESTAMP;
INSERT INTO career_job_snapshots (
    source, source_job_id, snapshot_time,
    employer_name, job_title, target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    city, education, salary_min, salary_max, headcount, benefits,
    publish_time, school_platform_listed, on_campus_verified
) VALUES (
    'whut', 'da5cf1c6-fc92-3079-ae52-7470a7021a93', '2026-08-14 15:52:23',
    '深圳市招商国际船舶代理有限公司', '船务综合操作岗', '其他相关', 'shore_based', 'C-相邻方向',
    9, 64,
    '深圳市', '本科及以上', 8000, 9999, '10人', '国有企业、带薪年假、公司福利、七险一金、上升期，发展空间大',
    '2026-03-24 16:10:36', 1, 0
);
INSERT INTO career_employers
(source_employer_id, canonical_name, raw_name, company_size, source, first_seen_at, last_seen_at)
SELECT
'603341cc-f654-2a37-0287-06aed32f32b8', '南通通海港口有限公司', '南通通海港口有限公司', '100-499人', 'whut', '2026-08-14 15:52:23', '2026-08-14 15:52:23'
WHERE NOT EXISTS (
    SELECT 1 FROM career_employers
    WHERE source='whut' AND source_employer_id='603341cc-f654-2a37-0287-06aed32f32b8'
);
UPDATE career_employers
SET canonical_name='南通通海港口有限公司',
    raw_name='南通通海港口有限公司',
    company_size='100-499人',
    last_seen_at='2026-08-14 15:52:23',
    updated_at=CURRENT_TIMESTAMP
WHERE source='whut' AND source_employer_id='603341cc-f654-2a37-0287-06aed32f32b8';
INSERT INTO career_job_postings (
    source, source_job_id, source_employer_id,
    employer_name, job_title,
    target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    province, city, headcount, education,
    salary_min, salary_max, company_size, benefits,
    publish_time,
    school_name, school_platform_listed, on_campus_verified,
    market_reason, personal_fit_reason,
    first_seen_at, last_seen_at, is_active
) VALUES (
    'whut', '4338bbcb-36ed-52b2-9549-6bfb379de0f8', '603341cc-f654-2a37-0287-06aed32f32b8',
    '南通通海港口有限公司', '机械技术管理岗',
    '其他相关', 'shore_based', 'C-相邻方向',
    5, 64,
    NULL, '南通市', '1人', '本科及以上',
    6000, 7999, '100-499人', '节假日福利、带薪年假、公司福利、年底十三薪、高温补贴',
    '2026-04-07 17:27:35',
    '武汉理工大学', 1, 0,
    '公司:港口 | 类别:工程技术人员', '学历门槛可匹配 | 薪资区间与目标有交集 | 平台/行业资源加分',
    '2026-08-14 15:52:23', '2026-08-14 15:52:23', 1
)
ON CONFLICT(source, source_job_id) DO UPDATE SET
    source_employer_id=excluded.source_employer_id,
    employer_name=excluded.employer_name,
    job_title=excluded.job_title,
    target_track=excluded.target_track,
    job_nature=excluded.job_nature,
    recommendation=excluded.recommendation,
    market_relevance_score=excluded.market_relevance_score,
    personal_fit_score=excluded.personal_fit_score,
    province=excluded.province,
    city=excluded.city,
    headcount=excluded.headcount,
    education=excluded.education,
    salary_min=excluded.salary_min,
    salary_max=excluded.salary_max,
    company_size=excluded.company_size,
    benefits=excluded.benefits,
    publish_time=excluded.publish_time,
    school_name=excluded.school_name,
    school_platform_listed=excluded.school_platform_listed,
    on_campus_verified=excluded.on_campus_verified,
    market_reason=excluded.market_reason,
    personal_fit_reason=excluded.personal_fit_reason,
    last_seen_at=excluded.last_seen_at,
    is_active=1,
    updated_at=CURRENT_TIMESTAMP;
INSERT INTO career_job_snapshots (
    source, source_job_id, snapshot_time,
    employer_name, job_title, target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    city, education, salary_min, salary_max, headcount, benefits,
    publish_time, school_platform_listed, on_campus_verified
) VALUES (
    'whut', '4338bbcb-36ed-52b2-9549-6bfb379de0f8', '2026-08-14 15:52:23',
    '南通通海港口有限公司', '机械技术管理岗', '其他相关', 'shore_based', 'C-相邻方向',
    5, 64,
    '南通市', '本科及以上', 6000, 7999, '1人', '节假日福利、带薪年假、公司福利、年底十三薪、高温补贴',
    '2026-04-07 17:27:35', 1, 0
);
INSERT INTO career_employers
(source_employer_id, canonical_name, raw_name, company_size, source, first_seen_at, last_seen_at)
SELECT
'03f66c62-a6cf-9442-52cd-e7f4c563b40d', '中船赛思亿（无锡）电气科技有限公司', '中船赛思亿（无锡）电气科技有限公司', '100-499人', 'whut', '2026-08-14 15:52:23', '2026-08-14 15:52:23'
WHERE NOT EXISTS (
    SELECT 1 FROM career_employers
    WHERE source='whut' AND source_employer_id='03f66c62-a6cf-9442-52cd-e7f4c563b40d'
);
UPDATE career_employers
SET canonical_name='中船赛思亿（无锡）电气科技有限公司',
    raw_name='中船赛思亿（无锡）电气科技有限公司',
    company_size='100-499人',
    last_seen_at='2026-08-14 15:52:23',
    updated_at=CURRENT_TIMESTAMP
WHERE source='whut' AND source_employer_id='03f66c62-a6cf-9442-52cd-e7f4c563b40d';
INSERT INTO career_job_postings (
    source, source_job_id, source_employer_id,
    employer_name, job_title,
    target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    province, city, headcount, education,
    salary_min, salary_max, company_size, benefits,
    publish_time,
    school_name, school_platform_listed, on_campus_verified,
    market_reason, personal_fit_reason,
    first_seen_at, last_seen_at, is_active
) VALUES (
    'whut', '86e36ab1-28af-3d7d-7fb1-ed2f84eb8449', '03f66c62-a6cf-9442-52cd-e7f4c563b40d',
    '中船赛思亿（无锡）电气科技有限公司', '销售经理',
    '其他相关', 'shore_based', 'C-相邻方向',
    5, 64,
    NULL, NULL, '5人', '本科及以上',
    8000, 9999, '100-499人', '出差补贴、各种零食、国有企业、热点城市、生日礼金',
    '2026-04-06 13:56:10',
    '武汉理工大学', 1, 0,
    '公司:中船 | 类别:其他专业技术人员', '学历门槛可匹配 | 薪资区间与目标有交集 | 平台/行业资源加分',
    '2026-08-14 15:52:23', '2026-08-14 15:52:23', 1
)
ON CONFLICT(source, source_job_id) DO UPDATE SET
    source_employer_id=excluded.source_employer_id,
    employer_name=excluded.employer_name,
    job_title=excluded.job_title,
    target_track=excluded.target_track,
    job_nature=excluded.job_nature,
    recommendation=excluded.recommendation,
    market_relevance_score=excluded.market_relevance_score,
    personal_fit_score=excluded.personal_fit_score,
    province=excluded.province,
    city=excluded.city,
    headcount=excluded.headcount,
    education=excluded.education,
    salary_min=excluded.salary_min,
    salary_max=excluded.salary_max,
    company_size=excluded.company_size,
    benefits=excluded.benefits,
    publish_time=excluded.publish_time,
    school_name=excluded.school_name,
    school_platform_listed=excluded.school_platform_listed,
    on_campus_verified=excluded.on_campus_verified,
    market_reason=excluded.market_reason,
    personal_fit_reason=excluded.personal_fit_reason,
    last_seen_at=excluded.last_seen_at,
    is_active=1,
    updated_at=CURRENT_TIMESTAMP;
INSERT INTO career_job_snapshots (
    source, source_job_id, snapshot_time,
    employer_name, job_title, target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    city, education, salary_min, salary_max, headcount, benefits,
    publish_time, school_platform_listed, on_campus_verified
) VALUES (
    'whut', '86e36ab1-28af-3d7d-7fb1-ed2f84eb8449', '2026-08-14 15:52:23',
    '中船赛思亿（无锡）电气科技有限公司', '销售经理', '其他相关', 'shore_based', 'C-相邻方向',
    5, 64,
    NULL, '本科及以上', 8000, 9999, '5人', '出差补贴、各种零食、国有企业、热点城市、生日礼金',
    '2026-04-06 13:56:10', 1, 0
);
INSERT INTO career_employers
(source_employer_id, canonical_name, raw_name, company_size, source, first_seen_at, last_seen_at)
SELECT
'03f66c62-a6cf-9442-52cd-e7f4c563b40d', '中船赛思亿（无锡）电气科技有限公司', '中船赛思亿（无锡）电气科技有限公司', '100-499人', 'whut', '2026-08-14 15:52:23', '2026-08-14 15:52:23'
WHERE NOT EXISTS (
    SELECT 1 FROM career_employers
    WHERE source='whut' AND source_employer_id='03f66c62-a6cf-9442-52cd-e7f4c563b40d'
);
UPDATE career_employers
SET canonical_name='中船赛思亿（无锡）电气科技有限公司',
    raw_name='中船赛思亿（无锡）电气科技有限公司',
    company_size='100-499人',
    last_seen_at='2026-08-14 15:52:23',
    updated_at=CURRENT_TIMESTAMP
WHERE source='whut' AND source_employer_id='03f66c62-a6cf-9442-52cd-e7f4c563b40d';
INSERT INTO career_job_postings (
    source, source_job_id, source_employer_id,
    employer_name, job_title,
    target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    province, city, headcount, education,
    salary_min, salary_max, company_size, benefits,
    publish_time,
    school_name, school_platform_listed, on_campus_verified,
    market_reason, personal_fit_reason,
    first_seen_at, last_seen_at, is_active
) VALUES (
    'whut', '830edab5-1bd4-101a-3d57-51cc2c25b720', '03f66c62-a6cf-9442-52cd-e7f4c563b40d',
    '中船赛思亿（无锡）电气科技有限公司', '系统应用技术工程师',
    '其他相关', 'shore_based', 'C-相邻方向',
    5, 64,
    NULL, NULL, '5人', '本科及以上',
    8000, 9999, '100-499人', '出差补贴、各种零食、国有企业、热点城市、生日礼金',
    '2026-04-06 13:56:10',
    '武汉理工大学', 1, 0,
    '公司:中船 | 类别:其他专业技术人员', '学历门槛可匹配 | 薪资区间与目标有交集 | 平台/行业资源加分',
    '2026-08-14 15:52:23', '2026-08-14 15:52:23', 1
)
ON CONFLICT(source, source_job_id) DO UPDATE SET
    source_employer_id=excluded.source_employer_id,
    employer_name=excluded.employer_name,
    job_title=excluded.job_title,
    target_track=excluded.target_track,
    job_nature=excluded.job_nature,
    recommendation=excluded.recommendation,
    market_relevance_score=excluded.market_relevance_score,
    personal_fit_score=excluded.personal_fit_score,
    province=excluded.province,
    city=excluded.city,
    headcount=excluded.headcount,
    education=excluded.education,
    salary_min=excluded.salary_min,
    salary_max=excluded.salary_max,
    company_size=excluded.company_size,
    benefits=excluded.benefits,
    publish_time=excluded.publish_time,
    school_name=excluded.school_name,
    school_platform_listed=excluded.school_platform_listed,
    on_campus_verified=excluded.on_campus_verified,
    market_reason=excluded.market_reason,
    personal_fit_reason=excluded.personal_fit_reason,
    last_seen_at=excluded.last_seen_at,
    is_active=1,
    updated_at=CURRENT_TIMESTAMP;
INSERT INTO career_job_snapshots (
    source, source_job_id, snapshot_time,
    employer_name, job_title, target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    city, education, salary_min, salary_max, headcount, benefits,
    publish_time, school_platform_listed, on_campus_verified
) VALUES (
    'whut', '830edab5-1bd4-101a-3d57-51cc2c25b720', '2026-08-14 15:52:23',
    '中船赛思亿（无锡）电气科技有限公司', '系统应用技术工程师', '其他相关', 'shore_based', 'C-相邻方向',
    5, 64,
    NULL, '本科及以上', 8000, 9999, '5人', '出差补贴、各种零食、国有企业、热点城市、生日礼金',
    '2026-04-06 13:56:10', 1, 0
);
INSERT INTO career_employers
(source_employer_id, canonical_name, raw_name, company_size, source, first_seen_at, last_seen_at)
SELECT
'e9d3604a-4afc-2664-d0a8-d0c0eac0caef', '莆田港务集团有限公司', '莆田港务集团有限公司', '500-999人', 'whut', '2026-08-14 15:52:23', '2026-08-14 15:52:23'
WHERE NOT EXISTS (
    SELECT 1 FROM career_employers
    WHERE source='whut' AND source_employer_id='e9d3604a-4afc-2664-d0a8-d0c0eac0caef'
);
UPDATE career_employers
SET canonical_name='莆田港务集团有限公司',
    raw_name='莆田港务集团有限公司',
    company_size='500-999人',
    last_seen_at='2026-08-14 15:52:23',
    updated_at=CURRENT_TIMESTAMP
WHERE source='whut' AND source_employer_id='e9d3604a-4afc-2664-d0a8-d0c0eac0caef';
INSERT INTO career_job_postings (
    source, source_job_id, source_employer_id,
    employer_name, job_title,
    target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    province, city, headcount, education,
    salary_min, salary_max, company_size, benefits,
    publish_time,
    school_name, school_platform_listed, on_campus_verified,
    market_reason, personal_fit_reason,
    first_seen_at, last_seen_at, is_active
) VALUES (
    'whut', '4490d411-7123-966b-532d-66182791a03f', 'e9d3604a-4afc-2664-d0a8-d0c0eac0caef',
    '莆田港务集团有限公司', '设备操作/检修岗',
    '其他相关', 'shore_based', 'C-相邻方向',
    5, 64,
    NULL, '莆田市', '5人', '本科及以上',
    8000, 9999, '500-999人', '节假日福利、包食宿',
    '2026-04-02 12:12:35',
    '武汉理工大学', 1, 0,
    '公司:港务 | 类别:生产和运输设备操作人员', '学历门槛可匹配 | 薪资区间与目标有交集 | 平台/行业资源加分',
    '2026-08-14 15:52:23', '2026-08-14 15:52:23', 1
)
ON CONFLICT(source, source_job_id) DO UPDATE SET
    source_employer_id=excluded.source_employer_id,
    employer_name=excluded.employer_name,
    job_title=excluded.job_title,
    target_track=excluded.target_track,
    job_nature=excluded.job_nature,
    recommendation=excluded.recommendation,
    market_relevance_score=excluded.market_relevance_score,
    personal_fit_score=excluded.personal_fit_score,
    province=excluded.province,
    city=excluded.city,
    headcount=excluded.headcount,
    education=excluded.education,
    salary_min=excluded.salary_min,
    salary_max=excluded.salary_max,
    company_size=excluded.company_size,
    benefits=excluded.benefits,
    publish_time=excluded.publish_time,
    school_name=excluded.school_name,
    school_platform_listed=excluded.school_platform_listed,
    on_campus_verified=excluded.on_campus_verified,
    market_reason=excluded.market_reason,
    personal_fit_reason=excluded.personal_fit_reason,
    last_seen_at=excluded.last_seen_at,
    is_active=1,
    updated_at=CURRENT_TIMESTAMP;
INSERT INTO career_job_snapshots (
    source, source_job_id, snapshot_time,
    employer_name, job_title, target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    city, education, salary_min, salary_max, headcount, benefits,
    publish_time, school_platform_listed, on_campus_verified
) VALUES (
    'whut', '4490d411-7123-966b-532d-66182791a03f', '2026-08-14 15:52:23',
    '莆田港务集团有限公司', '设备操作/检修岗', '其他相关', 'shore_based', 'C-相邻方向',
    5, 64,
    '莆田市', '本科及以上', 8000, 9999, '5人', '节假日福利、包食宿',
    '2026-04-02 12:12:35', 1, 0
);
INSERT INTO career_employers
(source_employer_id, canonical_name, raw_name, company_size, source, first_seen_at, last_seen_at)
SELECT
'e9d3604a-4afc-2664-d0a8-d0c0eac0caef', '莆田港务集团有限公司', '莆田港务集团有限公司', '500-999人', 'whut', '2026-08-14 15:52:23', '2026-08-14 15:52:23'
WHERE NOT EXISTS (
    SELECT 1 FROM career_employers
    WHERE source='whut' AND source_employer_id='e9d3604a-4afc-2664-d0a8-d0c0eac0caef'
);
UPDATE career_employers
SET canonical_name='莆田港务集团有限公司',
    raw_name='莆田港务集团有限公司',
    company_size='500-999人',
    last_seen_at='2026-08-14 15:52:23',
    updated_at=CURRENT_TIMESTAMP
WHERE source='whut' AND source_employer_id='e9d3604a-4afc-2664-d0a8-d0c0eac0caef';
INSERT INTO career_job_postings (
    source, source_job_id, source_employer_id,
    employer_name, job_title,
    target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    province, city, headcount, education,
    salary_min, salary_max, company_size, benefits,
    publish_time,
    school_name, school_platform_listed, on_campus_verified,
    market_reason, personal_fit_reason,
    first_seen_at, last_seen_at, is_active
) VALUES (
    'whut', 'c0b8ee70-d389-b576-49bb-3a4f1894cf80', 'e9d3604a-4afc-2664-d0a8-d0c0eac0caef',
    '莆田港务集团有限公司', '技术信息岗',
    '其他相关', 'shore_based', 'C-相邻方向',
    5, 64,
    NULL, '莆田市', '2人', '本科及以上',
    8000, 9999, '500-999人', '节假日福利、包食宿',
    '2026-04-02 12:12:35',
    '武汉理工大学', 1, 0,
    '公司:港务 | 类别:生产和运输设备操作人员', '学历门槛可匹配 | 薪资区间与目标有交集 | 平台/行业资源加分',
    '2026-08-14 15:52:23', '2026-08-14 15:52:23', 1
)
ON CONFLICT(source, source_job_id) DO UPDATE SET
    source_employer_id=excluded.source_employer_id,
    employer_name=excluded.employer_name,
    job_title=excluded.job_title,
    target_track=excluded.target_track,
    job_nature=excluded.job_nature,
    recommendation=excluded.recommendation,
    market_relevance_score=excluded.market_relevance_score,
    personal_fit_score=excluded.personal_fit_score,
    province=excluded.province,
    city=excluded.city,
    headcount=excluded.headcount,
    education=excluded.education,
    salary_min=excluded.salary_min,
    salary_max=excluded.salary_max,
    company_size=excluded.company_size,
    benefits=excluded.benefits,
    publish_time=excluded.publish_time,
    school_name=excluded.school_name,
    school_platform_listed=excluded.school_platform_listed,
    on_campus_verified=excluded.on_campus_verified,
    market_reason=excluded.market_reason,
    personal_fit_reason=excluded.personal_fit_reason,
    last_seen_at=excluded.last_seen_at,
    is_active=1,
    updated_at=CURRENT_TIMESTAMP;
INSERT INTO career_job_snapshots (
    source, source_job_id, snapshot_time,
    employer_name, job_title, target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    city, education, salary_min, salary_max, headcount, benefits,
    publish_time, school_platform_listed, on_campus_verified
) VALUES (
    'whut', 'c0b8ee70-d389-b576-49bb-3a4f1894cf80', '2026-08-14 15:52:23',
    '莆田港务集团有限公司', '技术信息岗', '其他相关', 'shore_based', 'C-相邻方向',
    5, 64,
    '莆田市', '本科及以上', 8000, 9999, '2人', '节假日福利、包食宿',
    '2026-04-02 12:12:35', 1, 0
);
INSERT INTO career_employers
(source_employer_id, canonical_name, raw_name, company_size, source, first_seen_at, last_seen_at)
SELECT
'9a08388f-48b8-e40e-4c63-2957b54cd28b', '深圳市招商国际船舶代理有限公司', '深圳市招商国际船舶代理有限公司', '100-499人', 'whut', '2026-08-14 15:52:23', '2026-08-14 15:52:23'
WHERE NOT EXISTS (
    SELECT 1 FROM career_employers
    WHERE source='whut' AND source_employer_id='9a08388f-48b8-e40e-4c63-2957b54cd28b'
);
UPDATE career_employers
SET canonical_name='深圳市招商国际船舶代理有限公司',
    raw_name='深圳市招商国际船舶代理有限公司',
    company_size='100-499人',
    last_seen_at='2026-08-14 15:52:23',
    updated_at=CURRENT_TIMESTAMP
WHERE source='whut' AND source_employer_id='9a08388f-48b8-e40e-4c63-2957b54cd28b';
INSERT INTO career_job_postings (
    source, source_job_id, source_employer_id,
    employer_name, job_title,
    target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    province, city, headcount, education,
    salary_min, salary_max, company_size, benefits,
    publish_time,
    school_name, school_platform_listed, on_campus_verified,
    market_reason, personal_fit_reason,
    first_seen_at, last_seen_at, is_active
) VALUES (
    'whut', 'b33b5097-05b1-0f95-440d-a8d46a65e700', '9a08388f-48b8-e40e-4c63-2957b54cd28b',
    '深圳市招商国际船舶代理有限公司', 'AI数据工程师',
    '其他相关', 'shore_based', 'C-相邻方向',
    5, 64,
    NULL, '深圳市', '2人', '本科及以上',
    8000, 9999, '100-499人', '国有企业、带薪年假、公司福利、七险一金、上升期，发展空间大',
    '2026-03-24 16:10:36',
    '武汉理工大学', 1, 0,
    '公司:船舶 | 类别:工程技术人员', '学历门槛可匹配 | 薪资区间与目标有交集 | 平台/行业资源加分',
    '2026-08-14 15:52:23', '2026-08-14 15:52:23', 1
)
ON CONFLICT(source, source_job_id) DO UPDATE SET
    source_employer_id=excluded.source_employer_id,
    employer_name=excluded.employer_name,
    job_title=excluded.job_title,
    target_track=excluded.target_track,
    job_nature=excluded.job_nature,
    recommendation=excluded.recommendation,
    market_relevance_score=excluded.market_relevance_score,
    personal_fit_score=excluded.personal_fit_score,
    province=excluded.province,
    city=excluded.city,
    headcount=excluded.headcount,
    education=excluded.education,
    salary_min=excluded.salary_min,
    salary_max=excluded.salary_max,
    company_size=excluded.company_size,
    benefits=excluded.benefits,
    publish_time=excluded.publish_time,
    school_name=excluded.school_name,
    school_platform_listed=excluded.school_platform_listed,
    on_campus_verified=excluded.on_campus_verified,
    market_reason=excluded.market_reason,
    personal_fit_reason=excluded.personal_fit_reason,
    last_seen_at=excluded.last_seen_at,
    is_active=1,
    updated_at=CURRENT_TIMESTAMP;
INSERT INTO career_job_snapshots (
    source, source_job_id, snapshot_time,
    employer_name, job_title, target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    city, education, salary_min, salary_max, headcount, benefits,
    publish_time, school_platform_listed, on_campus_verified
) VALUES (
    'whut', 'b33b5097-05b1-0f95-440d-a8d46a65e700', '2026-08-14 15:52:23',
    '深圳市招商国际船舶代理有限公司', 'AI数据工程师', '其他相关', 'shore_based', 'C-相邻方向',
    5, 64,
    '深圳市', '本科及以上', 8000, 9999, '2人', '国有企业、带薪年假、公司福利、七险一金、上升期，发展空间大',
    '2026-03-24 16:10:36', 1, 0
);
INSERT INTO career_employers
(source_employer_id, canonical_name, raw_name, company_size, source, first_seen_at, last_seen_at)
SELECT
'603341cc-f654-2a37-0287-06aed32f32b8', '南通通海港口有限公司', '南通通海港口有限公司', '100-499人', 'whut', '2026-08-14 15:52:23', '2026-08-14 15:52:23'
WHERE NOT EXISTS (
    SELECT 1 FROM career_employers
    WHERE source='whut' AND source_employer_id='603341cc-f654-2a37-0287-06aed32f32b8'
);
UPDATE career_employers
SET canonical_name='南通通海港口有限公司',
    raw_name='南通通海港口有限公司',
    company_size='100-499人',
    last_seen_at='2026-08-14 15:52:23',
    updated_at=CURRENT_TIMESTAMP
WHERE source='whut' AND source_employer_id='603341cc-f654-2a37-0287-06aed32f32b8';
INSERT INTO career_job_postings (
    source, source_job_id, source_employer_id,
    employer_name, job_title,
    target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    province, city, headcount, education,
    salary_min, salary_max, company_size, benefits,
    publish_time,
    school_name, school_platform_listed, on_campus_verified,
    market_reason, personal_fit_reason,
    first_seen_at, last_seen_at, is_active
) VALUES (
    'whut', '35b22163-721c-dcf1-4b34-0f4c17eba248', '603341cc-f654-2a37-0287-06aed32f32b8',
    '南通通海港口有限公司', '市场营销员',
    '其他相关', 'shore_based', 'C-相邻方向',
    4, 64,
    NULL, '南通市', '2人', '本科及以上',
    6000, 7999, '100-499人', '节假日福利、带薪年假、公司福利、年底十三薪、高温补贴',
    '2026-04-07 17:27:35',
    '武汉理工大学', 1, 0,
    '公司:港口', '学历门槛可匹配 | 薪资区间与目标有交集 | 平台/行业资源加分',
    '2026-08-14 15:52:23', '2026-08-14 15:52:23', 1
)
ON CONFLICT(source, source_job_id) DO UPDATE SET
    source_employer_id=excluded.source_employer_id,
    employer_name=excluded.employer_name,
    job_title=excluded.job_title,
    target_track=excluded.target_track,
    job_nature=excluded.job_nature,
    recommendation=excluded.recommendation,
    market_relevance_score=excluded.market_relevance_score,
    personal_fit_score=excluded.personal_fit_score,
    province=excluded.province,
    city=excluded.city,
    headcount=excluded.headcount,
    education=excluded.education,
    salary_min=excluded.salary_min,
    salary_max=excluded.salary_max,
    company_size=excluded.company_size,
    benefits=excluded.benefits,
    publish_time=excluded.publish_time,
    school_name=excluded.school_name,
    school_platform_listed=excluded.school_platform_listed,
    on_campus_verified=excluded.on_campus_verified,
    market_reason=excluded.market_reason,
    personal_fit_reason=excluded.personal_fit_reason,
    last_seen_at=excluded.last_seen_at,
    is_active=1,
    updated_at=CURRENT_TIMESTAMP;
INSERT INTO career_job_snapshots (
    source, source_job_id, snapshot_time,
    employer_name, job_title, target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    city, education, salary_min, salary_max, headcount, benefits,
    publish_time, school_platform_listed, on_campus_verified
) VALUES (
    'whut', '35b22163-721c-dcf1-4b34-0f4c17eba248', '2026-08-14 15:52:23',
    '南通通海港口有限公司', '市场营销员', '其他相关', 'shore_based', 'C-相邻方向',
    4, 64,
    '南通市', '本科及以上', 6000, 7999, '2人', '节假日福利、带薪年假、公司福利、年底十三薪、高温补贴',
    '2026-04-07 17:27:35', 1, 0
);
INSERT INTO career_employers
(source_employer_id, canonical_name, raw_name, company_size, source, first_seen_at, last_seen_at)
SELECT
'603341cc-f654-2a37-0287-06aed32f32b8', '南通通海港口有限公司', '南通通海港口有限公司', '100-499人', 'whut', '2026-08-14 15:52:23', '2026-08-14 15:52:23'
WHERE NOT EXISTS (
    SELECT 1 FROM career_employers
    WHERE source='whut' AND source_employer_id='603341cc-f654-2a37-0287-06aed32f32b8'
);
UPDATE career_employers
SET canonical_name='南通通海港口有限公司',
    raw_name='南通通海港口有限公司',
    company_size='100-499人',
    last_seen_at='2026-08-14 15:52:23',
    updated_at=CURRENT_TIMESTAMP
WHERE source='whut' AND source_employer_id='603341cc-f654-2a37-0287-06aed32f32b8';
INSERT INTO career_job_postings (
    source, source_job_id, source_employer_id,
    employer_name, job_title,
    target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    province, city, headcount, education,
    salary_min, salary_max, company_size, benefits,
    publish_time,
    school_name, school_platform_listed, on_campus_verified,
    market_reason, personal_fit_reason,
    first_seen_at, last_seen_at, is_active
) VALUES (
    'whut', '44361e4e-9ceb-a8ec-bb06-9ded5bad1913', '603341cc-f654-2a37-0287-06aed32f32b8',
    '南通通海港口有限公司', '安全环保员',
    '其他相关', 'shore_based', 'C-相邻方向',
    4, 64,
    NULL, '南通市', '2人', '本科及以上',
    6000, 7999, '100-499人', '节假日福利、带薪年假、公司福利、年底十三薪、高温补贴',
    '2026-04-07 17:27:35',
    '武汉理工大学', 1, 0,
    '公司:港口', '学历门槛可匹配 | 薪资区间与目标有交集 | 平台/行业资源加分',
    '2026-08-14 15:52:23', '2026-08-14 15:52:23', 1
)
ON CONFLICT(source, source_job_id) DO UPDATE SET
    source_employer_id=excluded.source_employer_id,
    employer_name=excluded.employer_name,
    job_title=excluded.job_title,
    target_track=excluded.target_track,
    job_nature=excluded.job_nature,
    recommendation=excluded.recommendation,
    market_relevance_score=excluded.market_relevance_score,
    personal_fit_score=excluded.personal_fit_score,
    province=excluded.province,
    city=excluded.city,
    headcount=excluded.headcount,
    education=excluded.education,
    salary_min=excluded.salary_min,
    salary_max=excluded.salary_max,
    company_size=excluded.company_size,
    benefits=excluded.benefits,
    publish_time=excluded.publish_time,
    school_name=excluded.school_name,
    school_platform_listed=excluded.school_platform_listed,
    on_campus_verified=excluded.on_campus_verified,
    market_reason=excluded.market_reason,
    personal_fit_reason=excluded.personal_fit_reason,
    last_seen_at=excluded.last_seen_at,
    is_active=1,
    updated_at=CURRENT_TIMESTAMP;
INSERT INTO career_job_snapshots (
    source, source_job_id, snapshot_time,
    employer_name, job_title, target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    city, education, salary_min, salary_max, headcount, benefits,
    publish_time, school_platform_listed, on_campus_verified
) VALUES (
    'whut', '44361e4e-9ceb-a8ec-bb06-9ded5bad1913', '2026-08-14 15:52:23',
    '南通通海港口有限公司', '安全环保员', '其他相关', 'shore_based', 'C-相邻方向',
    4, 64,
    '南通市', '本科及以上', 6000, 7999, '2人', '节假日福利、带薪年假、公司福利、年底十三薪、高温补贴',
    '2026-04-07 17:27:35', 1, 0
);
INSERT INTO career_employers
(source_employer_id, canonical_name, raw_name, company_size, source, first_seen_at, last_seen_at)
SELECT
'c64182bc-72a7-62a3-4a3d-bf07343db281', '招商局金陵船舶（江苏）有限公司', '招商局金陵船舶（江苏）有限公司', '500-999人', 'whut', '2026-08-14 15:52:23', '2026-08-14 15:52:23'
WHERE NOT EXISTS (
    SELECT 1 FROM career_employers
    WHERE source='whut' AND source_employer_id='c64182bc-72a7-62a3-4a3d-bf07343db281'
);
UPDATE career_employers
SET canonical_name='招商局金陵船舶（江苏）有限公司',
    raw_name='招商局金陵船舶（江苏）有限公司',
    company_size='500-999人',
    last_seen_at='2026-08-14 15:52:23',
    updated_at=CURRENT_TIMESTAMP
WHERE source='whut' AND source_employer_id='c64182bc-72a7-62a3-4a3d-bf07343db281';
INSERT INTO career_job_postings (
    source, source_job_id, source_employer_id,
    employer_name, job_title,
    target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    province, city, headcount, education,
    salary_min, salary_max, company_size, benefits,
    publish_time,
    school_name, school_platform_listed, on_campus_verified,
    market_reason, personal_fit_reason,
    first_seen_at, last_seen_at, is_active
) VALUES (
    'whut', '33f169a0-dd51-457d-6bdd-d64bcea82f69', 'c64182bc-72a7-62a3-4a3d-bf07343db281',
    '招商局金陵船舶（江苏）有限公司', '设计岗/生产管理岗',
    '其他相关', 'shore_based', 'C-相邻方向',
    4, 64,
    NULL, '扬州市', '15人', '本科及以上',
    8000, 9999, '500-999人', '出差补贴、节假日福利、带薪年假、高温补贴、包食宿',
    '2026-04-07 13:05:38',
    '武汉理工大学', 1, 0,
    '公司:船舶', '学历门槛可匹配 | 薪资区间与目标有交集 | 平台/行业资源加分',
    '2026-08-14 15:52:23', '2026-08-14 15:52:23', 1
)
ON CONFLICT(source, source_job_id) DO UPDATE SET
    source_employer_id=excluded.source_employer_id,
    employer_name=excluded.employer_name,
    job_title=excluded.job_title,
    target_track=excluded.target_track,
    job_nature=excluded.job_nature,
    recommendation=excluded.recommendation,
    market_relevance_score=excluded.market_relevance_score,
    personal_fit_score=excluded.personal_fit_score,
    province=excluded.province,
    city=excluded.city,
    headcount=excluded.headcount,
    education=excluded.education,
    salary_min=excluded.salary_min,
    salary_max=excluded.salary_max,
    company_size=excluded.company_size,
    benefits=excluded.benefits,
    publish_time=excluded.publish_time,
    school_name=excluded.school_name,
    school_platform_listed=excluded.school_platform_listed,
    on_campus_verified=excluded.on_campus_verified,
    market_reason=excluded.market_reason,
    personal_fit_reason=excluded.personal_fit_reason,
    last_seen_at=excluded.last_seen_at,
    is_active=1,
    updated_at=CURRENT_TIMESTAMP;
INSERT INTO career_job_snapshots (
    source, source_job_id, snapshot_time,
    employer_name, job_title, target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    city, education, salary_min, salary_max, headcount, benefits,
    publish_time, school_platform_listed, on_campus_verified
) VALUES (
    'whut', '33f169a0-dd51-457d-6bdd-d64bcea82f69', '2026-08-14 15:52:23',
    '招商局金陵船舶（江苏）有限公司', '设计岗/生产管理岗', '其他相关', 'shore_based', 'C-相邻方向',
    4, 64,
    '扬州市', '本科及以上', 8000, 9999, '15人', '出差补贴、节假日福利、带薪年假、高温补贴、包食宿',
    '2026-04-07 13:05:38', 1, 0
);
INSERT INTO career_employers
(source_employer_id, canonical_name, raw_name, company_size, source, first_seen_at, last_seen_at)
SELECT
'9a08388f-48b8-e40e-4c63-2957b54cd28b', '深圳市招商国际船舶代理有限公司', '深圳市招商国际船舶代理有限公司', '100-499人', 'whut', '2026-08-14 15:52:23', '2026-08-14 15:52:23'
WHERE NOT EXISTS (
    SELECT 1 FROM career_employers
    WHERE source='whut' AND source_employer_id='9a08388f-48b8-e40e-4c63-2957b54cd28b'
);
UPDATE career_employers
SET canonical_name='深圳市招商国际船舶代理有限公司',
    raw_name='深圳市招商国际船舶代理有限公司',
    company_size='100-499人',
    last_seen_at='2026-08-14 15:52:23',
    updated_at=CURRENT_TIMESTAMP
WHERE source='whut' AND source_employer_id='9a08388f-48b8-e40e-4c63-2957b54cd28b';
INSERT INTO career_job_postings (
    source, source_job_id, source_employer_id,
    employer_name, job_title,
    target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    province, city, headcount, education,
    salary_min, salary_max, company_size, benefits,
    publish_time,
    school_name, school_platform_listed, on_campus_verified,
    market_reason, personal_fit_reason,
    first_seen_at, last_seen_at, is_active
) VALUES (
    'whut', '5a3e4329-be27-9fea-26f2-388fd022ea2a', '9a08388f-48b8-e40e-4c63-2957b54cd28b',
    '深圳市招商国际船舶代理有限公司', '货代操作',
    '其他相关', 'shore_based', 'C-相邻方向',
    4, 64,
    NULL, '深圳市', '2人', '本科及以上',
    6000, 7999, '100-499人', '国有企业、带薪年假、公司福利、七险一金、上升期，发展空间大',
    '2026-03-24 16:10:36',
    '武汉理工大学', 1, 0,
    '公司:船舶', '学历门槛可匹配 | 薪资区间与目标有交集 | 平台/行业资源加分',
    '2026-08-14 15:52:23', '2026-08-14 15:52:23', 1
)
ON CONFLICT(source, source_job_id) DO UPDATE SET
    source_employer_id=excluded.source_employer_id,
    employer_name=excluded.employer_name,
    job_title=excluded.job_title,
    target_track=excluded.target_track,
    job_nature=excluded.job_nature,
    recommendation=excluded.recommendation,
    market_relevance_score=excluded.market_relevance_score,
    personal_fit_score=excluded.personal_fit_score,
    province=excluded.province,
    city=excluded.city,
    headcount=excluded.headcount,
    education=excluded.education,
    salary_min=excluded.salary_min,
    salary_max=excluded.salary_max,
    company_size=excluded.company_size,
    benefits=excluded.benefits,
    publish_time=excluded.publish_time,
    school_name=excluded.school_name,
    school_platform_listed=excluded.school_platform_listed,
    on_campus_verified=excluded.on_campus_verified,
    market_reason=excluded.market_reason,
    personal_fit_reason=excluded.personal_fit_reason,
    last_seen_at=excluded.last_seen_at,
    is_active=1,
    updated_at=CURRENT_TIMESTAMP;
INSERT INTO career_job_snapshots (
    source, source_job_id, snapshot_time,
    employer_name, job_title, target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    city, education, salary_min, salary_max, headcount, benefits,
    publish_time, school_platform_listed, on_campus_verified
) VALUES (
    'whut', '5a3e4329-be27-9fea-26f2-388fd022ea2a', '2026-08-14 15:52:23',
    '深圳市招商国际船舶代理有限公司', '货代操作', '其他相关', 'shore_based', 'C-相邻方向',
    4, 64,
    '深圳市', '本科及以上', 6000, 7999, '2人', '国有企业、带薪年假、公司福利、七险一金、上升期，发展空间大',
    '2026-03-24 16:10:36', 1, 0
);
INSERT INTO career_employers
(source_employer_id, canonical_name, raw_name, company_size, source, first_seen_at, last_seen_at)
SELECT
'9a08388f-48b8-e40e-4c63-2957b54cd28b', '深圳市招商国际船舶代理有限公司', '深圳市招商国际船舶代理有限公司', '100-499人', 'whut', '2026-08-14 15:52:23', '2026-08-14 15:52:23'
WHERE NOT EXISTS (
    SELECT 1 FROM career_employers
    WHERE source='whut' AND source_employer_id='9a08388f-48b8-e40e-4c63-2957b54cd28b'
);
UPDATE career_employers
SET canonical_name='深圳市招商国际船舶代理有限公司',
    raw_name='深圳市招商国际船舶代理有限公司',
    company_size='100-499人',
    last_seen_at='2026-08-14 15:52:23',
    updated_at=CURRENT_TIMESTAMP
WHERE source='whut' AND source_employer_id='9a08388f-48b8-e40e-4c63-2957b54cd28b';
INSERT INTO career_job_postings (
    source, source_job_id, source_employer_id,
    employer_name, job_title,
    target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    province, city, headcount, education,
    salary_min, salary_max, company_size, benefits,
    publish_time,
    school_name, school_platform_listed, on_campus_verified,
    market_reason, personal_fit_reason,
    first_seen_at, last_seen_at, is_active
) VALUES (
    'whut', '392a02af-4dc6-6153-84bc-b51f9e8621cf', '9a08388f-48b8-e40e-4c63-2957b54cd28b',
    '深圳市招商国际船舶代理有限公司', '市场专员（市场拓展/市场分析）',
    '其他相关', 'shore_based', 'C-相邻方向',
    4, 64,
    NULL, '深圳市', '2人', '本科及以上',
    8000, 9999, '100-499人', '国有企业、六险一金、公司福利、上升期，发展空间大、高温补贴',
    '2026-03-24 16:10:36',
    '武汉理工大学', 1, 0,
    '公司:船舶', '学历门槛可匹配 | 薪资区间与目标有交集 | 平台/行业资源加分',
    '2026-08-14 15:52:23', '2026-08-14 15:52:23', 1
)
ON CONFLICT(source, source_job_id) DO UPDATE SET
    source_employer_id=excluded.source_employer_id,
    employer_name=excluded.employer_name,
    job_title=excluded.job_title,
    target_track=excluded.target_track,
    job_nature=excluded.job_nature,
    recommendation=excluded.recommendation,
    market_relevance_score=excluded.market_relevance_score,
    personal_fit_score=excluded.personal_fit_score,
    province=excluded.province,
    city=excluded.city,
    headcount=excluded.headcount,
    education=excluded.education,
    salary_min=excluded.salary_min,
    salary_max=excluded.salary_max,
    company_size=excluded.company_size,
    benefits=excluded.benefits,
    publish_time=excluded.publish_time,
    school_name=excluded.school_name,
    school_platform_listed=excluded.school_platform_listed,
    on_campus_verified=excluded.on_campus_verified,
    market_reason=excluded.market_reason,
    personal_fit_reason=excluded.personal_fit_reason,
    last_seen_at=excluded.last_seen_at,
    is_active=1,
    updated_at=CURRENT_TIMESTAMP;
INSERT INTO career_job_snapshots (
    source, source_job_id, snapshot_time,
    employer_name, job_title, target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    city, education, salary_min, salary_max, headcount, benefits,
    publish_time, school_platform_listed, on_campus_verified
) VALUES (
    'whut', '392a02af-4dc6-6153-84bc-b51f9e8621cf', '2026-08-14 15:52:23',
    '深圳市招商国际船舶代理有限公司', '市场专员（市场拓展/市场分析）', '其他相关', 'shore_based', 'C-相邻方向',
    4, 64,
    '深圳市', '本科及以上', 8000, 9999, '2人', '国有企业、六险一金、公司福利、上升期，发展空间大、高温补贴',
    '2026-03-24 16:10:36', 1, 0
);
INSERT INTO career_employers
(source_employer_id, canonical_name, raw_name, company_size, source, first_seen_at, last_seen_at)
SELECT
'd8241bfc-ac92-caa0-64de-8122d011c21b', '江苏港口集装箱集团有限公司', '江苏港口集装箱集团有限公司', '500-999人', 'whut', '2026-08-14 15:52:23', '2026-08-14 15:52:23'
WHERE NOT EXISTS (
    SELECT 1 FROM career_employers
    WHERE source='whut' AND source_employer_id='d8241bfc-ac92-caa0-64de-8122d011c21b'
);
UPDATE career_employers
SET canonical_name='江苏港口集装箱集团有限公司',
    raw_name='江苏港口集装箱集团有限公司',
    company_size='500-999人',
    last_seen_at='2026-08-14 15:52:23',
    updated_at=CURRENT_TIMESTAMP
WHERE source='whut' AND source_employer_id='d8241bfc-ac92-caa0-64de-8122d011c21b';
INSERT INTO career_job_postings (
    source, source_job_id, source_employer_id,
    employer_name, job_title,
    target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    province, city, headcount, education,
    salary_min, salary_max, company_size, benefits,
    publish_time,
    school_name, school_platform_listed, on_campus_verified,
    market_reason, personal_fit_reason,
    first_seen_at, last_seen_at, is_active
) VALUES (
    'whut', '56be9ce9-075d-e688-f703-d06a879e7438', 'd8241bfc-ac92-caa0-64de-8122d011c21b',
    '江苏港口集装箱集团有限公司', '机务管理岗（船舶监造）',
    '其他相关', 'shore_based', 'C-相邻方向',
    13, 64,
    NULL, '苏州市', '10人', '本科及以上',
    6000, 7999, '500-999人', '出差补贴、节假日福利、七险一金、高温补贴、租房补贴',
    '2026-03-31 16:06:29',
    '武汉理工大学', 1, 0,
    '岗位:船舶 | 公司:港口 | 公司:集装箱', '学历门槛可匹配 | 薪资区间与目标有交集 | 平台/行业资源加分',
    '2026-08-14 15:52:23', '2026-08-14 15:52:23', 1
)
ON CONFLICT(source, source_job_id) DO UPDATE SET
    source_employer_id=excluded.source_employer_id,
    employer_name=excluded.employer_name,
    job_title=excluded.job_title,
    target_track=excluded.target_track,
    job_nature=excluded.job_nature,
    recommendation=excluded.recommendation,
    market_relevance_score=excluded.market_relevance_score,
    personal_fit_score=excluded.personal_fit_score,
    province=excluded.province,
    city=excluded.city,
    headcount=excluded.headcount,
    education=excluded.education,
    salary_min=excluded.salary_min,
    salary_max=excluded.salary_max,
    company_size=excluded.company_size,
    benefits=excluded.benefits,
    publish_time=excluded.publish_time,
    school_name=excluded.school_name,
    school_platform_listed=excluded.school_platform_listed,
    on_campus_verified=excluded.on_campus_verified,
    market_reason=excluded.market_reason,
    personal_fit_reason=excluded.personal_fit_reason,
    last_seen_at=excluded.last_seen_at,
    is_active=1,
    updated_at=CURRENT_TIMESTAMP;
INSERT INTO career_job_snapshots (
    source, source_job_id, snapshot_time,
    employer_name, job_title, target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    city, education, salary_min, salary_max, headcount, benefits,
    publish_time, school_platform_listed, on_campus_verified
) VALUES (
    'whut', '56be9ce9-075d-e688-f703-d06a879e7438', '2026-08-14 15:52:23',
    '江苏港口集装箱集团有限公司', '机务管理岗（船舶监造）', '其他相关', 'shore_based', 'C-相邻方向',
    13, 64,
    '苏州市', '本科及以上', 6000, 7999, '10人', '出差补贴、节假日福利、七险一金、高温补贴、租房补贴',
    '2026-03-31 16:06:29', 1, 0
);
INSERT INTO career_employers
(source_employer_id, canonical_name, raw_name, company_size, source, first_seen_at, last_seen_at)
SELECT
'06327b18-bc41-d114-4028-d25a9c32b20f', '江苏省船舶与海洋工程设计研究院', '江苏省船舶与海洋工程设计研究院', '1-49人', 'whut', '2026-08-14 15:52:23', '2026-08-14 15:52:23'
WHERE NOT EXISTS (
    SELECT 1 FROM career_employers
    WHERE source='whut' AND source_employer_id='06327b18-bc41-d114-4028-d25a9c32b20f'
);
UPDATE career_employers
SET canonical_name='江苏省船舶与海洋工程设计研究院',
    raw_name='江苏省船舶与海洋工程设计研究院',
    company_size='1-49人',
    last_seen_at='2026-08-14 15:52:23',
    updated_at=CURRENT_TIMESTAMP
WHERE source='whut' AND source_employer_id='06327b18-bc41-d114-4028-d25a9c32b20f';
INSERT INTO career_job_postings (
    source, source_job_id, source_employer_id,
    employer_name, job_title,
    target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    province, city, headcount, education,
    salary_min, salary_max, company_size, benefits,
    publish_time,
    school_name, school_platform_listed, on_campus_verified,
    market_reason, personal_fit_reason,
    first_seen_at, last_seen_at, is_active
) VALUES (
    'whut', 'eba2a4d1-6796-c01f-78d3-88e4d9e1f541', '06327b18-bc41-d114-4028-d25a9c32b20f',
    '江苏省船舶与海洋工程设计研究院', '船舶工程师',
    '其他相关', 'shore_based', 'C-相邻方向',
    9, 61,
    NULL, '镇江市', '3人', '硕士及以上',
    10000, 14999, '1-49人', '岗位补贴、节假日福利、宜居城市、生日礼金',
    '2026-04-02 12:12:38',
    '武汉理工大学', 1, 0,
    '岗位:船舶 | 公司:船舶', '薪资区间与目标有交集 | 平台/行业资源加分',
    '2026-08-14 15:52:23', '2026-08-14 15:52:23', 1
)
ON CONFLICT(source, source_job_id) DO UPDATE SET
    source_employer_id=excluded.source_employer_id,
    employer_name=excluded.employer_name,
    job_title=excluded.job_title,
    target_track=excluded.target_track,
    job_nature=excluded.job_nature,
    recommendation=excluded.recommendation,
    market_relevance_score=excluded.market_relevance_score,
    personal_fit_score=excluded.personal_fit_score,
    province=excluded.province,
    city=excluded.city,
    headcount=excluded.headcount,
    education=excluded.education,
    salary_min=excluded.salary_min,
    salary_max=excluded.salary_max,
    company_size=excluded.company_size,
    benefits=excluded.benefits,
    publish_time=excluded.publish_time,
    school_name=excluded.school_name,
    school_platform_listed=excluded.school_platform_listed,
    on_campus_verified=excluded.on_campus_verified,
    market_reason=excluded.market_reason,
    personal_fit_reason=excluded.personal_fit_reason,
    last_seen_at=excluded.last_seen_at,
    is_active=1,
    updated_at=CURRENT_TIMESTAMP;
INSERT INTO career_job_snapshots (
    source, source_job_id, snapshot_time,
    employer_name, job_title, target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    city, education, salary_min, salary_max, headcount, benefits,
    publish_time, school_platform_listed, on_campus_verified
) VALUES (
    'whut', 'eba2a4d1-6796-c01f-78d3-88e4d9e1f541', '2026-08-14 15:52:23',
    '江苏省船舶与海洋工程设计研究院', '船舶工程师', '其他相关', 'shore_based', 'C-相邻方向',
    9, 61,
    '镇江市', '硕士及以上', 10000, 14999, '3人', '岗位补贴、节假日福利、宜居城市、生日礼金',
    '2026-04-02 12:12:38', 1, 0
);
INSERT INTO career_employers
(source_employer_id, canonical_name, raw_name, company_size, source, first_seen_at, last_seen_at)
SELECT
'2530bf20-7e50-fd08-10fd-e65e4c514eac', '中国船舶科学研究中心', '中国船舶科学研究中心', '1000人以上', 'whut', '2026-08-14 15:52:23', '2026-08-14 15:52:23'
WHERE NOT EXISTS (
    SELECT 1 FROM career_employers
    WHERE source='whut' AND source_employer_id='2530bf20-7e50-fd08-10fd-e65e4c514eac'
);
UPDATE career_employers
SET canonical_name='中国船舶科学研究中心',
    raw_name='中国船舶科学研究中心',
    company_size='1000人以上',
    last_seen_at='2026-08-14 15:52:23',
    updated_at=CURRENT_TIMESTAMP
WHERE source='whut' AND source_employer_id='2530bf20-7e50-fd08-10fd-e65e4c514eac';
INSERT INTO career_job_postings (
    source, source_job_id, source_employer_id,
    employer_name, job_title,
    target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    province, city, headcount, education,
    salary_min, salary_max, company_size, benefits,
    publish_time,
    school_name, school_platform_listed, on_campus_verified,
    market_reason, personal_fit_reason,
    first_seen_at, last_seen_at, is_active
) VALUES (
    'whut', '1fa79278-0937-2774-eaba-d6d924c6cd16', '2530bf20-7e50-fd08-10fd-e65e4c514eac',
    '中国船舶科学研究中心', '科研',
    '其他相关', 'shore_based', 'C-相邻方向',
    8, 61,
    NULL, '无锡市', '10人', '硕士及以上',
    10000, 14999, '1000人以上', '事业单位、节假日福利、宜居城市、全面薪酬福利',
    '2026-04-07 17:27:41',
    '武汉理工大学', 1, 0,
    '公司:船舶 | 公司:中国船舶', '薪资区间与目标有交集 | 平台/行业资源加分',
    '2026-08-14 15:52:23', '2026-08-14 15:52:23', 1
)
ON CONFLICT(source, source_job_id) DO UPDATE SET
    source_employer_id=excluded.source_employer_id,
    employer_name=excluded.employer_name,
    job_title=excluded.job_title,
    target_track=excluded.target_track,
    job_nature=excluded.job_nature,
    recommendation=excluded.recommendation,
    market_relevance_score=excluded.market_relevance_score,
    personal_fit_score=excluded.personal_fit_score,
    province=excluded.province,
    city=excluded.city,
    headcount=excluded.headcount,
    education=excluded.education,
    salary_min=excluded.salary_min,
    salary_max=excluded.salary_max,
    company_size=excluded.company_size,
    benefits=excluded.benefits,
    publish_time=excluded.publish_time,
    school_name=excluded.school_name,
    school_platform_listed=excluded.school_platform_listed,
    on_campus_verified=excluded.on_campus_verified,
    market_reason=excluded.market_reason,
    personal_fit_reason=excluded.personal_fit_reason,
    last_seen_at=excluded.last_seen_at,
    is_active=1,
    updated_at=CURRENT_TIMESTAMP;
INSERT INTO career_job_snapshots (
    source, source_job_id, snapshot_time,
    employer_name, job_title, target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    city, education, salary_min, salary_max, headcount, benefits,
    publish_time, school_platform_listed, on_campus_verified
) VALUES (
    'whut', '1fa79278-0937-2774-eaba-d6d924c6cd16', '2026-08-14 15:52:23',
    '中国船舶科学研究中心', '科研', '其他相关', 'shore_based', 'C-相邻方向',
    8, 61,
    '无锡市', '硕士及以上', 10000, 14999, '10人', '事业单位、节假日福利、宜居城市、全面薪酬福利',
    '2026-04-07 17:27:41', 1, 0
);
INSERT INTO career_employers
(source_employer_id, canonical_name, raw_name, company_size, source, first_seen_at, last_seen_at)
SELECT
'c8d4362d-ce9a-d23d-c3e9-038b1353867e', '北京鑫裕盛船舶管理有限公司', '北京鑫裕盛船舶管理有限公司', '100-499人', 'whut', '2026-08-14 15:52:23', '2026-08-14 15:52:23'
WHERE NOT EXISTS (
    SELECT 1 FROM career_employers
    WHERE source='whut' AND source_employer_id='c8d4362d-ce9a-d23d-c3e9-038b1353867e'
);
UPDATE career_employers
SET canonical_name='北京鑫裕盛船舶管理有限公司',
    raw_name='北京鑫裕盛船舶管理有限公司',
    company_size='100-499人',
    last_seen_at='2026-08-14 15:52:23',
    updated_at=CURRENT_TIMESTAMP
WHERE source='whut' AND source_employer_id='c8d4362d-ce9a-d23d-c3e9-038b1353867e';
INSERT INTO career_job_postings (
    source, source_job_id, source_employer_id,
    employer_name, job_title,
    target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    province, city, headcount, education,
    salary_min, salary_max, company_size, benefits,
    publish_time,
    school_name, school_platform_listed, on_campus_verified,
    market_reason, personal_fit_reason,
    first_seen_at, last_seen_at, is_active
) VALUES (
    'whut', '8a101d1b-877b-6d6b-d853-402776fa7286', 'c8d4362d-ce9a-d23d-c3e9-038b1353867e',
    '北京鑫裕盛船舶管理有限公司', '航海技术，轮机工程',
    '其他相关', 'shore_based', 'C-相邻方向',
    5, 61,
    NULL, '市辖区', '30人', '本科及以上',
    20000, 0, '100-499人', '岗位补贴、节假日福利、行业领先、全国及海外',
    '2026-03-31 16:06:33',
    '武汉理工大学', 1, 0,
    '公司:船舶 | 类别:生产和运输设备操作人员', '目标城市 | 学历门槛可匹配',
    '2026-08-14 15:52:23', '2026-08-14 15:52:23', 1
)
ON CONFLICT(source, source_job_id) DO UPDATE SET
    source_employer_id=excluded.source_employer_id,
    employer_name=excluded.employer_name,
    job_title=excluded.job_title,
    target_track=excluded.target_track,
    job_nature=excluded.job_nature,
    recommendation=excluded.recommendation,
    market_relevance_score=excluded.market_relevance_score,
    personal_fit_score=excluded.personal_fit_score,
    province=excluded.province,
    city=excluded.city,
    headcount=excluded.headcount,
    education=excluded.education,
    salary_min=excluded.salary_min,
    salary_max=excluded.salary_max,
    company_size=excluded.company_size,
    benefits=excluded.benefits,
    publish_time=excluded.publish_time,
    school_name=excluded.school_name,
    school_platform_listed=excluded.school_platform_listed,
    on_campus_verified=excluded.on_campus_verified,
    market_reason=excluded.market_reason,
    personal_fit_reason=excluded.personal_fit_reason,
    last_seen_at=excluded.last_seen_at,
    is_active=1,
    updated_at=CURRENT_TIMESTAMP;
INSERT INTO career_job_snapshots (
    source, source_job_id, snapshot_time,
    employer_name, job_title, target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    city, education, salary_min, salary_max, headcount, benefits,
    publish_time, school_platform_listed, on_campus_verified
) VALUES (
    'whut', '8a101d1b-877b-6d6b-d853-402776fa7286', '2026-08-14 15:52:23',
    '北京鑫裕盛船舶管理有限公司', '航海技术，轮机工程', '其他相关', 'shore_based', 'C-相邻方向',
    5, 61,
    '市辖区', '本科及以上', 20000, 0, '30人', '岗位补贴、节假日福利、行业领先、全国及海外',
    '2026-03-31 16:06:33', 1, 0
);
INSERT INTO career_employers
(source_employer_id, canonical_name, raw_name, company_size, source, first_seen_at, last_seen_at)
SELECT
'14881737-f9b9-b0b9-d30a-658699c40fd9', '武汉华洋海事服务有限公司', '武汉华洋海事服务有限公司', '1-49人', 'whut', '2026-08-14 15:52:23', '2026-08-14 15:52:23'
WHERE NOT EXISTS (
    SELECT 1 FROM career_employers
    WHERE source='whut' AND source_employer_id='14881737-f9b9-b0b9-d30a-658699c40fd9'
);
UPDATE career_employers
SET canonical_name='武汉华洋海事服务有限公司',
    raw_name='武汉华洋海事服务有限公司',
    company_size='1-49人',
    last_seen_at='2026-08-14 15:52:23',
    updated_at=CURRENT_TIMESTAMP
WHERE source='whut' AND source_employer_id='14881737-f9b9-b0b9-d30a-658699c40fd9';
INSERT INTO career_job_postings (
    source, source_job_id, source_employer_id,
    employer_name, job_title,
    target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    province, city, headcount, education,
    salary_min, salary_max, company_size, benefits,
    publish_time,
    school_name, school_platform_listed, on_campus_verified,
    market_reason, personal_fit_reason,
    first_seen_at, last_seen_at, is_active
) VALUES (
    'whut', 'cba82e9b-4771-f20f-7fe8-1016964ee01f', '14881737-f9b9-b0b9-d30a-658699c40fd9',
    '武汉华洋海事服务有限公司', '甲板实习生',
    '其他相关', 'shore_based', 'C-相邻方向',
    5, 61,
    NULL, '武汉市', '10人', '本科及以上',
    20000, 0, '1-49人', '国有央企、五险、一线城市、五星办公环境、不限',
    '2026-03-31 16:06:29',
    '武汉理工大学', 1, 0,
    '公司:海事 | 类别:其他专业技术人员', '目标城市 | 学历门槛可匹配',
    '2026-08-14 15:52:23', '2026-08-14 15:52:23', 1
)
ON CONFLICT(source, source_job_id) DO UPDATE SET
    source_employer_id=excluded.source_employer_id,
    employer_name=excluded.employer_name,
    job_title=excluded.job_title,
    target_track=excluded.target_track,
    job_nature=excluded.job_nature,
    recommendation=excluded.recommendation,
    market_relevance_score=excluded.market_relevance_score,
    personal_fit_score=excluded.personal_fit_score,
    province=excluded.province,
    city=excluded.city,
    headcount=excluded.headcount,
    education=excluded.education,
    salary_min=excluded.salary_min,
    salary_max=excluded.salary_max,
    company_size=excluded.company_size,
    benefits=excluded.benefits,
    publish_time=excluded.publish_time,
    school_name=excluded.school_name,
    school_platform_listed=excluded.school_platform_listed,
    on_campus_verified=excluded.on_campus_verified,
    market_reason=excluded.market_reason,
    personal_fit_reason=excluded.personal_fit_reason,
    last_seen_at=excluded.last_seen_at,
    is_active=1,
    updated_at=CURRENT_TIMESTAMP;
INSERT INTO career_job_snapshots (
    source, source_job_id, snapshot_time,
    employer_name, job_title, target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    city, education, salary_min, salary_max, headcount, benefits,
    publish_time, school_platform_listed, on_campus_verified
) VALUES (
    'whut', 'cba82e9b-4771-f20f-7fe8-1016964ee01f', '2026-08-14 15:52:23',
    '武汉华洋海事服务有限公司', '甲板实习生', '其他相关', 'shore_based', 'C-相邻方向',
    5, 61,
    '武汉市', '本科及以上', 20000, 0, '10人', '国有央企、五险、一线城市、五星办公环境、不限',
    '2026-03-31 16:06:29', 1, 0
);
INSERT INTO career_employers
(source_employer_id, canonical_name, raw_name, company_size, source, first_seen_at, last_seen_at)
SELECT
'14881737-f9b9-b0b9-d30a-658699c40fd9', '武汉华洋海事服务有限公司', '武汉华洋海事服务有限公司', '1-49人', 'whut', '2026-08-14 15:52:23', '2026-08-14 15:52:23'
WHERE NOT EXISTS (
    SELECT 1 FROM career_employers
    WHERE source='whut' AND source_employer_id='14881737-f9b9-b0b9-d30a-658699c40fd9'
);
UPDATE career_employers
SET canonical_name='武汉华洋海事服务有限公司',
    raw_name='武汉华洋海事服务有限公司',
    company_size='1-49人',
    last_seen_at='2026-08-14 15:52:23',
    updated_at=CURRENT_TIMESTAMP
WHERE source='whut' AND source_employer_id='14881737-f9b9-b0b9-d30a-658699c40fd9';
INSERT INTO career_job_postings (
    source, source_job_id, source_employer_id,
    employer_name, job_title,
    target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    province, city, headcount, education,
    salary_min, salary_max, company_size, benefits,
    publish_time,
    school_name, school_platform_listed, on_campus_verified,
    market_reason, personal_fit_reason,
    first_seen_at, last_seen_at, is_active
) VALUES (
    'whut', 'ea13c574-6f02-193d-4748-e0e66971d8e2', '14881737-f9b9-b0b9-d30a-658699c40fd9',
    '武汉华洋海事服务有限公司', '轮机实习生',
    '其他相关', 'shore_based', 'C-相邻方向',
    5, 61,
    NULL, '市辖区', '10人', '本科及以上',
    20000, 0, '1-49人', '国有央企、五险、一线城市、五星办公环境、不限',
    '2026-03-31 16:06:29',
    '武汉理工大学', 1, 0,
    '公司:海事 | 类别:其他专业技术人员', '目标城市 | 学历门槛可匹配',
    '2026-08-14 15:52:23', '2026-08-14 15:52:23', 1
)
ON CONFLICT(source, source_job_id) DO UPDATE SET
    source_employer_id=excluded.source_employer_id,
    employer_name=excluded.employer_name,
    job_title=excluded.job_title,
    target_track=excluded.target_track,
    job_nature=excluded.job_nature,
    recommendation=excluded.recommendation,
    market_relevance_score=excluded.market_relevance_score,
    personal_fit_score=excluded.personal_fit_score,
    province=excluded.province,
    city=excluded.city,
    headcount=excluded.headcount,
    education=excluded.education,
    salary_min=excluded.salary_min,
    salary_max=excluded.salary_max,
    company_size=excluded.company_size,
    benefits=excluded.benefits,
    publish_time=excluded.publish_time,
    school_name=excluded.school_name,
    school_platform_listed=excluded.school_platform_listed,
    on_campus_verified=excluded.on_campus_verified,
    market_reason=excluded.market_reason,
    personal_fit_reason=excluded.personal_fit_reason,
    last_seen_at=excluded.last_seen_at,
    is_active=1,
    updated_at=CURRENT_TIMESTAMP;
INSERT INTO career_job_snapshots (
    source, source_job_id, snapshot_time,
    employer_name, job_title, target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    city, education, salary_min, salary_max, headcount, benefits,
    publish_time, school_platform_listed, on_campus_verified
) VALUES (
    'whut', 'ea13c574-6f02-193d-4748-e0e66971d8e2', '2026-08-14 15:52:23',
    '武汉华洋海事服务有限公司', '轮机实习生', '其他相关', 'shore_based', 'C-相邻方向',
    5, 61,
    '市辖区', '本科及以上', 20000, 0, '10人', '国有央企、五险、一线城市、五星办公环境、不限',
    '2026-03-31 16:06:29', 1, 0
);
INSERT INTO career_employers
(source_employer_id, canonical_name, raw_name, company_size, source, first_seen_at, last_seen_at)
SELECT
'45facb29-c59a-ec2c-5f0d-00cd24e483a3', '江苏新合路航运有限公司', '江苏新合路航运有限公司', '1-49人', 'whut', '2026-08-14 15:52:23', '2026-08-14 15:52:23'
WHERE NOT EXISTS (
    SELECT 1 FROM career_employers
    WHERE source='whut' AND source_employer_id='45facb29-c59a-ec2c-5f0d-00cd24e483a3'
);
UPDATE career_employers
SET canonical_name='江苏新合路航运有限公司',
    raw_name='江苏新合路航运有限公司',
    company_size='1-49人',
    last_seen_at='2026-08-14 15:52:23',
    updated_at=CURRENT_TIMESTAMP
WHERE source='whut' AND source_employer_id='45facb29-c59a-ec2c-5f0d-00cd24e483a3';
INSERT INTO career_job_postings (
    source, source_job_id, source_employer_id,
    employer_name, job_title,
    target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    province, city, headcount, education,
    salary_min, salary_max, company_size, benefits,
    publish_time,
    school_name, school_platform_listed, on_campus_verified,
    market_reason, personal_fit_reason,
    first_seen_at, last_seen_at, is_active
) VALUES (
    'whut', '73af31fd-b013-af9e-1713-fad91bd5e091', '45facb29-c59a-ec2c-5f0d-00cd24e483a3',
    '江苏新合路航运有限公司', '销售',
    '航运相关销售', 'shore_based', 'C-相邻方向',
    4, 60,
    NULL, NULL, '1人', '本科及以上',
    10000, 14999, '1-49人', '节假日福利、公司福利、七险一金、高温补贴、租房补贴',
    '2026-04-02 12:12:25',
    '武汉理工大学', 1, 0,
    '公司:航运', '相关但偏销售 | 学历门槛可匹配 | 薪资区间与目标有交集',
    '2026-08-14 15:52:23', '2026-08-14 15:52:23', 1
)
ON CONFLICT(source, source_job_id) DO UPDATE SET
    source_employer_id=excluded.source_employer_id,
    employer_name=excluded.employer_name,
    job_title=excluded.job_title,
    target_track=excluded.target_track,
    job_nature=excluded.job_nature,
    recommendation=excluded.recommendation,
    market_relevance_score=excluded.market_relevance_score,
    personal_fit_score=excluded.personal_fit_score,
    province=excluded.province,
    city=excluded.city,
    headcount=excluded.headcount,
    education=excluded.education,
    salary_min=excluded.salary_min,
    salary_max=excluded.salary_max,
    company_size=excluded.company_size,
    benefits=excluded.benefits,
    publish_time=excluded.publish_time,
    school_name=excluded.school_name,
    school_platform_listed=excluded.school_platform_listed,
    on_campus_verified=excluded.on_campus_verified,
    market_reason=excluded.market_reason,
    personal_fit_reason=excluded.personal_fit_reason,
    last_seen_at=excluded.last_seen_at,
    is_active=1,
    updated_at=CURRENT_TIMESTAMP;
INSERT INTO career_job_snapshots (
    source, source_job_id, snapshot_time,
    employer_name, job_title, target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    city, education, salary_min, salary_max, headcount, benefits,
    publish_time, school_platform_listed, on_campus_verified
) VALUES (
    'whut', '73af31fd-b013-af9e-1713-fad91bd5e091', '2026-08-14 15:52:23',
    '江苏新合路航运有限公司', '销售', '航运相关销售', 'shore_based', 'C-相邻方向',
    4, 60,
    NULL, '本科及以上', 10000, 14999, '1人', '节假日福利、公司福利、七险一金、高温补贴、租房补贴',
    '2026-04-02 12:12:25', 1, 0
);
INSERT INTO career_employers
(source_employer_id, canonical_name, raw_name, company_size, source, first_seen_at, last_seen_at)
SELECT
'ee2ee687-ffc1-3d92-3425-3c20bb43761f', '中谷海运集团有限公司', '中谷海运集团有限公司', '1000人以上', 'whut', '2026-08-14 15:52:23', '2026-08-14 15:52:23'
WHERE NOT EXISTS (
    SELECT 1 FROM career_employers
    WHERE source='whut' AND source_employer_id='ee2ee687-ffc1-3d92-3425-3c20bb43761f'
);
UPDATE career_employers
SET canonical_name='中谷海运集团有限公司',
    raw_name='中谷海运集团有限公司',
    company_size='1000人以上',
    last_seen_at='2026-08-14 15:52:23',
    updated_at=CURRENT_TIMESTAMP
WHERE source='whut' AND source_employer_id='ee2ee687-ffc1-3d92-3425-3c20bb43761f';
INSERT INTO career_job_postings (
    source, source_job_id, source_employer_id,
    employer_name, job_title,
    target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    province, city, headcount, education,
    salary_min, salary_max, company_size, benefits,
    publish_time,
    school_name, school_platform_listed, on_campus_verified,
    market_reason, personal_fit_reason,
    first_seen_at, last_seen_at, is_active
) VALUES (
    'whut', 'd8171dcd-5065-b477-019d-d3c5da9dcfdc', 'ee2ee687-ffc1-3d92-3425-3c20bb43761f',
    '中谷海运集团有限公司', '海外市场开发',
    '其他相关', 'shore_based', 'C-相邻方向',
    4, 59,
    NULL, '海外', '8人', '本科及以上',
    20000, 0, '1000人以上', '上市公司、公司福利、全国及海外、五星办公环境、国内外旅游',
    '2026-03-31 16:06:28',
    '武汉理工大学', 1, 0,
    '公司:海运', '学历门槛可匹配 | 平台/行业资源加分',
    '2026-08-14 15:52:23', '2026-08-14 15:52:23', 1
)
ON CONFLICT(source, source_job_id) DO UPDATE SET
    source_employer_id=excluded.source_employer_id,
    employer_name=excluded.employer_name,
    job_title=excluded.job_title,
    target_track=excluded.target_track,
    job_nature=excluded.job_nature,
    recommendation=excluded.recommendation,
    market_relevance_score=excluded.market_relevance_score,
    personal_fit_score=excluded.personal_fit_score,
    province=excluded.province,
    city=excluded.city,
    headcount=excluded.headcount,
    education=excluded.education,
    salary_min=excluded.salary_min,
    salary_max=excluded.salary_max,
    company_size=excluded.company_size,
    benefits=excluded.benefits,
    publish_time=excluded.publish_time,
    school_name=excluded.school_name,
    school_platform_listed=excluded.school_platform_listed,
    on_campus_verified=excluded.on_campus_verified,
    market_reason=excluded.market_reason,
    personal_fit_reason=excluded.personal_fit_reason,
    last_seen_at=excluded.last_seen_at,
    is_active=1,
    updated_at=CURRENT_TIMESTAMP;
INSERT INTO career_job_snapshots (
    source, source_job_id, snapshot_time,
    employer_name, job_title, target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    city, education, salary_min, salary_max, headcount, benefits,
    publish_time, school_platform_listed, on_campus_verified
) VALUES (
    'whut', 'd8171dcd-5065-b477-019d-d3c5da9dcfdc', '2026-08-14 15:52:23',
    '中谷海运集团有限公司', '海外市场开发', '其他相关', 'shore_based', 'C-相邻方向',
    4, 59,
    '海外', '本科及以上', 20000, 0, '8人', '上市公司、公司福利、全国及海外、五星办公环境、国内外旅游',
    '2026-03-31 16:06:28', 1, 0
);
INSERT INTO career_employers
(source_employer_id, canonical_name, raw_name, company_size, source, first_seen_at, last_seen_at)
SELECT
'ee2ee687-ffc1-3d92-3425-3c20bb43761f', '中谷海运集团有限公司', '中谷海运集团有限公司', '1000人以上', 'whut', '2026-08-14 15:52:23', '2026-08-14 15:52:23'
WHERE NOT EXISTS (
    SELECT 1 FROM career_employers
    WHERE source='whut' AND source_employer_id='ee2ee687-ffc1-3d92-3425-3c20bb43761f'
);
UPDATE career_employers
SET canonical_name='中谷海运集团有限公司',
    raw_name='中谷海运集团有限公司',
    company_size='1000人以上',
    last_seen_at='2026-08-14 15:52:23',
    updated_at=CURRENT_TIMESTAMP
WHERE source='whut' AND source_employer_id='ee2ee687-ffc1-3d92-3425-3c20bb43761f';
INSERT INTO career_job_postings (
    source, source_job_id, source_employer_id,
    employer_name, job_title,
    target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    province, city, headcount, education,
    salary_min, salary_max, company_size, benefits,
    publish_time,
    school_name, school_platform_listed, on_campus_verified,
    market_reason, personal_fit_reason,
    first_seen_at, last_seen_at, is_active
) VALUES (
    'whut', '8f957bc7-4912-09ba-5abf-53acd19d7d55', 'ee2ee687-ffc1-3d92-3425-3c20bb43761f',
    '中谷海运集团有限公司', '驻外翻译',
    '其他相关', 'shore_based', 'C-相邻方向',
    4, 59,
    NULL, '海外', '8人', '本科及以上',
    20000, 0, '1000人以上', '上市公司、公司福利、全国及海外、五星办公环境、国内外旅游',
    '2026-03-31 16:06:28',
    '武汉理工大学', 1, 0,
    '公司:海运', '学历门槛可匹配 | 平台/行业资源加分',
    '2026-08-14 15:52:23', '2026-08-14 15:52:23', 1
)
ON CONFLICT(source, source_job_id) DO UPDATE SET
    source_employer_id=excluded.source_employer_id,
    employer_name=excluded.employer_name,
    job_title=excluded.job_title,
    target_track=excluded.target_track,
    job_nature=excluded.job_nature,
    recommendation=excluded.recommendation,
    market_relevance_score=excluded.market_relevance_score,
    personal_fit_score=excluded.personal_fit_score,
    province=excluded.province,
    city=excluded.city,
    headcount=excluded.headcount,
    education=excluded.education,
    salary_min=excluded.salary_min,
    salary_max=excluded.salary_max,
    company_size=excluded.company_size,
    benefits=excluded.benefits,
    publish_time=excluded.publish_time,
    school_name=excluded.school_name,
    school_platform_listed=excluded.school_platform_listed,
    on_campus_verified=excluded.on_campus_verified,
    market_reason=excluded.market_reason,
    personal_fit_reason=excluded.personal_fit_reason,
    last_seen_at=excluded.last_seen_at,
    is_active=1,
    updated_at=CURRENT_TIMESTAMP;
INSERT INTO career_job_snapshots (
    source, source_job_id, snapshot_time,
    employer_name, job_title, target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    city, education, salary_min, salary_max, headcount, benefits,
    publish_time, school_platform_listed, on_campus_verified
) VALUES (
    'whut', '8f957bc7-4912-09ba-5abf-53acd19d7d55', '2026-08-14 15:52:23',
    '中谷海运集团有限公司', '驻外翻译', '其他相关', 'shore_based', 'C-相邻方向',
    4, 59,
    '海外', '本科及以上', 20000, 0, '8人', '上市公司、公司福利、全国及海外、五星办公环境、国内外旅游',
    '2026-03-31 16:06:28', 1, 0
);
INSERT INTO career_employers
(source_employer_id, canonical_name, raw_name, company_size, source, first_seen_at, last_seen_at)
SELECT
'6fcb2e93-c231-edab-fca5-b8407a1c96c6', '九江兴港集装箱码头有限公司', '九江兴港集装箱码头有限公司', '100-499人', 'whut', '2026-08-14 15:52:23', '2026-08-14 15:52:23'
WHERE NOT EXISTS (
    SELECT 1 FROM career_employers
    WHERE source='whut' AND source_employer_id='6fcb2e93-c231-edab-fca5-b8407a1c96c6'
);
UPDATE career_employers
SET canonical_name='九江兴港集装箱码头有限公司',
    raw_name='九江兴港集装箱码头有限公司',
    company_size='100-499人',
    last_seen_at='2026-08-14 15:52:23',
    updated_at=CURRENT_TIMESTAMP
WHERE source='whut' AND source_employer_id='6fcb2e93-c231-edab-fca5-b8407a1c96c6';
INSERT INTO career_job_postings (
    source, source_job_id, source_employer_id,
    employer_name, job_title,
    target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    province, city, headcount, education,
    salary_min, salary_max, company_size, benefits,
    publish_time,
    school_name, school_platform_listed, on_campus_verified,
    market_reason, personal_fit_reason,
    first_seen_at, last_seen_at, is_active
) VALUES (
    'whut', 'a15fa1a6-f135-3653-67a3-9f69262dcab8', '6fcb2e93-c231-edab-fca5-b8407a1c96c6',
    '九江兴港集装箱码头有限公司', '管理培训生',
    '其他相关', 'shore_based', 'C-相邻方向',
    8, 58,
    NULL, '九江市', '1人', '本科及以上',
    8000, 9999, '100-499人', '实行年薪制',
    '2026-04-03 16:30:32',
    '武汉理工大学', 1, 0,
    '公司:码头 | 公司:集装箱', '学历门槛可匹配 | 薪资区间与目标有交集',
    '2026-08-14 15:52:23', '2026-08-14 15:52:23', 1
)
ON CONFLICT(source, source_job_id) DO UPDATE SET
    source_employer_id=excluded.source_employer_id,
    employer_name=excluded.employer_name,
    job_title=excluded.job_title,
    target_track=excluded.target_track,
    job_nature=excluded.job_nature,
    recommendation=excluded.recommendation,
    market_relevance_score=excluded.market_relevance_score,
    personal_fit_score=excluded.personal_fit_score,
    province=excluded.province,
    city=excluded.city,
    headcount=excluded.headcount,
    education=excluded.education,
    salary_min=excluded.salary_min,
    salary_max=excluded.salary_max,
    company_size=excluded.company_size,
    benefits=excluded.benefits,
    publish_time=excluded.publish_time,
    school_name=excluded.school_name,
    school_platform_listed=excluded.school_platform_listed,
    on_campus_verified=excluded.on_campus_verified,
    market_reason=excluded.market_reason,
    personal_fit_reason=excluded.personal_fit_reason,
    last_seen_at=excluded.last_seen_at,
    is_active=1,
    updated_at=CURRENT_TIMESTAMP;
INSERT INTO career_job_snapshots (
    source, source_job_id, snapshot_time,
    employer_name, job_title, target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    city, education, salary_min, salary_max, headcount, benefits,
    publish_time, school_platform_listed, on_campus_verified
) VALUES (
    'whut', 'a15fa1a6-f135-3653-67a3-9f69262dcab8', '2026-08-14 15:52:23',
    '九江兴港集装箱码头有限公司', '管理培训生', '其他相关', 'shore_based', 'C-相邻方向',
    8, 58,
    '九江市', '本科及以上', 8000, 9999, '1人', '实行年薪制',
    '2026-04-03 16:30:32', 1, 0
);
INSERT INTO career_employers
(source_employer_id, canonical_name, raw_name, company_size, source, first_seen_at, last_seen_at)
SELECT
'deee4874-9df9-9952-a1d3-bdccebb2679f', '铜陵和友运输有限公司', '铜陵和友运输有限公司', '100-499人', 'whut', '2026-08-14 15:52:23', '2026-08-14 15:52:23'
WHERE NOT EXISTS (
    SELECT 1 FROM career_employers
    WHERE source='whut' AND source_employer_id='deee4874-9df9-9952-a1d3-bdccebb2679f'
);
UPDATE career_employers
SET canonical_name='铜陵和友运输有限公司',
    raw_name='铜陵和友运输有限公司',
    company_size='100-499人',
    last_seen_at='2026-08-14 15:52:23',
    updated_at=CURRENT_TIMESTAMP
WHERE source='whut' AND source_employer_id='deee4874-9df9-9952-a1d3-bdccebb2679f';
INSERT INTO career_job_postings (
    source, source_job_id, source_employer_id,
    employer_name, job_title,
    target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    province, city, headcount, education,
    salary_min, salary_max, company_size, benefits,
    publish_time,
    school_name, school_platform_listed, on_campus_verified,
    market_reason, personal_fit_reason,
    first_seen_at, last_seen_at, is_active
) VALUES (
    'whut', 'b773ddaf-1d78-c5e5-d9b1-64b799a2962b', 'deee4874-9df9-9952-a1d3-bdccebb2679f',
    '铜陵和友运输有限公司', '航运体系专员',
    '其他相关', 'shore_based', 'C-相邻方向',
    6, 58,
    NULL, '铜陵市', '3人', '本科及以上',
    8000, 9999, '100-499人', '五险一金 、宜居城市、国内外旅游、法定假日休息',
    '2026-06-09 15:55:27',
    '武汉理工大学', 1, 0,
    '岗位:航运 | 类别:其他专业技术人员', '学历门槛可匹配 | 薪资区间与目标有交集',
    '2026-08-14 15:52:23', '2026-08-14 15:52:23', 1
)
ON CONFLICT(source, source_job_id) DO UPDATE SET
    source_employer_id=excluded.source_employer_id,
    employer_name=excluded.employer_name,
    job_title=excluded.job_title,
    target_track=excluded.target_track,
    job_nature=excluded.job_nature,
    recommendation=excluded.recommendation,
    market_relevance_score=excluded.market_relevance_score,
    personal_fit_score=excluded.personal_fit_score,
    province=excluded.province,
    city=excluded.city,
    headcount=excluded.headcount,
    education=excluded.education,
    salary_min=excluded.salary_min,
    salary_max=excluded.salary_max,
    company_size=excluded.company_size,
    benefits=excluded.benefits,
    publish_time=excluded.publish_time,
    school_name=excluded.school_name,
    school_platform_listed=excluded.school_platform_listed,
    on_campus_verified=excluded.on_campus_verified,
    market_reason=excluded.market_reason,
    personal_fit_reason=excluded.personal_fit_reason,
    last_seen_at=excluded.last_seen_at,
    is_active=1,
    updated_at=CURRENT_TIMESTAMP;
INSERT INTO career_job_snapshots (
    source, source_job_id, snapshot_time,
    employer_name, job_title, target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    city, education, salary_min, salary_max, headcount, benefits,
    publish_time, school_platform_listed, on_campus_verified
) VALUES (
    'whut', 'b773ddaf-1d78-c5e5-d9b1-64b799a2962b', '2026-08-14 15:52:23',
    '铜陵和友运输有限公司', '航运体系专员', '其他相关', 'shore_based', 'C-相邻方向',
    6, 58,
    '铜陵市', '本科及以上', 8000, 9999, '3人', '五险一金 、宜居城市、国内外旅游、法定假日休息',
    '2026-06-09 15:55:27', 1, 0
);
INSERT INTO career_employers
(source_employer_id, canonical_name, raw_name, company_size, source, first_seen_at, last_seen_at)
SELECT
'bbe4e453-ea47-7180-9dc0-74f2480fc71d', '钦实集团有限公司', '钦实集团有限公司', '1000人以上', 'whut', '2026-08-14 15:52:23', '2026-08-14 15:52:23'
WHERE NOT EXISTS (
    SELECT 1 FROM career_employers
    WHERE source='whut' AND source_employer_id='bbe4e453-ea47-7180-9dc0-74f2480fc71d'
);
UPDATE career_employers
SET canonical_name='钦实集团有限公司',
    raw_name='钦实集团有限公司',
    company_size='1000人以上',
    last_seen_at='2026-08-14 15:52:23',
    updated_at=CURRENT_TIMESTAMP
WHERE source='whut' AND source_employer_id='bbe4e453-ea47-7180-9dc0-74f2480fc71d';
INSERT INTO career_job_postings (
    source, source_job_id, source_employer_id,
    employer_name, job_title,
    target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    province, city, headcount, education,
    salary_min, salary_max, company_size, benefits,
    publish_time,
    school_name, school_platform_listed, on_campus_verified,
    market_reason, personal_fit_reason,
    first_seen_at, last_seen_at, is_active
) VALUES (
    'whut', '0d836e7a-6301-f9f9-b5b4-385914c58ce8', 'bbe4e453-ea47-7180-9dc0-74f2480fc71d',
    '钦实集团有限公司', '船舶结构设计师',
    '其他相关', 'shore_based', 'C-相邻方向',
    6, 58,
    NULL, '厦门市', '4人', '本科及以上',
    8000, 9999, '1000人以上', '五险一金 ',
    '2026-04-06 13:56:14',
    '武汉理工大学', 1, 0,
    '岗位:船舶 | 类别:工程技术人员', '学历门槛可匹配 | 薪资区间与目标有交集',
    '2026-08-14 15:52:23', '2026-08-14 15:52:23', 1
)
ON CONFLICT(source, source_job_id) DO UPDATE SET
    source_employer_id=excluded.source_employer_id,
    employer_name=excluded.employer_name,
    job_title=excluded.job_title,
    target_track=excluded.target_track,
    job_nature=excluded.job_nature,
    recommendation=excluded.recommendation,
    market_relevance_score=excluded.market_relevance_score,
    personal_fit_score=excluded.personal_fit_score,
    province=excluded.province,
    city=excluded.city,
    headcount=excluded.headcount,
    education=excluded.education,
    salary_min=excluded.salary_min,
    salary_max=excluded.salary_max,
    company_size=excluded.company_size,
    benefits=excluded.benefits,
    publish_time=excluded.publish_time,
    school_name=excluded.school_name,
    school_platform_listed=excluded.school_platform_listed,
    on_campus_verified=excluded.on_campus_verified,
    market_reason=excluded.market_reason,
    personal_fit_reason=excluded.personal_fit_reason,
    last_seen_at=excluded.last_seen_at,
    is_active=1,
    updated_at=CURRENT_TIMESTAMP;
INSERT INTO career_job_snapshots (
    source, source_job_id, snapshot_time,
    employer_name, job_title, target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    city, education, salary_min, salary_max, headcount, benefits,
    publish_time, school_platform_listed, on_campus_verified
) VALUES (
    'whut', '0d836e7a-6301-f9f9-b5b4-385914c58ce8', '2026-08-14 15:52:23',
    '钦实集团有限公司', '船舶结构设计师', '其他相关', 'shore_based', 'C-相邻方向',
    6, 58,
    '厦门市', '本科及以上', 8000, 9999, '4人', '五险一金 ',
    '2026-04-06 13:56:14', 1, 0
);
INSERT INTO career_employers
(source_employer_id, canonical_name, raw_name, company_size, source, first_seen_at, last_seen_at)
SELECT
'bbe4e453-ea47-7180-9dc0-74f2480fc71d', '钦实集团有限公司', '钦实集团有限公司', '1000人以上', 'whut', '2026-08-14 15:52:23', '2026-08-14 15:52:23'
WHERE NOT EXISTS (
    SELECT 1 FROM career_employers
    WHERE source='whut' AND source_employer_id='bbe4e453-ea47-7180-9dc0-74f2480fc71d'
);
UPDATE career_employers
SET canonical_name='钦实集团有限公司',
    raw_name='钦实集团有限公司',
    company_size='1000人以上',
    last_seen_at='2026-08-14 15:52:23',
    updated_at=CURRENT_TIMESTAMP
WHERE source='whut' AND source_employer_id='bbe4e453-ea47-7180-9dc0-74f2480fc71d';
INSERT INTO career_job_postings (
    source, source_job_id, source_employer_id,
    employer_name, job_title,
    target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    province, city, headcount, education,
    salary_min, salary_max, company_size, benefits,
    publish_time,
    school_name, school_platform_listed, on_campus_verified,
    market_reason, personal_fit_reason,
    first_seen_at, last_seen_at, is_active
) VALUES (
    'whut', '2543825d-67d8-4154-0c77-d2d173a71c94', 'bbe4e453-ea47-7180-9dc0-74f2480fc71d',
    '钦实集团有限公司', '智能船舶工程师',
    '其他相关', 'shore_based', 'C-相邻方向',
    6, 58,
    NULL, '九江市', '2人', '本科及以上',
    10000, 14999, '1000人以上', '五险一金 ',
    '2026-04-06 13:56:14',
    '武汉理工大学', 1, 0,
    '岗位:船舶 | 类别:工程技术人员', '学历门槛可匹配 | 薪资区间与目标有交集',
    '2026-08-14 15:52:23', '2026-08-14 15:52:23', 1
)
ON CONFLICT(source, source_job_id) DO UPDATE SET
    source_employer_id=excluded.source_employer_id,
    employer_name=excluded.employer_name,
    job_title=excluded.job_title,
    target_track=excluded.target_track,
    job_nature=excluded.job_nature,
    recommendation=excluded.recommendation,
    market_relevance_score=excluded.market_relevance_score,
    personal_fit_score=excluded.personal_fit_score,
    province=excluded.province,
    city=excluded.city,
    headcount=excluded.headcount,
    education=excluded.education,
    salary_min=excluded.salary_min,
    salary_max=excluded.salary_max,
    company_size=excluded.company_size,
    benefits=excluded.benefits,
    publish_time=excluded.publish_time,
    school_name=excluded.school_name,
    school_platform_listed=excluded.school_platform_listed,
    on_campus_verified=excluded.on_campus_verified,
    market_reason=excluded.market_reason,
    personal_fit_reason=excluded.personal_fit_reason,
    last_seen_at=excluded.last_seen_at,
    is_active=1,
    updated_at=CURRENT_TIMESTAMP;
INSERT INTO career_job_snapshots (
    source, source_job_id, snapshot_time,
    employer_name, job_title, target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    city, education, salary_min, salary_max, headcount, benefits,
    publish_time, school_platform_listed, on_campus_verified
) VALUES (
    'whut', '2543825d-67d8-4154-0c77-d2d173a71c94', '2026-08-14 15:52:23',
    '钦实集团有限公司', '智能船舶工程师', '其他相关', 'shore_based', 'C-相邻方向',
    6, 58,
    '九江市', '本科及以上', 10000, 14999, '2人', '五险一金 ',
    '2026-04-06 13:56:14', 1, 0
);
INSERT INTO career_employers
(source_employer_id, canonical_name, raw_name, company_size, source, first_seen_at, last_seen_at)
SELECT
'dd1e3c75-2afa-e25f-7f2e-4ed187d3666b', '江苏海宏建设工程有限公司', '江苏海宏建设工程有限公司', '100-499人', 'whut', '2026-08-14 15:52:23', '2026-08-14 15:52:23'
WHERE NOT EXISTS (
    SELECT 1 FROM career_employers
    WHERE source='whut' AND source_employer_id='dd1e3c75-2afa-e25f-7f2e-4ed187d3666b'
);
UPDATE career_employers
SET canonical_name='江苏海宏建设工程有限公司',
    raw_name='江苏海宏建设工程有限公司',
    company_size='100-499人',
    last_seen_at='2026-08-14 15:52:23',
    updated_at=CURRENT_TIMESTAMP
WHERE source='whut' AND source_employer_id='dd1e3c75-2afa-e25f-7f2e-4ed187d3666b';
INSERT INTO career_job_postings (
    source, source_job_id, source_employer_id,
    employer_name, job_title,
    target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    province, city, headcount, education,
    salary_min, salary_max, company_size, benefits,
    publish_time,
    school_name, school_platform_listed, on_campus_verified,
    market_reason, personal_fit_reason,
    first_seen_at, last_seen_at, is_active
) VALUES (
    'whut', '400051ce-3466-5919-dde0-c4f117dff296', 'dd1e3c75-2afa-e25f-7f2e-4ed187d3666b',
    '江苏海宏建设工程有限公司', '港航项目船舶施工管理',
    '其他相关', 'shore_based', 'C-相邻方向',
    6, 58,
    NULL, '南通市', '15人', '本科及以上',
    8000, 9999, '100-499人', '企业文化、公司福利、年终奖、宜居城市、包食宿',
    '2026-03-31 16:06:32',
    '武汉理工大学', 1, 0,
    '岗位:船舶 | 类别:工程技术人员', '学历门槛可匹配 | 薪资区间与目标有交集',
    '2026-08-14 15:52:23', '2026-08-14 15:52:23', 1
)
ON CONFLICT(source, source_job_id) DO UPDATE SET
    source_employer_id=excluded.source_employer_id,
    employer_name=excluded.employer_name,
    job_title=excluded.job_title,
    target_track=excluded.target_track,
    job_nature=excluded.job_nature,
    recommendation=excluded.recommendation,
    market_relevance_score=excluded.market_relevance_score,
    personal_fit_score=excluded.personal_fit_score,
    province=excluded.province,
    city=excluded.city,
    headcount=excluded.headcount,
    education=excluded.education,
    salary_min=excluded.salary_min,
    salary_max=excluded.salary_max,
    company_size=excluded.company_size,
    benefits=excluded.benefits,
    publish_time=excluded.publish_time,
    school_name=excluded.school_name,
    school_platform_listed=excluded.school_platform_listed,
    on_campus_verified=excluded.on_campus_verified,
    market_reason=excluded.market_reason,
    personal_fit_reason=excluded.personal_fit_reason,
    last_seen_at=excluded.last_seen_at,
    is_active=1,
    updated_at=CURRENT_TIMESTAMP;
INSERT INTO career_job_snapshots (
    source, source_job_id, snapshot_time,
    employer_name, job_title, target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    city, education, salary_min, salary_max, headcount, benefits,
    publish_time, school_platform_listed, on_campus_verified
) VALUES (
    'whut', '400051ce-3466-5919-dde0-c4f117dff296', '2026-08-14 15:52:23',
    '江苏海宏建设工程有限公司', '港航项目船舶施工管理', '其他相关', 'shore_based', 'C-相邻方向',
    6, 58,
    '南通市', '本科及以上', 8000, 9999, '15人', '企业文化、公司福利、年终奖、宜居城市、包食宿',
    '2026-03-31 16:06:32', 1, 0
);
INSERT INTO career_employers
(source_employer_id, canonical_name, raw_name, company_size, source, first_seen_at, last_seen_at)
SELECT
'b293d3ae-597f-0f1c-013a-aa4207cbbb8c', '湛江海滨船厂', '湛江海滨船厂', '1000人以上', 'whut', '2026-08-14 15:52:23', '2026-08-14 15:52:23'
WHERE NOT EXISTS (
    SELECT 1 FROM career_employers
    WHERE source='whut' AND source_employer_id='b293d3ae-597f-0f1c-013a-aa4207cbbb8c'
);
UPDATE career_employers
SET canonical_name='湛江海滨船厂',
    raw_name='湛江海滨船厂',
    company_size='1000人以上',
    last_seen_at='2026-08-14 15:52:23',
    updated_at=CURRENT_TIMESTAMP
WHERE source='whut' AND source_employer_id='b293d3ae-597f-0f1c-013a-aa4207cbbb8c';
INSERT INTO career_job_postings (
    source, source_job_id, source_employer_id,
    employer_name, job_title,
    target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    province, city, headcount, education,
    salary_min, salary_max, company_size, benefits,
    publish_time,
    school_name, school_platform_listed, on_campus_verified,
    market_reason, personal_fit_reason,
    first_seen_at, last_seen_at, is_active
) VALUES (
    'whut', 'ce107a70-42c5-432b-a82e-9d14b8adc61a', 'b293d3ae-597f-0f1c-013a-aa4207cbbb8c',
    '湛江海滨船厂', '装备保障岗',
    '其他相关', 'shore_based', 'C-相邻方向',
    5, 58,
    NULL, '湛江市', '5人', '本科及以上',
    8000, 9999, '1000人以上', '节假日福利、国有央企、五险一金 、带薪探亲假、年底十三薪',
    '2026-05-19 08:13:31',
    '武汉理工大学', 1, 0,
    '公司:船厂 | 类别:工程技术人员', '学历门槛可匹配 | 薪资区间与目标有交集',
    '2026-08-14 15:52:23', '2026-08-14 15:52:23', 1
)
ON CONFLICT(source, source_job_id) DO UPDATE SET
    source_employer_id=excluded.source_employer_id,
    employer_name=excluded.employer_name,
    job_title=excluded.job_title,
    target_track=excluded.target_track,
    job_nature=excluded.job_nature,
    recommendation=excluded.recommendation,
    market_relevance_score=excluded.market_relevance_score,
    personal_fit_score=excluded.personal_fit_score,
    province=excluded.province,
    city=excluded.city,
    headcount=excluded.headcount,
    education=excluded.education,
    salary_min=excluded.salary_min,
    salary_max=excluded.salary_max,
    company_size=excluded.company_size,
    benefits=excluded.benefits,
    publish_time=excluded.publish_time,
    school_name=excluded.school_name,
    school_platform_listed=excluded.school_platform_listed,
    on_campus_verified=excluded.on_campus_verified,
    market_reason=excluded.market_reason,
    personal_fit_reason=excluded.personal_fit_reason,
    last_seen_at=excluded.last_seen_at,
    is_active=1,
    updated_at=CURRENT_TIMESTAMP;
INSERT INTO career_job_snapshots (
    source, source_job_id, snapshot_time,
    employer_name, job_title, target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    city, education, salary_min, salary_max, headcount, benefits,
    publish_time, school_platform_listed, on_campus_verified
) VALUES (
    'whut', 'ce107a70-42c5-432b-a82e-9d14b8adc61a', '2026-08-14 15:52:23',
    '湛江海滨船厂', '装备保障岗', '其他相关', 'shore_based', 'C-相邻方向',
    5, 58,
    '湛江市', '本科及以上', 8000, 9999, '5人', '节假日福利、国有央企、五险一金 、带薪探亲假、年底十三薪',
    '2026-05-19 08:13:31', 1, 0
);
INSERT INTO career_employers
(source_employer_id, canonical_name, raw_name, company_size, source, first_seen_at, last_seen_at)
SELECT
'8dd40ee7-7074-dcb7-c741-13c667db3506', '长航集团武汉青山船厂有限公司', '长航集团武汉青山船厂有限公司', '100-499人', 'whut', '2026-08-14 15:52:23', '2026-08-14 15:52:23'
WHERE NOT EXISTS (
    SELECT 1 FROM career_employers
    WHERE source='whut' AND source_employer_id='8dd40ee7-7074-dcb7-c741-13c667db3506'
);
UPDATE career_employers
SET canonical_name='长航集团武汉青山船厂有限公司',
    raw_name='长航集团武汉青山船厂有限公司',
    company_size='100-499人',
    last_seen_at='2026-08-14 15:52:23',
    updated_at=CURRENT_TIMESTAMP
WHERE source='whut' AND source_employer_id='8dd40ee7-7074-dcb7-c741-13c667db3506';
INSERT INTO career_job_postings (
    source, source_job_id, source_employer_id,
    employer_name, job_title,
    target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    province, city, headcount, education,
    salary_min, salary_max, company_size, benefits,
    publish_time,
    school_name, school_platform_listed, on_campus_verified,
    market_reason, personal_fit_reason,
    first_seen_at, last_seen_at, is_active
) VALUES (
    'whut', '3bce0ed4-11c4-25a0-3f88-3e90a6989c49', '8dd40ee7-7074-dcb7-c741-13c667db3506',
    '长航集团武汉青山船厂有限公司', '安全工程师',
    '其他相关', 'shore_based', 'C-相邻方向',
    5, 58,
    NULL, NULL, '2人', '本科及以上',
    8000, 9999, '100-499人', NULL,
    '2026-04-07 17:27:44',
    '武汉理工大学', 1, 0,
    '公司:船厂 | 类别:工程技术人员', '学历门槛可匹配 | 薪资区间与目标有交集',
    '2026-08-14 15:52:23', '2026-08-14 15:52:23', 1
)
ON CONFLICT(source, source_job_id) DO UPDATE SET
    source_employer_id=excluded.source_employer_id,
    employer_name=excluded.employer_name,
    job_title=excluded.job_title,
    target_track=excluded.target_track,
    job_nature=excluded.job_nature,
    recommendation=excluded.recommendation,
    market_relevance_score=excluded.market_relevance_score,
    personal_fit_score=excluded.personal_fit_score,
    province=excluded.province,
    city=excluded.city,
    headcount=excluded.headcount,
    education=excluded.education,
    salary_min=excluded.salary_min,
    salary_max=excluded.salary_max,
    company_size=excluded.company_size,
    benefits=excluded.benefits,
    publish_time=excluded.publish_time,
    school_name=excluded.school_name,
    school_platform_listed=excluded.school_platform_listed,
    on_campus_verified=excluded.on_campus_verified,
    market_reason=excluded.market_reason,
    personal_fit_reason=excluded.personal_fit_reason,
    last_seen_at=excluded.last_seen_at,
    is_active=1,
    updated_at=CURRENT_TIMESTAMP;
INSERT INTO career_job_snapshots (
    source, source_job_id, snapshot_time,
    employer_name, job_title, target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    city, education, salary_min, salary_max, headcount, benefits,
    publish_time, school_platform_listed, on_campus_verified
) VALUES (
    'whut', '3bce0ed4-11c4-25a0-3f88-3e90a6989c49', '2026-08-14 15:52:23',
    '长航集团武汉青山船厂有限公司', '安全工程师', '其他相关', 'shore_based', 'C-相邻方向',
    5, 58,
    NULL, '本科及以上', 8000, 9999, '2人', NULL,
    '2026-04-07 17:27:44', 1, 0
);
INSERT INTO career_employers
(source_employer_id, canonical_name, raw_name, company_size, source, first_seen_at, last_seen_at)
SELECT
'8dd40ee7-7074-dcb7-c741-13c667db3506', '长航集团武汉青山船厂有限公司', '长航集团武汉青山船厂有限公司', '100-499人', 'whut', '2026-08-14 15:52:23', '2026-08-14 15:52:23'
WHERE NOT EXISTS (
    SELECT 1 FROM career_employers
    WHERE source='whut' AND source_employer_id='8dd40ee7-7074-dcb7-c741-13c667db3506'
);
UPDATE career_employers
SET canonical_name='长航集团武汉青山船厂有限公司',
    raw_name='长航集团武汉青山船厂有限公司',
    company_size='100-499人',
    last_seen_at='2026-08-14 15:52:23',
    updated_at=CURRENT_TIMESTAMP
WHERE source='whut' AND source_employer_id='8dd40ee7-7074-dcb7-c741-13c667db3506';
INSERT INTO career_job_postings (
    source, source_job_id, source_employer_id,
    employer_name, job_title,
    target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    province, city, headcount, education,
    salary_min, salary_max, company_size, benefits,
    publish_time,
    school_name, school_platform_listed, on_campus_verified,
    market_reason, personal_fit_reason,
    first_seen_at, last_seen_at, is_active
) VALUES (
    'whut', '0add2e5c-8130-7fff-1ec1-f124db8a6cb6', '8dd40ee7-7074-dcb7-c741-13c667db3506',
    '长航集团武汉青山船厂有限公司', '生产主管',
    '其他相关', 'shore_based', 'C-相邻方向',
    5, 58,
    NULL, NULL, '4人', '本科及以上',
    8000, 9999, '100-499人', NULL,
    '2026-04-07 17:27:44',
    '武汉理工大学', 1, 0,
    '公司:船厂 | 类别:工程技术人员', '学历门槛可匹配 | 薪资区间与目标有交集',
    '2026-08-14 15:52:23', '2026-08-14 15:52:23', 1
)
ON CONFLICT(source, source_job_id) DO UPDATE SET
    source_employer_id=excluded.source_employer_id,
    employer_name=excluded.employer_name,
    job_title=excluded.job_title,
    target_track=excluded.target_track,
    job_nature=excluded.job_nature,
    recommendation=excluded.recommendation,
    market_relevance_score=excluded.market_relevance_score,
    personal_fit_score=excluded.personal_fit_score,
    province=excluded.province,
    city=excluded.city,
    headcount=excluded.headcount,
    education=excluded.education,
    salary_min=excluded.salary_min,
    salary_max=excluded.salary_max,
    company_size=excluded.company_size,
    benefits=excluded.benefits,
    publish_time=excluded.publish_time,
    school_name=excluded.school_name,
    school_platform_listed=excluded.school_platform_listed,
    on_campus_verified=excluded.on_campus_verified,
    market_reason=excluded.market_reason,
    personal_fit_reason=excluded.personal_fit_reason,
    last_seen_at=excluded.last_seen_at,
    is_active=1,
    updated_at=CURRENT_TIMESTAMP;
INSERT INTO career_job_snapshots (
    source, source_job_id, snapshot_time,
    employer_name, job_title, target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    city, education, salary_min, salary_max, headcount, benefits,
    publish_time, school_platform_listed, on_campus_verified
) VALUES (
    'whut', '0add2e5c-8130-7fff-1ec1-f124db8a6cb6', '2026-08-14 15:52:23',
    '长航集团武汉青山船厂有限公司', '生产主管', '其他相关', 'shore_based', 'C-相邻方向',
    5, 58,
    NULL, '本科及以上', 8000, 9999, '4人', NULL,
    '2026-04-07 17:27:44', 1, 0
);
INSERT INTO career_employers
(source_employer_id, canonical_name, raw_name, company_size, source, first_seen_at, last_seen_at)
SELECT
'8dd40ee7-7074-dcb7-c741-13c667db3506', '长航集团武汉青山船厂有限公司', '长航集团武汉青山船厂有限公司', '100-499人', 'whut', '2026-08-14 15:52:23', '2026-08-14 15:52:23'
WHERE NOT EXISTS (
    SELECT 1 FROM career_employers
    WHERE source='whut' AND source_employer_id='8dd40ee7-7074-dcb7-c741-13c667db3506'
);
UPDATE career_employers
SET canonical_name='长航集团武汉青山船厂有限公司',
    raw_name='长航集团武汉青山船厂有限公司',
    company_size='100-499人',
    last_seen_at='2026-08-14 15:52:23',
    updated_at=CURRENT_TIMESTAMP
WHERE source='whut' AND source_employer_id='8dd40ee7-7074-dcb7-c741-13c667db3506';
INSERT INTO career_job_postings (
    source, source_job_id, source_employer_id,
    employer_name, job_title,
    target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    province, city, headcount, education,
    salary_min, salary_max, company_size, benefits,
    publish_time,
    school_name, school_platform_listed, on_campus_verified,
    market_reason, personal_fit_reason,
    first_seen_at, last_seen_at, is_active
) VALUES (
    'whut', '4d48cb19-a6a9-9c1d-b9d6-4722a9a008cc', '8dd40ee7-7074-dcb7-c741-13c667db3506',
    '长航集团武汉青山船厂有限公司', '生产主管',
    '其他相关', 'shore_based', 'C-相邻方向',
    5, 58,
    NULL, NULL, '15人', '本科及以上',
    8000, 9999, '100-499人', NULL,
    '2026-04-07 17:27:44',
    '武汉理工大学', 1, 0,
    '公司:船厂 | 类别:工程技术人员', '学历门槛可匹配 | 薪资区间与目标有交集',
    '2026-08-14 15:52:23', '2026-08-14 15:52:23', 1
)
ON CONFLICT(source, source_job_id) DO UPDATE SET
    source_employer_id=excluded.source_employer_id,
    employer_name=excluded.employer_name,
    job_title=excluded.job_title,
    target_track=excluded.target_track,
    job_nature=excluded.job_nature,
    recommendation=excluded.recommendation,
    market_relevance_score=excluded.market_relevance_score,
    personal_fit_score=excluded.personal_fit_score,
    province=excluded.province,
    city=excluded.city,
    headcount=excluded.headcount,
    education=excluded.education,
    salary_min=excluded.salary_min,
    salary_max=excluded.salary_max,
    company_size=excluded.company_size,
    benefits=excluded.benefits,
    publish_time=excluded.publish_time,
    school_name=excluded.school_name,
    school_platform_listed=excluded.school_platform_listed,
    on_campus_verified=excluded.on_campus_verified,
    market_reason=excluded.market_reason,
    personal_fit_reason=excluded.personal_fit_reason,
    last_seen_at=excluded.last_seen_at,
    is_active=1,
    updated_at=CURRENT_TIMESTAMP;
INSERT INTO career_job_snapshots (
    source, source_job_id, snapshot_time,
    employer_name, job_title, target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    city, education, salary_min, salary_max, headcount, benefits,
    publish_time, school_platform_listed, on_campus_verified
) VALUES (
    'whut', '4d48cb19-a6a9-9c1d-b9d6-4722a9a008cc', '2026-08-14 15:52:23',
    '长航集团武汉青山船厂有限公司', '生产主管', '其他相关', 'shore_based', 'C-相邻方向',
    5, 58,
    NULL, '本科及以上', 8000, 9999, '15人', NULL,
    '2026-04-07 17:27:44', 1, 0
);
INSERT INTO career_employers
(source_employer_id, canonical_name, raw_name, company_size, source, first_seen_at, last_seen_at)
SELECT
'8dd40ee7-7074-dcb7-c741-13c667db3506', '长航集团武汉青山船厂有限公司', '长航集团武汉青山船厂有限公司', '100-499人', 'whut', '2026-08-14 15:52:23', '2026-08-14 15:52:23'
WHERE NOT EXISTS (
    SELECT 1 FROM career_employers
    WHERE source='whut' AND source_employer_id='8dd40ee7-7074-dcb7-c741-13c667db3506'
);
UPDATE career_employers
SET canonical_name='长航集团武汉青山船厂有限公司',
    raw_name='长航集团武汉青山船厂有限公司',
    company_size='100-499人',
    last_seen_at='2026-08-14 15:52:23',
    updated_at=CURRENT_TIMESTAMP
WHERE source='whut' AND source_employer_id='8dd40ee7-7074-dcb7-c741-13c667db3506';
INSERT INTO career_job_postings (
    source, source_job_id, source_employer_id,
    employer_name, job_title,
    target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    province, city, headcount, education,
    salary_min, salary_max, company_size, benefits,
    publish_time,
    school_name, school_platform_listed, on_campus_verified,
    market_reason, personal_fit_reason,
    first_seen_at, last_seen_at, is_active
) VALUES (
    'whut', 'fc9ae1d9-1e85-77af-8391-fb994a8d6a38', '8dd40ee7-7074-dcb7-c741-13c667db3506',
    '长航集团武汉青山船厂有限公司', '结构工程师',
    '其他相关', 'shore_based', 'C-相邻方向',
    5, 58,
    NULL, NULL, '10人', '本科及以上',
    8000, 9999, '100-499人', NULL,
    '2026-04-07 17:27:44',
    '武汉理工大学', 1, 0,
    '公司:船厂 | 类别:工程技术人员', '学历门槛可匹配 | 薪资区间与目标有交集',
    '2026-08-14 15:52:23', '2026-08-14 15:52:23', 1
)
ON CONFLICT(source, source_job_id) DO UPDATE SET
    source_employer_id=excluded.source_employer_id,
    employer_name=excluded.employer_name,
    job_title=excluded.job_title,
    target_track=excluded.target_track,
    job_nature=excluded.job_nature,
    recommendation=excluded.recommendation,
    market_relevance_score=excluded.market_relevance_score,
    personal_fit_score=excluded.personal_fit_score,
    province=excluded.province,
    city=excluded.city,
    headcount=excluded.headcount,
    education=excluded.education,
    salary_min=excluded.salary_min,
    salary_max=excluded.salary_max,
    company_size=excluded.company_size,
    benefits=excluded.benefits,
    publish_time=excluded.publish_time,
    school_name=excluded.school_name,
    school_platform_listed=excluded.school_platform_listed,
    on_campus_verified=excluded.on_campus_verified,
    market_reason=excluded.market_reason,
    personal_fit_reason=excluded.personal_fit_reason,
    last_seen_at=excluded.last_seen_at,
    is_active=1,
    updated_at=CURRENT_TIMESTAMP;
INSERT INTO career_job_snapshots (
    source, source_job_id, snapshot_time,
    employer_name, job_title, target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    city, education, salary_min, salary_max, headcount, benefits,
    publish_time, school_platform_listed, on_campus_verified
) VALUES (
    'whut', 'fc9ae1d9-1e85-77af-8391-fb994a8d6a38', '2026-08-14 15:52:23',
    '长航集团武汉青山船厂有限公司', '结构工程师', '其他相关', 'shore_based', 'C-相邻方向',
    5, 58,
    NULL, '本科及以上', 8000, 9999, '10人', NULL,
    '2026-04-07 17:27:44', 1, 0
);
INSERT INTO career_employers
(source_employer_id, canonical_name, raw_name, company_size, source, first_seen_at, last_seen_at)
SELECT
'bbe4e453-ea47-7180-9dc0-74f2480fc71d', '钦实集团有限公司', '钦实集团有限公司', '1000人以上', 'whut', '2026-08-14 15:52:23', '2026-08-14 15:52:23'
WHERE NOT EXISTS (
    SELECT 1 FROM career_employers
    WHERE source='whut' AND source_employer_id='bbe4e453-ea47-7180-9dc0-74f2480fc71d'
);
UPDATE career_employers
SET canonical_name='钦实集团有限公司',
    raw_name='钦实集团有限公司',
    company_size='1000人以上',
    last_seen_at='2026-08-14 15:52:23',
    updated_at=CURRENT_TIMESTAMP
WHERE source='whut' AND source_employer_id='bbe4e453-ea47-7180-9dc0-74f2480fc71d';
INSERT INTO career_job_postings (
    source, source_job_id, source_employer_id,
    employer_name, job_title,
    target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    province, city, headcount, education,
    salary_min, salary_max, company_size, benefits,
    publish_time,
    school_name, school_platform_listed, on_campus_verified,
    market_reason, personal_fit_reason,
    first_seen_at, last_seen_at, is_active
) VALUES (
    'whut', '349dc8df-a15a-fafd-173c-d0a5d6886fd5', 'bbe4e453-ea47-7180-9dc0-74f2480fc71d',
    '钦实集团有限公司', 'EPC虚拟造船管控平台专员',
    '其他相关', 'shore_based', 'C-相邻方向',
    5, 58,
    NULL, '九江市', '1人', '本科及以上',
    10000, 14999, '1000人以上', '五险一金 ',
    '2026-04-06 13:56:14',
    '武汉理工大学', 1, 0,
    '岗位:造船', '学历门槛可匹配 | 薪资区间与目标有交集',
    '2026-08-14 15:52:23', '2026-08-14 15:52:23', 1
)
ON CONFLICT(source, source_job_id) DO UPDATE SET
    source_employer_id=excluded.source_employer_id,
    employer_name=excluded.employer_name,
    job_title=excluded.job_title,
    target_track=excluded.target_track,
    job_nature=excluded.job_nature,
    recommendation=excluded.recommendation,
    market_relevance_score=excluded.market_relevance_score,
    personal_fit_score=excluded.personal_fit_score,
    province=excluded.province,
    city=excluded.city,
    headcount=excluded.headcount,
    education=excluded.education,
    salary_min=excluded.salary_min,
    salary_max=excluded.salary_max,
    company_size=excluded.company_size,
    benefits=excluded.benefits,
    publish_time=excluded.publish_time,
    school_name=excluded.school_name,
    school_platform_listed=excluded.school_platform_listed,
    on_campus_verified=excluded.on_campus_verified,
    market_reason=excluded.market_reason,
    personal_fit_reason=excluded.personal_fit_reason,
    last_seen_at=excluded.last_seen_at,
    is_active=1,
    updated_at=CURRENT_TIMESTAMP;
INSERT INTO career_job_snapshots (
    source, source_job_id, snapshot_time,
    employer_name, job_title, target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    city, education, salary_min, salary_max, headcount, benefits,
    publish_time, school_platform_listed, on_campus_verified
) VALUES (
    'whut', '349dc8df-a15a-fafd-173c-d0a5d6886fd5', '2026-08-14 15:52:23',
    '钦实集团有限公司', 'EPC虚拟造船管控平台专员', '其他相关', 'shore_based', 'C-相邻方向',
    5, 58,
    '九江市', '本科及以上', 10000, 14999, '1人', '五险一金 ',
    '2026-04-06 13:56:14', 1, 0
);
INSERT INTO career_employers
(source_employer_id, canonical_name, raw_name, company_size, source, first_seen_at, last_seen_at)
SELECT
'45facb29-c59a-ec2c-5f0d-00cd24e483a3', '江苏新合路航运有限公司', '江苏新合路航运有限公司', '1-49人', 'whut', '2026-08-14 15:52:23', '2026-08-14 15:52:23'
WHERE NOT EXISTS (
    SELECT 1 FROM career_employers
    WHERE source='whut' AND source_employer_id='45facb29-c59a-ec2c-5f0d-00cd24e483a3'
);
UPDATE career_employers
SET canonical_name='江苏新合路航运有限公司',
    raw_name='江苏新合路航运有限公司',
    company_size='1-49人',
    last_seen_at='2026-08-14 15:52:23',
    updated_at=CURRENT_TIMESTAMP
WHERE source='whut' AND source_employer_id='45facb29-c59a-ec2c-5f0d-00cd24e483a3';
INSERT INTO career_job_postings (
    source, source_job_id, source_employer_id,
    employer_name, job_title,
    target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    province, city, headcount, education,
    salary_min, salary_max, company_size, benefits,
    publish_time,
    school_name, school_platform_listed, on_campus_verified,
    market_reason, personal_fit_reason,
    first_seen_at, last_seen_at, is_active
) VALUES (
    'whut', '63f23b07-3bff-3b6b-3daf-a86f35758c7b', '45facb29-c59a-ec2c-5f0d-00cd24e483a3',
    '江苏新合路航运有限公司', '中转支线操作',
    '其他相关', 'shore_based', 'C-相邻方向',
    5, 58,
    NULL, NULL, '1人', '本科及以上',
    10000, 14999, '1-49人', '节假日福利、公司福利、七险一金、高温补贴、租房补贴',
    '2026-04-02 12:12:25',
    '武汉理工大学', 1, 0,
    '公司:航运 | 类别:生产和运输设备操作人员', '学历门槛可匹配 | 薪资区间与目标有交集',
    '2026-08-14 15:52:23', '2026-08-14 15:52:23', 1
)
ON CONFLICT(source, source_job_id) DO UPDATE SET
    source_employer_id=excluded.source_employer_id,
    employer_name=excluded.employer_name,
    job_title=excluded.job_title,
    target_track=excluded.target_track,
    job_nature=excluded.job_nature,
    recommendation=excluded.recommendation,
    market_relevance_score=excluded.market_relevance_score,
    personal_fit_score=excluded.personal_fit_score,
    province=excluded.province,
    city=excluded.city,
    headcount=excluded.headcount,
    education=excluded.education,
    salary_min=excluded.salary_min,
    salary_max=excluded.salary_max,
    company_size=excluded.company_size,
    benefits=excluded.benefits,
    publish_time=excluded.publish_time,
    school_name=excluded.school_name,
    school_platform_listed=excluded.school_platform_listed,
    on_campus_verified=excluded.on_campus_verified,
    market_reason=excluded.market_reason,
    personal_fit_reason=excluded.personal_fit_reason,
    last_seen_at=excluded.last_seen_at,
    is_active=1,
    updated_at=CURRENT_TIMESTAMP;
INSERT INTO career_job_snapshots (
    source, source_job_id, snapshot_time,
    employer_name, job_title, target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    city, education, salary_min, salary_max, headcount, benefits,
    publish_time, school_platform_listed, on_campus_verified
) VALUES (
    'whut', '63f23b07-3bff-3b6b-3daf-a86f35758c7b', '2026-08-14 15:52:23',
    '江苏新合路航运有限公司', '中转支线操作', '其他相关', 'shore_based', 'C-相邻方向',
    5, 58,
    NULL, '本科及以上', 10000, 14999, '1人', '节假日福利、公司福利、七险一金、高温补贴、租房补贴',
    '2026-04-02 12:12:25', 1, 0
);
INSERT INTO career_employers
(source_employer_id, canonical_name, raw_name, company_size, source, first_seen_at, last_seen_at)
SELECT
'45facb29-c59a-ec2c-5f0d-00cd24e483a3', '江苏新合路航运有限公司', '江苏新合路航运有限公司', '1-49人', 'whut', '2026-08-14 15:52:23', '2026-08-14 15:52:23'
WHERE NOT EXISTS (
    SELECT 1 FROM career_employers
    WHERE source='whut' AND source_employer_id='45facb29-c59a-ec2c-5f0d-00cd24e483a3'
);
UPDATE career_employers
SET canonical_name='江苏新合路航运有限公司',
    raw_name='江苏新合路航运有限公司',
    company_size='1-49人',
    last_seen_at='2026-08-14 15:52:23',
    updated_at=CURRENT_TIMESTAMP
WHERE source='whut' AND source_employer_id='45facb29-c59a-ec2c-5f0d-00cd24e483a3';
INSERT INTO career_job_postings (
    source, source_job_id, source_employer_id,
    employer_name, job_title,
    target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    province, city, headcount, education,
    salary_min, salary_max, company_size, benefits,
    publish_time,
    school_name, school_platform_listed, on_campus_verified,
    market_reason, personal_fit_reason,
    first_seen_at, last_seen_at, is_active
) VALUES (
    'whut', '99ca0552-18b3-850d-9ef6-94eb58895921', '45facb29-c59a-ec2c-5f0d-00cd24e483a3',
    '江苏新合路航运有限公司', '安全专员',
    '其他相关', 'shore_based', 'C-相邻方向',
    5, 58,
    NULL, NULL, '1人', '本科及以上',
    10000, 14999, '1-49人', '节假日福利、公司福利、七险一金、高温补贴、租房补贴',
    '2026-04-02 12:12:25',
    '武汉理工大学', 1, 0,
    '公司:航运 | 类别:其他专业技术人员', '学历门槛可匹配 | 薪资区间与目标有交集',
    '2026-08-14 15:52:23', '2026-08-14 15:52:23', 1
)
ON CONFLICT(source, source_job_id) DO UPDATE SET
    source_employer_id=excluded.source_employer_id,
    employer_name=excluded.employer_name,
    job_title=excluded.job_title,
    target_track=excluded.target_track,
    job_nature=excluded.job_nature,
    recommendation=excluded.recommendation,
    market_relevance_score=excluded.market_relevance_score,
    personal_fit_score=excluded.personal_fit_score,
    province=excluded.province,
    city=excluded.city,
    headcount=excluded.headcount,
    education=excluded.education,
    salary_min=excluded.salary_min,
    salary_max=excluded.salary_max,
    company_size=excluded.company_size,
    benefits=excluded.benefits,
    publish_time=excluded.publish_time,
    school_name=excluded.school_name,
    school_platform_listed=excluded.school_platform_listed,
    on_campus_verified=excluded.on_campus_verified,
    market_reason=excluded.market_reason,
    personal_fit_reason=excluded.personal_fit_reason,
    last_seen_at=excluded.last_seen_at,
    is_active=1,
    updated_at=CURRENT_TIMESTAMP;
INSERT INTO career_job_snapshots (
    source, source_job_id, snapshot_time,
    employer_name, job_title, target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    city, education, salary_min, salary_max, headcount, benefits,
    publish_time, school_platform_listed, on_campus_verified
) VALUES (
    'whut', '99ca0552-18b3-850d-9ef6-94eb58895921', '2026-08-14 15:52:23',
    '江苏新合路航运有限公司', '安全专员', '其他相关', 'shore_based', 'C-相邻方向',
    5, 58,
    NULL, '本科及以上', 10000, 14999, '1人', '节假日福利、公司福利、七险一金、高温补贴、租房补贴',
    '2026-04-02 12:12:25', 1, 0
);
INSERT INTO career_employers
(source_employer_id, canonical_name, raw_name, company_size, source, first_seen_at, last_seen_at)
SELECT
'45facb29-c59a-ec2c-5f0d-00cd24e483a3', '江苏新合路航运有限公司', '江苏新合路航运有限公司', '1-49人', 'whut', '2026-08-14 15:52:23', '2026-08-14 15:52:23'
WHERE NOT EXISTS (
    SELECT 1 FROM career_employers
    WHERE source='whut' AND source_employer_id='45facb29-c59a-ec2c-5f0d-00cd24e483a3'
);
UPDATE career_employers
SET canonical_name='江苏新合路航运有限公司',
    raw_name='江苏新合路航运有限公司',
    company_size='1-49人',
    last_seen_at='2026-08-14 15:52:23',
    updated_at=CURRENT_TIMESTAMP
WHERE source='whut' AND source_employer_id='45facb29-c59a-ec2c-5f0d-00cd24e483a3';
INSERT INTO career_job_postings (
    source, source_job_id, source_employer_id,
    employer_name, job_title,
    target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    province, city, headcount, education,
    salary_min, salary_max, company_size, benefits,
    publish_time,
    school_name, school_platform_listed, on_campus_verified,
    market_reason, personal_fit_reason,
    first_seen_at, last_seen_at, is_active
) VALUES (
    'whut', '8fa9188c-c9a6-5ae3-c766-10d993093ad7', '45facb29-c59a-ec2c-5f0d-00cd24e483a3',
    '江苏新合路航运有限公司', '箱管',
    '其他相关', 'shore_based', 'C-相邻方向',
    5, 58,
    NULL, NULL, '1人', '本科及以上',
    10000, 14999, '1-49人', '节假日福利、公司福利、七险一金、高温补贴、租房补贴',
    '2026-04-02 12:12:25',
    '武汉理工大学', 1, 0,
    '公司:航运 | 类别:生产和运输设备操作人员', '学历门槛可匹配 | 薪资区间与目标有交集',
    '2026-08-14 15:52:23', '2026-08-14 15:52:23', 1
)
ON CONFLICT(source, source_job_id) DO UPDATE SET
    source_employer_id=excluded.source_employer_id,
    employer_name=excluded.employer_name,
    job_title=excluded.job_title,
    target_track=excluded.target_track,
    job_nature=excluded.job_nature,
    recommendation=excluded.recommendation,
    market_relevance_score=excluded.market_relevance_score,
    personal_fit_score=excluded.personal_fit_score,
    province=excluded.province,
    city=excluded.city,
    headcount=excluded.headcount,
    education=excluded.education,
    salary_min=excluded.salary_min,
    salary_max=excluded.salary_max,
    company_size=excluded.company_size,
    benefits=excluded.benefits,
    publish_time=excluded.publish_time,
    school_name=excluded.school_name,
    school_platform_listed=excluded.school_platform_listed,
    on_campus_verified=excluded.on_campus_verified,
    market_reason=excluded.market_reason,
    personal_fit_reason=excluded.personal_fit_reason,
    last_seen_at=excluded.last_seen_at,
    is_active=1,
    updated_at=CURRENT_TIMESTAMP;
INSERT INTO career_job_snapshots (
    source, source_job_id, snapshot_time,
    employer_name, job_title, target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    city, education, salary_min, salary_max, headcount, benefits,
    publish_time, school_platform_listed, on_campus_verified
) VALUES (
    'whut', '8fa9188c-c9a6-5ae3-c766-10d993093ad7', '2026-08-14 15:52:23',
    '江苏新合路航运有限公司', '箱管', '其他相关', 'shore_based', 'C-相邻方向',
    5, 58,
    NULL, '本科及以上', 10000, 14999, '1人', '节假日福利、公司福利、七险一金、高温补贴、租房补贴',
    '2026-04-02 12:12:25', 1, 0
);
INSERT INTO career_employers
(source_employer_id, canonical_name, raw_name, company_size, source, first_seen_at, last_seen_at)
SELECT
'dce845d4-6eda-addb-1aad-fd214e4cb538', '山东融汇物产集团有限公司', '山东融汇物产集团有限公司', '1000人以上', 'whut', '2026-08-14 15:52:23', '2026-08-14 15:52:23'
WHERE NOT EXISTS (
    SELECT 1 FROM career_employers
    WHERE source='whut' AND source_employer_id='dce845d4-6eda-addb-1aad-fd214e4cb538'
);
UPDATE career_employers
SET canonical_name='山东融汇物产集团有限公司',
    raw_name='山东融汇物产集团有限公司',
    company_size='1000人以上',
    last_seen_at='2026-08-14 15:52:23',
    updated_at=CURRENT_TIMESTAMP
WHERE source='whut' AND source_employer_id='dce845d4-6eda-addb-1aad-fd214e4cb538';
INSERT INTO career_job_postings (
    source, source_job_id, source_employer_id,
    employer_name, job_title,
    target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    province, city, headcount, education,
    salary_min, salary_max, company_size, benefits,
    publish_time,
    school_name, school_platform_listed, on_campus_verified,
    market_reason, personal_fit_reason,
    first_seen_at, last_seen_at, is_active
) VALUES (
    'whut', 'e5bebe2a-38fd-5db2-8f24-4ac9a99b2dd9', 'dce845d4-6eda-addb-1aad-fd214e4cb538',
    '山东融汇物产集团有限公司', '船舶技术岗',
    '其他相关', 'shore_based', 'C-相邻方向',
    5, 58,
    NULL, '济宁市', '8人', '本科及以上',
    6000, 7999, '1000人以上', '节假日福利、六险一金、高温补贴',
    '2026-03-31 16:06:31',
    '武汉理工大学', 1, 0,
    '岗位:船舶', '学历门槛可匹配 | 薪资区间与目标有交集',
    '2026-08-14 15:52:23', '2026-08-14 15:52:23', 1
)
ON CONFLICT(source, source_job_id) DO UPDATE SET
    source_employer_id=excluded.source_employer_id,
    employer_name=excluded.employer_name,
    job_title=excluded.job_title,
    target_track=excluded.target_track,
    job_nature=excluded.job_nature,
    recommendation=excluded.recommendation,
    market_relevance_score=excluded.market_relevance_score,
    personal_fit_score=excluded.personal_fit_score,
    province=excluded.province,
    city=excluded.city,
    headcount=excluded.headcount,
    education=excluded.education,
    salary_min=excluded.salary_min,
    salary_max=excluded.salary_max,
    company_size=excluded.company_size,
    benefits=excluded.benefits,
    publish_time=excluded.publish_time,
    school_name=excluded.school_name,
    school_platform_listed=excluded.school_platform_listed,
    on_campus_verified=excluded.on_campus_verified,
    market_reason=excluded.market_reason,
    personal_fit_reason=excluded.personal_fit_reason,
    last_seen_at=excluded.last_seen_at,
    is_active=1,
    updated_at=CURRENT_TIMESTAMP;
INSERT INTO career_job_snapshots (
    source, source_job_id, snapshot_time,
    employer_name, job_title, target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    city, education, salary_min, salary_max, headcount, benefits,
    publish_time, school_platform_listed, on_campus_verified
) VALUES (
    'whut', 'e5bebe2a-38fd-5db2-8f24-4ac9a99b2dd9', '2026-08-14 15:52:23',
    '山东融汇物产集团有限公司', '船舶技术岗', '其他相关', 'shore_based', 'C-相邻方向',
    5, 58,
    '济宁市', '本科及以上', 6000, 7999, '8人', '节假日福利、六险一金、高温补贴',
    '2026-03-31 16:06:31', 1, 0
);
INSERT INTO career_employers
(source_employer_id, canonical_name, raw_name, company_size, source, first_seen_at, last_seen_at)
SELECT
'00186a4a-df83-aaa6-f5d1-5a77b2a456b7', '江苏海新船务重工有限公司', '江苏海新船务重工有限公司', '500-999人', 'whut', '2026-08-14 15:52:23', '2026-08-14 15:52:23'
WHERE NOT EXISTS (
    SELECT 1 FROM career_employers
    WHERE source='whut' AND source_employer_id='00186a4a-df83-aaa6-f5d1-5a77b2a456b7'
);
UPDATE career_employers
SET canonical_name='江苏海新船务重工有限公司',
    raw_name='江苏海新船务重工有限公司',
    company_size='500-999人',
    last_seen_at='2026-08-14 15:52:23',
    updated_at=CURRENT_TIMESTAMP
WHERE source='whut' AND source_employer_id='00186a4a-df83-aaa6-f5d1-5a77b2a456b7';
INSERT INTO career_job_postings (
    source, source_job_id, source_employer_id,
    employer_name, job_title,
    target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    province, city, headcount, education,
    salary_min, salary_max, company_size, benefits,
    publish_time,
    school_name, school_platform_listed, on_campus_verified,
    market_reason, personal_fit_reason,
    first_seen_at, last_seen_at, is_active
) VALUES (
    'whut', 'a8318ba6-8cd0-6423-3797-079dfe12d59c', '00186a4a-df83-aaa6-f5d1-5a77b2a456b7',
    '江苏海新船务重工有限公司', '生产设计',
    '其他相关', 'shore_based', 'C-相邻方向',
    5, 58,
    NULL, '南通市', '10人', '本科及以上',
    8000, 9999, '500-999人', '岗位补贴、公司福利、年终奖金、五险一金、免费食宿',
    '2026-03-31 16:06:27',
    '武汉理工大学', 1, 0,
    '公司:船务 | 类别:工程技术人员', '学历门槛可匹配 | 薪资区间与目标有交集',
    '2026-08-14 15:52:23', '2026-08-14 15:52:23', 1
)
ON CONFLICT(source, source_job_id) DO UPDATE SET
    source_employer_id=excluded.source_employer_id,
    employer_name=excluded.employer_name,
    job_title=excluded.job_title,
    target_track=excluded.target_track,
    job_nature=excluded.job_nature,
    recommendation=excluded.recommendation,
    market_relevance_score=excluded.market_relevance_score,
    personal_fit_score=excluded.personal_fit_score,
    province=excluded.province,
    city=excluded.city,
    headcount=excluded.headcount,
    education=excluded.education,
    salary_min=excluded.salary_min,
    salary_max=excluded.salary_max,
    company_size=excluded.company_size,
    benefits=excluded.benefits,
    publish_time=excluded.publish_time,
    school_name=excluded.school_name,
    school_platform_listed=excluded.school_platform_listed,
    on_campus_verified=excluded.on_campus_verified,
    market_reason=excluded.market_reason,
    personal_fit_reason=excluded.personal_fit_reason,
    last_seen_at=excluded.last_seen_at,
    is_active=1,
    updated_at=CURRENT_TIMESTAMP;
INSERT INTO career_job_snapshots (
    source, source_job_id, snapshot_time,
    employer_name, job_title, target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    city, education, salary_min, salary_max, headcount, benefits,
    publish_time, school_platform_listed, on_campus_verified
) VALUES (
    'whut', 'a8318ba6-8cd0-6423-3797-079dfe12d59c', '2026-08-14 15:52:23',
    '江苏海新船务重工有限公司', '生产设计', '其他相关', 'shore_based', 'C-相邻方向',
    5, 58,
    '南通市', '本科及以上', 8000, 9999, '10人', '岗位补贴、公司福利、年终奖金、五险一金、免费食宿',
    '2026-03-31 16:06:27', 1, 0
);
INSERT INTO career_employers
(source_employer_id, canonical_name, raw_name, company_size, source, first_seen_at, last_seen_at)
SELECT
'00186a4a-df83-aaa6-f5d1-5a77b2a456b7', '江苏海新船务重工有限公司', '江苏海新船务重工有限公司', '500-999人', 'whut', '2026-08-14 15:52:23', '2026-08-14 15:52:23'
WHERE NOT EXISTS (
    SELECT 1 FROM career_employers
    WHERE source='whut' AND source_employer_id='00186a4a-df83-aaa6-f5d1-5a77b2a456b7'
);
UPDATE career_employers
SET canonical_name='江苏海新船务重工有限公司',
    raw_name='江苏海新船务重工有限公司',
    company_size='500-999人',
    last_seen_at='2026-08-14 15:52:23',
    updated_at=CURRENT_TIMESTAMP
WHERE source='whut' AND source_employer_id='00186a4a-df83-aaa6-f5d1-5a77b2a456b7';
INSERT INTO career_job_postings (
    source, source_job_id, source_employer_id,
    employer_name, job_title,
    target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    province, city, headcount, education,
    salary_min, salary_max, company_size, benefits,
    publish_time,
    school_name, school_platform_listed, on_campus_verified,
    market_reason, personal_fit_reason,
    first_seen_at, last_seen_at, is_active
) VALUES (
    'whut', '03951729-89df-bc8e-d393-e412b225a254', '00186a4a-df83-aaa6-f5d1-5a77b2a456b7',
    '江苏海新船务重工有限公司', '生产管理',
    '其他相关', 'shore_based', 'C-相邻方向',
    5, 58,
    NULL, '南通市', '20人', '本科及以上',
    8000, 9999, '500-999人', '岗位补贴、节假日福利、五险一金 、宜居城市、包食宿',
    '2026-03-31 16:06:27',
    '武汉理工大学', 1, 0,
    '公司:船务 | 类别:工程技术人员', '学历门槛可匹配 | 薪资区间与目标有交集',
    '2026-08-14 15:52:23', '2026-08-14 15:52:23', 1
)
ON CONFLICT(source, source_job_id) DO UPDATE SET
    source_employer_id=excluded.source_employer_id,
    employer_name=excluded.employer_name,
    job_title=excluded.job_title,
    target_track=excluded.target_track,
    job_nature=excluded.job_nature,
    recommendation=excluded.recommendation,
    market_relevance_score=excluded.market_relevance_score,
    personal_fit_score=excluded.personal_fit_score,
    province=excluded.province,
    city=excluded.city,
    headcount=excluded.headcount,
    education=excluded.education,
    salary_min=excluded.salary_min,
    salary_max=excluded.salary_max,
    company_size=excluded.company_size,
    benefits=excluded.benefits,
    publish_time=excluded.publish_time,
    school_name=excluded.school_name,
    school_platform_listed=excluded.school_platform_listed,
    on_campus_verified=excluded.on_campus_verified,
    market_reason=excluded.market_reason,
    personal_fit_reason=excluded.personal_fit_reason,
    last_seen_at=excluded.last_seen_at,
    is_active=1,
    updated_at=CURRENT_TIMESTAMP;
INSERT INTO career_job_snapshots (
    source, source_job_id, snapshot_time,
    employer_name, job_title, target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    city, education, salary_min, salary_max, headcount, benefits,
    publish_time, school_platform_listed, on_campus_verified
) VALUES (
    'whut', '03951729-89df-bc8e-d393-e412b225a254', '2026-08-14 15:52:23',
    '江苏海新船务重工有限公司', '生产管理', '其他相关', 'shore_based', 'C-相邻方向',
    5, 58,
    '南通市', '本科及以上', 8000, 9999, '20人', '岗位补贴、节假日福利、五险一金 、宜居城市、包食宿',
    '2026-03-31 16:06:27', 1, 0
);
INSERT INTO career_employers
(source_employer_id, canonical_name, raw_name, company_size, source, first_seen_at, last_seen_at)
SELECT
'00186a4a-df83-aaa6-f5d1-5a77b2a456b7', '江苏海新船务重工有限公司', '江苏海新船务重工有限公司', '500-999人', 'whut', '2026-08-14 15:52:23', '2026-08-14 15:52:23'
WHERE NOT EXISTS (
    SELECT 1 FROM career_employers
    WHERE source='whut' AND source_employer_id='00186a4a-df83-aaa6-f5d1-5a77b2a456b7'
);
UPDATE career_employers
SET canonical_name='江苏海新船务重工有限公司',
    raw_name='江苏海新船务重工有限公司',
    company_size='500-999人',
    last_seen_at='2026-08-14 15:52:23',
    updated_at=CURRENT_TIMESTAMP
WHERE source='whut' AND source_employer_id='00186a4a-df83-aaa6-f5d1-5a77b2a456b7';
INSERT INTO career_job_postings (
    source, source_job_id, source_employer_id,
    employer_name, job_title,
    target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    province, city, headcount, education,
    salary_min, salary_max, company_size, benefits,
    publish_time,
    school_name, school_platform_listed, on_campus_verified,
    market_reason, personal_fit_reason,
    first_seen_at, last_seen_at, is_active
) VALUES (
    'whut', 'a191fedc-6512-06db-0af8-5ec0835eae04', '00186a4a-df83-aaa6-f5d1-5a77b2a456b7',
    '江苏海新船务重工有限公司', '生产管理',
    '其他相关', 'shore_based', 'C-相邻方向',
    5, 58,
    NULL, '南通市', '20人', '本科及以上',
    8000, 9999, '500-999人', '岗位补贴、节假日福利、五险一金 、宜居城市、包食宿',
    '2026-03-31 16:06:27',
    '武汉理工大学', 1, 0,
    '公司:船务 | 类别:工程技术人员', '学历门槛可匹配 | 薪资区间与目标有交集',
    '2026-08-14 15:52:23', '2026-08-14 15:52:23', 1
)
ON CONFLICT(source, source_job_id) DO UPDATE SET
    source_employer_id=excluded.source_employer_id,
    employer_name=excluded.employer_name,
    job_title=excluded.job_title,
    target_track=excluded.target_track,
    job_nature=excluded.job_nature,
    recommendation=excluded.recommendation,
    market_relevance_score=excluded.market_relevance_score,
    personal_fit_score=excluded.personal_fit_score,
    province=excluded.province,
    city=excluded.city,
    headcount=excluded.headcount,
    education=excluded.education,
    salary_min=excluded.salary_min,
    salary_max=excluded.salary_max,
    company_size=excluded.company_size,
    benefits=excluded.benefits,
    publish_time=excluded.publish_time,
    school_name=excluded.school_name,
    school_platform_listed=excluded.school_platform_listed,
    on_campus_verified=excluded.on_campus_verified,
    market_reason=excluded.market_reason,
    personal_fit_reason=excluded.personal_fit_reason,
    last_seen_at=excluded.last_seen_at,
    is_active=1,
    updated_at=CURRENT_TIMESTAMP;
INSERT INTO career_job_snapshots (
    source, source_job_id, snapshot_time,
    employer_name, job_title, target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    city, education, salary_min, salary_max, headcount, benefits,
    publish_time, school_platform_listed, on_campus_verified
) VALUES (
    'whut', 'a191fedc-6512-06db-0af8-5ec0835eae04', '2026-08-14 15:52:23',
    '江苏海新船务重工有限公司', '生产管理', '其他相关', 'shore_based', 'C-相邻方向',
    5, 58,
    '南通市', '本科及以上', 8000, 9999, '20人', '岗位补贴、节假日福利、五险一金 、宜居城市、包食宿',
    '2026-03-31 16:06:27', 1, 0
);
INSERT INTO career_employers
(source_employer_id, canonical_name, raw_name, company_size, source, first_seen_at, last_seen_at)
SELECT
'94b2401b-e48b-bbea-0199-2c3924a9c3b3', '武汉中铁伊通物流有限公司', '武汉中铁伊通物流有限公司', '100-499人', 'whut', '2026-08-14 15:52:23', '2026-08-14 15:52:23'
WHERE NOT EXISTS (
    SELECT 1 FROM career_employers
    WHERE source='whut' AND source_employer_id='94b2401b-e48b-bbea-0199-2c3924a9c3b3'
);
UPDATE career_employers
SET canonical_name='武汉中铁伊通物流有限公司',
    raw_name='武汉中铁伊通物流有限公司',
    company_size='100-499人',
    last_seen_at='2026-08-14 15:52:23',
    updated_at=CURRENT_TIMESTAMP
WHERE source='whut' AND source_employer_id='94b2401b-e48b-bbea-0199-2c3924a9c3b3';
INSERT INTO career_job_postings (
    source, source_job_id, source_employer_id,
    employer_name, job_title,
    target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    province, city, headcount, education,
    salary_min, salary_max, company_size, benefits,
    publish_time,
    school_name, school_platform_listed, on_campus_verified,
    market_reason, personal_fit_reason,
    first_seen_at, last_seen_at, is_active
) VALUES (
    'whut', '026ca472-ebc3-b105-93f2-6fdce8160c78', '94b2401b-e48b-bbea-0199-2c3924a9c3b3',
    '武汉中铁伊通物流有限公司', '储备干部（职能管理方向）',
    '其他相关', 'shore_based', 'C-相邻方向',
    4, 58,
    NULL, NULL, '5人', '本科及以上',
    6000, 7999, '100-499人', '国企央企、节假日福利、五险一金 、带薪年假',
    '2026-04-02 12:12:28',
    '武汉理工大学', 1, 0,
    '公司:物流', '学历门槛可匹配 | 薪资区间与目标有交集',
    '2026-08-14 15:52:23', '2026-08-14 15:52:23', 1
)
ON CONFLICT(source, source_job_id) DO UPDATE SET
    source_employer_id=excluded.source_employer_id,
    employer_name=excluded.employer_name,
    job_title=excluded.job_title,
    target_track=excluded.target_track,
    job_nature=excluded.job_nature,
    recommendation=excluded.recommendation,
    market_relevance_score=excluded.market_relevance_score,
    personal_fit_score=excluded.personal_fit_score,
    province=excluded.province,
    city=excluded.city,
    headcount=excluded.headcount,
    education=excluded.education,
    salary_min=excluded.salary_min,
    salary_max=excluded.salary_max,
    company_size=excluded.company_size,
    benefits=excluded.benefits,
    publish_time=excluded.publish_time,
    school_name=excluded.school_name,
    school_platform_listed=excluded.school_platform_listed,
    on_campus_verified=excluded.on_campus_verified,
    market_reason=excluded.market_reason,
    personal_fit_reason=excluded.personal_fit_reason,
    last_seen_at=excluded.last_seen_at,
    is_active=1,
    updated_at=CURRENT_TIMESTAMP;
INSERT INTO career_job_snapshots (
    source, source_job_id, snapshot_time,
    employer_name, job_title, target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    city, education, salary_min, salary_max, headcount, benefits,
    publish_time, school_platform_listed, on_campus_verified
) VALUES (
    'whut', '026ca472-ebc3-b105-93f2-6fdce8160c78', '2026-08-14 15:52:23',
    '武汉中铁伊通物流有限公司', '储备干部（职能管理方向）', '其他相关', 'shore_based', 'C-相邻方向',
    4, 58,
    NULL, '本科及以上', 6000, 7999, '5人', '国企央企、节假日福利、五险一金 、带薪年假',
    '2026-04-02 12:12:28', 1, 0
);
INSERT INTO career_employers
(source_employer_id, canonical_name, raw_name, company_size, source, first_seen_at, last_seen_at)
SELECT
'45facb29-c59a-ec2c-5f0d-00cd24e483a3', '江苏新合路航运有限公司', '江苏新合路航运有限公司', '1-49人', 'whut', '2026-08-14 15:52:23', '2026-08-14 15:52:23'
WHERE NOT EXISTS (
    SELECT 1 FROM career_employers
    WHERE source='whut' AND source_employer_id='45facb29-c59a-ec2c-5f0d-00cd24e483a3'
);
UPDATE career_employers
SET canonical_name='江苏新合路航运有限公司',
    raw_name='江苏新合路航运有限公司',
    company_size='1-49人',
    last_seen_at='2026-08-14 15:52:23',
    updated_at=CURRENT_TIMESTAMP
WHERE source='whut' AND source_employer_id='45facb29-c59a-ec2c-5f0d-00cd24e483a3';
INSERT INTO career_job_postings (
    source, source_job_id, source_employer_id,
    employer_name, job_title,
    target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    province, city, headcount, education,
    salary_min, salary_max, company_size, benefits,
    publish_time,
    school_name, school_platform_listed, on_campus_verified,
    market_reason, personal_fit_reason,
    first_seen_at, last_seen_at, is_active
) VALUES (
    'whut', 'ab91d516-da85-cb87-eae4-44651c72f71f', '45facb29-c59a-ec2c-5f0d-00cd24e483a3',
    '江苏新合路航运有限公司', '风控管理员',
    '其他相关', 'shore_based', 'C-相邻方向',
    4, 58,
    NULL, NULL, '1人', '本科及以上',
    10000, 14999, '1-49人', '节假日福利、公司福利、七险一金、高温补贴、租房补贴',
    '2026-04-02 12:12:25',
    '武汉理工大学', 1, 0,
    '公司:航运', '学历门槛可匹配 | 薪资区间与目标有交集',
    '2026-08-14 15:52:23', '2026-08-14 15:52:23', 1
)
ON CONFLICT(source, source_job_id) DO UPDATE SET
    source_employer_id=excluded.source_employer_id,
    employer_name=excluded.employer_name,
    job_title=excluded.job_title,
    target_track=excluded.target_track,
    job_nature=excluded.job_nature,
    recommendation=excluded.recommendation,
    market_relevance_score=excluded.market_relevance_score,
    personal_fit_score=excluded.personal_fit_score,
    province=excluded.province,
    city=excluded.city,
    headcount=excluded.headcount,
    education=excluded.education,
    salary_min=excluded.salary_min,
    salary_max=excluded.salary_max,
    company_size=excluded.company_size,
    benefits=excluded.benefits,
    publish_time=excluded.publish_time,
    school_name=excluded.school_name,
    school_platform_listed=excluded.school_platform_listed,
    on_campus_verified=excluded.on_campus_verified,
    market_reason=excluded.market_reason,
    personal_fit_reason=excluded.personal_fit_reason,
    last_seen_at=excluded.last_seen_at,
    is_active=1,
    updated_at=CURRENT_TIMESTAMP;
INSERT INTO career_job_snapshots (
    source, source_job_id, snapshot_time,
    employer_name, job_title, target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    city, education, salary_min, salary_max, headcount, benefits,
    publish_time, school_platform_listed, on_campus_verified
) VALUES (
    'whut', 'ab91d516-da85-cb87-eae4-44651c72f71f', '2026-08-14 15:52:23',
    '江苏新合路航运有限公司', '风控管理员', '其他相关', 'shore_based', 'C-相邻方向',
    4, 58,
    NULL, '本科及以上', 10000, 14999, '1人', '节假日福利、公司福利、七险一金、高温补贴、租房补贴',
    '2026-04-02 12:12:25', 1, 0
);
INSERT INTO career_employers
(source_employer_id, canonical_name, raw_name, company_size, source, first_seen_at, last_seen_at)
SELECT
'00186a4a-df83-aaa6-f5d1-5a77b2a456b7', '江苏海新船务重工有限公司', '江苏海新船务重工有限公司', '500-999人', 'whut', '2026-08-14 15:52:23', '2026-08-14 15:52:23'
WHERE NOT EXISTS (
    SELECT 1 FROM career_employers
    WHERE source='whut' AND source_employer_id='00186a4a-df83-aaa6-f5d1-5a77b2a456b7'
);
UPDATE career_employers
SET canonical_name='江苏海新船务重工有限公司',
    raw_name='江苏海新船务重工有限公司',
    company_size='500-999人',
    last_seen_at='2026-08-14 15:52:23',
    updated_at=CURRENT_TIMESTAMP
WHERE source='whut' AND source_employer_id='00186a4a-df83-aaa6-f5d1-5a77b2a456b7';
INSERT INTO career_job_postings (
    source, source_job_id, source_employer_id,
    employer_name, job_title,
    target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    province, city, headcount, education,
    salary_min, salary_max, company_size, benefits,
    publish_time,
    school_name, school_platform_listed, on_campus_verified,
    market_reason, personal_fit_reason,
    first_seen_at, last_seen_at, is_active
) VALUES (
    'whut', '836163f2-398b-a750-ca26-300820026982', '00186a4a-df83-aaa6-f5d1-5a77b2a456b7',
    '江苏海新船务重工有限公司', '综合职能岗',
    '其他相关', 'shore_based', 'C-相邻方向',
    4, 58,
    NULL, '南通市', '2人', '本科及以上',
    6000, 7999, '500-999人', '岗位补贴、公司福利、年终奖金、五险一金、免费食宿',
    '2026-03-31 16:06:27',
    '武汉理工大学', 1, 0,
    '公司:船务', '学历门槛可匹配 | 薪资区间与目标有交集',
    '2026-08-14 15:52:23', '2026-08-14 15:52:23', 1
)
ON CONFLICT(source, source_job_id) DO UPDATE SET
    source_employer_id=excluded.source_employer_id,
    employer_name=excluded.employer_name,
    job_title=excluded.job_title,
    target_track=excluded.target_track,
    job_nature=excluded.job_nature,
    recommendation=excluded.recommendation,
    market_relevance_score=excluded.market_relevance_score,
    personal_fit_score=excluded.personal_fit_score,
    province=excluded.province,
    city=excluded.city,
    headcount=excluded.headcount,
    education=excluded.education,
    salary_min=excluded.salary_min,
    salary_max=excluded.salary_max,
    company_size=excluded.company_size,
    benefits=excluded.benefits,
    publish_time=excluded.publish_time,
    school_name=excluded.school_name,
    school_platform_listed=excluded.school_platform_listed,
    on_campus_verified=excluded.on_campus_verified,
    market_reason=excluded.market_reason,
    personal_fit_reason=excluded.personal_fit_reason,
    last_seen_at=excluded.last_seen_at,
    is_active=1,
    updated_at=CURRENT_TIMESTAMP;
INSERT INTO career_job_snapshots (
    source, source_job_id, snapshot_time,
    employer_name, job_title, target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    city, education, salary_min, salary_max, headcount, benefits,
    publish_time, school_platform_listed, on_campus_verified
) VALUES (
    'whut', '836163f2-398b-a750-ca26-300820026982', '2026-08-14 15:52:23',
    '江苏海新船务重工有限公司', '综合职能岗', '其他相关', 'shore_based', 'C-相邻方向',
    4, 58,
    '南通市', '本科及以上', 6000, 7999, '2人', '岗位补贴、公司福利、年终奖金、五险一金、免费食宿',
    '2026-03-31 16:06:27', 1, 0
);
INSERT INTO career_employers
(source_employer_id, canonical_name, raw_name, company_size, source, first_seen_at, last_seen_at)
SELECT
'00186a4a-df83-aaa6-f5d1-5a77b2a456b7', '江苏海新船务重工有限公司', '江苏海新船务重工有限公司', '500-999人', 'whut', '2026-08-14 15:52:23', '2026-08-14 15:52:23'
WHERE NOT EXISTS (
    SELECT 1 FROM career_employers
    WHERE source='whut' AND source_employer_id='00186a4a-df83-aaa6-f5d1-5a77b2a456b7'
);
UPDATE career_employers
SET canonical_name='江苏海新船务重工有限公司',
    raw_name='江苏海新船务重工有限公司',
    company_size='500-999人',
    last_seen_at='2026-08-14 15:52:23',
    updated_at=CURRENT_TIMESTAMP
WHERE source='whut' AND source_employer_id='00186a4a-df83-aaa6-f5d1-5a77b2a456b7';
INSERT INTO career_job_postings (
    source, source_job_id, source_employer_id,
    employer_name, job_title,
    target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    province, city, headcount, education,
    salary_min, salary_max, company_size, benefits,
    publish_time,
    school_name, school_platform_listed, on_campus_verified,
    market_reason, personal_fit_reason,
    first_seen_at, last_seen_at, is_active
) VALUES (
    'whut', '98be2448-14c2-a1d0-09bf-c6ec0872a2c5', '00186a4a-df83-aaa6-f5d1-5a77b2a456b7',
    '江苏海新船务重工有限公司', '企业宣传',
    '其他相关', 'shore_based', 'C-相邻方向',
    4, 58,
    NULL, '南通市', '5人', '本科及以上',
    8000, 9999, '500-999人', '岗位补贴、公司福利、年终奖金、五险一金、免费食宿',
    '2026-03-31 16:06:27',
    '武汉理工大学', 1, 0,
    '公司:船务', '学历门槛可匹配 | 薪资区间与目标有交集',
    '2026-08-14 15:52:23', '2026-08-14 15:52:23', 1
)
ON CONFLICT(source, source_job_id) DO UPDATE SET
    source_employer_id=excluded.source_employer_id,
    employer_name=excluded.employer_name,
    job_title=excluded.job_title,
    target_track=excluded.target_track,
    job_nature=excluded.job_nature,
    recommendation=excluded.recommendation,
    market_relevance_score=excluded.market_relevance_score,
    personal_fit_score=excluded.personal_fit_score,
    province=excluded.province,
    city=excluded.city,
    headcount=excluded.headcount,
    education=excluded.education,
    salary_min=excluded.salary_min,
    salary_max=excluded.salary_max,
    company_size=excluded.company_size,
    benefits=excluded.benefits,
    publish_time=excluded.publish_time,
    school_name=excluded.school_name,
    school_platform_listed=excluded.school_platform_listed,
    on_campus_verified=excluded.on_campus_verified,
    market_reason=excluded.market_reason,
    personal_fit_reason=excluded.personal_fit_reason,
    last_seen_at=excluded.last_seen_at,
    is_active=1,
    updated_at=CURRENT_TIMESTAMP;
INSERT INTO career_job_snapshots (
    source, source_job_id, snapshot_time,
    employer_name, job_title, target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    city, education, salary_min, salary_max, headcount, benefits,
    publish_time, school_platform_listed, on_campus_verified
) VALUES (
    'whut', '98be2448-14c2-a1d0-09bf-c6ec0872a2c5', '2026-08-14 15:52:23',
    '江苏海新船务重工有限公司', '企业宣传', '其他相关', 'shore_based', 'C-相邻方向',
    4, 58,
    '南通市', '本科及以上', 8000, 9999, '5人', '岗位补贴、公司福利、年终奖金、五险一金、免费食宿',
    '2026-03-31 16:06:27', 1, 0
);
INSERT INTO career_employers
(source_employer_id, canonical_name, raw_name, company_size, source, first_seen_at, last_seen_at)
SELECT
'00186a4a-df83-aaa6-f5d1-5a77b2a456b7', '江苏海新船务重工有限公司', '江苏海新船务重工有限公司', '500-999人', 'whut', '2026-08-14 15:52:23', '2026-08-14 15:52:23'
WHERE NOT EXISTS (
    SELECT 1 FROM career_employers
    WHERE source='whut' AND source_employer_id='00186a4a-df83-aaa6-f5d1-5a77b2a456b7'
);
UPDATE career_employers
SET canonical_name='江苏海新船务重工有限公司',
    raw_name='江苏海新船务重工有限公司',
    company_size='500-999人',
    last_seen_at='2026-08-14 15:52:23',
    updated_at=CURRENT_TIMESTAMP
WHERE source='whut' AND source_employer_id='00186a4a-df83-aaa6-f5d1-5a77b2a456b7';
INSERT INTO career_job_postings (
    source, source_job_id, source_employer_id,
    employer_name, job_title,
    target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    province, city, headcount, education,
    salary_min, salary_max, company_size, benefits,
    publish_time,
    school_name, school_platform_listed, on_campus_verified,
    market_reason, personal_fit_reason,
    first_seen_at, last_seen_at, is_active
) VALUES (
    'whut', 'c9861a0a-5e60-23de-bdd1-61c82a9b1b07', '00186a4a-df83-aaa6-f5d1-5a77b2a456b7',
    '江苏海新船务重工有限公司', '人事专员',
    '其他相关', 'shore_based', 'C-相邻方向',
    4, 58,
    NULL, '南通市', '5人', '本科及以上',
    8000, 9999, '500-999人', '岗位补贴、公司福利、年终奖金、五险一金、免费食宿',
    '2026-03-31 16:06:27',
    '武汉理工大学', 1, 0,
    '公司:船务', '学历门槛可匹配 | 薪资区间与目标有交集',
    '2026-08-14 15:52:23', '2026-08-14 15:52:23', 1
)
ON CONFLICT(source, source_job_id) DO UPDATE SET
    source_employer_id=excluded.source_employer_id,
    employer_name=excluded.employer_name,
    job_title=excluded.job_title,
    target_track=excluded.target_track,
    job_nature=excluded.job_nature,
    recommendation=excluded.recommendation,
    market_relevance_score=excluded.market_relevance_score,
    personal_fit_score=excluded.personal_fit_score,
    province=excluded.province,
    city=excluded.city,
    headcount=excluded.headcount,
    education=excluded.education,
    salary_min=excluded.salary_min,
    salary_max=excluded.salary_max,
    company_size=excluded.company_size,
    benefits=excluded.benefits,
    publish_time=excluded.publish_time,
    school_name=excluded.school_name,
    school_platform_listed=excluded.school_platform_listed,
    on_campus_verified=excluded.on_campus_verified,
    market_reason=excluded.market_reason,
    personal_fit_reason=excluded.personal_fit_reason,
    last_seen_at=excluded.last_seen_at,
    is_active=1,
    updated_at=CURRENT_TIMESTAMP;
INSERT INTO career_job_snapshots (
    source, source_job_id, snapshot_time,
    employer_name, job_title, target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    city, education, salary_min, salary_max, headcount, benefits,
    publish_time, school_platform_listed, on_campus_verified
) VALUES (
    'whut', 'c9861a0a-5e60-23de-bdd1-61c82a9b1b07', '2026-08-14 15:52:23',
    '江苏海新船务重工有限公司', '人事专员', '其他相关', 'shore_based', 'C-相邻方向',
    4, 58,
    '南通市', '本科及以上', 8000, 9999, '5人', '岗位补贴、公司福利、年终奖金、五险一金、免费食宿',
    '2026-03-31 16:06:27', 1, 0
);
INSERT INTO career_employers
(source_employer_id, canonical_name, raw_name, company_size, source, first_seen_at, last_seen_at)
SELECT
'00186a4a-df83-aaa6-f5d1-5a77b2a456b7', '江苏海新船务重工有限公司', '江苏海新船务重工有限公司', '500-999人', 'whut', '2026-08-14 15:52:23', '2026-08-14 15:52:23'
WHERE NOT EXISTS (
    SELECT 1 FROM career_employers
    WHERE source='whut' AND source_employer_id='00186a4a-df83-aaa6-f5d1-5a77b2a456b7'
);
UPDATE career_employers
SET canonical_name='江苏海新船务重工有限公司',
    raw_name='江苏海新船务重工有限公司',
    company_size='500-999人',
    last_seen_at='2026-08-14 15:52:23',
    updated_at=CURRENT_TIMESTAMP
WHERE source='whut' AND source_employer_id='00186a4a-df83-aaa6-f5d1-5a77b2a456b7';
INSERT INTO career_job_postings (
    source, source_job_id, source_employer_id,
    employer_name, job_title,
    target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    province, city, headcount, education,
    salary_min, salary_max, company_size, benefits,
    publish_time,
    school_name, school_platform_listed, on_campus_verified,
    market_reason, personal_fit_reason,
    first_seen_at, last_seen_at, is_active
) VALUES (
    'whut', 'c03a214b-f783-976c-9e73-ea85de15b015', '00186a4a-df83-aaa6-f5d1-5a77b2a456b7',
    '江苏海新船务重工有限公司', '船舶生产管理',
    '其他相关', 'shore_based', 'C-相邻方向',
    10, 58,
    NULL, '南通市', '20人', '本科及以上',
    8000, 9999, '500-999人', '岗位补贴、节假日福利、五险一金 、宜居城市、包食宿',
    '2026-03-31 16:06:27',
    '武汉理工大学', 1, 0,
    '岗位:船舶 | 公司:船务 | 类别:工程技术人员', '学历门槛可匹配 | 薪资区间与目标有交集',
    '2026-08-14 15:52:23', '2026-08-14 15:52:23', 1
)
ON CONFLICT(source, source_job_id) DO UPDATE SET
    source_employer_id=excluded.source_employer_id,
    employer_name=excluded.employer_name,
    job_title=excluded.job_title,
    target_track=excluded.target_track,
    job_nature=excluded.job_nature,
    recommendation=excluded.recommendation,
    market_relevance_score=excluded.market_relevance_score,
    personal_fit_score=excluded.personal_fit_score,
    province=excluded.province,
    city=excluded.city,
    headcount=excluded.headcount,
    education=excluded.education,
    salary_min=excluded.salary_min,
    salary_max=excluded.salary_max,
    company_size=excluded.company_size,
    benefits=excluded.benefits,
    publish_time=excluded.publish_time,
    school_name=excluded.school_name,
    school_platform_listed=excluded.school_platform_listed,
    on_campus_verified=excluded.on_campus_verified,
    market_reason=excluded.market_reason,
    personal_fit_reason=excluded.personal_fit_reason,
    last_seen_at=excluded.last_seen_at,
    is_active=1,
    updated_at=CURRENT_TIMESTAMP;
INSERT INTO career_job_snapshots (
    source, source_job_id, snapshot_time,
    employer_name, job_title, target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    city, education, salary_min, salary_max, headcount, benefits,
    publish_time, school_platform_listed, on_campus_verified
) VALUES (
    'whut', 'c03a214b-f783-976c-9e73-ea85de15b015', '2026-08-14 15:52:23',
    '江苏海新船务重工有限公司', '船舶生产管理', '其他相关', 'shore_based', 'C-相邻方向',
    10, 58,
    '南通市', '本科及以上', 8000, 9999, '20人', '岗位补贴、节假日福利、五险一金 、宜居城市、包食宿',
    '2026-03-31 16:06:27', 1, 0
);
INSERT INTO career_employers
(source_employer_id, canonical_name, raw_name, company_size, source, first_seen_at, last_seen_at)
SELECT
'00186a4a-df83-aaa6-f5d1-5a77b2a456b7', '江苏海新船务重工有限公司', '江苏海新船务重工有限公司', '500-999人', 'whut', '2026-08-14 15:52:23', '2026-08-14 15:52:23'
WHERE NOT EXISTS (
    SELECT 1 FROM career_employers
    WHERE source='whut' AND source_employer_id='00186a4a-df83-aaa6-f5d1-5a77b2a456b7'
);
UPDATE career_employers
SET canonical_name='江苏海新船务重工有限公司',
    raw_name='江苏海新船务重工有限公司',
    company_size='500-999人',
    last_seen_at='2026-08-14 15:52:23',
    updated_at=CURRENT_TIMESTAMP
WHERE source='whut' AND source_employer_id='00186a4a-df83-aaa6-f5d1-5a77b2a456b7';
INSERT INTO career_job_postings (
    source, source_job_id, source_employer_id,
    employer_name, job_title,
    target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    province, city, headcount, education,
    salary_min, salary_max, company_size, benefits,
    publish_time,
    school_name, school_platform_listed, on_campus_verified,
    market_reason, personal_fit_reason,
    first_seen_at, last_seen_at, is_active
) VALUES (
    'whut', 'df7aa089-cc7d-2d25-c8da-ba329c4dbb9f', '00186a4a-df83-aaa6-f5d1-5a77b2a456b7',
    '江苏海新船务重工有限公司', '船舶生产设计',
    '其他相关', 'shore_based', 'C-相邻方向',
    10, 58,
    NULL, '南通市', '15人', '本科及以上',
    10000, 14999, '500-999人', '岗位补贴、公司福利、年终奖金、五险一金、免费食宿',
    '2026-03-31 11:24:24',
    '武汉理工大学', 1, 0,
    '岗位:船舶 | 公司:船务 | 类别:工程技术人员', '学历门槛可匹配 | 薪资区间与目标有交集',
    '2026-08-14 15:52:23', '2026-08-14 15:52:23', 1
)
ON CONFLICT(source, source_job_id) DO UPDATE SET
    source_employer_id=excluded.source_employer_id,
    employer_name=excluded.employer_name,
    job_title=excluded.job_title,
    target_track=excluded.target_track,
    job_nature=excluded.job_nature,
    recommendation=excluded.recommendation,
    market_relevance_score=excluded.market_relevance_score,
    personal_fit_score=excluded.personal_fit_score,
    province=excluded.province,
    city=excluded.city,
    headcount=excluded.headcount,
    education=excluded.education,
    salary_min=excluded.salary_min,
    salary_max=excluded.salary_max,
    company_size=excluded.company_size,
    benefits=excluded.benefits,
    publish_time=excluded.publish_time,
    school_name=excluded.school_name,
    school_platform_listed=excluded.school_platform_listed,
    on_campus_verified=excluded.on_campus_verified,
    market_reason=excluded.market_reason,
    personal_fit_reason=excluded.personal_fit_reason,
    last_seen_at=excluded.last_seen_at,
    is_active=1,
    updated_at=CURRENT_TIMESTAMP;
INSERT INTO career_job_snapshots (
    source, source_job_id, snapshot_time,
    employer_name, job_title, target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    city, education, salary_min, salary_max, headcount, benefits,
    publish_time, school_platform_listed, on_campus_verified
) VALUES (
    'whut', 'df7aa089-cc7d-2d25-c8da-ba329c4dbb9f', '2026-08-14 15:52:23',
    '江苏海新船务重工有限公司', '船舶生产设计', '其他相关', 'shore_based', 'C-相邻方向',
    10, 58,
    '南通市', '本科及以上', 10000, 14999, '15人', '岗位补贴、公司福利、年终奖金、五险一金、免费食宿',
    '2026-03-31 11:24:24', 1, 0
);
INSERT INTO career_employers
(source_employer_id, canonical_name, raw_name, company_size, source, first_seen_at, last_seen_at)
SELECT
'b953fc46-ccaa-f911-a354-0462315aba25', '宁波舟山港舟山港务有限公司', '宁波舟山港舟山港务有限公司', '1000人以上', 'whut', '2026-08-14 15:52:23', '2026-08-14 15:52:23'
WHERE NOT EXISTS (
    SELECT 1 FROM career_employers
    WHERE source='whut' AND source_employer_id='b953fc46-ccaa-f911-a354-0462315aba25'
);
UPDATE career_employers
SET canonical_name='宁波舟山港舟山港务有限公司',
    raw_name='宁波舟山港舟山港务有限公司',
    company_size='1000人以上',
    last_seen_at='2026-08-14 15:52:23',
    updated_at=CURRENT_TIMESTAMP
WHERE source='whut' AND source_employer_id='b953fc46-ccaa-f911-a354-0462315aba25';
INSERT INTO career_job_postings (
    source, source_job_id, source_employer_id,
    employer_name, job_title,
    target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    province, city, headcount, education,
    salary_min, salary_max, company_size, benefits,
    publish_time,
    school_name, school_platform_listed, on_campus_verified,
    market_reason, personal_fit_reason,
    first_seen_at, last_seen_at, is_active
) VALUES (
    'whut', 'f4f99691-b310-0138-bb34-17c89e331dbb', 'b953fc46-ccaa-f911-a354-0462315aba25',
    '宁波舟山港舟山港务有限公司', '信息技术管理',
    '行业公司职能岗', 'shore_based', 'C-相邻方向',
    9, 57,
    NULL, '舟山市', '2人', '本科及以上',
    8000, 9999, '1000人以上', '节假日福利、国有企业、六险一金、公司福利、高温补贴',
    '2026-04-02 12:12:36',
    '武汉理工大学', 1, 0,
    '公司:港务 | 公司:宁波舟山港 | 类别:其他专业技术人员', '非目标职能:财务/软件/行政等 | 目标城市 | 学历门槛可匹配 | 薪资区间与目标有交集 | 平台/行业资源加分',
    '2026-08-14 15:52:23', '2026-08-14 15:52:23', 1
)
ON CONFLICT(source, source_job_id) DO UPDATE SET
    source_employer_id=excluded.source_employer_id,
    employer_name=excluded.employer_name,
    job_title=excluded.job_title,
    target_track=excluded.target_track,
    job_nature=excluded.job_nature,
    recommendation=excluded.recommendation,
    market_relevance_score=excluded.market_relevance_score,
    personal_fit_score=excluded.personal_fit_score,
    province=excluded.province,
    city=excluded.city,
    headcount=excluded.headcount,
    education=excluded.education,
    salary_min=excluded.salary_min,
    salary_max=excluded.salary_max,
    company_size=excluded.company_size,
    benefits=excluded.benefits,
    publish_time=excluded.publish_time,
    school_name=excluded.school_name,
    school_platform_listed=excluded.school_platform_listed,
    on_campus_verified=excluded.on_campus_verified,
    market_reason=excluded.market_reason,
    personal_fit_reason=excluded.personal_fit_reason,
    last_seen_at=excluded.last_seen_at,
    is_active=1,
    updated_at=CURRENT_TIMESTAMP;
INSERT INTO career_job_snapshots (
    source, source_job_id, snapshot_time,
    employer_name, job_title, target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    city, education, salary_min, salary_max, headcount, benefits,
    publish_time, school_platform_listed, on_campus_verified
) VALUES (
    'whut', 'f4f99691-b310-0138-bb34-17c89e331dbb', '2026-08-14 15:52:23',
    '宁波舟山港舟山港务有限公司', '信息技术管理', '行业公司职能岗', 'shore_based', 'C-相邻方向',
    9, 57,
    '舟山市', '本科及以上', 8000, 9999, '2人', '节假日福利、国有企业、六险一金、公司福利、高温补贴',
    '2026-04-02 12:12:36', 1, 0
);
INSERT INTO career_employers
(source_employer_id, canonical_name, raw_name, company_size, source, first_seen_at, last_seen_at)
SELECT
'bbe4e453-ea47-7180-9dc0-74f2480fc71d', '钦实集团有限公司', '钦实集团有限公司', '1000人以上', 'whut', '2026-08-14 15:52:23', '2026-08-14 15:52:23'
WHERE NOT EXISTS (
    SELECT 1 FROM career_employers
    WHERE source='whut' AND source_employer_id='bbe4e453-ea47-7180-9dc0-74f2480fc71d'
);
UPDATE career_employers
SET canonical_name='钦实集团有限公司',
    raw_name='钦实集团有限公司',
    company_size='1000人以上',
    last_seen_at='2026-08-14 15:52:23',
    updated_at=CURRENT_TIMESTAMP
WHERE source='whut' AND source_employer_id='bbe4e453-ea47-7180-9dc0-74f2480fc71d';
INSERT INTO career_job_postings (
    source, source_job_id, source_employer_id,
    employer_name, job_title,
    target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    province, city, headcount, education,
    salary_min, salary_max, company_size, benefits,
    publish_time,
    school_name, school_platform_listed, on_campus_verified,
    market_reason, personal_fit_reason,
    first_seen_at, last_seen_at, is_active
) VALUES (
    'whut', '358023d8-afe4-a3d3-4628-2af34fdf4559', 'bbe4e453-ea47-7180-9dc0-74f2480fc71d',
    '钦实集团有限公司', '船舶总体设计师',
    '其他相关', 'shore_based', 'C-相邻方向',
    6, 55,
    NULL, '厦门市', '2人', '硕士及以上',
    10000, 14999, '1000人以上', '五险一金 ',
    '2026-04-06 13:56:14',
    '武汉理工大学', 1, 0,
    '岗位:船舶 | 类别:工程技术人员', '薪资区间与目标有交集',
    '2026-08-14 15:52:23', '2026-08-14 15:52:23', 1
)
ON CONFLICT(source, source_job_id) DO UPDATE SET
    source_employer_id=excluded.source_employer_id,
    employer_name=excluded.employer_name,
    job_title=excluded.job_title,
    target_track=excluded.target_track,
    job_nature=excluded.job_nature,
    recommendation=excluded.recommendation,
    market_relevance_score=excluded.market_relevance_score,
    personal_fit_score=excluded.personal_fit_score,
    province=excluded.province,
    city=excluded.city,
    headcount=excluded.headcount,
    education=excluded.education,
    salary_min=excluded.salary_min,
    salary_max=excluded.salary_max,
    company_size=excluded.company_size,
    benefits=excluded.benefits,
    publish_time=excluded.publish_time,
    school_name=excluded.school_name,
    school_platform_listed=excluded.school_platform_listed,
    on_campus_verified=excluded.on_campus_verified,
    market_reason=excluded.market_reason,
    personal_fit_reason=excluded.personal_fit_reason,
    last_seen_at=excluded.last_seen_at,
    is_active=1,
    updated_at=CURRENT_TIMESTAMP;
INSERT INTO career_job_snapshots (
    source, source_job_id, snapshot_time,
    employer_name, job_title, target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    city, education, salary_min, salary_max, headcount, benefits,
    publish_time, school_platform_listed, on_campus_verified
) VALUES (
    'whut', '358023d8-afe4-a3d3-4628-2af34fdf4559', '2026-08-14 15:52:23',
    '钦实集团有限公司', '船舶总体设计师', '其他相关', 'shore_based', 'C-相邻方向',
    6, 55,
    '厦门市', '硕士及以上', 10000, 14999, '2人', '五险一金 ',
    '2026-04-06 13:56:14', 1, 0
);
INSERT INTO career_employers
(source_employer_id, canonical_name, raw_name, company_size, source, first_seen_at, last_seen_at)
SELECT
'8a7e03ef-065e-fbaa-f717-84c826a8147d', '长航货运有限公司蕲春分公司', '长航货运有限公司蕲春分公司', '1-49人', 'whut', '2026-08-14 15:52:23', '2026-08-14 15:52:23'
WHERE NOT EXISTS (
    SELECT 1 FROM career_employers
    WHERE source='whut' AND source_employer_id='8a7e03ef-065e-fbaa-f717-84c826a8147d'
);
UPDATE career_employers
SET canonical_name='长航货运有限公司蕲春分公司',
    raw_name='长航货运有限公司蕲春分公司',
    company_size='1-49人',
    last_seen_at='2026-08-14 15:52:23',
    updated_at=CURRENT_TIMESTAMP
WHERE source='whut' AND source_employer_id='8a7e03ef-065e-fbaa-f717-84c826a8147d';
INSERT INTO career_job_postings (
    source, source_job_id, source_employer_id,
    employer_name, job_title,
    target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    province, city, headcount, education,
    salary_min, salary_max, company_size, benefits,
    publish_time,
    school_name, school_platform_listed, on_campus_verified,
    market_reason, personal_fit_reason,
    first_seen_at, last_seen_at, is_active
) VALUES (
    'whut', '3cd405f6-32ae-4813-e27f-0f9a7b2545c5', '8a7e03ef-065e-fbaa-f717-84c826a8147d',
    '长航货运有限公司蕲春分公司', '电气安全管理岗（央企）',
    '其他相关', 'shore_based', 'D-低优先级',
    5, 53,
    NULL, '黄冈市', '1人', '本科及以上',
    4000, 5999, '1-49人', '节假日福利、六险一金双休、十四薪、高温补贴、包食宿',
    '2026-04-29 08:48:57',
    '武汉理工大学', 1, 0,
    '公司:货运 | 类别:工程技术人员', '学历门槛可匹配',
    '2026-08-14 15:52:23', '2026-08-14 15:52:23', 1
)
ON CONFLICT(source, source_job_id) DO UPDATE SET
    source_employer_id=excluded.source_employer_id,
    employer_name=excluded.employer_name,
    job_title=excluded.job_title,
    target_track=excluded.target_track,
    job_nature=excluded.job_nature,
    recommendation=excluded.recommendation,
    market_relevance_score=excluded.market_relevance_score,
    personal_fit_score=excluded.personal_fit_score,
    province=excluded.province,
    city=excluded.city,
    headcount=excluded.headcount,
    education=excluded.education,
    salary_min=excluded.salary_min,
    salary_max=excluded.salary_max,
    company_size=excluded.company_size,
    benefits=excluded.benefits,
    publish_time=excluded.publish_time,
    school_name=excluded.school_name,
    school_platform_listed=excluded.school_platform_listed,
    on_campus_verified=excluded.on_campus_verified,
    market_reason=excluded.market_reason,
    personal_fit_reason=excluded.personal_fit_reason,
    last_seen_at=excluded.last_seen_at,
    is_active=1,
    updated_at=CURRENT_TIMESTAMP;
INSERT INTO career_job_snapshots (
    source, source_job_id, snapshot_time,
    employer_name, job_title, target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    city, education, salary_min, salary_max, headcount, benefits,
    publish_time, school_platform_listed, on_campus_verified
) VALUES (
    'whut', '3cd405f6-32ae-4813-e27f-0f9a7b2545c5', '2026-08-14 15:52:23',
    '长航货运有限公司蕲春分公司', '电气安全管理岗（央企）', '其他相关', 'shore_based', 'D-低优先级',
    5, 53,
    '黄冈市', '本科及以上', 4000, 5999, '1人', '节假日福利、六险一金双休、十四薪、高温补贴、包食宿',
    '2026-04-29 08:48:57', 1, 0
);
INSERT INTO career_employers
(source_employer_id, canonical_name, raw_name, company_size, source, first_seen_at, last_seen_at)
SELECT
'8a7e03ef-065e-fbaa-f717-84c826a8147d', '长航货运有限公司蕲春分公司', '长航货运有限公司蕲春分公司', '1-49人', 'whut', '2026-08-14 15:52:23', '2026-08-14 15:52:23'
WHERE NOT EXISTS (
    SELECT 1 FROM career_employers
    WHERE source='whut' AND source_employer_id='8a7e03ef-065e-fbaa-f717-84c826a8147d'
);
UPDATE career_employers
SET canonical_name='长航货运有限公司蕲春分公司',
    raw_name='长航货运有限公司蕲春分公司',
    company_size='1-49人',
    last_seen_at='2026-08-14 15:52:23',
    updated_at=CURRENT_TIMESTAMP
WHERE source='whut' AND source_employer_id='8a7e03ef-065e-fbaa-f717-84c826a8147d';
INSERT INTO career_job_postings (
    source, source_job_id, source_employer_id,
    employer_name, job_title,
    target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    province, city, headcount, education,
    salary_min, salary_max, company_size, benefits,
    publish_time,
    school_name, school_platform_listed, on_campus_verified,
    market_reason, personal_fit_reason,
    first_seen_at, last_seen_at, is_active
) VALUES (
    'whut', 'f490654c-4ff5-1d67-01a6-926ff406cbeb', '8a7e03ef-065e-fbaa-f717-84c826a8147d',
    '长航货运有限公司蕲春分公司', '业务经营岗（央企）',
    '其他相关', 'shore_based', 'D-低优先级',
    4, 53,
    NULL, '黄冈市', '1人', '本科及以上',
    4000, 5999, '1-49人', '节假日福利、六险一金双休、十四薪、高温补贴、包食宿',
    '2026-04-29 08:48:57',
    '武汉理工大学', 1, 0,
    '公司:货运', '学历门槛可匹配',
    '2026-08-14 15:52:23', '2026-08-14 15:52:23', 1
)
ON CONFLICT(source, source_job_id) DO UPDATE SET
    source_employer_id=excluded.source_employer_id,
    employer_name=excluded.employer_name,
    job_title=excluded.job_title,
    target_track=excluded.target_track,
    job_nature=excluded.job_nature,
    recommendation=excluded.recommendation,
    market_relevance_score=excluded.market_relevance_score,
    personal_fit_score=excluded.personal_fit_score,
    province=excluded.province,
    city=excluded.city,
    headcount=excluded.headcount,
    education=excluded.education,
    salary_min=excluded.salary_min,
    salary_max=excluded.salary_max,
    company_size=excluded.company_size,
    benefits=excluded.benefits,
    publish_time=excluded.publish_time,
    school_name=excluded.school_name,
    school_platform_listed=excluded.school_platform_listed,
    on_campus_verified=excluded.on_campus_verified,
    market_reason=excluded.market_reason,
    personal_fit_reason=excluded.personal_fit_reason,
    last_seen_at=excluded.last_seen_at,
    is_active=1,
    updated_at=CURRENT_TIMESTAMP;
INSERT INTO career_job_snapshots (
    source, source_job_id, snapshot_time,
    employer_name, job_title, target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    city, education, salary_min, salary_max, headcount, benefits,
    publish_time, school_platform_listed, on_campus_verified
) VALUES (
    'whut', 'f490654c-4ff5-1d67-01a6-926ff406cbeb', '2026-08-14 15:52:23',
    '长航货运有限公司蕲春分公司', '业务经营岗（央企）', '其他相关', 'shore_based', 'D-低优先级',
    4, 53,
    '黄冈市', '本科及以上', 4000, 5999, '1人', '节假日福利、六险一金双休、十四薪、高温补贴、包食宿',
    '2026-04-29 08:48:57', 1, 0
);
INSERT INTO career_employers
(source_employer_id, canonical_name, raw_name, company_size, source, first_seen_at, last_seen_at)
SELECT
'45facb29-c59a-ec2c-5f0d-00cd24e483a3', '江苏新合路航运有限公司', '江苏新合路航运有限公司', '1-49人', 'whut', '2026-08-14 15:52:23', '2026-08-14 15:52:23'
WHERE NOT EXISTS (
    SELECT 1 FROM career_employers
    WHERE source='whut' AND source_employer_id='45facb29-c59a-ec2c-5f0d-00cd24e483a3'
);
UPDATE career_employers
SET canonical_name='江苏新合路航运有限公司',
    raw_name='江苏新合路航运有限公司',
    company_size='1-49人',
    last_seen_at='2026-08-14 15:52:23',
    updated_at=CURRENT_TIMESTAMP
WHERE source='whut' AND source_employer_id='45facb29-c59a-ec2c-5f0d-00cd24e483a3';
INSERT INTO career_job_postings (
    source, source_job_id, source_employer_id,
    employer_name, job_title,
    target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    province, city, headcount, education,
    salary_min, salary_max, company_size, benefits,
    publish_time,
    school_name, school_platform_listed, on_campus_verified,
    market_reason, personal_fit_reason,
    first_seen_at, last_seen_at, is_active
) VALUES (
    'whut', 'e7d72a50-5faf-bb5a-21ee-04e5bea87b19', '45facb29-c59a-ec2c-5f0d-00cd24e483a3',
    '江苏新合路航运有限公司', '操作',
    '其他相关', 'shore_based', 'D-低优先级',
    4, 53,
    NULL, NULL, '2人', '本科及以上',
    0, 1500, '1-49人', '节假日福利、公司福利、七险一金、高温补贴、租房补贴',
    '2026-04-02 12:12:25',
    '武汉理工大学', 1, 0,
    '公司:航运', '学历门槛可匹配',
    '2026-08-14 15:52:23', '2026-08-14 15:52:23', 1
)
ON CONFLICT(source, source_job_id) DO UPDATE SET
    source_employer_id=excluded.source_employer_id,
    employer_name=excluded.employer_name,
    job_title=excluded.job_title,
    target_track=excluded.target_track,
    job_nature=excluded.job_nature,
    recommendation=excluded.recommendation,
    market_relevance_score=excluded.market_relevance_score,
    personal_fit_score=excluded.personal_fit_score,
    province=excluded.province,
    city=excluded.city,
    headcount=excluded.headcount,
    education=excluded.education,
    salary_min=excluded.salary_min,
    salary_max=excluded.salary_max,
    company_size=excluded.company_size,
    benefits=excluded.benefits,
    publish_time=excluded.publish_time,
    school_name=excluded.school_name,
    school_platform_listed=excluded.school_platform_listed,
    on_campus_verified=excluded.on_campus_verified,
    market_reason=excluded.market_reason,
    personal_fit_reason=excluded.personal_fit_reason,
    last_seen_at=excluded.last_seen_at,
    is_active=1,
    updated_at=CURRENT_TIMESTAMP;
INSERT INTO career_job_snapshots (
    source, source_job_id, snapshot_time,
    employer_name, job_title, target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    city, education, salary_min, salary_max, headcount, benefits,
    publish_time, school_platform_listed, on_campus_verified
) VALUES (
    'whut', 'e7d72a50-5faf-bb5a-21ee-04e5bea87b19', '2026-08-14 15:52:23',
    '江苏新合路航运有限公司', '操作', '其他相关', 'shore_based', 'D-低优先级',
    4, 53,
    NULL, '本科及以上', 0, 1500, '2人', '节假日福利、公司福利、七险一金、高温补贴、租房补贴',
    '2026-04-02 12:12:25', 1, 0
);
INSERT INTO career_employers
(source_employer_id, canonical_name, raw_name, company_size, source, first_seen_at, last_seen_at)
SELECT
'b953fc46-ccaa-f911-a354-0462315aba25', '宁波舟山港舟山港务有限公司', '宁波舟山港舟山港务有限公司', '1000人以上', 'whut', '2026-08-14 15:52:23', '2026-08-14 15:52:23'
WHERE NOT EXISTS (
    SELECT 1 FROM career_employers
    WHERE source='whut' AND source_employer_id='b953fc46-ccaa-f911-a354-0462315aba25'
);
UPDATE career_employers
SET canonical_name='宁波舟山港舟山港务有限公司',
    raw_name='宁波舟山港舟山港务有限公司',
    company_size='1000人以上',
    last_seen_at='2026-08-14 15:52:23',
    updated_at=CURRENT_TIMESTAMP
WHERE source='whut' AND source_employer_id='b953fc46-ccaa-f911-a354-0462315aba25';
INSERT INTO career_job_postings (
    source, source_job_id, source_employer_id,
    employer_name, job_title,
    target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    province, city, headcount, education,
    salary_min, salary_max, company_size, benefits,
    publish_time,
    school_name, school_platform_listed, on_campus_verified,
    market_reason, personal_fit_reason,
    first_seen_at, last_seen_at, is_active
) VALUES (
    'whut', '65186ce2-8439-85db-4c78-f42cdfe46efd', 'b953fc46-ccaa-f911-a354-0462315aba25',
    '宁波舟山港舟山港务有限公司', '船舶驾驶（拖轮）',
    '港作船/拖轮岗位', 'shipboard_port_tug', '低优先级-港作船',
    14, 52,
    NULL, '舟山市', '2人', '本科及以上',
    8000, 9999, '1000人以上', '节假日福利、六险一金、公司福利、工作服装、高温补贴',
    '2026-04-02 12:12:36',
    '武汉理工大学', 1, 0,
    '岗位:船舶 | 公司:港务 | 公司:宁波舟山港 | 类别:其他专业技术人员', '船上岗位:港作拖轮，非岸基主线 | 目标城市 | 学历门槛可匹配 | 薪资区间与目标有交集 | 平台/行业资源加分',
    '2026-08-14 15:52:23', '2026-08-14 15:52:23', 1
)
ON CONFLICT(source, source_job_id) DO UPDATE SET
    source_employer_id=excluded.source_employer_id,
    employer_name=excluded.employer_name,
    job_title=excluded.job_title,
    target_track=excluded.target_track,
    job_nature=excluded.job_nature,
    recommendation=excluded.recommendation,
    market_relevance_score=excluded.market_relevance_score,
    personal_fit_score=excluded.personal_fit_score,
    province=excluded.province,
    city=excluded.city,
    headcount=excluded.headcount,
    education=excluded.education,
    salary_min=excluded.salary_min,
    salary_max=excluded.salary_max,
    company_size=excluded.company_size,
    benefits=excluded.benefits,
    publish_time=excluded.publish_time,
    school_name=excluded.school_name,
    school_platform_listed=excluded.school_platform_listed,
    on_campus_verified=excluded.on_campus_verified,
    market_reason=excluded.market_reason,
    personal_fit_reason=excluded.personal_fit_reason,
    last_seen_at=excluded.last_seen_at,
    is_active=1,
    updated_at=CURRENT_TIMESTAMP;
INSERT INTO career_job_snapshots (
    source, source_job_id, snapshot_time,
    employer_name, job_title, target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    city, education, salary_min, salary_max, headcount, benefits,
    publish_time, school_platform_listed, on_campus_verified
) VALUES (
    'whut', '65186ce2-8439-85db-4c78-f42cdfe46efd', '2026-08-14 15:52:23',
    '宁波舟山港舟山港务有限公司', '船舶驾驶（拖轮）', '港作船/拖轮岗位', 'shipboard_port_tug', '低优先级-港作船',
    14, 52,
    '舟山市', '本科及以上', 8000, 9999, '2人', '节假日福利、六险一金、公司福利、工作服装、高温补贴',
    '2026-04-02 12:12:36', 1, 0
);
INSERT INTO career_employers
(source_employer_id, canonical_name, raw_name, company_size, source, first_seen_at, last_seen_at)
SELECT
'b953fc46-ccaa-f911-a354-0462315aba25', '宁波舟山港舟山港务有限公司', '宁波舟山港舟山港务有限公司', '1000人以上', 'whut', '2026-08-14 15:52:23', '2026-08-14 15:52:23'
WHERE NOT EXISTS (
    SELECT 1 FROM career_employers
    WHERE source='whut' AND source_employer_id='b953fc46-ccaa-f911-a354-0462315aba25'
);
UPDATE career_employers
SET canonical_name='宁波舟山港舟山港务有限公司',
    raw_name='宁波舟山港舟山港务有限公司',
    company_size='1000人以上',
    last_seen_at='2026-08-14 15:52:23',
    updated_at=CURRENT_TIMESTAMP
WHERE source='whut' AND source_employer_id='b953fc46-ccaa-f911-a354-0462315aba25';
INSERT INTO career_job_postings (
    source, source_job_id, source_employer_id,
    employer_name, job_title,
    target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    province, city, headcount, education,
    salary_min, salary_max, company_size, benefits,
    publish_time,
    school_name, school_platform_listed, on_campus_verified,
    market_reason, personal_fit_reason,
    first_seen_at, last_seen_at, is_active
) VALUES (
    'whut', '043998df-dd39-4047-1ad5-79ba3dd711e7', 'b953fc46-ccaa-f911-a354-0462315aba25',
    '宁波舟山港舟山港务有限公司', '船舶轮机（拖轮）',
    '港作船/拖轮岗位', 'shipboard_port_tug', '低优先级-港作船',
    14, 52,
    NULL, '舟山市', '2人', '本科及以上',
    8000, 9999, '1000人以上', '节假日福利、国有企业、六险一金、带薪年假、高温补贴',
    '2026-04-02 12:12:36',
    '武汉理工大学', 1, 0,
    '岗位:船舶 | 公司:港务 | 公司:宁波舟山港 | 类别:其他专业技术人员', '船上岗位:港作拖轮，非岸基主线 | 目标城市 | 学历门槛可匹配 | 薪资区间与目标有交集 | 平台/行业资源加分',
    '2026-08-14 15:52:23', '2026-08-14 15:52:23', 1
)
ON CONFLICT(source, source_job_id) DO UPDATE SET
    source_employer_id=excluded.source_employer_id,
    employer_name=excluded.employer_name,
    job_title=excluded.job_title,
    target_track=excluded.target_track,
    job_nature=excluded.job_nature,
    recommendation=excluded.recommendation,
    market_relevance_score=excluded.market_relevance_score,
    personal_fit_score=excluded.personal_fit_score,
    province=excluded.province,
    city=excluded.city,
    headcount=excluded.headcount,
    education=excluded.education,
    salary_min=excluded.salary_min,
    salary_max=excluded.salary_max,
    company_size=excluded.company_size,
    benefits=excluded.benefits,
    publish_time=excluded.publish_time,
    school_name=excluded.school_name,
    school_platform_listed=excluded.school_platform_listed,
    on_campus_verified=excluded.on_campus_verified,
    market_reason=excluded.market_reason,
    personal_fit_reason=excluded.personal_fit_reason,
    last_seen_at=excluded.last_seen_at,
    is_active=1,
    updated_at=CURRENT_TIMESTAMP;
INSERT INTO career_job_snapshots (
    source, source_job_id, snapshot_time,
    employer_name, job_title, target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    city, education, salary_min, salary_max, headcount, benefits,
    publish_time, school_platform_listed, on_campus_verified
) VALUES (
    'whut', '043998df-dd39-4047-1ad5-79ba3dd711e7', '2026-08-14 15:52:23',
    '宁波舟山港舟山港务有限公司', '船舶轮机（拖轮）', '港作船/拖轮岗位', 'shipboard_port_tug', '低优先级-港作船',
    14, 52,
    '舟山市', '本科及以上', 8000, 9999, '2人', '节假日福利、国有企业、六险一金、带薪年假、高温补贴',
    '2026-04-02 12:12:36', 1, 0
);
INSERT INTO career_employers
(source_employer_id, canonical_name, raw_name, company_size, source, first_seen_at, last_seen_at)
SELECT
'ec807289-3237-ac7c-c87b-80064e8adee5', '瀚辰船舶海洋工程设计研究（武汉）有限公司', '瀚辰船舶海洋工程设计研究（武汉）有限公司', '100-499人', 'whut', '2026-08-14 15:52:23', '2026-08-14 15:52:23'
WHERE NOT EXISTS (
    SELECT 1 FROM career_employers
    WHERE source='whut' AND source_employer_id='ec807289-3237-ac7c-c87b-80064e8adee5'
);
UPDATE career_employers
SET canonical_name='瀚辰船舶海洋工程设计研究（武汉）有限公司',
    raw_name='瀚辰船舶海洋工程设计研究（武汉）有限公司',
    company_size='100-499人',
    last_seen_at='2026-08-14 15:52:23',
    updated_at=CURRENT_TIMESTAMP
WHERE source='whut' AND source_employer_id='ec807289-3237-ac7c-c87b-80064e8adee5';
INSERT INTO career_job_postings (
    source, source_job_id, source_employer_id,
    employer_name, job_title,
    target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    province, city, headcount, education,
    salary_min, salary_max, company_size, benefits,
    publish_time,
    school_name, school_platform_listed, on_campus_verified,
    market_reason, personal_fit_reason,
    first_seen_at, last_seen_at, is_active
) VALUES (
    'whut', 'e091bc3f-abab-78e8-8f32-2f70f39dc64f', 'ec807289-3237-ac7c-c87b-80064e8adee5',
    '瀚辰船舶海洋工程设计研究（武汉）有限公司', '结构/管系/轮机/机械暖通/电气/舾装设计',
    '船舶设计/技术', 'technical_design', 'D-低优先级',
    5, 51,
    NULL, '武汉市', '10人', '硕士及以上',
    8000, 9999, '100-499人', '节假日福利、扁平管理、带薪年假、全国及海外、上升期，发展空间大',
    '2026-03-31 16:06:30',
    '武汉理工大学', 1, 0,
    '公司:船舶 | 类别:工程技术人员', '专业匹配风险:偏船舶设计技术 | 目标城市 | 薪资区间与目标有交集 | 平台/行业资源加分',
    '2026-08-14 15:52:23', '2026-08-14 15:52:23', 1
)
ON CONFLICT(source, source_job_id) DO UPDATE SET
    source_employer_id=excluded.source_employer_id,
    employer_name=excluded.employer_name,
    job_title=excluded.job_title,
    target_track=excluded.target_track,
    job_nature=excluded.job_nature,
    recommendation=excluded.recommendation,
    market_relevance_score=excluded.market_relevance_score,
    personal_fit_score=excluded.personal_fit_score,
    province=excluded.province,
    city=excluded.city,
    headcount=excluded.headcount,
    education=excluded.education,
    salary_min=excluded.salary_min,
    salary_max=excluded.salary_max,
    company_size=excluded.company_size,
    benefits=excluded.benefits,
    publish_time=excluded.publish_time,
    school_name=excluded.school_name,
    school_platform_listed=excluded.school_platform_listed,
    on_campus_verified=excluded.on_campus_verified,
    market_reason=excluded.market_reason,
    personal_fit_reason=excluded.personal_fit_reason,
    last_seen_at=excluded.last_seen_at,
    is_active=1,
    updated_at=CURRENT_TIMESTAMP;
INSERT INTO career_job_snapshots (
    source, source_job_id, snapshot_time,
    employer_name, job_title, target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    city, education, salary_min, salary_max, headcount, benefits,
    publish_time, school_platform_listed, on_campus_verified
) VALUES (
    'whut', 'e091bc3f-abab-78e8-8f32-2f70f39dc64f', '2026-08-14 15:52:23',
    '瀚辰船舶海洋工程设计研究（武汉）有限公司', '结构/管系/轮机/机械暖通/电气/舾装设计', '船舶设计/技术', 'technical_design', 'D-低优先级',
    5, 51,
    '武汉市', '硕士及以上', 8000, 9999, '10人', '节假日福利、扁平管理、带薪年假、全国及海外、上升期，发展空间大',
    '2026-03-31 16:06:30', 1, 0
);
INSERT INTO career_employers
(source_employer_id, canonical_name, raw_name, company_size, source, first_seen_at, last_seen_at)
SELECT
'be9d8f38-28cb-da21-7235-9b8c461149b5', '浙江友联修造船有限公司', '浙江友联修造船有限公司', '500-999人', 'whut', '2026-08-14 15:52:23', '2026-08-14 15:52:23'
WHERE NOT EXISTS (
    SELECT 1 FROM career_employers
    WHERE source='whut' AND source_employer_id='be9d8f38-28cb-da21-7235-9b8c461149b5'
);
UPDATE career_employers
SET canonical_name='浙江友联修造船有限公司',
    raw_name='浙江友联修造船有限公司',
    company_size='500-999人',
    last_seen_at='2026-08-14 15:52:23',
    updated_at=CURRENT_TIMESTAMP
WHERE source='whut' AND source_employer_id='be9d8f38-28cb-da21-7235-9b8c461149b5';
INSERT INTO career_job_postings (
    source, source_job_id, source_employer_id,
    employer_name, job_title,
    target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    province, city, headcount, education,
    salary_min, salary_max, company_size, benefits,
    publish_time,
    school_name, school_platform_listed, on_campus_verified,
    market_reason, personal_fit_reason,
    first_seen_at, last_seen_at, is_active
) VALUES (
    'whut', 'beaac590-7093-34be-2cb9-e42c86fbe6a4', 'be9d8f38-28cb-da21-7235-9b8c461149b5',
    '浙江友联修造船有限公司', '行政管理类',
    '行业公司职能岗', 'shore_based', 'D-低优先级',
    4, 51,
    NULL, '舟山市', '1人', '本科及以上',
    6000, 7999, '500-999人', '六险一金、交通补贴、公司福利、法定假日、高温补贴',
    '2026-04-06 13:56:11',
    '武汉理工大学', 1, 0,
    '公司:造船', '非目标职能:财务/软件/行政等 | 目标城市 | 学历门槛可匹配 | 薪资区间与目标有交集',
    '2026-08-14 15:52:23', '2026-08-14 15:52:23', 1
)
ON CONFLICT(source, source_job_id) DO UPDATE SET
    source_employer_id=excluded.source_employer_id,
    employer_name=excluded.employer_name,
    job_title=excluded.job_title,
    target_track=excluded.target_track,
    job_nature=excluded.job_nature,
    recommendation=excluded.recommendation,
    market_relevance_score=excluded.market_relevance_score,
    personal_fit_score=excluded.personal_fit_score,
    province=excluded.province,
    city=excluded.city,
    headcount=excluded.headcount,
    education=excluded.education,
    salary_min=excluded.salary_min,
    salary_max=excluded.salary_max,
    company_size=excluded.company_size,
    benefits=excluded.benefits,
    publish_time=excluded.publish_time,
    school_name=excluded.school_name,
    school_platform_listed=excluded.school_platform_listed,
    on_campus_verified=excluded.on_campus_verified,
    market_reason=excluded.market_reason,
    personal_fit_reason=excluded.personal_fit_reason,
    last_seen_at=excluded.last_seen_at,
    is_active=1,
    updated_at=CURRENT_TIMESTAMP;
INSERT INTO career_job_snapshots (
    source, source_job_id, snapshot_time,
    employer_name, job_title, target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    city, education, salary_min, salary_max, headcount, benefits,
    publish_time, school_platform_listed, on_campus_verified
) VALUES (
    'whut', 'beaac590-7093-34be-2cb9-e42c86fbe6a4', '2026-08-14 15:52:23',
    '浙江友联修造船有限公司', '行政管理类', '行业公司职能岗', 'shore_based', 'D-低优先级',
    4, 51,
    '舟山市', '本科及以上', 6000, 7999, '1人', '六险一金、交通补贴、公司福利、法定假日、高温补贴',
    '2026-04-06 13:56:11', 1, 0
);
INSERT INTO career_employers
(source_employer_id, canonical_name, raw_name, company_size, source, first_seen_at, last_seen_at)
SELECT
'ec807289-3237-ac7c-c87b-80064e8adee5', '瀚辰船舶海洋工程设计研究（武汉）有限公司', '瀚辰船舶海洋工程设计研究（武汉）有限公司', '100-499人', 'whut', '2026-08-14 15:52:23', '2026-08-14 15:52:23'
WHERE NOT EXISTS (
    SELECT 1 FROM career_employers
    WHERE source='whut' AND source_employer_id='ec807289-3237-ac7c-c87b-80064e8adee5'
);
UPDATE career_employers
SET canonical_name='瀚辰船舶海洋工程设计研究（武汉）有限公司',
    raw_name='瀚辰船舶海洋工程设计研究（武汉）有限公司',
    company_size='100-499人',
    last_seen_at='2026-08-14 15:52:23',
    updated_at=CURRENT_TIMESTAMP
WHERE source='whut' AND source_employer_id='ec807289-3237-ac7c-c87b-80064e8adee5';
INSERT INTO career_job_postings (
    source, source_job_id, source_employer_id,
    employer_name, job_title,
    target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    province, city, headcount, education,
    salary_min, salary_max, company_size, benefits,
    publish_time,
    school_name, school_platform_listed, on_campus_verified,
    market_reason, personal_fit_reason,
    first_seen_at, last_seen_at, is_active
) VALUES (
    'whut', '81d3ffcb-6602-f040-f747-7462f435ea0d', 'ec807289-3237-ac7c-c87b-80064e8adee5',
    '瀚辰船舶海洋工程设计研究（武汉）有限公司', '船舶设计',
    '船舶设计/技术', 'technical_design', 'D-低优先级',
    10, 51,
    NULL, '武汉市', '20人', '硕士及以上',
    10000, 14999, '100-499人', '节假日福利、六险一金双休、年底十三薪、租房补贴',
    '2026-03-31 16:06:30',
    '武汉理工大学', 1, 0,
    '岗位:船舶 | 公司:船舶 | 类别:工程技术人员', '专业匹配风险:偏船舶设计技术 | 目标城市 | 薪资区间与目标有交集 | 平台/行业资源加分',
    '2026-08-14 15:52:23', '2026-08-14 15:52:23', 1
)
ON CONFLICT(source, source_job_id) DO UPDATE SET
    source_employer_id=excluded.source_employer_id,
    employer_name=excluded.employer_name,
    job_title=excluded.job_title,
    target_track=excluded.target_track,
    job_nature=excluded.job_nature,
    recommendation=excluded.recommendation,
    market_relevance_score=excluded.market_relevance_score,
    personal_fit_score=excluded.personal_fit_score,
    province=excluded.province,
    city=excluded.city,
    headcount=excluded.headcount,
    education=excluded.education,
    salary_min=excluded.salary_min,
    salary_max=excluded.salary_max,
    company_size=excluded.company_size,
    benefits=excluded.benefits,
    publish_time=excluded.publish_time,
    school_name=excluded.school_name,
    school_platform_listed=excluded.school_platform_listed,
    on_campus_verified=excluded.on_campus_verified,
    market_reason=excluded.market_reason,
    personal_fit_reason=excluded.personal_fit_reason,
    last_seen_at=excluded.last_seen_at,
    is_active=1,
    updated_at=CURRENT_TIMESTAMP;
INSERT INTO career_job_snapshots (
    source, source_job_id, snapshot_time,
    employer_name, job_title, target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    city, education, salary_min, salary_max, headcount, benefits,
    publish_time, school_platform_listed, on_campus_verified
) VALUES (
    'whut', '81d3ffcb-6602-f040-f747-7462f435ea0d', '2026-08-14 15:52:23',
    '瀚辰船舶海洋工程设计研究（武汉）有限公司', '船舶设计', '船舶设计/技术', 'technical_design', 'D-低优先级',
    10, 51,
    '武汉市', '硕士及以上', 10000, 14999, '20人', '节假日福利、六险一金双休、年底十三薪、租房补贴',
    '2026-03-31 16:06:30', 1, 0
);
INSERT INTO career_employers
(source_employer_id, canonical_name, raw_name, company_size, source, first_seen_at, last_seen_at)
SELECT
'603341cc-f654-2a37-0287-06aed32f32b8', '南通通海港口有限公司', '南通通海港口有限公司', '100-499人', 'whut', '2026-08-14 15:52:23', '2026-08-14 15:52:23'
WHERE NOT EXISTS (
    SELECT 1 FROM career_employers
    WHERE source='whut' AND source_employer_id='603341cc-f654-2a37-0287-06aed32f32b8'
);
UPDATE career_employers
SET canonical_name='南通通海港口有限公司',
    raw_name='南通通海港口有限公司',
    company_size='100-499人',
    last_seen_at='2026-08-14 15:52:23',
    updated_at=CURRENT_TIMESTAMP
WHERE source='whut' AND source_employer_id='603341cc-f654-2a37-0287-06aed32f32b8';
INSERT INTO career_job_postings (
    source, source_job_id, source_employer_id,
    employer_name, job_title,
    target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    province, city, headcount, education,
    salary_min, salary_max, company_size, benefits,
    publish_time,
    school_name, school_platform_listed, on_campus_verified,
    market_reason, personal_fit_reason,
    first_seen_at, last_seen_at, is_active
) VALUES (
    'whut', '2bc21bd0-90ce-3515-c336-0ea76b5dfd3e', '603341cc-f654-2a37-0287-06aed32f32b8',
    '南通通海港口有限公司', '行政助理',
    '行业公司职能岗', 'shore_based', 'D-低优先级',
    4, 49,
    NULL, '南通市', '1人', '本科及以上',
    6000, 7999, '100-499人', '节假日福利、带薪年假、公司福利、年底十三薪、高温补贴',
    '2026-04-07 17:27:35',
    '武汉理工大学', 1, 0,
    '公司:港口', '非目标职能:财务/软件/行政等 | 学历门槛可匹配 | 薪资区间与目标有交集 | 平台/行业资源加分',
    '2026-08-14 15:52:23', '2026-08-14 15:52:23', 1
)
ON CONFLICT(source, source_job_id) DO UPDATE SET
    source_employer_id=excluded.source_employer_id,
    employer_name=excluded.employer_name,
    job_title=excluded.job_title,
    target_track=excluded.target_track,
    job_nature=excluded.job_nature,
    recommendation=excluded.recommendation,
    market_relevance_score=excluded.market_relevance_score,
    personal_fit_score=excluded.personal_fit_score,
    province=excluded.province,
    city=excluded.city,
    headcount=excluded.headcount,
    education=excluded.education,
    salary_min=excluded.salary_min,
    salary_max=excluded.salary_max,
    company_size=excluded.company_size,
    benefits=excluded.benefits,
    publish_time=excluded.publish_time,
    school_name=excluded.school_name,
    school_platform_listed=excluded.school_platform_listed,
    on_campus_verified=excluded.on_campus_verified,
    market_reason=excluded.market_reason,
    personal_fit_reason=excluded.personal_fit_reason,
    last_seen_at=excluded.last_seen_at,
    is_active=1,
    updated_at=CURRENT_TIMESTAMP;
INSERT INTO career_job_snapshots (
    source, source_job_id, snapshot_time,
    employer_name, job_title, target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    city, education, salary_min, salary_max, headcount, benefits,
    publish_time, school_platform_listed, on_campus_verified
) VALUES (
    'whut', '2bc21bd0-90ce-3515-c336-0ea76b5dfd3e', '2026-08-14 15:52:23',
    '南通通海港口有限公司', '行政助理', '行业公司职能岗', 'shore_based', 'D-低优先级',
    4, 49,
    '南通市', '本科及以上', 6000, 7999, '1人', '节假日福利、带薪年假、公司福利、年底十三薪、高温补贴',
    '2026-04-07 17:27:35', 1, 0
);
INSERT INTO career_employers
(source_employer_id, canonical_name, raw_name, company_size, source, first_seen_at, last_seen_at)
SELECT
'ee2ee687-ffc1-3d92-3425-3c20bb43761f', '中谷海运集团有限公司', '中谷海运集团有限公司', '1000人以上', 'whut', '2026-08-14 15:52:23', '2026-08-14 15:52:23'
WHERE NOT EXISTS (
    SELECT 1 FROM career_employers
    WHERE source='whut' AND source_employer_id='ee2ee687-ffc1-3d92-3425-3c20bb43761f'
);
UPDATE career_employers
SET canonical_name='中谷海运集团有限公司',
    raw_name='中谷海运集团有限公司',
    company_size='1000人以上',
    last_seen_at='2026-08-14 15:52:23',
    updated_at=CURRENT_TIMESTAMP
WHERE source='whut' AND source_employer_id='ee2ee687-ffc1-3d92-3425-3c20bb43761f';
INSERT INTO career_job_postings (
    source, source_job_id, source_employer_id,
    employer_name, job_title,
    target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    province, city, headcount, education,
    salary_min, salary_max, company_size, benefits,
    publish_time,
    school_name, school_platform_listed, on_campus_verified,
    market_reason, personal_fit_reason,
    first_seen_at, last_seen_at, is_active
) VALUES (
    'whut', '9ea0ff43-d4a2-6254-5592-31eddc673c77', 'ee2ee687-ffc1-3d92-3425-3c20bb43761f',
    '中谷海运集团有限公司', '财务管理管培生',
    '行业公司职能岗', 'shore_based', 'D-低优先级',
    4, 49,
    NULL, NULL, '6人', '本科及以上',
    10000, 14999, '1000人以上', '上市公司、公司福利、全国及海外、五星办公环境、国内外旅游',
    '2026-03-31 16:06:28',
    '武汉理工大学', 1, 0,
    '公司:海运', '非目标职能:财务/软件/行政等 | 学历门槛可匹配 | 薪资区间与目标有交集 | 平台/行业资源加分',
    '2026-08-14 15:52:23', '2026-08-14 15:52:23', 1
)
ON CONFLICT(source, source_job_id) DO UPDATE SET
    source_employer_id=excluded.source_employer_id,
    employer_name=excluded.employer_name,
    job_title=excluded.job_title,
    target_track=excluded.target_track,
    job_nature=excluded.job_nature,
    recommendation=excluded.recommendation,
    market_relevance_score=excluded.market_relevance_score,
    personal_fit_score=excluded.personal_fit_score,
    province=excluded.province,
    city=excluded.city,
    headcount=excluded.headcount,
    education=excluded.education,
    salary_min=excluded.salary_min,
    salary_max=excluded.salary_max,
    company_size=excluded.company_size,
    benefits=excluded.benefits,
    publish_time=excluded.publish_time,
    school_name=excluded.school_name,
    school_platform_listed=excluded.school_platform_listed,
    on_campus_verified=excluded.on_campus_verified,
    market_reason=excluded.market_reason,
    personal_fit_reason=excluded.personal_fit_reason,
    last_seen_at=excluded.last_seen_at,
    is_active=1,
    updated_at=CURRENT_TIMESTAMP;
INSERT INTO career_job_snapshots (
    source, source_job_id, snapshot_time,
    employer_name, job_title, target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    city, education, salary_min, salary_max, headcount, benefits,
    publish_time, school_platform_listed, on_campus_verified
) VALUES (
    'whut', '9ea0ff43-d4a2-6254-5592-31eddc673c77', '2026-08-14 15:52:23',
    '中谷海运集团有限公司', '财务管理管培生', '行业公司职能岗', 'shore_based', 'D-低优先级',
    4, 49,
    NULL, '本科及以上', 10000, 14999, '6人', '上市公司、公司福利、全国及海外、五星办公环境、国内外旅游',
    '2026-03-31 16:06:28', 1, 0
);
INSERT INTO career_employers
(source_employer_id, canonical_name, raw_name, company_size, source, first_seen_at, last_seen_at)
SELECT
'9a08388f-48b8-e40e-4c63-2957b54cd28b', '深圳市招商国际船舶代理有限公司', '深圳市招商国际船舶代理有限公司', '100-499人', 'whut', '2026-08-14 15:52:23', '2026-08-14 15:52:23'
WHERE NOT EXISTS (
    SELECT 1 FROM career_employers
    WHERE source='whut' AND source_employer_id='9a08388f-48b8-e40e-4c63-2957b54cd28b'
);
UPDATE career_employers
SET canonical_name='深圳市招商国际船舶代理有限公司',
    raw_name='深圳市招商国际船舶代理有限公司',
    company_size='100-499人',
    last_seen_at='2026-08-14 15:52:23',
    updated_at=CURRENT_TIMESTAMP
WHERE source='whut' AND source_employer_id='9a08388f-48b8-e40e-4c63-2957b54cd28b';
INSERT INTO career_job_postings (
    source, source_job_id, source_employer_id,
    employer_name, job_title,
    target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    province, city, headcount, education,
    salary_min, salary_max, company_size, benefits,
    publish_time,
    school_name, school_platform_listed, on_campus_verified,
    market_reason, personal_fit_reason,
    first_seen_at, last_seen_at, is_active
) VALUES (
    'whut', 'a5dcb31b-f42b-1f93-d13f-ce001d734f86', '9a08388f-48b8-e40e-4c63-2957b54cd28b',
    '深圳市招商国际船舶代理有限公司', '财务会计岗',
    '行业公司职能岗', 'shore_based', 'D-低优先级',
    4, 49,
    NULL, '深圳市', '2人', '本科及以上',
    8000, 9999, '100-499人', '国有企业、带薪年假、公司福利、七险一金、上升期，发展空间大',
    '2026-03-24 16:10:36',
    '武汉理工大学', 1, 0,
    '公司:船舶', '非目标职能:财务/软件/行政等 | 学历门槛可匹配 | 薪资区间与目标有交集 | 平台/行业资源加分',
    '2026-08-14 15:52:23', '2026-08-14 15:52:23', 1
)
ON CONFLICT(source, source_job_id) DO UPDATE SET
    source_employer_id=excluded.source_employer_id,
    employer_name=excluded.employer_name,
    job_title=excluded.job_title,
    target_track=excluded.target_track,
    job_nature=excluded.job_nature,
    recommendation=excluded.recommendation,
    market_relevance_score=excluded.market_relevance_score,
    personal_fit_score=excluded.personal_fit_score,
    province=excluded.province,
    city=excluded.city,
    headcount=excluded.headcount,
    education=excluded.education,
    salary_min=excluded.salary_min,
    salary_max=excluded.salary_max,
    company_size=excluded.company_size,
    benefits=excluded.benefits,
    publish_time=excluded.publish_time,
    school_name=excluded.school_name,
    school_platform_listed=excluded.school_platform_listed,
    on_campus_verified=excluded.on_campus_verified,
    market_reason=excluded.market_reason,
    personal_fit_reason=excluded.personal_fit_reason,
    last_seen_at=excluded.last_seen_at,
    is_active=1,
    updated_at=CURRENT_TIMESTAMP;
INSERT INTO career_job_snapshots (
    source, source_job_id, snapshot_time,
    employer_name, job_title, target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    city, education, salary_min, salary_max, headcount, benefits,
    publish_time, school_platform_listed, on_campus_verified
) VALUES (
    'whut', 'a5dcb31b-f42b-1f93-d13f-ce001d734f86', '2026-08-14 15:52:23',
    '深圳市招商国际船舶代理有限公司', '财务会计岗', '行业公司职能岗', 'shore_based', 'D-低优先级',
    4, 49,
    '深圳市', '本科及以上', 8000, 9999, '2人', '国有企业、带薪年假、公司福利、七险一金、上升期，发展空间大',
    '2026-03-24 16:10:36', 1, 0
);
INSERT INTO career_employers
(source_employer_id, canonical_name, raw_name, company_size, source, first_seen_at, last_seen_at)
SELECT
'67779507-9348-7061-d270-f1a274598108', '海庭工程科技（武汉）有限公司', '海庭工程科技（武汉）有限公司', '100-499人', 'whut', '2026-08-14 15:52:23', '2026-08-14 15:52:23'
WHERE NOT EXISTS (
    SELECT 1 FROM career_employers
    WHERE source='whut' AND source_employer_id='67779507-9348-7061-d270-f1a274598108'
);
UPDATE career_employers
SET canonical_name='海庭工程科技（武汉）有限公司',
    raw_name='海庭工程科技（武汉）有限公司',
    company_size='100-499人',
    last_seen_at='2026-08-14 15:52:23',
    updated_at=CURRENT_TIMESTAMP
WHERE source='whut' AND source_employer_id='67779507-9348-7061-d270-f1a274598108';
INSERT INTO career_job_postings (
    source, source_job_id, source_employer_id,
    employer_name, job_title,
    target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    province, city, headcount, education,
    salary_min, salary_max, company_size, benefits,
    publish_time,
    school_name, school_platform_listed, on_campus_verified,
    market_reason, personal_fit_reason,
    first_seen_at, last_seen_at, is_active
) VALUES (
    'whut', 'a2877652-8a03-c141-afe6-841f44bc2998', '67779507-9348-7061-d270-f1a274598108',
    '海庭工程科技（武汉）有限公司', '船舶电气工程师',
    '船舶设计/技术', 'technical_design', 'D-低优先级',
    6, 48,
    NULL, '武汉市', '5人', '本科及以上',
    8000, 9999, '100-499人', '生活补贴、六险一金双休、带薪年假、行业领先、出国机会',
    '2026-05-15 12:12:56',
    '武汉理工大学', 1, 0,
    '岗位:船舶 | 类别:工程技术人员', '专业匹配风险:偏船舶设计技术 | 目标城市 | 学历门槛可匹配 | 薪资区间与目标有交集',
    '2026-08-14 15:52:23', '2026-08-14 15:52:23', 1
)
ON CONFLICT(source, source_job_id) DO UPDATE SET
    source_employer_id=excluded.source_employer_id,
    employer_name=excluded.employer_name,
    job_title=excluded.job_title,
    target_track=excluded.target_track,
    job_nature=excluded.job_nature,
    recommendation=excluded.recommendation,
    market_relevance_score=excluded.market_relevance_score,
    personal_fit_score=excluded.personal_fit_score,
    province=excluded.province,
    city=excluded.city,
    headcount=excluded.headcount,
    education=excluded.education,
    salary_min=excluded.salary_min,
    salary_max=excluded.salary_max,
    company_size=excluded.company_size,
    benefits=excluded.benefits,
    publish_time=excluded.publish_time,
    school_name=excluded.school_name,
    school_platform_listed=excluded.school_platform_listed,
    on_campus_verified=excluded.on_campus_verified,
    market_reason=excluded.market_reason,
    personal_fit_reason=excluded.personal_fit_reason,
    last_seen_at=excluded.last_seen_at,
    is_active=1,
    updated_at=CURRENT_TIMESTAMP;
INSERT INTO career_job_snapshots (
    source, source_job_id, snapshot_time,
    employer_name, job_title, target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    city, education, salary_min, salary_max, headcount, benefits,
    publish_time, school_platform_listed, on_campus_verified
) VALUES (
    'whut', 'a2877652-8a03-c141-afe6-841f44bc2998', '2026-08-14 15:52:23',
    '海庭工程科技（武汉）有限公司', '船舶电气工程师', '船舶设计/技术', 'technical_design', 'D-低优先级',
    6, 48,
    '武汉市', '本科及以上', 8000, 9999, '5人', '生活补贴、六险一金双休、带薪年假、行业领先、出国机会',
    '2026-05-15 12:12:56', 1, 0
);
INSERT INTO career_employers
(source_employer_id, canonical_name, raw_name, company_size, source, first_seen_at, last_seen_at)
SELECT
'18cd7e78-e230-d2e6-5bb6-71c973a01019', '武昌船舶重工集团有限公司', '武昌船舶重工集团有限公司', '1000人以上', 'whut', '2026-08-14 15:52:23', '2026-08-14 15:52:23'
WHERE NOT EXISTS (
    SELECT 1 FROM career_employers
    WHERE source='whut' AND source_employer_id='18cd7e78-e230-d2e6-5bb6-71c973a01019'
);
UPDATE career_employers
SET canonical_name='武昌船舶重工集团有限公司',
    raw_name='武昌船舶重工集团有限公司',
    company_size='1000人以上',
    last_seen_at='2026-08-14 15:52:23',
    updated_at=CURRENT_TIMESTAMP
WHERE source='whut' AND source_employer_id='18cd7e78-e230-d2e6-5bb6-71c973a01019';
INSERT INTO career_job_postings (
    source, source_job_id, source_employer_id,
    employer_name, job_title,
    target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    province, city, headcount, education,
    salary_min, salary_max, company_size, benefits,
    publish_time,
    school_name, school_platform_listed, on_campus_verified,
    market_reason, personal_fit_reason,
    first_seen_at, last_seen_at, is_active
) VALUES (
    'whut', '056f12e7-3e60-141c-6c00-89ddfb218f6d', '18cd7e78-e230-d2e6-5bb6-71c973a01019',
    '武昌船舶重工集团有限公司', '工程技术人员',
    '船舶设计/技术', 'technical_design', 'D-低优先级',
    5, 48,
    NULL, '武汉市', '40人', '本科及以上',
    6000, 7999, '1000人以上', '国企央企、六险一金双休、交通补贴、法定假日',
    '2026-04-03 16:30:36',
    '武汉理工大学', 1, 0,
    '公司:船舶 | 类别:工程技术人员', '专业匹配风险:偏船舶设计技术 | 目标城市 | 学历门槛可匹配 | 薪资区间与目标有交集',
    '2026-08-14 15:52:23', '2026-08-14 15:52:23', 1
)
ON CONFLICT(source, source_job_id) DO UPDATE SET
    source_employer_id=excluded.source_employer_id,
    employer_name=excluded.employer_name,
    job_title=excluded.job_title,
    target_track=excluded.target_track,
    job_nature=excluded.job_nature,
    recommendation=excluded.recommendation,
    market_relevance_score=excluded.market_relevance_score,
    personal_fit_score=excluded.personal_fit_score,
    province=excluded.province,
    city=excluded.city,
    headcount=excluded.headcount,
    education=excluded.education,
    salary_min=excluded.salary_min,
    salary_max=excluded.salary_max,
    company_size=excluded.company_size,
    benefits=excluded.benefits,
    publish_time=excluded.publish_time,
    school_name=excluded.school_name,
    school_platform_listed=excluded.school_platform_listed,
    on_campus_verified=excluded.on_campus_verified,
    market_reason=excluded.market_reason,
    personal_fit_reason=excluded.personal_fit_reason,
    last_seen_at=excluded.last_seen_at,
    is_active=1,
    updated_at=CURRENT_TIMESTAMP;
INSERT INTO career_job_snapshots (
    source, source_job_id, snapshot_time,
    employer_name, job_title, target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    city, education, salary_min, salary_max, headcount, benefits,
    publish_time, school_platform_listed, on_campus_verified
) VALUES (
    'whut', '056f12e7-3e60-141c-6c00-89ddfb218f6d', '2026-08-14 15:52:23',
    '武昌船舶重工集团有限公司', '工程技术人员', '船舶设计/技术', 'technical_design', 'D-低优先级',
    5, 48,
    '武汉市', '本科及以上', 6000, 7999, '40人', '国企央企、六险一金双休、交通补贴、法定假日',
    '2026-04-03 16:30:36', 1, 0
);
INSERT INTO career_employers
(source_employer_id, canonical_name, raw_name, company_size, source, first_seen_at, last_seen_at)
SELECT
'd2c6ab03-17c6-389c-5e0c-2e45ea1b7efb', '常石（上海）船舶设计有限公司', '常石（上海）船舶设计有限公司', '50-99人', 'whut', '2026-08-14 15:52:23', '2026-08-14 15:52:23'
WHERE NOT EXISTS (
    SELECT 1 FROM career_employers
    WHERE source='whut' AND source_employer_id='d2c6ab03-17c6-389c-5e0c-2e45ea1b7efb'
);
UPDATE career_employers
SET canonical_name='常石（上海）船舶设计有限公司',
    raw_name='常石（上海）船舶设计有限公司',
    company_size='50-99人',
    last_seen_at='2026-08-14 15:52:23',
    updated_at=CURRENT_TIMESTAMP
WHERE source='whut' AND source_employer_id='d2c6ab03-17c6-389c-5e0c-2e45ea1b7efb';
INSERT INTO career_job_postings (
    source, source_job_id, source_employer_id,
    employer_name, job_title,
    target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    province, city, headcount, education,
    salary_min, salary_max, company_size, benefits,
    publish_time,
    school_name, school_platform_listed, on_campus_verified,
    market_reason, personal_fit_reason,
    first_seen_at, last_seen_at, is_active
) VALUES (
    'whut', 'fbc296cb-b02e-f745-c5b7-f9eb3308ff39', 'd2c6ab03-17c6-389c-5e0c-2e45ea1b7efb',
    '常石（上海）船舶设计有限公司', '船体结构设计师',
    '船舶设计/技术', 'technical_design', 'D-低优先级',
    5, 48,
    NULL, '市辖区', '10人', '本科及以上',
    8000, 9999, '50-99人', '交通补贴、重大疾病保险、一线城市、周末双休、租房补贴',
    '2026-03-31 16:06:32',
    '武汉理工大学', 1, 0,
    '公司:船舶 | 类别:工程技术人员', '专业匹配风险:偏船舶设计技术 | 目标城市 | 学历门槛可匹配 | 薪资区间与目标有交集',
    '2026-08-14 15:52:23', '2026-08-14 15:52:23', 1
)
ON CONFLICT(source, source_job_id) DO UPDATE SET
    source_employer_id=excluded.source_employer_id,
    employer_name=excluded.employer_name,
    job_title=excluded.job_title,
    target_track=excluded.target_track,
    job_nature=excluded.job_nature,
    recommendation=excluded.recommendation,
    market_relevance_score=excluded.market_relevance_score,
    personal_fit_score=excluded.personal_fit_score,
    province=excluded.province,
    city=excluded.city,
    headcount=excluded.headcount,
    education=excluded.education,
    salary_min=excluded.salary_min,
    salary_max=excluded.salary_max,
    company_size=excluded.company_size,
    benefits=excluded.benefits,
    publish_time=excluded.publish_time,
    school_name=excluded.school_name,
    school_platform_listed=excluded.school_platform_listed,
    on_campus_verified=excluded.on_campus_verified,
    market_reason=excluded.market_reason,
    personal_fit_reason=excluded.personal_fit_reason,
    last_seen_at=excluded.last_seen_at,
    is_active=1,
    updated_at=CURRENT_TIMESTAMP;
INSERT INTO career_job_snapshots (
    source, source_job_id, snapshot_time,
    employer_name, job_title, target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    city, education, salary_min, salary_max, headcount, benefits,
    publish_time, school_platform_listed, on_campus_verified
) VALUES (
    'whut', 'fbc296cb-b02e-f745-c5b7-f9eb3308ff39', '2026-08-14 15:52:23',
    '常石（上海）船舶设计有限公司', '船体结构设计师', '船舶设计/技术', 'technical_design', 'D-低优先级',
    5, 48,
    '市辖区', '本科及以上', 8000, 9999, '10人', '交通补贴、重大疾病保险、一线城市、周末双休、租房补贴',
    '2026-03-31 16:06:32', 1, 0
);
INSERT INTO career_employers
(source_employer_id, canonical_name, raw_name, company_size, source, first_seen_at, last_seen_at)
SELECT
'ce917d0e-ef70-d512-0930-709ba02349e9', '舟山宁兴船舶修造有限公司', '舟山宁兴船舶修造有限公司', '500-999人', 'whut', '2026-08-14 15:52:23', '2026-08-14 15:52:23'
WHERE NOT EXISTS (
    SELECT 1 FROM career_employers
    WHERE source='whut' AND source_employer_id='ce917d0e-ef70-d512-0930-709ba02349e9'
);
UPDATE career_employers
SET canonical_name='舟山宁兴船舶修造有限公司',
    raw_name='舟山宁兴船舶修造有限公司',
    company_size='500-999人',
    last_seen_at='2026-08-14 15:52:23',
    updated_at=CURRENT_TIMESTAMP
WHERE source='whut' AND source_employer_id='ce917d0e-ef70-d512-0930-709ba02349e9';
INSERT INTO career_job_postings (
    source, source_job_id, source_employer_id,
    employer_name, job_title,
    target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    province, city, headcount, education,
    salary_min, salary_max, company_size, benefits,
    publish_time,
    school_name, school_platform_listed, on_campus_verified,
    market_reason, personal_fit_reason,
    first_seen_at, last_seen_at, is_active
) VALUES (
    'whut', '0c95c922-d094-398a-5c92-79f315f1c705', 'ce917d0e-ef70-d512-0930-709ba02349e9',
    '舟山宁兴船舶修造有限公司', '船体建造师',
    '船舶设计/技术', 'technical_design', 'D-低优先级',
    4, 48,
    NULL, '舟山市', '3人', '本科及以上',
    6000, 7999, '500-999人', '节假日福利、公司福利、高温补贴、包食宿',
    '2026-03-25 08:55:28',
    '武汉理工大学', 1, 0,
    '公司:船舶', '专业匹配风险:偏船舶设计技术 | 目标城市 | 学历门槛可匹配 | 薪资区间与目标有交集',
    '2026-08-14 15:52:23', '2026-08-14 15:52:23', 1
)
ON CONFLICT(source, source_job_id) DO UPDATE SET
    source_employer_id=excluded.source_employer_id,
    employer_name=excluded.employer_name,
    job_title=excluded.job_title,
    target_track=excluded.target_track,
    job_nature=excluded.job_nature,
    recommendation=excluded.recommendation,
    market_relevance_score=excluded.market_relevance_score,
    personal_fit_score=excluded.personal_fit_score,
    province=excluded.province,
    city=excluded.city,
    headcount=excluded.headcount,
    education=excluded.education,
    salary_min=excluded.salary_min,
    salary_max=excluded.salary_max,
    company_size=excluded.company_size,
    benefits=excluded.benefits,
    publish_time=excluded.publish_time,
    school_name=excluded.school_name,
    school_platform_listed=excluded.school_platform_listed,
    on_campus_verified=excluded.on_campus_verified,
    market_reason=excluded.market_reason,
    personal_fit_reason=excluded.personal_fit_reason,
    last_seen_at=excluded.last_seen_at,
    is_active=1,
    updated_at=CURRENT_TIMESTAMP;
INSERT INTO career_job_snapshots (
    source, source_job_id, snapshot_time,
    employer_name, job_title, target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    city, education, salary_min, salary_max, headcount, benefits,
    publish_time, school_platform_listed, on_campus_verified
) VALUES (
    'whut', '0c95c922-d094-398a-5c92-79f315f1c705', '2026-08-14 15:52:23',
    '舟山宁兴船舶修造有限公司', '船体建造师', '船舶设计/技术', 'technical_design', 'D-低优先级',
    4, 48,
    '舟山市', '本科及以上', 6000, 7999, '3人', '节假日福利、公司福利、高温补贴、包食宿',
    '2026-03-25 08:55:28', 1, 0
);
INSERT INTO career_employers
(source_employer_id, canonical_name, raw_name, company_size, source, first_seen_at, last_seen_at)
SELECT
'b47f54f5-c26d-53ca-b17a-f248fbc3d530', '武汉船舶设计研究院有限公司', '武汉船舶设计研究院有限公司', '100-499人', 'whut', '2026-08-14 15:52:23', '2026-08-14 15:52:23'
WHERE NOT EXISTS (
    SELECT 1 FROM career_employers
    WHERE source='whut' AND source_employer_id='b47f54f5-c26d-53ca-b17a-f248fbc3d530'
);
UPDATE career_employers
SET canonical_name='武汉船舶设计研究院有限公司',
    raw_name='武汉船舶设计研究院有限公司',
    company_size='100-499人',
    last_seen_at='2026-08-14 15:52:23',
    updated_at=CURRENT_TIMESTAMP
WHERE source='whut' AND source_employer_id='b47f54f5-c26d-53ca-b17a-f248fbc3d530';
INSERT INTO career_job_postings (
    source, source_job_id, source_employer_id,
    employer_name, job_title,
    target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    province, city, headcount, education,
    salary_min, salary_max, company_size, benefits,
    publish_time,
    school_name, school_platform_listed, on_campus_verified,
    market_reason, personal_fit_reason,
    first_seen_at, last_seen_at, is_active
) VALUES (
    'whut', '18efa2d7-e1c4-955d-3fa3-f184e742bac5', 'b47f54f5-c26d-53ca-b17a-f248fbc3d530',
    '武汉船舶设计研究院有限公司', '船舶电气设计师',
    '船舶设计/技术', 'technical_design', 'D-低优先级',
    10, 48,
    NULL, '武汉市', '2人', '本科及以上',
    6000, 7999, '100-499人', '节假日福利、五险一金 、国有企业、全面薪酬福利',
    '2026-04-07 17:27:40',
    '武汉理工大学', 1, 0,
    '岗位:船舶 | 公司:船舶 | 类别:其他专业技术人员', '专业匹配风险:偏船舶设计技术 | 目标城市 | 学历门槛可匹配 | 薪资区间与目标有交集',
    '2026-08-14 15:52:23', '2026-08-14 15:52:23', 1
)
ON CONFLICT(source, source_job_id) DO UPDATE SET
    source_employer_id=excluded.source_employer_id,
    employer_name=excluded.employer_name,
    job_title=excluded.job_title,
    target_track=excluded.target_track,
    job_nature=excluded.job_nature,
    recommendation=excluded.recommendation,
    market_relevance_score=excluded.market_relevance_score,
    personal_fit_score=excluded.personal_fit_score,
    province=excluded.province,
    city=excluded.city,
    headcount=excluded.headcount,
    education=excluded.education,
    salary_min=excluded.salary_min,
    salary_max=excluded.salary_max,
    company_size=excluded.company_size,
    benefits=excluded.benefits,
    publish_time=excluded.publish_time,
    school_name=excluded.school_name,
    school_platform_listed=excluded.school_platform_listed,
    on_campus_verified=excluded.on_campus_verified,
    market_reason=excluded.market_reason,
    personal_fit_reason=excluded.personal_fit_reason,
    last_seen_at=excluded.last_seen_at,
    is_active=1,
    updated_at=CURRENT_TIMESTAMP;
INSERT INTO career_job_snapshots (
    source, source_job_id, snapshot_time,
    employer_name, job_title, target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    city, education, salary_min, salary_max, headcount, benefits,
    publish_time, school_platform_listed, on_campus_verified
) VALUES (
    'whut', '18efa2d7-e1c4-955d-3fa3-f184e742bac5', '2026-08-14 15:52:23',
    '武汉船舶设计研究院有限公司', '船舶电气设计师', '船舶设计/技术', 'technical_design', 'D-低优先级',
    10, 48,
    '武汉市', '本科及以上', 6000, 7999, '2人', '节假日福利、五险一金 、国有企业、全面薪酬福利',
    '2026-04-07 17:27:40', 1, 0
);
INSERT INTO career_employers
(source_employer_id, canonical_name, raw_name, company_size, source, first_seen_at, last_seen_at)
SELECT
'be9d8f38-28cb-da21-7235-9b8c461149b5', '浙江友联修造船有限公司', '浙江友联修造船有限公司', '500-999人', 'whut', '2026-08-14 15:52:23', '2026-08-14 15:52:23'
WHERE NOT EXISTS (
    SELECT 1 FROM career_employers
    WHERE source='whut' AND source_employer_id='be9d8f38-28cb-da21-7235-9b8c461149b5'
);
UPDATE career_employers
SET canonical_name='浙江友联修造船有限公司',
    raw_name='浙江友联修造船有限公司',
    company_size='500-999人',
    last_seen_at='2026-08-14 15:52:23',
    updated_at=CURRENT_TIMESTAMP
WHERE source='whut' AND source_employer_id='be9d8f38-28cb-da21-7235-9b8c461149b5';
INSERT INTO career_job_postings (
    source, source_job_id, source_employer_id,
    employer_name, job_title,
    target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    province, city, headcount, education,
    salary_min, salary_max, company_size, benefits,
    publish_time,
    school_name, school_platform_listed, on_campus_verified,
    market_reason, personal_fit_reason,
    first_seen_at, last_seen_at, is_active
) VALUES (
    'whut', '804ccc47-abea-7493-2d3a-074daac54fb8', 'be9d8f38-28cb-da21-7235-9b8c461149b5',
    '浙江友联修造船有限公司', '船舶设计类',
    '船舶设计/技术', 'technical_design', 'D-低优先级',
    10, 48,
    NULL, '舟山市', '5人', '本科及以上',
    6000, 7999, '500-999人', '六险一金、交通补贴、公司福利、法定假日、高温补贴',
    '2026-04-06 13:56:11',
    '武汉理工大学', 1, 0,
    '岗位:船舶 | 公司:造船 | 类别:工程技术人员', '专业匹配风险:偏船舶设计技术 | 目标城市 | 学历门槛可匹配 | 薪资区间与目标有交集',
    '2026-08-14 15:52:23', '2026-08-14 15:52:23', 1
)
ON CONFLICT(source, source_job_id) DO UPDATE SET
    source_employer_id=excluded.source_employer_id,
    employer_name=excluded.employer_name,
    job_title=excluded.job_title,
    target_track=excluded.target_track,
    job_nature=excluded.job_nature,
    recommendation=excluded.recommendation,
    market_relevance_score=excluded.market_relevance_score,
    personal_fit_score=excluded.personal_fit_score,
    province=excluded.province,
    city=excluded.city,
    headcount=excluded.headcount,
    education=excluded.education,
    salary_min=excluded.salary_min,
    salary_max=excluded.salary_max,
    company_size=excluded.company_size,
    benefits=excluded.benefits,
    publish_time=excluded.publish_time,
    school_name=excluded.school_name,
    school_platform_listed=excluded.school_platform_listed,
    on_campus_verified=excluded.on_campus_verified,
    market_reason=excluded.market_reason,
    personal_fit_reason=excluded.personal_fit_reason,
    last_seen_at=excluded.last_seen_at,
    is_active=1,
    updated_at=CURRENT_TIMESTAMP;
INSERT INTO career_job_snapshots (
    source, source_job_id, snapshot_time,
    employer_name, job_title, target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    city, education, salary_min, salary_max, headcount, benefits,
    publish_time, school_platform_listed, on_campus_verified
) VALUES (
    'whut', '804ccc47-abea-7493-2d3a-074daac54fb8', '2026-08-14 15:52:23',
    '浙江友联修造船有限公司', '船舶设计类', '船舶设计/技术', 'technical_design', 'D-低优先级',
    10, 48,
    '舟山市', '本科及以上', 6000, 7999, '5人', '六险一金、交通补贴、公司福利、法定假日、高温补贴',
    '2026-04-06 13:56:11', 1, 0
);
INSERT INTO career_employers
(source_employer_id, canonical_name, raw_name, company_size, source, first_seen_at, last_seen_at)
SELECT
'd2c6ab03-17c6-389c-5e0c-2e45ea1b7efb', '常石（上海）船舶设计有限公司', '常石（上海）船舶设计有限公司', '50-99人', 'whut', '2026-08-14 15:52:23', '2026-08-14 15:52:23'
WHERE NOT EXISTS (
    SELECT 1 FROM career_employers
    WHERE source='whut' AND source_employer_id='d2c6ab03-17c6-389c-5e0c-2e45ea1b7efb'
);
UPDATE career_employers
SET canonical_name='常石（上海）船舶设计有限公司',
    raw_name='常石（上海）船舶设计有限公司',
    company_size='50-99人',
    last_seen_at='2026-08-14 15:52:23',
    updated_at=CURRENT_TIMESTAMP
WHERE source='whut' AND source_employer_id='d2c6ab03-17c6-389c-5e0c-2e45ea1b7efb';
INSERT INTO career_job_postings (
    source, source_job_id, source_employer_id,
    employer_name, job_title,
    target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    province, city, headcount, education,
    salary_min, salary_max, company_size, benefits,
    publish_time,
    school_name, school_platform_listed, on_campus_verified,
    market_reason, personal_fit_reason,
    first_seen_at, last_seen_at, is_active
) VALUES (
    'whut', 'b82b828c-b407-f2fa-2068-7f9733f3a15a', 'd2c6ab03-17c6-389c-5e0c-2e45ea1b7efb',
    '常石（上海）船舶设计有限公司', '船舶舾装设计师',
    '船舶设计/技术', 'technical_design', 'D-低优先级',
    10, 48,
    NULL, '市辖区', '5人', '本科及以上',
    8000, 9999, '50-99人', '交通补贴、重大疾病保险、一线城市、周末双休、租房补贴',
    '2026-03-31 16:06:32',
    '武汉理工大学', 1, 0,
    '岗位:船舶 | 公司:船舶 | 类别:工程技术人员', '专业匹配风险:偏船舶设计技术 | 目标城市 | 学历门槛可匹配 | 薪资区间与目标有交集',
    '2026-08-14 15:52:23', '2026-08-14 15:52:23', 1
)
ON CONFLICT(source, source_job_id) DO UPDATE SET
    source_employer_id=excluded.source_employer_id,
    employer_name=excluded.employer_name,
    job_title=excluded.job_title,
    target_track=excluded.target_track,
    job_nature=excluded.job_nature,
    recommendation=excluded.recommendation,
    market_relevance_score=excluded.market_relevance_score,
    personal_fit_score=excluded.personal_fit_score,
    province=excluded.province,
    city=excluded.city,
    headcount=excluded.headcount,
    education=excluded.education,
    salary_min=excluded.salary_min,
    salary_max=excluded.salary_max,
    company_size=excluded.company_size,
    benefits=excluded.benefits,
    publish_time=excluded.publish_time,
    school_name=excluded.school_name,
    school_platform_listed=excluded.school_platform_listed,
    on_campus_verified=excluded.on_campus_verified,
    market_reason=excluded.market_reason,
    personal_fit_reason=excluded.personal_fit_reason,
    last_seen_at=excluded.last_seen_at,
    is_active=1,
    updated_at=CURRENT_TIMESTAMP;
INSERT INTO career_job_snapshots (
    source, source_job_id, snapshot_time,
    employer_name, job_title, target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    city, education, salary_min, salary_max, headcount, benefits,
    publish_time, school_platform_listed, on_campus_verified
) VALUES (
    'whut', 'b82b828c-b407-f2fa-2068-7f9733f3a15a', '2026-08-14 15:52:23',
    '常石（上海）船舶设计有限公司', '船舶舾装设计师', '船舶设计/技术', 'technical_design', 'D-低优先级',
    10, 48,
    '市辖区', '本科及以上', 8000, 9999, '5人', '交通补贴、重大疾病保险、一线城市、周末双休、租房补贴',
    '2026-03-31 16:06:32', 1, 0
);
INSERT INTO career_employers
(source_employer_id, canonical_name, raw_name, company_size, source, first_seen_at, last_seen_at)
SELECT
'd2c6ab03-17c6-389c-5e0c-2e45ea1b7efb', '常石（上海）船舶设计有限公司', '常石（上海）船舶设计有限公司', '50-99人', 'whut', '2026-08-14 15:52:23', '2026-08-14 15:52:23'
WHERE NOT EXISTS (
    SELECT 1 FROM career_employers
    WHERE source='whut' AND source_employer_id='d2c6ab03-17c6-389c-5e0c-2e45ea1b7efb'
);
UPDATE career_employers
SET canonical_name='常石（上海）船舶设计有限公司',
    raw_name='常石（上海）船舶设计有限公司',
    company_size='50-99人',
    last_seen_at='2026-08-14 15:52:23',
    updated_at=CURRENT_TIMESTAMP
WHERE source='whut' AND source_employer_id='d2c6ab03-17c6-389c-5e0c-2e45ea1b7efb';
INSERT INTO career_job_postings (
    source, source_job_id, source_employer_id,
    employer_name, job_title,
    target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    province, city, headcount, education,
    salary_min, salary_max, company_size, benefits,
    publish_time,
    school_name, school_platform_listed, on_campus_verified,
    market_reason, personal_fit_reason,
    first_seen_at, last_seen_at, is_active
) VALUES (
    'whut', 'a49e730f-d886-4f44-a3ff-2a55b53d2891', 'd2c6ab03-17c6-389c-5e0c-2e45ea1b7efb',
    '常石（上海）船舶设计有限公司', '船舶电气设计师',
    '船舶设计/技术', 'technical_design', 'D-低优先级',
    10, 48,
    NULL, '市辖区', '5人', '本科及以上',
    8000, 9999, '50-99人', '交通补贴、重大疾病保险、一线城市、周末双休、租房补贴',
    '2026-03-31 16:06:32',
    '武汉理工大学', 1, 0,
    '岗位:船舶 | 公司:船舶 | 类别:工程技术人员', '专业匹配风险:偏船舶设计技术 | 目标城市 | 学历门槛可匹配 | 薪资区间与目标有交集',
    '2026-08-14 15:52:23', '2026-08-14 15:52:23', 1
)
ON CONFLICT(source, source_job_id) DO UPDATE SET
    source_employer_id=excluded.source_employer_id,
    employer_name=excluded.employer_name,
    job_title=excluded.job_title,
    target_track=excluded.target_track,
    job_nature=excluded.job_nature,
    recommendation=excluded.recommendation,
    market_relevance_score=excluded.market_relevance_score,
    personal_fit_score=excluded.personal_fit_score,
    province=excluded.province,
    city=excluded.city,
    headcount=excluded.headcount,
    education=excluded.education,
    salary_min=excluded.salary_min,
    salary_max=excluded.salary_max,
    company_size=excluded.company_size,
    benefits=excluded.benefits,
    publish_time=excluded.publish_time,
    school_name=excluded.school_name,
    school_platform_listed=excluded.school_platform_listed,
    on_campus_verified=excluded.on_campus_verified,
    market_reason=excluded.market_reason,
    personal_fit_reason=excluded.personal_fit_reason,
    last_seen_at=excluded.last_seen_at,
    is_active=1,
    updated_at=CURRENT_TIMESTAMP;
INSERT INTO career_job_snapshots (
    source, source_job_id, snapshot_time,
    employer_name, job_title, target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    city, education, salary_min, salary_max, headcount, benefits,
    publish_time, school_platform_listed, on_campus_verified
) VALUES (
    'whut', 'a49e730f-d886-4f44-a3ff-2a55b53d2891', '2026-08-14 15:52:23',
    '常石（上海）船舶设计有限公司', '船舶电气设计师', '船舶设计/技术', 'technical_design', 'D-低优先级',
    10, 48,
    '市辖区', '本科及以上', 8000, 9999, '5人', '交通补贴、重大疾病保险、一线城市、周末双休、租房补贴',
    '2026-03-31 16:06:32', 1, 0
);
INSERT INTO career_employers
(source_employer_id, canonical_name, raw_name, company_size, source, first_seen_at, last_seen_at)
SELECT
'6c7b1dd2-ff04-ce3b-9382-5057a71b0499', '武汉长江船舶设计院有限公司', '武汉长江船舶设计院有限公司', '100-499人', 'whut', '2026-08-14 15:52:23', '2026-08-14 15:52:23'
WHERE NOT EXISTS (
    SELECT 1 FROM career_employers
    WHERE source='whut' AND source_employer_id='6c7b1dd2-ff04-ce3b-9382-5057a71b0499'
);
UPDATE career_employers
SET canonical_name='武汉长江船舶设计院有限公司',
    raw_name='武汉长江船舶设计院有限公司',
    company_size='100-499人',
    last_seen_at='2026-08-14 15:52:23',
    updated_at=CURRENT_TIMESTAMP
WHERE source='whut' AND source_employer_id='6c7b1dd2-ff04-ce3b-9382-5057a71b0499';
INSERT INTO career_job_postings (
    source, source_job_id, source_employer_id,
    employer_name, job_title,
    target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    province, city, headcount, education,
    salary_min, salary_max, company_size, benefits,
    publish_time,
    school_name, school_platform_listed, on_campus_verified,
    market_reason, personal_fit_reason,
    first_seen_at, last_seen_at, is_active
) VALUES (
    'whut', '577ffa2f-273f-a747-b3ed-0aed6f556043', '6c7b1dd2-ff04-ce3b-9382-5057a71b0499',
    '武汉长江船舶设计院有限公司', '船舶设计岗（船体、轮机、电气）',
    '船舶设计/技术', 'technical_design', 'D-低优先级',
    10, 48,
    NULL, '武汉市', '10人', '本科及以上',
    8000, 9999, '100-499人', '国有央企、带薪年假、七险一金、生日庆祝、租房补贴',
    '2026-03-31 16:06:30',
    '武汉理工大学', 1, 0,
    '岗位:船舶 | 公司:船舶 | 类别:工程技术人员', '专业匹配风险:偏船舶设计技术 | 目标城市 | 学历门槛可匹配 | 薪资区间与目标有交集',
    '2026-08-14 15:52:23', '2026-08-14 15:52:23', 1
)
ON CONFLICT(source, source_job_id) DO UPDATE SET
    source_employer_id=excluded.source_employer_id,
    employer_name=excluded.employer_name,
    job_title=excluded.job_title,
    target_track=excluded.target_track,
    job_nature=excluded.job_nature,
    recommendation=excluded.recommendation,
    market_relevance_score=excluded.market_relevance_score,
    personal_fit_score=excluded.personal_fit_score,
    province=excluded.province,
    city=excluded.city,
    headcount=excluded.headcount,
    education=excluded.education,
    salary_min=excluded.salary_min,
    salary_max=excluded.salary_max,
    company_size=excluded.company_size,
    benefits=excluded.benefits,
    publish_time=excluded.publish_time,
    school_name=excluded.school_name,
    school_platform_listed=excluded.school_platform_listed,
    on_campus_verified=excluded.on_campus_verified,
    market_reason=excluded.market_reason,
    personal_fit_reason=excluded.personal_fit_reason,
    last_seen_at=excluded.last_seen_at,
    is_active=1,
    updated_at=CURRENT_TIMESTAMP;
INSERT INTO career_job_snapshots (
    source, source_job_id, snapshot_time,
    employer_name, job_title, target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    city, education, salary_min, salary_max, headcount, benefits,
    publish_time, school_platform_listed, on_campus_verified
) VALUES (
    'whut', '577ffa2f-273f-a747-b3ed-0aed6f556043', '2026-08-14 15:52:23',
    '武汉长江船舶设计院有限公司', '船舶设计岗（船体、轮机、电气）', '船舶设计/技术', 'technical_design', 'D-低优先级',
    10, 48,
    '武汉市', '本科及以上', 8000, 9999, '10人', '国有央企、带薪年假、七险一金、生日庆祝、租房补贴',
    '2026-03-31 16:06:30', 1, 0
);
INSERT INTO career_employers
(source_employer_id, canonical_name, raw_name, company_size, source, first_seen_at, last_seen_at)
SELECT
'06327b18-bc41-d114-4028-d25a9c32b20f', '江苏省船舶与海洋工程设计研究院', '江苏省船舶与海洋工程设计研究院', '1-49人', 'whut', '2026-08-14 15:52:23', '2026-08-14 15:52:23'
WHERE NOT EXISTS (
    SELECT 1 FROM career_employers
    WHERE source='whut' AND source_employer_id='06327b18-bc41-d114-4028-d25a9c32b20f'
);
UPDATE career_employers
SET canonical_name='江苏省船舶与海洋工程设计研究院',
    raw_name='江苏省船舶与海洋工程设计研究院',
    company_size='1-49人',
    last_seen_at='2026-08-14 15:52:23',
    updated_at=CURRENT_TIMESTAMP
WHERE source='whut' AND source_employer_id='06327b18-bc41-d114-4028-d25a9c32b20f';
INSERT INTO career_job_postings (
    source, source_job_id, source_employer_id,
    employer_name, job_title,
    target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    province, city, headcount, education,
    salary_min, salary_max, company_size, benefits,
    publish_time,
    school_name, school_platform_listed, on_campus_verified,
    market_reason, personal_fit_reason,
    first_seen_at, last_seen_at, is_active
) VALUES (
    'whut', 'd58966a4-4715-c5ce-48df-ed7b74b571af', '06327b18-bc41-d114-4028-d25a9c32b20f',
    '江苏省船舶与海洋工程设计研究院', '船舶助理研究员',
    '船舶设计/技术', 'technical_design', 'D-低优先级',
    9, 46,
    NULL, '镇江市', '2人', '本科及以上',
    6000, 7999, '1-49人', '岗位补贴、节假日福利、宜居城市、生日礼金',
    '2026-04-02 12:12:38',
    '武汉理工大学', 1, 0,
    '岗位:船舶 | 公司:船舶', '专业匹配风险:偏船舶设计技术 | 学历门槛可匹配 | 薪资区间与目标有交集 | 平台/行业资源加分',
    '2026-08-14 15:52:23', '2026-08-14 15:52:23', 1
)
ON CONFLICT(source, source_job_id) DO UPDATE SET
    source_employer_id=excluded.source_employer_id,
    employer_name=excluded.employer_name,
    job_title=excluded.job_title,
    target_track=excluded.target_track,
    job_nature=excluded.job_nature,
    recommendation=excluded.recommendation,
    market_relevance_score=excluded.market_relevance_score,
    personal_fit_score=excluded.personal_fit_score,
    province=excluded.province,
    city=excluded.city,
    headcount=excluded.headcount,
    education=excluded.education,
    salary_min=excluded.salary_min,
    salary_max=excluded.salary_max,
    company_size=excluded.company_size,
    benefits=excluded.benefits,
    publish_time=excluded.publish_time,
    school_name=excluded.school_name,
    school_platform_listed=excluded.school_platform_listed,
    on_campus_verified=excluded.on_campus_verified,
    market_reason=excluded.market_reason,
    personal_fit_reason=excluded.personal_fit_reason,
    last_seen_at=excluded.last_seen_at,
    is_active=1,
    updated_at=CURRENT_TIMESTAMP;
INSERT INTO career_job_snapshots (
    source, source_job_id, snapshot_time,
    employer_name, job_title, target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    city, education, salary_min, salary_max, headcount, benefits,
    publish_time, school_platform_listed, on_campus_verified
) VALUES (
    'whut', 'd58966a4-4715-c5ce-48df-ed7b74b571af', '2026-08-14 15:52:23',
    '江苏省船舶与海洋工程设计研究院', '船舶助理研究员', '船舶设计/技术', 'technical_design', 'D-低优先级',
    9, 46,
    '镇江市', '本科及以上', 6000, 7999, '2人', '岗位补贴、节假日福利、宜居城市、生日礼金',
    '2026-04-02 12:12:38', 1, 0
);
INSERT INTO career_employers
(source_employer_id, canonical_name, raw_name, company_size, source, first_seen_at, last_seen_at)
SELECT
'ee84dc16-fac7-32ca-796e-48e26ded837a', '上海振华重工启东海洋工程股份有限公司', '上海振华重工启东海洋工程股份有限公司', '1000人以上', 'whut', '2026-08-14 15:52:23', '2026-08-14 15:52:23'
WHERE NOT EXISTS (
    SELECT 1 FROM career_employers
    WHERE source='whut' AND source_employer_id='ee84dc16-fac7-32ca-796e-48e26ded837a'
);
UPDATE career_employers
SET canonical_name='上海振华重工启东海洋工程股份有限公司',
    raw_name='上海振华重工启东海洋工程股份有限公司',
    company_size='1000人以上',
    last_seen_at='2026-08-14 15:52:23',
    updated_at=CURRENT_TIMESTAMP
WHERE source='whut' AND source_employer_id='ee84dc16-fac7-32ca-796e-48e26ded837a';
INSERT INTO career_job_postings (
    source, source_job_id, source_employer_id,
    employer_name, job_title,
    target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    province, city, headcount, education,
    salary_min, salary_max, company_size, benefits,
    publish_time,
    school_name, school_platform_listed, on_campus_verified,
    market_reason, personal_fit_reason,
    first_seen_at, last_seen_at, is_active
) VALUES (
    'whut', '4bcd7707-9a66-0cab-ed2b-39e2e5d4ecd3', 'ee84dc16-fac7-32ca-796e-48e26ded837a',
    '上海振华重工启东海洋工程股份有限公司', '船舶设计',
    '船舶设计/技术', 'technical_design', 'D-低优先级',
    6, 46,
    NULL, '南通市', '15人', '本科及以上',
    8000, 9999, '1000人以上', '六险一金双休、工作服装、高温补贴、租房补贴',
    '2026-04-02 12:12:29',
    '武汉理工大学', 1, 0,
    '岗位:船舶 | 类别:工程技术人员', '专业匹配风险:偏船舶设计技术 | 学历门槛可匹配 | 薪资区间与目标有交集 | 平台/行业资源加分',
    '2026-08-14 15:52:23', '2026-08-14 15:52:23', 1
)
ON CONFLICT(source, source_job_id) DO UPDATE SET
    source_employer_id=excluded.source_employer_id,
    employer_name=excluded.employer_name,
    job_title=excluded.job_title,
    target_track=excluded.target_track,
    job_nature=excluded.job_nature,
    recommendation=excluded.recommendation,
    market_relevance_score=excluded.market_relevance_score,
    personal_fit_score=excluded.personal_fit_score,
    province=excluded.province,
    city=excluded.city,
    headcount=excluded.headcount,
    education=excluded.education,
    salary_min=excluded.salary_min,
    salary_max=excluded.salary_max,
    company_size=excluded.company_size,
    benefits=excluded.benefits,
    publish_time=excluded.publish_time,
    school_name=excluded.school_name,
    school_platform_listed=excluded.school_platform_listed,
    on_campus_verified=excluded.on_campus_verified,
    market_reason=excluded.market_reason,
    personal_fit_reason=excluded.personal_fit_reason,
    last_seen_at=excluded.last_seen_at,
    is_active=1,
    updated_at=CURRENT_TIMESTAMP;
INSERT INTO career_job_snapshots (
    source, source_job_id, snapshot_time,
    employer_name, job_title, target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    city, education, salary_min, salary_max, headcount, benefits,
    publish_time, school_platform_listed, on_campus_verified
) VALUES (
    'whut', '4bcd7707-9a66-0cab-ed2b-39e2e5d4ecd3', '2026-08-14 15:52:23',
    '上海振华重工启东海洋工程股份有限公司', '船舶设计', '船舶设计/技术', 'technical_design', 'D-低优先级',
    6, 46,
    '南通市', '本科及以上', 8000, 9999, '15人', '六险一金双休、工作服装、高温补贴、租房补贴',
    '2026-04-02 12:12:29', 1, 0
);
INSERT INTO career_employers
(source_employer_id, canonical_name, raw_name, company_size, source, first_seen_at, last_seen_at)
SELECT
'ec807289-3237-ac7c-c87b-80064e8adee5', '瀚辰船舶海洋工程设计研究（武汉）有限公司', '瀚辰船舶海洋工程设计研究（武汉）有限公司', '100-499人', 'whut', '2026-08-14 15:52:23', '2026-08-14 15:52:23'
WHERE NOT EXISTS (
    SELECT 1 FROM career_employers
    WHERE source='whut' AND source_employer_id='ec807289-3237-ac7c-c87b-80064e8adee5'
);
UPDATE career_employers
SET canonical_name='瀚辰船舶海洋工程设计研究（武汉）有限公司',
    raw_name='瀚辰船舶海洋工程设计研究（武汉）有限公司',
    company_size='100-499人',
    last_seen_at='2026-08-14 15:52:23',
    updated_at=CURRENT_TIMESTAMP
WHERE source='whut' AND source_employer_id='ec807289-3237-ac7c-c87b-80064e8adee5';
INSERT INTO career_job_postings (
    source, source_job_id, source_employer_id,
    employer_name, job_title,
    target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    province, city, headcount, education,
    salary_min, salary_max, company_size, benefits,
    publish_time,
    school_name, school_platform_listed, on_campus_verified,
    market_reason, personal_fit_reason,
    first_seen_at, last_seen_at, is_active
) VALUES (
    'whut', '684118b8-f992-198a-d634-c859232c2d91', 'ec807289-3237-ac7c-c87b-80064e8adee5',
    '瀚辰船舶海洋工程设计研究（武汉）有限公司', '船舶设计',
    '船舶设计/技术', 'technical_design', 'D-低优先级',
    10, 46,
    NULL, NULL, '10人', '本科及以上',
    8000, 9999, '100-499人', '六险一金双休、交通补贴、年底十三薪、租房补贴',
    '2026-03-31 16:06:30',
    '武汉理工大学', 1, 0,
    '岗位:船舶 | 公司:船舶 | 类别:工程技术人员', '专业匹配风险:偏船舶设计技术 | 学历门槛可匹配 | 薪资区间与目标有交集 | 平台/行业资源加分',
    '2026-08-14 15:52:23', '2026-08-14 15:52:23', 1
)
ON CONFLICT(source, source_job_id) DO UPDATE SET
    source_employer_id=excluded.source_employer_id,
    employer_name=excluded.employer_name,
    job_title=excluded.job_title,
    target_track=excluded.target_track,
    job_nature=excluded.job_nature,
    recommendation=excluded.recommendation,
    market_relevance_score=excluded.market_relevance_score,
    personal_fit_score=excluded.personal_fit_score,
    province=excluded.province,
    city=excluded.city,
    headcount=excluded.headcount,
    education=excluded.education,
    salary_min=excluded.salary_min,
    salary_max=excluded.salary_max,
    company_size=excluded.company_size,
    benefits=excluded.benefits,
    publish_time=excluded.publish_time,
    school_name=excluded.school_name,
    school_platform_listed=excluded.school_platform_listed,
    on_campus_verified=excluded.on_campus_verified,
    market_reason=excluded.market_reason,
    personal_fit_reason=excluded.personal_fit_reason,
    last_seen_at=excluded.last_seen_at,
    is_active=1,
    updated_at=CURRENT_TIMESTAMP;
INSERT INTO career_job_snapshots (
    source, source_job_id, snapshot_time,
    employer_name, job_title, target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    city, education, salary_min, salary_max, headcount, benefits,
    publish_time, school_platform_listed, on_campus_verified
) VALUES (
    'whut', '684118b8-f992-198a-d634-c859232c2d91', '2026-08-14 15:52:23',
    '瀚辰船舶海洋工程设计研究（武汉）有限公司', '船舶设计', '船舶设计/技术', 'technical_design', 'D-低优先级',
    10, 46,
    NULL, '本科及以上', 8000, 9999, '10人', '六险一金双休、交通补贴、年底十三薪、租房补贴',
    '2026-03-31 16:06:30', 1, 0
);
INSERT INTO career_employers
(source_employer_id, canonical_name, raw_name, company_size, source, first_seen_at, last_seen_at)
SELECT
'ee2ee687-ffc1-3d92-3425-3c20bb43761f', '中谷海运集团有限公司', '中谷海运集团有限公司', '1000人以上', 'whut', '2026-08-14 15:52:23', '2026-08-14 15:52:23'
WHERE NOT EXISTS (
    SELECT 1 FROM career_employers
    WHERE source='whut' AND source_employer_id='ee2ee687-ffc1-3d92-3425-3c20bb43761f'
);
UPDATE career_employers
SET canonical_name='中谷海运集团有限公司',
    raw_name='中谷海运集团有限公司',
    company_size='1000人以上',
    last_seen_at='2026-08-14 15:52:23',
    updated_at=CURRENT_TIMESTAMP
WHERE source='whut' AND source_employer_id='ee2ee687-ffc1-3d92-3425-3c20bb43761f';
INSERT INTO career_job_postings (
    source, source_job_id, source_employer_id,
    employer_name, job_title,
    target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    province, city, headcount, education,
    salary_min, salary_max, company_size, benefits,
    publish_time,
    school_name, school_platform_listed, on_campus_verified,
    market_reason, personal_fit_reason,
    first_seen_at, last_seen_at, is_active
) VALUES (
    'whut', '4a2aa930-1c52-3a80-be12-d7843030a027', 'ee2ee687-ffc1-3d92-3425-3c20bb43761f',
    '中谷海运集团有限公司', '软件开发管培生',
    '行业公司职能岗', 'shore_based', 'D-低优先级',
    5, 44,
    NULL, NULL, '6人', '本科及以上',
    15000, 19999, '1000人以上', '上市公司、公司福利、全国及海外、五星办公环境、国内外旅游',
    '2026-03-31 16:06:28',
    '武汉理工大学', 1, 0,
    '公司:海运 | 类别:其他专业技术人员', '非目标职能:财务/软件/行政等 | 学历门槛可匹配 | 平台/行业资源加分',
    '2026-08-14 15:52:23', '2026-08-14 15:52:23', 1
)
ON CONFLICT(source, source_job_id) DO UPDATE SET
    source_employer_id=excluded.source_employer_id,
    employer_name=excluded.employer_name,
    job_title=excluded.job_title,
    target_track=excluded.target_track,
    job_nature=excluded.job_nature,
    recommendation=excluded.recommendation,
    market_relevance_score=excluded.market_relevance_score,
    personal_fit_score=excluded.personal_fit_score,
    province=excluded.province,
    city=excluded.city,
    headcount=excluded.headcount,
    education=excluded.education,
    salary_min=excluded.salary_min,
    salary_max=excluded.salary_max,
    company_size=excluded.company_size,
    benefits=excluded.benefits,
    publish_time=excluded.publish_time,
    school_name=excluded.school_name,
    school_platform_listed=excluded.school_platform_listed,
    on_campus_verified=excluded.on_campus_verified,
    market_reason=excluded.market_reason,
    personal_fit_reason=excluded.personal_fit_reason,
    last_seen_at=excluded.last_seen_at,
    is_active=1,
    updated_at=CURRENT_TIMESTAMP;
INSERT INTO career_job_snapshots (
    source, source_job_id, snapshot_time,
    employer_name, job_title, target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    city, education, salary_min, salary_max, headcount, benefits,
    publish_time, school_platform_listed, on_campus_verified
) VALUES (
    'whut', '4a2aa930-1c52-3a80-be12-d7843030a027', '2026-08-14 15:52:23',
    '中谷海运集团有限公司', '软件开发管培生', '行业公司职能岗', 'shore_based', 'D-低优先级',
    5, 44,
    NULL, '本科及以上', 15000, 19999, '6人', '上市公司、公司福利、全国及海外、五星办公环境、国内外旅游',
    '2026-03-31 16:06:28', 1, 0
);
INSERT INTO career_employers
(source_employer_id, canonical_name, raw_name, company_size, source, first_seen_at, last_seen_at)
SELECT
'2f4eaac9-221f-845e-073a-59e605de1833', '启东中远海运海洋工程有限公司', '启东中远海运海洋工程有限公司', '1000人以上', 'whut', '2026-08-14 15:52:23', '2026-08-14 15:52:23'
WHERE NOT EXISTS (
    SELECT 1 FROM career_employers
    WHERE source='whut' AND source_employer_id='2f4eaac9-221f-845e-073a-59e605de1833'
);
UPDATE career_employers
SET canonical_name='启东中远海运海洋工程有限公司',
    raw_name='启东中远海运海洋工程有限公司',
    company_size='1000人以上',
    last_seen_at='2026-08-14 15:52:23',
    updated_at=CURRENT_TIMESTAMP
WHERE source='whut' AND source_employer_id='2f4eaac9-221f-845e-073a-59e605de1833';
INSERT INTO career_job_postings (
    source, source_job_id, source_employer_id,
    employer_name, job_title,
    target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    province, city, headcount, education,
    salary_min, salary_max, company_size, benefits,
    publish_time,
    school_name, school_platform_listed, on_campus_verified,
    market_reason, personal_fit_reason,
    first_seen_at, last_seen_at, is_active
) VALUES (
    'whut', '9574dbb7-98f8-b3ce-2b7c-76ff70d84cd8', '2f4eaac9-221f-845e-073a-59e605de1833',
    '启东中远海运海洋工程有限公司', '技术设计岗',
    '船舶设计/技术', 'technical_design', 'D-低优先级',
    9, 43,
    NULL, '南通市', '30人', '硕士及以上',
    10000, 14999, '1000人以上', '节假日福利、六险一金、公司福利、工龄工资、高温补贴',
    '2026-04-07 17:27:36',
    '武汉理工大学', 1, 0,
    '公司:海运 | 公司:中远海运 | 类别:工程技术人员', '专业匹配风险:偏船舶设计技术 | 薪资区间与目标有交集 | 平台/行业资源加分',
    '2026-08-14 15:52:23', '2026-08-14 15:52:23', 1
)
ON CONFLICT(source, source_job_id) DO UPDATE SET
    source_employer_id=excluded.source_employer_id,
    employer_name=excluded.employer_name,
    job_title=excluded.job_title,
    target_track=excluded.target_track,
    job_nature=excluded.job_nature,
    recommendation=excluded.recommendation,
    market_relevance_score=excluded.market_relevance_score,
    personal_fit_score=excluded.personal_fit_score,
    province=excluded.province,
    city=excluded.city,
    headcount=excluded.headcount,
    education=excluded.education,
    salary_min=excluded.salary_min,
    salary_max=excluded.salary_max,
    company_size=excluded.company_size,
    benefits=excluded.benefits,
    publish_time=excluded.publish_time,
    school_name=excluded.school_name,
    school_platform_listed=excluded.school_platform_listed,
    on_campus_verified=excluded.on_campus_verified,
    market_reason=excluded.market_reason,
    personal_fit_reason=excluded.personal_fit_reason,
    last_seen_at=excluded.last_seen_at,
    is_active=1,
    updated_at=CURRENT_TIMESTAMP;
INSERT INTO career_job_snapshots (
    source, source_job_id, snapshot_time,
    employer_name, job_title, target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    city, education, salary_min, salary_max, headcount, benefits,
    publish_time, school_platform_listed, on_campus_verified
) VALUES (
    'whut', '9574dbb7-98f8-b3ce-2b7c-76ff70d84cd8', '2026-08-14 15:52:23',
    '启东中远海运海洋工程有限公司', '技术设计岗', '船舶设计/技术', 'technical_design', 'D-低优先级',
    9, 43,
    '南通市', '硕士及以上', 10000, 14999, '30人', '节假日福利、六险一金、公司福利、工龄工资、高温补贴',
    '2026-04-07 17:27:36', 1, 0
);
INSERT INTO career_employers
(source_employer_id, canonical_name, raw_name, company_size, source, first_seen_at, last_seen_at)
SELECT
'8dd40ee7-7074-dcb7-c741-13c667db3506', '长航集团武汉青山船厂有限公司', '长航集团武汉青山船厂有限公司', '100-499人', 'whut', '2026-08-14 15:52:23', '2026-08-14 15:52:23'
WHERE NOT EXISTS (
    SELECT 1 FROM career_employers
    WHERE source='whut' AND source_employer_id='8dd40ee7-7074-dcb7-c741-13c667db3506'
);
UPDATE career_employers
SET canonical_name='长航集团武汉青山船厂有限公司',
    raw_name='长航集团武汉青山船厂有限公司',
    company_size='100-499人',
    last_seen_at='2026-08-14 15:52:23',
    updated_at=CURRENT_TIMESTAMP
WHERE source='whut' AND source_employer_id='8dd40ee7-7074-dcb7-c741-13c667db3506';
INSERT INTO career_job_postings (
    source, source_job_id, source_employer_id,
    employer_name, job_title,
    target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    province, city, headcount, education,
    salary_min, salary_max, company_size, benefits,
    publish_time,
    school_name, school_platform_listed, on_campus_verified,
    market_reason, personal_fit_reason,
    first_seen_at, last_seen_at, is_active
) VALUES (
    'whut', 'cdae91f8-27ea-ac51-15eb-9f4b015b4b0f', '8dd40ee7-7074-dcb7-c741-13c667db3506',
    '长航集团武汉青山船厂有限公司', '软件工程师',
    '行业公司职能岗', 'shore_based', 'D-低优先级',
    5, 43,
    NULL, NULL, '5人', '本科及以上',
    8000, 9999, '100-499人', NULL,
    '2026-04-07 17:27:44',
    '武汉理工大学', 1, 0,
    '公司:船厂 | 类别:工程技术人员', '非目标职能:财务/软件/行政等 | 学历门槛可匹配 | 薪资区间与目标有交集',
    '2026-08-14 15:52:23', '2026-08-14 15:52:23', 1
)
ON CONFLICT(source, source_job_id) DO UPDATE SET
    source_employer_id=excluded.source_employer_id,
    employer_name=excluded.employer_name,
    job_title=excluded.job_title,
    target_track=excluded.target_track,
    job_nature=excluded.job_nature,
    recommendation=excluded.recommendation,
    market_relevance_score=excluded.market_relevance_score,
    personal_fit_score=excluded.personal_fit_score,
    province=excluded.province,
    city=excluded.city,
    headcount=excluded.headcount,
    education=excluded.education,
    salary_min=excluded.salary_min,
    salary_max=excluded.salary_max,
    company_size=excluded.company_size,
    benefits=excluded.benefits,
    publish_time=excluded.publish_time,
    school_name=excluded.school_name,
    school_platform_listed=excluded.school_platform_listed,
    on_campus_verified=excluded.on_campus_verified,
    market_reason=excluded.market_reason,
    personal_fit_reason=excluded.personal_fit_reason,
    last_seen_at=excluded.last_seen_at,
    is_active=1,
    updated_at=CURRENT_TIMESTAMP;
INSERT INTO career_job_snapshots (
    source, source_job_id, snapshot_time,
    employer_name, job_title, target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    city, education, salary_min, salary_max, headcount, benefits,
    publish_time, school_platform_listed, on_campus_verified
) VALUES (
    'whut', 'cdae91f8-27ea-ac51-15eb-9f4b015b4b0f', '2026-08-14 15:52:23',
    '长航集团武汉青山船厂有限公司', '软件工程师', '行业公司职能岗', 'shore_based', 'D-低优先级',
    5, 43,
    NULL, '本科及以上', 8000, 9999, '5人', NULL,
    '2026-04-07 17:27:44', 1, 0
);
INSERT INTO career_employers
(source_employer_id, canonical_name, raw_name, company_size, source, first_seen_at, last_seen_at)
SELECT
'be9d8f38-28cb-da21-7235-9b8c461149b5', '浙江友联修造船有限公司', '浙江友联修造船有限公司', '500-999人', 'whut', '2026-08-14 15:52:23', '2026-08-14 15:52:23'
WHERE NOT EXISTS (
    SELECT 1 FROM career_employers
    WHERE source='whut' AND source_employer_id='be9d8f38-28cb-da21-7235-9b8c461149b5'
);
UPDATE career_employers
SET canonical_name='浙江友联修造船有限公司',
    raw_name='浙江友联修造船有限公司',
    company_size='500-999人',
    last_seen_at='2026-08-14 15:52:23',
    updated_at=CURRENT_TIMESTAMP
WHERE source='whut' AND source_employer_id='be9d8f38-28cb-da21-7235-9b8c461149b5';
INSERT INTO career_job_postings (
    source, source_job_id, source_employer_id,
    employer_name, job_title,
    target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    province, city, headcount, education,
    salary_min, salary_max, company_size, benefits,
    publish_time,
    school_name, school_platform_listed, on_campus_verified,
    market_reason, personal_fit_reason,
    first_seen_at, last_seen_at, is_active
) VALUES (
    'whut', 'd0d48b9f-3f51-fb56-6229-0f5e836916e6', 'be9d8f38-28cb-da21-7235-9b8c461149b5',
    '浙江友联修造船有限公司', '会计',
    '行业公司职能岗', 'shore_based', 'D-低优先级',
    5, 43,
    NULL, NULL, '2人', '本科及以上',
    6000, 7999, '500-999人', '六险一金、交通补贴、公司福利、法定假日、高温补贴',
    '2026-04-06 13:56:11',
    '武汉理工大学', 1, 0,
    '公司:造船 | 类别:其他专业技术人员', '非目标职能:财务/软件/行政等 | 学历门槛可匹配 | 薪资区间与目标有交集',
    '2026-08-14 15:52:23', '2026-08-14 15:52:23', 1
)
ON CONFLICT(source, source_job_id) DO UPDATE SET
    source_employer_id=excluded.source_employer_id,
    employer_name=excluded.employer_name,
    job_title=excluded.job_title,
    target_track=excluded.target_track,
    job_nature=excluded.job_nature,
    recommendation=excluded.recommendation,
    market_relevance_score=excluded.market_relevance_score,
    personal_fit_score=excluded.personal_fit_score,
    province=excluded.province,
    city=excluded.city,
    headcount=excluded.headcount,
    education=excluded.education,
    salary_min=excluded.salary_min,
    salary_max=excluded.salary_max,
    company_size=excluded.company_size,
    benefits=excluded.benefits,
    publish_time=excluded.publish_time,
    school_name=excluded.school_name,
    school_platform_listed=excluded.school_platform_listed,
    on_campus_verified=excluded.on_campus_verified,
    market_reason=excluded.market_reason,
    personal_fit_reason=excluded.personal_fit_reason,
    last_seen_at=excluded.last_seen_at,
    is_active=1,
    updated_at=CURRENT_TIMESTAMP;
INSERT INTO career_job_snapshots (
    source, source_job_id, snapshot_time,
    employer_name, job_title, target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    city, education, salary_min, salary_max, headcount, benefits,
    publish_time, school_platform_listed, on_campus_verified
) VALUES (
    'whut', 'd0d48b9f-3f51-fb56-6229-0f5e836916e6', '2026-08-14 15:52:23',
    '浙江友联修造船有限公司', '会计', '行业公司职能岗', 'shore_based', 'D-低优先级',
    5, 43,
    NULL, '本科及以上', 6000, 7999, '2人', '六险一金、交通补贴、公司福利、法定假日、高温补贴',
    '2026-04-06 13:56:11', 1, 0
);
INSERT INTO career_employers
(source_employer_id, canonical_name, raw_name, company_size, source, first_seen_at, last_seen_at)
SELECT
'00186a4a-df83-aaa6-f5d1-5a77b2a456b7', '江苏海新船务重工有限公司', '江苏海新船务重工有限公司', '500-999人', 'whut', '2026-08-14 15:52:23', '2026-08-14 15:52:23'
WHERE NOT EXISTS (
    SELECT 1 FROM career_employers
    WHERE source='whut' AND source_employer_id='00186a4a-df83-aaa6-f5d1-5a77b2a456b7'
);
UPDATE career_employers
SET canonical_name='江苏海新船务重工有限公司',
    raw_name='江苏海新船务重工有限公司',
    company_size='500-999人',
    last_seen_at='2026-08-14 15:52:23',
    updated_at=CURRENT_TIMESTAMP
WHERE source='whut' AND source_employer_id='00186a4a-df83-aaa6-f5d1-5a77b2a456b7';
INSERT INTO career_job_postings (
    source, source_job_id, source_employer_id,
    employer_name, job_title,
    target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    province, city, headcount, education,
    salary_min, salary_max, company_size, benefits,
    publish_time,
    school_name, school_platform_listed, on_campus_verified,
    market_reason, personal_fit_reason,
    first_seen_at, last_seen_at, is_active
) VALUES (
    'whut', '47dbf3d1-76c3-9041-15e5-4135374e5cc3', '00186a4a-df83-aaa6-f5d1-5a77b2a456b7',
    '江苏海新船务重工有限公司', '会计',
    '行业公司职能岗', 'shore_based', 'D-低优先级',
    4, 43,
    NULL, '南通市', '5人', '本科及以上',
    8000, 9999, '500-999人', '岗位补贴、公司福利、年终奖金、五险一金、免费食宿',
    '2026-03-31 16:06:27',
    '武汉理工大学', 1, 0,
    '公司:船务', '非目标职能:财务/软件/行政等 | 学历门槛可匹配 | 薪资区间与目标有交集',
    '2026-08-14 15:52:23', '2026-08-14 15:52:23', 1
)
ON CONFLICT(source, source_job_id) DO UPDATE SET
    source_employer_id=excluded.source_employer_id,
    employer_name=excluded.employer_name,
    job_title=excluded.job_title,
    target_track=excluded.target_track,
    job_nature=excluded.job_nature,
    recommendation=excluded.recommendation,
    market_relevance_score=excluded.market_relevance_score,
    personal_fit_score=excluded.personal_fit_score,
    province=excluded.province,
    city=excluded.city,
    headcount=excluded.headcount,
    education=excluded.education,
    salary_min=excluded.salary_min,
    salary_max=excluded.salary_max,
    company_size=excluded.company_size,
    benefits=excluded.benefits,
    publish_time=excluded.publish_time,
    school_name=excluded.school_name,
    school_platform_listed=excluded.school_platform_listed,
    on_campus_verified=excluded.on_campus_verified,
    market_reason=excluded.market_reason,
    personal_fit_reason=excluded.personal_fit_reason,
    last_seen_at=excluded.last_seen_at,
    is_active=1,
    updated_at=CURRENT_TIMESTAMP;
INSERT INTO career_job_snapshots (
    source, source_job_id, snapshot_time,
    employer_name, job_title, target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    city, education, salary_min, salary_max, headcount, benefits,
    publish_time, school_platform_listed, on_campus_verified
) VALUES (
    'whut', '47dbf3d1-76c3-9041-15e5-4135374e5cc3', '2026-08-14 15:52:23',
    '江苏海新船务重工有限公司', '会计', '行业公司职能岗', 'shore_based', 'D-低优先级',
    4, 43,
    '南通市', '本科及以上', 8000, 9999, '5人', '岗位补贴、公司福利、年终奖金、五险一金、免费食宿',
    '2026-03-31 16:06:27', 1, 0
);
INSERT INTO career_employers
(source_employer_id, canonical_name, raw_name, company_size, source, first_seen_at, last_seen_at)
SELECT
'bbe4e453-ea47-7180-9dc0-74f2480fc71d', '钦实集团有限公司', '钦实集团有限公司', '1000人以上', 'whut', '2026-08-14 15:52:23', '2026-08-14 15:52:23'
WHERE NOT EXISTS (
    SELECT 1 FROM career_employers
    WHERE source='whut' AND source_employer_id='bbe4e453-ea47-7180-9dc0-74f2480fc71d'
);
UPDATE career_employers
SET canonical_name='钦实集团有限公司',
    raw_name='钦实集团有限公司',
    company_size='1000人以上',
    last_seen_at='2026-08-14 15:52:23',
    updated_at=CURRENT_TIMESTAMP
WHERE source='whut' AND source_employer_id='bbe4e453-ea47-7180-9dc0-74f2480fc71d';
INSERT INTO career_job_postings (
    source, source_job_id, source_employer_id,
    employer_name, job_title,
    target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    province, city, headcount, education,
    salary_min, salary_max, company_size, benefits,
    publish_time,
    school_name, school_platform_listed, on_campus_verified,
    market_reason, personal_fit_reason,
    first_seen_at, last_seen_at, is_active
) VALUES (
    'whut', 'ea2341d9-8d34-c5aa-42dd-c9811e75469a', 'bbe4e453-ea47-7180-9dc0-74f2480fc71d',
    '钦实集团有限公司', '船舶电气设计师',
    '船舶设计/技术', 'technical_design', 'D-低优先级',
    6, 40,
    NULL, '厦门市', '8人', '本科及以上',
    8000, 9999, '1000人以上', '五险一金 ',
    '2026-04-06 13:56:14',
    '武汉理工大学', 1, 0,
    '岗位:船舶 | 类别:工程技术人员', '专业匹配风险:偏船舶设计技术 | 学历门槛可匹配 | 薪资区间与目标有交集',
    '2026-08-14 15:52:23', '2026-08-14 15:52:23', 1
)
ON CONFLICT(source, source_job_id) DO UPDATE SET
    source_employer_id=excluded.source_employer_id,
    employer_name=excluded.employer_name,
    job_title=excluded.job_title,
    target_track=excluded.target_track,
    job_nature=excluded.job_nature,
    recommendation=excluded.recommendation,
    market_relevance_score=excluded.market_relevance_score,
    personal_fit_score=excluded.personal_fit_score,
    province=excluded.province,
    city=excluded.city,
    headcount=excluded.headcount,
    education=excluded.education,
    salary_min=excluded.salary_min,
    salary_max=excluded.salary_max,
    company_size=excluded.company_size,
    benefits=excluded.benefits,
    publish_time=excluded.publish_time,
    school_name=excluded.school_name,
    school_platform_listed=excluded.school_platform_listed,
    on_campus_verified=excluded.on_campus_verified,
    market_reason=excluded.market_reason,
    personal_fit_reason=excluded.personal_fit_reason,
    last_seen_at=excluded.last_seen_at,
    is_active=1,
    updated_at=CURRENT_TIMESTAMP;
INSERT INTO career_job_snapshots (
    source, source_job_id, snapshot_time,
    employer_name, job_title, target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    city, education, salary_min, salary_max, headcount, benefits,
    publish_time, school_platform_listed, on_campus_verified
) VALUES (
    'whut', 'ea2341d9-8d34-c5aa-42dd-c9811e75469a', '2026-08-14 15:52:23',
    '钦实集团有限公司', '船舶电气设计师', '船舶设计/技术', 'technical_design', 'D-低优先级',
    6, 40,
    '厦门市', '本科及以上', 8000, 9999, '8人', '五险一金 ',
    '2026-04-06 13:56:14', 1, 0
);
INSERT INTO career_employers
(source_employer_id, canonical_name, raw_name, company_size, source, first_seen_at, last_seen_at)
SELECT
'bbe4e453-ea47-7180-9dc0-74f2480fc71d', '钦实集团有限公司', '钦实集团有限公司', '1000人以上', 'whut', '2026-08-14 15:52:23', '2026-08-14 15:52:23'
WHERE NOT EXISTS (
    SELECT 1 FROM career_employers
    WHERE source='whut' AND source_employer_id='bbe4e453-ea47-7180-9dc0-74f2480fc71d'
);
UPDATE career_employers
SET canonical_name='钦实集团有限公司',
    raw_name='钦实集团有限公司',
    company_size='1000人以上',
    last_seen_at='2026-08-14 15:52:23',
    updated_at=CURRENT_TIMESTAMP
WHERE source='whut' AND source_employer_id='bbe4e453-ea47-7180-9dc0-74f2480fc71d';
INSERT INTO career_job_postings (
    source, source_job_id, source_employer_id,
    employer_name, job_title,
    target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    province, city, headcount, education,
    salary_min, salary_max, company_size, benefits,
    publish_time,
    school_name, school_platform_listed, on_campus_verified,
    market_reason, personal_fit_reason,
    first_seen_at, last_seen_at, is_active
) VALUES (
    'whut', 'ecc9d423-e2f0-2b45-57cf-e7399689bd61', 'bbe4e453-ea47-7180-9dc0-74f2480fc71d',
    '钦实集团有限公司', '船舶软件工程师',
    '行业公司职能岗', 'shore_based', 'D-低优先级',
    6, 40,
    NULL, '九江市', '2人', '硕士及以上',
    10000, 14999, '1000人以上', '五险一金 ',
    '2026-04-06 13:56:14',
    '武汉理工大学', 1, 0,
    '岗位:船舶 | 类别:工程技术人员', '非目标职能:财务/软件/行政等 | 薪资区间与目标有交集',
    '2026-08-14 15:52:23', '2026-08-14 15:52:23', 1
)
ON CONFLICT(source, source_job_id) DO UPDATE SET
    source_employer_id=excluded.source_employer_id,
    employer_name=excluded.employer_name,
    job_title=excluded.job_title,
    target_track=excluded.target_track,
    job_nature=excluded.job_nature,
    recommendation=excluded.recommendation,
    market_relevance_score=excluded.market_relevance_score,
    personal_fit_score=excluded.personal_fit_score,
    province=excluded.province,
    city=excluded.city,
    headcount=excluded.headcount,
    education=excluded.education,
    salary_min=excluded.salary_min,
    salary_max=excluded.salary_max,
    company_size=excluded.company_size,
    benefits=excluded.benefits,
    publish_time=excluded.publish_time,
    school_name=excluded.school_name,
    school_platform_listed=excluded.school_platform_listed,
    on_campus_verified=excluded.on_campus_verified,
    market_reason=excluded.market_reason,
    personal_fit_reason=excluded.personal_fit_reason,
    last_seen_at=excluded.last_seen_at,
    is_active=1,
    updated_at=CURRENT_TIMESTAMP;
INSERT INTO career_job_snapshots (
    source, source_job_id, snapshot_time,
    employer_name, job_title, target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    city, education, salary_min, salary_max, headcount, benefits,
    publish_time, school_platform_listed, on_campus_verified
) VALUES (
    'whut', 'ecc9d423-e2f0-2b45-57cf-e7399689bd61', '2026-08-14 15:52:23',
    '钦实集团有限公司', '船舶软件工程师', '行业公司职能岗', 'shore_based', 'D-低优先级',
    6, 40,
    '九江市', '硕士及以上', 10000, 14999, '2人', '五险一金 ',
    '2026-04-06 13:56:14', 1, 0
);
INSERT INTO career_employers
(source_employer_id, canonical_name, raw_name, company_size, source, first_seen_at, last_seen_at)
SELECT
'4c11c1e6-9db9-8690-72fe-6de737a7eddb', '中交疏浚技术装备国家工程研究中心有限公司', '中交疏浚技术装备国家工程研究中心有限公司', '100-499人', 'whut', '2026-08-14 15:52:23', '2026-08-14 15:52:23'
WHERE NOT EXISTS (
    SELECT 1 FROM career_employers
    WHERE source='whut' AND source_employer_id='4c11c1e6-9db9-8690-72fe-6de737a7eddb'
);
UPDATE career_employers
SET canonical_name='中交疏浚技术装备国家工程研究中心有限公司',
    raw_name='中交疏浚技术装备国家工程研究中心有限公司',
    company_size='100-499人',
    last_seen_at='2026-08-14 15:52:23',
    updated_at=CURRENT_TIMESTAMP
WHERE source='whut' AND source_employer_id='4c11c1e6-9db9-8690-72fe-6de737a7eddb';
INSERT INTO career_job_postings (
    source, source_job_id, source_employer_id,
    employer_name, job_title,
    target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    province, city, headcount, education,
    salary_min, salary_max, company_size, benefits,
    publish_time,
    school_name, school_platform_listed, on_campus_verified,
    market_reason, personal_fit_reason,
    first_seen_at, last_seen_at, is_active
) VALUES (
    'whut', 'a13fb92d-f6a0-ecc3-573d-5b2a1c90421f', '4c11c1e6-9db9-8690-72fe-6de737a7eddb',
    '中交疏浚技术装备国家工程研究中心有限公司', '船舶设计工程师',
    '船舶设计/技术', 'technical_design', 'D-低优先级',
    5, 40,
    NULL, '市辖区', '3人', '硕士及以上',
    15000, 19999, '100-499人', '国有央企、七险一金、周末双休、租房补贴',
    '2026-04-03 16:30:37',
    '武汉理工大学', 1, 0,
    '岗位:船舶', '专业匹配风险:偏船舶设计技术 | 目标城市',
    '2026-08-14 15:52:23', '2026-08-14 15:52:23', 1
)
ON CONFLICT(source, source_job_id) DO UPDATE SET
    source_employer_id=excluded.source_employer_id,
    employer_name=excluded.employer_name,
    job_title=excluded.job_title,
    target_track=excluded.target_track,
    job_nature=excluded.job_nature,
    recommendation=excluded.recommendation,
    market_relevance_score=excluded.market_relevance_score,
    personal_fit_score=excluded.personal_fit_score,
    province=excluded.province,
    city=excluded.city,
    headcount=excluded.headcount,
    education=excluded.education,
    salary_min=excluded.salary_min,
    salary_max=excluded.salary_max,
    company_size=excluded.company_size,
    benefits=excluded.benefits,
    publish_time=excluded.publish_time,
    school_name=excluded.school_name,
    school_platform_listed=excluded.school_platform_listed,
    on_campus_verified=excluded.on_campus_verified,
    market_reason=excluded.market_reason,
    personal_fit_reason=excluded.personal_fit_reason,
    last_seen_at=excluded.last_seen_at,
    is_active=1,
    updated_at=CURRENT_TIMESTAMP;
INSERT INTO career_job_snapshots (
    source, source_job_id, snapshot_time,
    employer_name, job_title, target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    city, education, salary_min, salary_max, headcount, benefits,
    publish_time, school_platform_listed, on_campus_verified
) VALUES (
    'whut', 'a13fb92d-f6a0-ecc3-573d-5b2a1c90421f', '2026-08-14 15:52:23',
    '中交疏浚技术装备国家工程研究中心有限公司', '船舶设计工程师', '船舶设计/技术', 'technical_design', 'D-低优先级',
    5, 40,
    '市辖区', '硕士及以上', 15000, 19999, '3人', '国有央企、七险一金、周末双休、租房补贴',
    '2026-04-03 16:30:37', 1, 0
);
INSERT INTO career_employers
(source_employer_id, canonical_name, raw_name, company_size, source, first_seen_at, last_seen_at)
SELECT
'd028e1d0-d6d4-a2de-41fc-26d978c8da10', '湛江港（集团）股份有限公司', '湛江港（集团）股份有限公司', '1000人以上', 'whut', '2026-08-14 15:52:23', '2026-08-14 15:52:23'
WHERE NOT EXISTS (
    SELECT 1 FROM career_employers
    WHERE source='whut' AND source_employer_id='d028e1d0-d6d4-a2de-41fc-26d978c8da10'
);
UPDATE career_employers
SET canonical_name='湛江港（集团）股份有限公司',
    raw_name='湛江港（集团）股份有限公司',
    company_size='1000人以上',
    last_seen_at='2026-08-14 15:52:23',
    updated_at=CURRENT_TIMESTAMP
WHERE source='whut' AND source_employer_id='d028e1d0-d6d4-a2de-41fc-26d978c8da10';
INSERT INTO career_job_postings (
    source, source_job_id, source_employer_id,
    employer_name, job_title,
    target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    province, city, headcount, education,
    salary_min, salary_max, company_size, benefits,
    publish_time,
    school_name, school_platform_listed, on_campus_verified,
    market_reason, personal_fit_reason,
    first_seen_at, last_seen_at, is_active
) VALUES (
    'whut', '8e66a8ec-54ab-202b-ae2c-9af83d3a4e4a', 'd028e1d0-d6d4-a2de-41fc-26d978c8da10',
    '湛江港（集团）股份有限公司', '船舶轮机员',
    '港口船舶岗位（船型待核验）', 'shipboard_port_unknown', '待核验-港口船舶',
    6, 30,
    NULL, '湛江市', '2人', '本科及以上',
    6000, 7999, '1000人以上', '国企央企、节假日福利、五险一金 、带薪年假、免费班车',
    '2026-04-06 13:56:12',
    '武汉理工大学', 1, 0,
    '岗位:船舶 | 类别:生产和运输设备操作人员', '船上岗位:港口所属船舶，具体船型待核验 | 学历门槛可匹配 | 薪资区间与目标有交集',
    '2026-08-14 15:52:23', '2026-08-14 15:52:23', 1
)
ON CONFLICT(source, source_job_id) DO UPDATE SET
    source_employer_id=excluded.source_employer_id,
    employer_name=excluded.employer_name,
    job_title=excluded.job_title,
    target_track=excluded.target_track,
    job_nature=excluded.job_nature,
    recommendation=excluded.recommendation,
    market_relevance_score=excluded.market_relevance_score,
    personal_fit_score=excluded.personal_fit_score,
    province=excluded.province,
    city=excluded.city,
    headcount=excluded.headcount,
    education=excluded.education,
    salary_min=excluded.salary_min,
    salary_max=excluded.salary_max,
    company_size=excluded.company_size,
    benefits=excluded.benefits,
    publish_time=excluded.publish_time,
    school_name=excluded.school_name,
    school_platform_listed=excluded.school_platform_listed,
    on_campus_verified=excluded.on_campus_verified,
    market_reason=excluded.market_reason,
    personal_fit_reason=excluded.personal_fit_reason,
    last_seen_at=excluded.last_seen_at,
    is_active=1,
    updated_at=CURRENT_TIMESTAMP;
INSERT INTO career_job_snapshots (
    source, source_job_id, snapshot_time,
    employer_name, job_title, target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    city, education, salary_min, salary_max, headcount, benefits,
    publish_time, school_platform_listed, on_campus_verified
) VALUES (
    'whut', '8e66a8ec-54ab-202b-ae2c-9af83d3a4e4a', '2026-08-14 15:52:23',
    '湛江港（集团）股份有限公司', '船舶轮机员', '港口船舶岗位（船型待核验）', 'shipboard_port_unknown', '待核验-港口船舶',
    6, 30,
    '湛江市', '本科及以上', 6000, 7999, '2人', '国企央企、节假日福利、五险一金 、带薪年假、免费班车',
    '2026-04-06 13:56:12', 1, 0
);
INSERT INTO career_employers
(source_employer_id, canonical_name, raw_name, company_size, source, first_seen_at, last_seen_at)
SELECT
'd028e1d0-d6d4-a2de-41fc-26d978c8da10', '湛江港（集团）股份有限公司', '湛江港（集团）股份有限公司', '1000人以上', 'whut', '2026-08-14 15:52:23', '2026-08-14 15:52:23'
WHERE NOT EXISTS (
    SELECT 1 FROM career_employers
    WHERE source='whut' AND source_employer_id='d028e1d0-d6d4-a2de-41fc-26d978c8da10'
);
UPDATE career_employers
SET canonical_name='湛江港（集团）股份有限公司',
    raw_name='湛江港（集团）股份有限公司',
    company_size='1000人以上',
    last_seen_at='2026-08-14 15:52:23',
    updated_at=CURRENT_TIMESTAMP
WHERE source='whut' AND source_employer_id='d028e1d0-d6d4-a2de-41fc-26d978c8da10';
INSERT INTO career_job_postings (
    source, source_job_id, source_employer_id,
    employer_name, job_title,
    target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    province, city, headcount, education,
    salary_min, salary_max, company_size, benefits,
    publish_time,
    school_name, school_platform_listed, on_campus_verified,
    market_reason, personal_fit_reason,
    first_seen_at, last_seen_at, is_active
) VALUES (
    'whut', '5dcdeebf-c5c2-b7b4-4a48-18767663ed27', 'd028e1d0-d6d4-a2de-41fc-26d978c8da10',
    '湛江港（集团）股份有限公司', '船舶驾驶员',
    '港口船舶岗位（船型待核验）', 'shipboard_port_unknown', '待核验-港口船舶',
    6, 30,
    NULL, '湛江市', '2人', '本科及以上',
    6000, 7999, '1000人以上', '国企央企、节假日福利、五险一金 、带薪年假、免费班车',
    '2026-04-06 13:56:12',
    '武汉理工大学', 1, 0,
    '岗位:船舶 | 类别:生产和运输设备操作人员', '船上岗位:港口所属船舶，具体船型待核验 | 学历门槛可匹配 | 薪资区间与目标有交集',
    '2026-08-14 15:52:23', '2026-08-14 15:52:23', 1
)
ON CONFLICT(source, source_job_id) DO UPDATE SET
    source_employer_id=excluded.source_employer_id,
    employer_name=excluded.employer_name,
    job_title=excluded.job_title,
    target_track=excluded.target_track,
    job_nature=excluded.job_nature,
    recommendation=excluded.recommendation,
    market_relevance_score=excluded.market_relevance_score,
    personal_fit_score=excluded.personal_fit_score,
    province=excluded.province,
    city=excluded.city,
    headcount=excluded.headcount,
    education=excluded.education,
    salary_min=excluded.salary_min,
    salary_max=excluded.salary_max,
    company_size=excluded.company_size,
    benefits=excluded.benefits,
    publish_time=excluded.publish_time,
    school_name=excluded.school_name,
    school_platform_listed=excluded.school_platform_listed,
    on_campus_verified=excluded.on_campus_verified,
    market_reason=excluded.market_reason,
    personal_fit_reason=excluded.personal_fit_reason,
    last_seen_at=excluded.last_seen_at,
    is_active=1,
    updated_at=CURRENT_TIMESTAMP;
INSERT INTO career_job_snapshots (
    source, source_job_id, snapshot_time,
    employer_name, job_title, target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    city, education, salary_min, salary_max, headcount, benefits,
    publish_time, school_platform_listed, on_campus_verified
) VALUES (
    'whut', '5dcdeebf-c5c2-b7b4-4a48-18767663ed27', '2026-08-14 15:52:23',
    '湛江港（集团）股份有限公司', '船舶驾驶员', '港口船舶岗位（船型待核验）', 'shipboard_port_unknown', '待核验-港口船舶',
    6, 30,
    '湛江市', '本科及以上', 6000, 7999, '2人', '国企央企、节假日福利、五险一金 、带薪年假、免费班车',
    '2026-04-06 13:56:12', 1, 0
);
INSERT INTO career_employers
(source_employer_id, canonical_name, raw_name, company_size, source, first_seen_at, last_seen_at)
SELECT
'1d32c0dc-4907-1f19-bd6e-6a850c75f295', '中远海运船员管理有限公司', '中远海运船员管理有限公司', '1000人以上', 'whut', '2026-08-14 15:52:23', '2026-08-14 15:52:23'
WHERE NOT EXISTS (
    SELECT 1 FROM career_employers
    WHERE source='whut' AND source_employer_id='1d32c0dc-4907-1f19-bd6e-6a850c75f295'
);
UPDATE career_employers
SET canonical_name='中远海运船员管理有限公司',
    raw_name='中远海运船员管理有限公司',
    company_size='1000人以上',
    last_seen_at='2026-08-14 15:52:23',
    updated_at=CURRENT_TIMESTAMP
WHERE source='whut' AND source_employer_id='1d32c0dc-4907-1f19-bd6e-6a850c75f295';
INSERT INTO career_job_postings (
    source, source_job_id, source_employer_id,
    employer_name, job_title,
    target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    province, city, headcount, education,
    salary_min, salary_max, company_size, benefits,
    publish_time,
    school_name, school_platform_listed, on_campus_verified,
    market_reason, personal_fit_reason,
    first_seen_at, last_seen_at, is_active
) VALUES (
    'whut', 'b48c9344-3b57-854d-eab7-da1360ce0c93', '1d32c0dc-4907-1f19-bd6e-6a850c75f295',
    '中远海运船员管理有限公司', '船舶三副、船舶三管轮',
    '远洋船上岗位', 'shipboard_oceangoing', '市场样本-远洋船上',
    14, 4,
    NULL, NULL, '20人', '本科及以上',
    15000, 19999, '1000人以上', '五险一金 、国有企业',
    '2026-04-07 17:27:42',
    '武汉理工大学', 1, 0,
    '岗位:船舶 | 公司:海运 | 公司:中远海运 | 类别:工程技术人员', '当前主线不符:远洋船上岗位 | 学历门槛可匹配 | 平台/行业资源加分',
    '2026-08-14 15:52:23', '2026-08-14 15:52:23', 1
)
ON CONFLICT(source, source_job_id) DO UPDATE SET
    source_employer_id=excluded.source_employer_id,
    employer_name=excluded.employer_name,
    job_title=excluded.job_title,
    target_track=excluded.target_track,
    job_nature=excluded.job_nature,
    recommendation=excluded.recommendation,
    market_relevance_score=excluded.market_relevance_score,
    personal_fit_score=excluded.personal_fit_score,
    province=excluded.province,
    city=excluded.city,
    headcount=excluded.headcount,
    education=excluded.education,
    salary_min=excluded.salary_min,
    salary_max=excluded.salary_max,
    company_size=excluded.company_size,
    benefits=excluded.benefits,
    publish_time=excluded.publish_time,
    school_name=excluded.school_name,
    school_platform_listed=excluded.school_platform_listed,
    on_campus_verified=excluded.on_campus_verified,
    market_reason=excluded.market_reason,
    personal_fit_reason=excluded.personal_fit_reason,
    last_seen_at=excluded.last_seen_at,
    is_active=1,
    updated_at=CURRENT_TIMESTAMP;
INSERT INTO career_job_snapshots (
    source, source_job_id, snapshot_time,
    employer_name, job_title, target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    city, education, salary_min, salary_max, headcount, benefits,
    publish_time, school_platform_listed, on_campus_verified
) VALUES (
    'whut', 'b48c9344-3b57-854d-eab7-da1360ce0c93', '2026-08-14 15:52:23',
    '中远海运船员管理有限公司', '船舶三副、船舶三管轮', '远洋船上岗位', 'shipboard_oceangoing', '市场样本-远洋船上',
    14, 4,
    NULL, '本科及以上', 15000, 19999, '20人', '五险一金 、国有企业',
    '2026-04-07 17:27:42', 1, 0
);
INSERT INTO career_employers
(source_employer_id, canonical_name, raw_name, company_size, source, first_seen_at, last_seen_at)
SELECT
'82456a50-5a5f-4a3c-8c84-cf72c92987f8', '华洋海事中心', '华洋海事中心', '500-999人', 'whut', '2026-08-14 15:52:23', '2026-08-14 15:52:23'
WHERE NOT EXISTS (
    SELECT 1 FROM career_employers
    WHERE source='whut' AND source_employer_id='82456a50-5a5f-4a3c-8c84-cf72c92987f8'
);
UPDATE career_employers
SET canonical_name='华洋海事中心',
    raw_name='华洋海事中心',
    company_size='500-999人',
    last_seen_at='2026-08-14 15:52:23',
    updated_at=CURRENT_TIMESTAMP
WHERE source='whut' AND source_employer_id='82456a50-5a5f-4a3c-8c84-cf72c92987f8';
INSERT INTO career_job_postings (
    source, source_job_id, source_employer_id,
    employer_name, job_title,
    target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    province, city, headcount, education,
    salary_min, salary_max, company_size, benefits,
    publish_time,
    school_name, school_platform_listed, on_campus_verified,
    market_reason, personal_fit_reason,
    first_seen_at, last_seen_at, is_active
) VALUES (
    'whut', 'b8d3d818-b988-a1c9-1edd-9a8488307a81', '82456a50-5a5f-4a3c-8c84-cf72c92987f8',
    '华洋海事中心', '实习三副/实习三管轮/实习电子电气员',
    '远洋船上岗位', 'shipboard_oceangoing', '市场样本-远洋船上',
    4, 0,
    NULL, NULL, '20人', '本科及以上',
    4000, 5999, '500-999人', '国有企业、重大疾病保险、行业领先、全国及海外、发展前景广阔',
    '2026-03-31 16:06:32',
    '武汉理工大学', 1, 0,
    '公司:海事', '当前主线不符:远洋船上岗位 | 学历门槛可匹配',
    '2026-08-14 15:52:23', '2026-08-14 15:52:23', 1
)
ON CONFLICT(source, source_job_id) DO UPDATE SET
    source_employer_id=excluded.source_employer_id,
    employer_name=excluded.employer_name,
    job_title=excluded.job_title,
    target_track=excluded.target_track,
    job_nature=excluded.job_nature,
    recommendation=excluded.recommendation,
    market_relevance_score=excluded.market_relevance_score,
    personal_fit_score=excluded.personal_fit_score,
    province=excluded.province,
    city=excluded.city,
    headcount=excluded.headcount,
    education=excluded.education,
    salary_min=excluded.salary_min,
    salary_max=excluded.salary_max,
    company_size=excluded.company_size,
    benefits=excluded.benefits,
    publish_time=excluded.publish_time,
    school_name=excluded.school_name,
    school_platform_listed=excluded.school_platform_listed,
    on_campus_verified=excluded.on_campus_verified,
    market_reason=excluded.market_reason,
    personal_fit_reason=excluded.personal_fit_reason,
    last_seen_at=excluded.last_seen_at,
    is_active=1,
    updated_at=CURRENT_TIMESTAMP;
INSERT INTO career_job_snapshots (
    source, source_job_id, snapshot_time,
    employer_name, job_title, target_track, job_nature, recommendation,
    market_relevance_score, personal_fit_score,
    city, education, salary_min, salary_max, headcount, benefits,
    publish_time, school_platform_listed, on_campus_verified
) VALUES (
    'whut', 'b8d3d818-b988-a1c9-1edd-9a8488307a81', '2026-08-14 15:52:23',
    '华洋海事中心', '实习三副/实习三管轮/实习电子电气员', '远洋船上岗位', 'shipboard_oceangoing', '市场样本-远洋船上',
    4, 0,
    NULL, '本科及以上', 4000, 5999, '20人', '国有企业、重大疾病保险、行业领先、全国及海外、发展前景广阔',
    '2026-03-31 16:06:32', 1, 0
);
INSERT INTO career_collection_runs (
    source, collector_version, started_at, finished_at,
    pages_requested, pages_succeeded,
    raw_records, candidate_records,
    inserted_records, updated_records, snapshot_records,
    status, notes
) VALUES (
    'whut', 'v0.2.4-import', '2026-08-14 15:52:23', '2026-08-14 15:52:23',
    NULL, NULL,
    NULL, 129,
    NULL, NULL, 129,
    'success',
    'Initial normalized import from whut_job_candidates_v024_scored.csv'
);
COMMIT;
