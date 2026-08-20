import type { RoleCandidate } from "./role_generator_v02";

type JDEvidenceClass =
  | "JD_CORE"
  | "TITLE_CORE_ONLY"
  | "JD_SUPPORT_ONLY"
  | "EXCLUDED_ROLE_CONFLICT"
  | "JD_MISSING"
  | "NO_ROLE_EVIDENCE";

const JD_EVIDENCE_ORDER: Record<JDEvidenceClass, number> = {
  JD_CORE: 1,
  TITLE_CORE_ONLY: 2,
  JD_SUPPORT_ONLY: 3,
  EXCLUDED_ROLE_CONFLICT: 4,
  JD_MISSING: 5,
  NO_ROLE_EVIDENCE: 6
};

const ROLE_IDENTITY_KEYWORDS: Record<string, string[]> = {
  "Chartering / Freight Trading": [
    "租船", "租船经纪", "租船操作", "chartering", "fixture",
    "freight trading", "freight trader", "charter broker"
  ],
  "Commercial / Voyage Operations": [
    "航次运营", "航次操作", "航次管理", "船务操作", "船务运营",
    "船舶运营", "航运操作", "海运操作", "voyage operations",
    "voyage operator", "shipping operator", "vessel operations"
  ],
  "Market Intelligence / Freight Analysis": [
    "航运市场分析", "航运市场研究", "运价分析", "市场分析",
    "市场研究", "市场情报", "市场分析师", "航运分析师",
    "freight analysis", "shipping market analysis",
    "market intelligence", "market research"
  ],
  "Commercial Risk / Planning": [
    "商务风险", "经营风险", "风险管理", "风险控制", "风险敞口",
    "敞口管理", "商业风险", "commercial risk", "risk management",
    "risk control", "exposure management"
  ],
  "Commercial Risk / Cost Planning": [
    "商务风险", "经营风险", "风险管理", "风险控制", "风险敞口",
    "敞口管理", "成本规划", "cost planning", "commercial risk",
    "risk management", "risk control", "exposure management"
  ],
  "Network / Capacity Planning": [
    "航线规划", "航线网络", "网络规划", "运力规划", "运力配置",
    "运力分配", "舱位配置", "舱位管理", "航线计划", "运力计划",
    "capacity planning", "capacity allocation", "network planning",
    "network design"
  ],
  "Revenue / Pricing / Commercial Planning": [
    "收益管理", "收益优化", "运价管理", "运价定价", "价格策略",
    "定价策略", "舱位收益", "收益计划", "定价", "pricing",
    "revenue management", "revenue optimization", "pricing strategy",
    "freight pricing", "yield management"
  ],
  "Schedule Reliability / Operations Control": [
    "船期管理", "班期管理", "船期可靠性", "班期可靠性",
    "航线调度", "班轮调度", "船期恢复", "班期恢复",
    "运营控制", "操作控制", "schedule reliability",
    "schedule control", "schedule recovery", "liner scheduling"
  ],
  "Commercial Operations / Cost & Performance": [
    "成本控制", "成本管理", "航次成本", "运营成本", "经营绩效",
    "运营绩效", "绩效管理", "成本绩效", "cost control",
    "cost management", "voyage cost", "operating cost",
    "performance management"
  ],
  "Capacity / Cost Control": [
    "运力控制", "运力管理", "成本控制", "成本管理",
    "capacity control", "capacity management", "cost control",
    "cost management"
  ]
};

function roleIdentityKeywords(candidate: RoleCandidate) {
  const configured = ROLE_IDENTITY_KEYWORDS[candidate.role_family] ?? [];
  return [...new Set([
    ...configured,
    ...candidate.core_keywords
  ])];
}

function jdNormalizeText(value: unknown) {
  return String(value ?? "").toLowerCase();
}

function jdHtmlToText(html: unknown) {
  let text = String(html ?? "");
  if (!text) return "";

  return text
    .replace(/<br\s*\/?\s*>/gi, "\n")
    .replace(/<\/p\s*>/gi, "\n")
    .replace(/<[^>]+>/g, " ")
    .replace(/&nbsp;/gi, " ")
    .replace(/&amp;/gi, "&")
    .replace(/&lt;/gi, "<")
    .replace(/&gt;/gi, ">")
    .replace(/&quot;/gi, '"')
    .replace(/&#39;/gi, "'")
    .replace(/[\t ]+/g, " ")
    .replace(/(\r?\n\s*){2,}/g, "\n")
    .trim();
}

function jdKeywordHits(text: string, keywords: string[]) {
  if (!text || !keywords.length) return [] as string[];
  const haystack = jdNormalizeText(text);
  return keywords.filter((keyword) =>
    haystack.includes(jdNormalizeText(keyword))
  );
}

function jdRedactContactDetails(text: string) {
  return text
    .replace(/\b1[3-9]\d{9}\b/g, "[PHONE_REDACTED]")
    .replace(/[A-Z0-9._%+-]+@[A-Z0-9.-]+\.[A-Z]{2,}/gi, "[EMAIL_REDACTED]");
}

function jdEvidenceExcerpt(jdText: string, hits: string[]) {
  if (!jdText) return "";

  const lines = jdText
    .split(/[\r\n。；;]+/)
    .map((line) => line.trim())
    .filter(Boolean);

  const hit = hits.find(Boolean);
  let selected = hit
    ? lines.find((line) =>
        jdNormalizeText(line).includes(jdNormalizeText(hit))
      )
    : lines[0];

  if (!selected) selected = jdText.slice(0, 260);
  selected = jdRedactContactDetails(selected);

  return selected.length > 300
    ? `${selected.slice(0, 297)}...`
    : selected;
}

function classifyJDRoleEvidence(
  candidate: RoleCandidate,
  title: string,
  jdText: string
) {
  const jdAvailable = Boolean(jdText);
  const identityKeywords = roleIdentityKeywords(candidate);

  const titleIdentityHits = jdKeywordHits(title, identityKeywords);
  const titleCoreHits = jdKeywordHits(title, candidate.core_keywords);
  const jdCoreHits = jdKeywordHits(jdText, candidate.core_keywords);
  const titleSupportHits = jdKeywordHits(title, candidate.support_keywords);
  const jdSupportHits = jdKeywordHits(jdText, candidate.support_keywords);
  const titleExcludeHits = jdKeywordHits(title, candidate.exclude_keywords);
  const jdExcludeHits = jdKeywordHits(jdText, candidate.exclude_keywords);

  const excludeHits = [...new Set([
    ...titleExcludeHits,
    ...jdExcludeHits
  ])];

  const coreHits = [...new Set([
    ...titleCoreHits,
    ...jdCoreHits
  ])];

  const supportHits = [...new Set([
    ...titleSupportHits,
    ...jdSupportHits
  ])];

  const roleIdentityConfirmed = titleIdentityHits.length > 0;

  const strongRoleSignal =
    roleIdentityConfirmed ||
    titleCoreHits.length > 0 ||
    jdCoreHits.length > 0 ||
    jdSupportHits.length > 0;

  const positiveRoleSignal =
    strongRoleSignal ||
    titleSupportHits.length > 0;

  const roleRelevant =
    strongRoleSignal ||
    (excludeHits.length > 0 && positiveRoleSignal);

  let evidenceClass: JDEvidenceClass = "NO_ROLE_EVIDENCE";

  if (excludeHits.length > 0 && positiveRoleSignal) {
    evidenceClass = "EXCLUDED_ROLE_CONFLICT";
  } else if (roleIdentityConfirmed && jdCoreHits.length > 0) {
    evidenceClass = "JD_CORE";
  } else if (!jdAvailable && roleIdentityConfirmed) {
    evidenceClass = "TITLE_CORE_ONLY";
  } else if (
    jdAvailable &&
    (
      jdCoreHits.length > 0 ||
      jdSupportHits.length > 0 ||
      titleSupportHits.length > 0 ||
      roleIdentityConfirmed
    )
  ) {
    evidenceClass = "JD_SUPPORT_ONLY";
  } else if (!jdAvailable && positiveRoleSignal) {
    evidenceClass = "JD_MISSING";
  }

  return {
    jdAvailable,
    identityKeywords,
    titleIdentityHits,
    roleIdentityConfirmed,
    strongRoleSignal,
    positiveRoleSignal,
    roleRelevant,
    evidenceClass,
    titleCoreHits,
    jdCoreHits,
    titleSupportHits,
    jdSupportHits,
    excludeHits,
    coreHits,
    supportHits
  };
}

export async function validateCandidateRecruitmentJD(
  db: any,
  candidate: RoleCandidate,
  jobNature: string,
  limitPerFamily: number
) {
  const result = await db
    .prepare(`
      SELECT
        p.source_job_id,
        p.employer_name,
        p.job_title,
        p.target_track,
        p.city,
        p.education,
        p.salary_min,
        p.salary_max,
        p.headcount,
        p.publish_time,
        p.school_platform_listed,
        p.on_campus_verified,
        p.personal_fit_score,
        p.personal_fit_reason,
        s.snapshot_time AS jd_snapshot_time,
        CASE
          WHEN s.raw_payload IS NOT NULL
           AND json_valid(s.raw_payload)
          THEN COALESCE(
            json_extract(s.raw_payload, '$.data.jobInfo.remarks'),
            json_extract(s.raw_payload, '$.data.remarks')
          )
          ELSE NULL
        END AS jd_html
      FROM career_job_postings p
      LEFT JOIN career_job_snapshots s
        ON s.id = (
          SELECT s2.id
          FROM career_job_snapshots s2
          WHERE s2.source = p.source
            AND s2.source_job_id = p.source_job_id
            AND s2.raw_payload IS NOT NULL
          ORDER BY s2.snapshot_time DESC, s2.id DESC
          LIMIT 1
        )
      WHERE p.source = 'whut'
        AND p.is_active = 1
        AND p.job_nature = ?
      ORDER BY
        p.on_campus_verified DESC,
        p.school_platform_listed DESC,
        p.publish_time DESC,
        p.employer_name,
        p.job_title
    `)
    .bind(jobNature)
    .all();

  const rows = Array.isArray(result?.results) ? result.results : [];

  const classified = rows.map((row: any) => {
    const title = String(row.job_title ?? "");
    const jdText = jdHtmlToText(row.jd_html);
    const assessment = classifyJDRoleEvidence(
      candidate,
      title,
      jdText
    );

    return {
      ...row,
      jd_available: assessment.jdAvailable,
      role_relevant: assessment.roleRelevant,
      role_identity_confirmed:
        assessment.roleIdentityConfirmed,
      role_identity_keywords:
        assessment.identityKeywords,
      matched_role_identity_keywords:
        assessment.titleIdentityHits,
      jd_evidence_class:
        assessment.evidenceClass,
      title_core_hits:
        assessment.titleCoreHits,
      jd_core_hits:
        assessment.jdCoreHits,
      matched_core_keywords:
        assessment.coreHits,
      matched_support_keywords:
        assessment.supportHits,
      matched_exclude_keywords:
        assessment.excludeHits,
      jd_evidence_excerpt:
        assessment.evidenceClass === "JD_CORE" ||
        assessment.evidenceClass === "JD_SUPPORT_ONLY"
          ? jdEvidenceExcerpt(
              jdText,
              assessment.evidenceClass === "JD_CORE"
                ? assessment.jdCoreHits
                : (
                    assessment.jdSupportHits.length > 0
                      ? assessment.jdSupportHits
                      : assessment.jdCoreHits
                  )
            )
          : ""
    };
  });

  const roleSignalRows = classified.filter(
    (row: any) => row.role_relevant
  );

  const usable = roleSignalRows.filter(
    (row: any) =>
      row.jd_evidence_class !== "EXCLUDED_ROLE_CONFLICT"
  );

  const jdCoreRows = usable.filter(
    (row: any) => row.jd_evidence_class === "JD_CORE"
  );

  const jdCoreEmployers = new Set(
    jdCoreRows
      .map((row: any) => row.employer_name)
      .filter(Boolean)
  );

  const titleCoreOnlyRows = usable.filter(
    (row: any) =>
      row.jd_evidence_class === "TITLE_CORE_ONLY"
  );

  const jdSupportOnlyRows = usable.filter(
    (row: any) =>
      row.jd_evidence_class === "JD_SUPPORT_ONLY"
  );

  const jdCoverageCount = roleSignalRows.filter(
    (row: any) => row.jd_available
  ).length;

  const jdMissingCount =
    roleSignalRows.length - jdCoverageCount;

  const excludedCount = roleSignalRows.filter(
    (row: any) =>
      row.jd_evidence_class === "EXCLUDED_ROLE_CONFLICT"
  ).length;

  const trackRows = classified.filter(
    (row: any) =>
      row.target_track === candidate.target_track
  );

  let recruitmentStatus = "NO_RECRUITMENT_EVIDENCE";

  if (
    jdCoreRows.length >= 2 &&
    jdCoreEmployers.size >= 2
  ) {
    recruitmentStatus = "ROLE_CORE_CONFIRMED";
  } else if (jdCoreRows.length >= 1) {
    recruitmentStatus = "ROLE_CORE_LIMITED";
  } else if (
    titleCoreOnlyRows.length >= 1 ||
    jdSupportOnlyRows.length >= 1
  ) {
    recruitmentStatus = "ROLE_SUPPORT_ONLY";
  } else if (trackRows.length >= 1) {
    recruitmentStatus = "TRACK_ONLY";
  }

  let coverageStatus = "NO_JD_COVERAGE";

  if (
    roleSignalRows.length > 0 &&
    jdCoverageCount === roleSignalRows.length
  ) {
    coverageStatus = "COMPLETE_JD_COVERAGE";
  } else if (
    jdCoverageCount > 0 &&
    jdMissingCount > jdCoverageCount
  ) {
    coverageStatus = "INCOMPLETE_JD_COVERAGE";
  } else if (jdCoverageCount > 0) {
    coverageStatus = "PARTIAL_JD_COVERAGE";
  }

  const topJobs = roleSignalRows
    .filter(
      (row: any) =>
        row.jd_evidence_class !== "NO_ROLE_EVIDENCE"
    )
    .sort(
      (a: any, b: any) => {
        const evidenceDelta =
          JD_EVIDENCE_ORDER[
            a.jd_evidence_class as JDEvidenceClass
          ] -
          JD_EVIDENCE_ORDER[
            b.jd_evidence_class as JDEvidenceClass
          ];
        if (evidenceDelta !== 0) return evidenceDelta;

        const identityDelta =
          Number(b.role_identity_confirmed) -
          Number(a.role_identity_confirmed);
        if (identityDelta !== 0) return identityDelta;

        return (
          Number(b.on_campus_verified ?? 0) -
          Number(a.on_campus_verified ?? 0)
        );
      }
    )
    .slice(0, limitPerFamily)
    .map((row: any) => ({
      source_job_id: row.source_job_id,
      employer_name: row.employer_name,
      job_title: row.job_title,
      target_track: row.target_track,
      city: row.city,
      education: row.education,
      salary_min: row.salary_min,
      salary_max: row.salary_max,
      publish_time: row.publish_time,
      jd_snapshot_time: row.jd_snapshot_time,
      jd_available: row.jd_available,
      role_identity_confirmed:
        row.role_identity_confirmed,
      matched_role_identity_keywords:
        row.matched_role_identity_keywords,
      jd_evidence_class:
        row.jd_evidence_class,
      matched_core_keywords:
        row.matched_core_keywords,
      matched_support_keywords:
        row.matched_support_keywords,
      matched_exclude_keywords:
        row.matched_exclude_keywords,
      jd_evidence_excerpt:
        row.jd_evidence_excerpt,
      personal_fit_score:
        row.personal_fit_score,
      personal_fit_reason:
        row.personal_fit_reason
    }));

  return {
    recruitment_status: recruitmentStatus,
    coverage_status: coverageStatus,
    candidate_population_summary: {
      job_count: classified.length,
      employer_count: new Set(
        classified
          .map((row: any) => row.employer_name)
          .filter(Boolean)
      ).size,
      population_rule:
        "All active WHUT postings with matching factual job_nature enter title/JD role validation. target_track is not an eligibility gate."
    },
    track_summary: {
      job_count: trackRows.length,
      employer_count: new Set(
        trackRows
          .map((row: any) => row.employer_name)
          .filter(Boolean)
      ).size,
      usage:
        "Weak fallback context only. target_track cannot create JD_CORE, JD_SUPPORT_ONLY, or EXCLUDED_ROLE_CONFLICT."
    },
    role_signal_summary: {
      job_count: roleSignalRows.length,
      employer_count: new Set(
        roleSignalRows
          .map((row: any) => row.employer_name)
          .filter(Boolean)
      ).size
    },
    jd_coverage_count: jdCoverageCount,
    jd_missing_count: jdMissingCount,
    jd_core_count: jdCoreRows.length,
    jd_core_employer_count: jdCoreEmployers.size,
    title_core_only_count:
      titleCoreOnlyRows.length,
    jd_support_only_count:
      jdSupportOnlyRows.length,
    excluded_role_conflict_count:
      excludedCount,
    top_jobs: topJobs,
    matching_policy: {
      role_identity_keywords:
        roleIdentityKeywords(candidate),
      core_keywords: candidate.core_keywords,
      support_keywords:
        candidate.support_keywords,
      exclude_keywords:
        candidate.exclude_keywords,
      rule:
        "JD_CORE requires both role identity in the job title and full-JD core evidence. A core duty inside another role is downgraded to JD_SUPPORT_ONLY. Exclusion wins only when the posting also contains positive role evidence. target_track is weak fallback context only."
    },
    personal_fit_governance:
      "personal_fit_score is downstream context only: it does not create a JD match, confirm recruitment demand, change cycle position, or change upstream opportunity priority."
  };
}
