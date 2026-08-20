export type JDValidatorCandidate = {
  role_family: string;
  target_track: string;
  core_keywords: string[];
  support_keywords: string[];
  exclude_keywords: string[];
};

type EvidenceClass =
  | "JD_CORE"
  | "TITLE_CORE_ONLY"
  | "JD_SUPPORT_ONLY"
  | "EXCLUDED_ROLE_CONFLICT"
  | "JD_MISSING"
  | "NO_ROLE_EVIDENCE";

const EVIDENCE_ORDER: Record<EvidenceClass, number> = {
  JD_CORE: 1,
  TITLE_CORE_ONLY: 2,
  JD_SUPPORT_ONLY: 3,
  JD_MISSING: 4,
  EXCLUDED_ROLE_CONFLICT: 5,
  NO_ROLE_EVIDENCE: 6
};

function normalizeText(value: unknown) {
  return String(value ?? "").toLowerCase();
}

function htmlToText(html: unknown) {
  let text = String(html ?? "");
  if (!text) return "";

  text = text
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

  return text;
}

function keywordHits(text: string, keywords: string[]) {
  if (!text || !keywords.length) return [] as string[];
  const haystack = normalizeText(text);
  return keywords.filter((keyword) => haystack.includes(normalizeText(keyword)));
}

function redactContactDetails(text: string) {
  return text
    .replace(/\b1[3-9]\d{9}\b/g, "[PHONE_REDACTED]")
    .replace(/[A-Z0-9._%+-]+@[A-Z0-9.-]+\.[A-Z]{2,}/gi, "[EMAIL_REDACTED]")
    .replace(/(?:联系人|contact)[:：]?\s*[\u4e00-\u9fa5A-Za-z·]{2,20}/gi, "[CONTACT_REDACTED]");
}

function evidenceExcerpt(jdText: string, hits: string[]) {
  if (!jdText) return "";

  const lines = jdText
    .split(/[\r\n。；;]+/)
    .map((line) => line.trim())
    .filter(Boolean);

  const hit = hits.find(Boolean);
  let selected = hit
    ? lines.find((line) => normalizeText(line).includes(normalizeText(hit)))
    : lines[0];

  if (!selected) selected = jdText.slice(0, 260);
  selected = redactContactDetails(selected);
  return selected.length > 300 ? `${selected.slice(0, 297)}...` : selected;
}

export async function validateCandidateRecruitmentJD(
  db: any,
  candidate: JDValidatorCandidate,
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
          WHEN s.raw_payload IS NOT NULL AND json_valid(s.raw_payload)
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
        AND p.target_track = ?
        AND p.job_nature = ?
      ORDER BY
        p.on_campus_verified DESC,
        p.school_platform_listed DESC,
        p.publish_time DESC,
        p.employer_name,
        p.job_title
    `)
    .bind(candidate.target_track, jobNature)
    .all();

  const rows = Array.isArray(result?.results) ? result.results : [];

  const classified = rows.map((row: any) => {
    const title = String(row.job_title ?? "");
    const jdText = htmlToText(row.jd_html);
    const jdAvailable = Boolean(jdText);

    const titleCoreHits = keywordHits(title, candidate.core_keywords);
    const jdCoreHits = keywordHits(jdText, candidate.core_keywords);
    const titleSupportHits = keywordHits(title, candidate.support_keywords);
    const jdSupportHits = keywordHits(jdText, candidate.support_keywords);
    const titleExcludeHits = keywordHits(title, candidate.exclude_keywords);
    const jdExcludeHits = keywordHits(jdText, candidate.exclude_keywords);

    const excludeHits = [...new Set([...titleExcludeHits, ...jdExcludeHits])];
    const coreHits = [...new Set([...titleCoreHits, ...jdCoreHits])];
    const supportHits = [...new Set([...titleSupportHits, ...jdSupportHits])];

    let evidenceClass: EvidenceClass = "NO_ROLE_EVIDENCE";

    if (excludeHits.length > 0) {
      evidenceClass = "EXCLUDED_ROLE_CONFLICT";
    } else if (jdCoreHits.length > 0) {
      evidenceClass = "JD_CORE";
    } else if (!jdAvailable) {
      evidenceClass = "JD_MISSING";
    } else if (titleCoreHits.length > 0) {
      evidenceClass = "TITLE_CORE_ONLY";
    } else if (jdSupportHits.length > 0 || titleSupportHits.length > 0) {
      evidenceClass = "JD_SUPPORT_ONLY";
    }

    return {
      ...row,
      jd_available: jdAvailable,
      jd_evidence_class: evidenceClass,
      title_core_hits: titleCoreHits,
      jd_core_hits: jdCoreHits,
      title_support_hits: titleSupportHits,
      jd_support_hits: jdSupportHits,
      title_exclude_hits: titleExcludeHits,
      jd_exclude_hits: jdExcludeHits,
      matched_core_keywords: coreHits,
      matched_support_keywords: supportHits,
      matched_exclude_keywords: excludeHits,
      jd_evidence_excerpt:
        evidenceClass === "JD_CORE" || evidenceClass === "JD_SUPPORT_ONLY"
          ? evidenceExcerpt(jdText, evidenceClass === "JD_CORE" ? jdCoreHits : jdSupportHits)
          : ""
    };
  });

  const usable = classified.filter(
    (row: any) => row.jd_evidence_class !== "EXCLUDED_ROLE_CONFLICT"
  );
  const jdCoreRows = usable.filter((row: any) => row.jd_evidence_class === "JD_CORE");
  const jdCoreEmployers = new Set(jdCoreRows.map((row: any) => row.employer_name).filter(Boolean));
  const titleCoreOnlyRows = usable.filter(
    (row: any) =>
      row.jd_evidence_class === "TITLE_CORE_ONLY" ||
      (row.jd_evidence_class === "JD_MISSING" && row.title_core_hits.length > 0)
  );
  const jdSupportOnlyRows = usable.filter(
    (row: any) => row.jd_evidence_class === "JD_SUPPORT_ONLY"
  );
  const jdCoverageCount = classified.filter((row: any) => row.jd_available).length;
  const jdMissingCount = classified.length - jdCoverageCount;
  const excludedCount = classified.filter(
    (row: any) => row.jd_evidence_class === "EXCLUDED_ROLE_CONFLICT"
  ).length;

  let recruitmentStatus = "NO_RECRUITMENT_EVIDENCE";
  if (jdCoreRows.length >= 2 && jdCoreEmployers.size >= 2) {
    recruitmentStatus = "ROLE_CORE_CONFIRMED";
  } else if (jdCoreRows.length >= 1) {
    recruitmentStatus = "ROLE_CORE_LIMITED";
  } else if (titleCoreOnlyRows.length >= 1 || jdSupportOnlyRows.length >= 1) {
    recruitmentStatus = "ROLE_SUPPORT_ONLY";
  } else if (classified.length >= 1) {
    recruitmentStatus = "TRACK_ONLY";
  }

  let coverageStatus = "NO_JD_COVERAGE";
  if (classified.length > 0 && jdCoverageCount === classified.length) {
    coverageStatus = "COMPLETE_JD_COVERAGE";
  } else if (jdCoverageCount > 0 && jdMissingCount > jdCoverageCount) {
    coverageStatus = "INCOMPLETE_JD_COVERAGE";
  } else if (jdCoverageCount > 0) {
    coverageStatus = "PARTIAL_JD_COVERAGE";
  }

  const topJobs = classified
    .filter((row: any) => row.jd_evidence_class !== "NO_ROLE_EVIDENCE")
    .sort(
      (a: any, b: any) =>
        EVIDENCE_ORDER[a.jd_evidence_class as EvidenceClass] -
        EVIDENCE_ORDER[b.jd_evidence_class as EvidenceClass]
    )
    .slice(0, limitPerFamily)
    .map((row: any) => ({
      source_job_id: row.source_job_id,
      employer_name: row.employer_name,
      job_title: row.job_title,
      city: row.city,
      education: row.education,
      salary_min: row.salary_min,
      salary_max: row.salary_max,
      headcount: row.headcount,
      publish_time: row.publish_time,
      school_platform_listed: row.school_platform_listed,
      on_campus_verified: row.on_campus_verified,
      jd_snapshot_time: row.jd_snapshot_time,
      jd_available: row.jd_available,
      jd_evidence_class: row.jd_evidence_class,
      matched_core_keywords: row.matched_core_keywords,
      matched_support_keywords: row.matched_support_keywords,
      matched_exclude_keywords: row.matched_exclude_keywords,
      jd_evidence_excerpt: row.jd_evidence_excerpt,
      personal_fit_score: row.personal_fit_score,
      personal_fit_reason: row.personal_fit_reason
    }));

  return {
    recruitment_status: recruitmentStatus,
    coverage_status: coverageStatus,
    track_summary: {
      job_count: classified.length,
      employer_count: new Set(classified.map((row: any) => row.employer_name).filter(Boolean)).size
    },
    jd_coverage_count: jdCoverageCount,
    jd_missing_count: jdMissingCount,
    jd_core_count: jdCoreRows.length,
    jd_core_employer_count: jdCoreEmployers.size,
    title_core_only_count: titleCoreOnlyRows.length,
    jd_support_only_count: jdSupportOnlyRows.length,
    excluded_role_conflict_count: excludedCount,
    matching_policy: {
      core_keywords: candidate.core_keywords,
      support_keywords: candidate.support_keywords,
      exclude_keywords: candidate.exclude_keywords,
      rule:
        "Only full-JD core-keyword matches can confirm a Role Family. Title-only core matches and support-only matches cannot confirm it. Exclusion keywords override positive matches."
    },
    top_jobs: topJobs,
    personal_fit_governance:
      "personal_fit_score is downstream context only: it does not create a JD match, confirm recruitment demand, change cycle position, or change upstream opportunity priority."
  };
}
