INSERT INTO career_campus_events
(
    source,
    source_event_id,
    event_type,
    employer_name,
    event_title,
    event_date,
    venue,
    school_name,
    source_url,
    raw_text
)
VALUES
(
    'whut',
    '70ccfdbc-3cdb-ca35-45fb-7711394cd0f9::5d8618fe-4851-3924-ef6c-436094b5899b',
    'jobfair_official_unit_list',
    '上港集团九江港务有限公司',
    '武汉理工大学2026年春季攻坚促就业行动交通与船舶行业双选会',
    '2026-04-09',
    '余家头校区海虹学生社区就业服务广场',
    '武汉理工大学',
    'https://scc.whut.edu.cn/?field#/doubleElection/70ccfdbc-3cdb-ca35-45fb-7711394cd0f9/notice',
    'WHUT官方jobfair/detail的remarks单位列表；fair_id=70ccfdbc-3cdb-ca35-45fb-7711394cd0f9；list_no=8；企业=上港集团九江港务有限公司；证据类型=官方双选会单位名单；该证据证明企业被列入官方活动单位名单，不单独证明企业当天现场签到。'
)
ON CONFLICT(source, source_event_id) WHERE source_event_id IS NOT NULL
DO UPDATE SET
    employer_name = excluded.employer_name,
    event_title = excluded.event_title,
    event_date = excluded.event_date,
    venue = excluded.venue,
    source_url = excluded.source_url,
    raw_text = excluded.raw_text,
    last_seen_at = CURRENT_TIMESTAMP,
    updated_at = CURRENT_TIMESTAMP;
INSERT INTO career_campus_events
(
    source,
    source_event_id,
    event_type,
    employer_name,
    event_title,
    event_date,
    venue,
    school_name,
    source_url,
    raw_text
)
VALUES
(
    'whut',
    '70ccfdbc-3cdb-ca35-45fb-7711394cd0f9::5f61033d-8b44-b87a-fee1-f382511862f5',
    'jobfair_official_unit_list',
    '中国船级社实业有限公司上海分公司',
    '武汉理工大学2026年春季攻坚促就业行动交通与船舶行业双选会',
    '2026-04-09',
    '余家头校区海虹学生社区就业服务广场',
    '武汉理工大学',
    'https://scc.whut.edu.cn/?field#/doubleElection/70ccfdbc-3cdb-ca35-45fb-7711394cd0f9/notice',
    'WHUT官方jobfair/detail的remarks单位列表；fair_id=70ccfdbc-3cdb-ca35-45fb-7711394cd0f9；list_no=85；企业=中国船级社实业有限公司上海分公司；证据类型=官方双选会单位名单；该证据证明企业被列入官方活动单位名单，不单独证明企业当天现场签到。'
)
ON CONFLICT(source, source_event_id) WHERE source_event_id IS NOT NULL
DO UPDATE SET
    employer_name = excluded.employer_name,
    event_title = excluded.event_title,
    event_date = excluded.event_date,
    venue = excluded.venue,
    source_url = excluded.source_url,
    raw_text = excluded.raw_text,
    last_seen_at = CURRENT_TIMESTAMP,
    updated_at = CURRENT_TIMESTAMP;
INSERT INTO career_campus_events
(
    source,
    source_event_id,
    event_type,
    employer_name,
    event_title,
    event_date,
    venue,
    school_name,
    source_url,
    raw_text
)
VALUES
(
    'whut',
    '70ccfdbc-3cdb-ca35-45fb-7711394cd0f9::ee2ee687-ffc1-3d92-3425-3c20bb43761f',
    'jobfair_official_unit_list',
    '中谷海运集团有限公司',
    '武汉理工大学2026年春季攻坚促就业行动交通与船舶行业双选会',
    '2026-04-09',
    '余家头校区海虹学生社区就业服务广场',
    '武汉理工大学',
    'https://scc.whut.edu.cn/?field#/doubleElection/70ccfdbc-3cdb-ca35-45fb-7711394cd0f9/notice',
    'WHUT官方jobfair/detail的remarks单位列表；fair_id=70ccfdbc-3cdb-ca35-45fb-7711394cd0f9；list_no=82；企业=中谷海运集团有限公司；证据类型=官方双选会单位名单；该证据证明企业被列入官方活动单位名单，不单独证明企业当天现场签到。'
)
ON CONFLICT(source, source_event_id) WHERE source_event_id IS NOT NULL
DO UPDATE SET
    employer_name = excluded.employer_name,
    event_title = excluded.event_title,
    event_date = excluded.event_date,
    venue = excluded.venue,
    source_url = excluded.source_url,
    raw_text = excluded.raw_text,
    last_seen_at = CURRENT_TIMESTAMP,
    updated_at = CURRENT_TIMESTAMP;
INSERT INTO career_campus_events
(
    source,
    source_event_id,
    event_type,
    employer_name,
    event_title,
    event_date,
    venue,
    school_name,
    source_url,
    raw_text
)
VALUES
(
    'whut',
    '70ccfdbc-3cdb-ca35-45fb-7711394cd0f9::50d2b25b-0f8f-a15a-0040-b2b948d80793',
    'jobfair_official_unit_list',
    '信风（宁波）海运物流有限公司',
    '武汉理工大学2026年春季攻坚促就业行动交通与船舶行业双选会',
    '2026-04-09',
    '余家头校区海虹学生社区就业服务广场',
    '武汉理工大学',
    'https://scc.whut.edu.cn/?field#/doubleElection/70ccfdbc-3cdb-ca35-45fb-7711394cd0f9/notice',
    'WHUT官方jobfair/detail的remarks单位列表；fair_id=70ccfdbc-3cdb-ca35-45fb-7711394cd0f9；list_no=69；企业=信风（宁波）海运物流有限公司；证据类型=官方双选会单位名单；该证据证明企业被列入官方活动单位名单，不单独证明企业当天现场签到。'
)
ON CONFLICT(source, source_event_id) WHERE source_event_id IS NOT NULL
DO UPDATE SET
    employer_name = excluded.employer_name,
    event_title = excluded.event_title,
    event_date = excluded.event_date,
    venue = excluded.venue,
    source_url = excluded.source_url,
    raw_text = excluded.raw_text,
    last_seen_at = CURRENT_TIMESTAMP,
    updated_at = CURRENT_TIMESTAMP;
INSERT INTO career_campus_events
(
    source,
    source_event_id,
    event_type,
    employer_name,
    event_title,
    event_date,
    venue,
    school_name,
    source_url,
    raw_text
)
VALUES
(
    'whut',
    '70ccfdbc-3cdb-ca35-45fb-7711394cd0f9::603341cc-f654-2a37-0287-06aed32f32b8',
    'jobfair_official_unit_list',
    '南通通海港口有限公司',
    '武汉理工大学2026年春季攻坚促就业行动交通与船舶行业双选会',
    '2026-04-09',
    '余家头校区海虹学生社区就业服务广场',
    '武汉理工大学',
    'https://scc.whut.edu.cn/?field#/doubleElection/70ccfdbc-3cdb-ca35-45fb-7711394cd0f9/notice',
    'WHUT官方jobfair/detail的remarks单位列表；fair_id=70ccfdbc-3cdb-ca35-45fb-7711394cd0f9；list_no=2；企业=南通通海港口有限公司；证据类型=官方双选会单位名单；该证据证明企业被列入官方活动单位名单，不单独证明企业当天现场签到。'
)
ON CONFLICT(source, source_event_id) WHERE source_event_id IS NOT NULL
DO UPDATE SET
    employer_name = excluded.employer_name,
    event_title = excluded.event_title,
    event_date = excluded.event_date,
    venue = excluded.venue,
    source_url = excluded.source_url,
    raw_text = excluded.raw_text,
    last_seen_at = CURRENT_TIMESTAMP,
    updated_at = CURRENT_TIMESTAMP;
INSERT INTO career_campus_events
(
    source,
    source_event_id,
    event_type,
    employer_name,
    event_title,
    event_date,
    venue,
    school_name,
    source_url,
    raw_text
)
VALUES
(
    'whut',
    '70ccfdbc-3cdb-ca35-45fb-7711394cd0f9::2f4eaac9-221f-845e-073a-59e605de1833',
    'jobfair_official_unit_list',
    '启东中远海运海洋工程有限公司',
    '武汉理工大学2026年春季攻坚促就业行动交通与船舶行业双选会',
    '2026-04-09',
    '余家头校区海虹学生社区就业服务广场',
    '武汉理工大学',
    'https://scc.whut.edu.cn/?field#/doubleElection/70ccfdbc-3cdb-ca35-45fb-7711394cd0f9/notice',
    'WHUT官方jobfair/detail的remarks单位列表；fair_id=70ccfdbc-3cdb-ca35-45fb-7711394cd0f9；list_no=46；企业=启东中远海运海洋工程有限公司；证据类型=官方双选会单位名单；该证据证明企业被列入官方活动单位名单，不单独证明企业当天现场签到。'
)
ON CONFLICT(source, source_event_id) WHERE source_event_id IS NOT NULL
DO UPDATE SET
    employer_name = excluded.employer_name,
    event_title = excluded.event_title,
    event_date = excluded.event_date,
    venue = excluded.venue,
    source_url = excluded.source_url,
    raw_text = excluded.raw_text,
    last_seen_at = CURRENT_TIMESTAMP,
    updated_at = CURRENT_TIMESTAMP;
INSERT INTO career_campus_events
(
    source,
    source_event_id,
    event_type,
    employer_name,
    event_title,
    event_date,
    venue,
    school_name,
    source_url,
    raw_text
)
VALUES
(
    'whut',
    '70ccfdbc-3cdb-ca35-45fb-7711394cd0f9::cac884ee-f79f-0700-c67b-cc81c96d1b30',
    'jobfair_official_unit_list',
    '宁德港务集团有限公司',
    '武汉理工大学2026年春季攻坚促就业行动交通与船舶行业双选会',
    '2026-04-09',
    '余家头校区海虹学生社区就业服务广场',
    '武汉理工大学',
    'https://scc.whut.edu.cn/?field#/doubleElection/70ccfdbc-3cdb-ca35-45fb-7711394cd0f9/notice',
    'WHUT官方jobfair/detail的remarks单位列表；fair_id=70ccfdbc-3cdb-ca35-45fb-7711394cd0f9；list_no=11；企业=宁德港务集团有限公司；证据类型=官方双选会单位名单；该证据证明企业被列入官方活动单位名单，不单独证明企业当天现场签到。'
)
ON CONFLICT(source, source_event_id) WHERE source_event_id IS NOT NULL
DO UPDATE SET
    employer_name = excluded.employer_name,
    event_title = excluded.event_title,
    event_date = excluded.event_date,
    venue = excluded.venue,
    source_url = excluded.source_url,
    raw_text = excluded.raw_text,
    last_seen_at = CURRENT_TIMESTAMP,
    updated_at = CURRENT_TIMESTAMP;
INSERT INTO career_campus_events
(
    source,
    source_event_id,
    event_type,
    employer_name,
    event_title,
    event_date,
    venue,
    school_name,
    source_url,
    raw_text
)
VALUES
(
    'whut',
    '70ccfdbc-3cdb-ca35-45fb-7711394cd0f9::caa6ac9f-28b8-441e-3224-4d78650fada3',
    'jobfair_official_unit_list',
    '武汉泛和船舶管理有限公司',
    '武汉理工大学2026年春季攻坚促就业行动交通与船舶行业双选会',
    '2026-04-09',
    '余家头校区海虹学生社区就业服务广场',
    '武汉理工大学',
    'https://scc.whut.edu.cn/?field#/doubleElection/70ccfdbc-3cdb-ca35-45fb-7711394cd0f9/notice',
    'WHUT官方jobfair/detail的remarks单位列表；fair_id=70ccfdbc-3cdb-ca35-45fb-7711394cd0f9；list_no=59；企业=武汉泛和船舶管理有限公司；证据类型=官方双选会单位名单；该证据证明企业被列入官方活动单位名单，不单独证明企业当天现场签到。'
)
ON CONFLICT(source, source_event_id) WHERE source_event_id IS NOT NULL
DO UPDATE SET
    employer_name = excluded.employer_name,
    event_title = excluded.event_title,
    event_date = excluded.event_date,
    venue = excluded.venue,
    source_url = excluded.source_url,
    raw_text = excluded.raw_text,
    last_seen_at = CURRENT_TIMESTAMP,
    updated_at = CURRENT_TIMESTAMP;
INSERT INTO career_campus_events
(
    source,
    source_event_id,
    event_type,
    employer_name,
    event_title,
    event_date,
    venue,
    school_name,
    source_url,
    raw_text
)
VALUES
(
    'whut',
    '70ccfdbc-3cdb-ca35-45fb-7711394cd0f9::45facb29-c59a-ec2c-5f0d-00cd24e483a3',
    'jobfair_official_unit_list',
    '江苏新合路航运有限公司',
    '武汉理工大学2026年春季攻坚促就业行动交通与船舶行业双选会',
    '2026-04-09',
    '余家头校区海虹学生社区就业服务广场',
    '武汉理工大学',
    'https://scc.whut.edu.cn/?field#/doubleElection/70ccfdbc-3cdb-ca35-45fb-7711394cd0f9/notice',
    'WHUT官方jobfair/detail的remarks单位列表；fair_id=70ccfdbc-3cdb-ca35-45fb-7711394cd0f9；list_no=38；企业=江苏新合路航运有限公司；证据类型=官方双选会单位名单；该证据证明企业被列入官方活动单位名单，不单独证明企业当天现场签到。'
)
ON CONFLICT(source, source_event_id) WHERE source_event_id IS NOT NULL
DO UPDATE SET
    employer_name = excluded.employer_name,
    event_title = excluded.event_title,
    event_date = excluded.event_date,
    venue = excluded.venue,
    source_url = excluded.source_url,
    raw_text = excluded.raw_text,
    last_seen_at = CURRENT_TIMESTAMP,
    updated_at = CURRENT_TIMESTAMP;
INSERT INTO career_campus_events
(
    source,
    source_event_id,
    event_type,
    employer_name,
    event_title,
    event_date,
    venue,
    school_name,
    source_url,
    raw_text
)
VALUES
(
    'whut',
    '70ccfdbc-3cdb-ca35-45fb-7711394cd0f9::d8241bfc-ac92-caa0-64de-8122d011c21b',
    'jobfair_official_unit_list',
    '江苏港口集装箱集团有限公司',
    '武汉理工大学2026年春季攻坚促就业行动交通与船舶行业双选会',
    '2026-04-09',
    '余家头校区海虹学生社区就业服务广场',
    '武汉理工大学',
    'https://scc.whut.edu.cn/?field#/doubleElection/70ccfdbc-3cdb-ca35-45fb-7711394cd0f9/notice',
    'WHUT官方jobfair/detail的remarks单位列表；fair_id=70ccfdbc-3cdb-ca35-45fb-7711394cd0f9；list_no=9；企业=江苏港口集装箱集团有限公司；证据类型=官方双选会单位名单；该证据证明企业被列入官方活动单位名单，不单独证明企业当天现场签到。'
)
ON CONFLICT(source, source_event_id) WHERE source_event_id IS NOT NULL
DO UPDATE SET
    employer_name = excluded.employer_name,
    event_title = excluded.event_title,
    event_date = excluded.event_date,
    venue = excluded.venue,
    source_url = excluded.source_url,
    raw_text = excluded.raw_text,
    last_seen_at = CURRENT_TIMESTAMP,
    updated_at = CURRENT_TIMESTAMP;
INSERT INTO career_campus_events
(
    source,
    source_event_id,
    event_type,
    employer_name,
    event_title,
    event_date,
    venue,
    school_name,
    source_url,
    raw_text
)
VALUES
(
    'whut',
    '70ccfdbc-3cdb-ca35-45fb-7711394cd0f9::bbe4e453-ea47-7180-9dc0-74f2480fc71d',
    'jobfair_official_unit_list',
    '钦实集团有限公司',
    '武汉理工大学2026年春季攻坚促就业行动交通与船舶行业双选会',
    '2026-04-09',
    '余家头校区海虹学生社区就业服务广场',
    '武汉理工大学',
    'https://scc.whut.edu.cn/?field#/doubleElection/70ccfdbc-3cdb-ca35-45fb-7711394cd0f9/notice',
    'WHUT官方jobfair/detail的remarks单位列表；fair_id=70ccfdbc-3cdb-ca35-45fb-7711394cd0f9；list_no=47；企业=钦实集团有限公司；证据类型=官方双选会单位名单；该证据证明企业被列入官方活动单位名单，不单独证明企业当天现场签到。'
)
ON CONFLICT(source, source_event_id) WHERE source_event_id IS NOT NULL
DO UPDATE SET
    employer_name = excluded.employer_name,
    event_title = excluded.event_title,
    event_date = excluded.event_date,
    venue = excluded.venue,
    source_url = excluded.source_url,
    raw_text = excluded.raw_text,
    last_seen_at = CURRENT_TIMESTAMP,
    updated_at = CURRENT_TIMESTAMP;