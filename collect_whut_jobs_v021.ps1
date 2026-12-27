param(
    [int]$Pages = 20,
    [int]$PageSize = 50,
    [int]$MinScore = 4,
    [int]$DetailDelayMs = 250
)

$ErrorActionPreference = "Stop"

$listUri = "https://scc.whut.edu.cn/mobile.php/job/getlist"
$detailUri = "https://scc.whut.edu.cn/mobile.php/job/detail"
$schoolId = "b525083d-b83c-4c7e-892f-29909421d961"

$headers = @{
    "Accept"     = "application/json, text/plain, */*"
    "Origin"     = "https://scc.whut.edu.cn"
    "Referer"    = "https://scc.whut.edu.cn/"
    "auth"       = "Baisc MTAyNDY6MTAyNDY="
    "User-Agent" = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 Chrome/151 Safari/537.36"
}

$strongTitleTerms = @(
    "航运","海运","船舶","船务","船代","港口","港务","码头",
    "船厂","造船","船级社","船检","海事","集装箱","干散货","油运","租船"
)
$mediumTitleTerms = @("物流","货运","供应链","大宗商品","贸易","运营","调度","报关","单证","外贸")
$companyTerms = @(
    "航运","海运","船舶","船务","船代","港口","港务","码头","船厂","造船",
    "船级社","海事","集装箱","物流","货运","中远海运","招商轮船","招商港口",
    "中国船舶","中船","上港","宁波舟山港","山东港口"
)
$negativeTitleTerms = @(
    "教师","教务","保险","置业顾问","房地产","主播","客服","电话销售",
    "java","前端","后端","算法工程师","c++","pcb","嵌入式","芯片"
)

function Parse-JsonValue([object]$Value) {
    $current = $Value
    for ($i = 0; $i -lt 6; $i++) {
        if ($null -eq $current) { return $null }
        if ($current -isnot [string]) { return $current }

        $text = ([string]$current).Trim()
        if ([string]::IsNullOrWhiteSpace($text)) { return $current }
        if ($text.Length -gt 0 -and [int][char]$text[0] -eq 65279) {
            $text = $text.Substring(1)
        }

        try {
            $current = ConvertFrom-Json -InputObject $text -ErrorAction Stop
        }
        catch {
            return $current
        }
    }
    return $current
}

function Invoke-WhutJsonPost([string]$Uri, [hashtable]$BodyObject, [int]$TimeoutSec = 30) {
    $bodyJson = $BodyObject | ConvertTo-Json -Compress
    $response = Invoke-WebRequest `
        -UseBasicParsing `
        -Uri $Uri `
        -Method POST `
        -Headers $headers `
        -ContentType "application/json;charset=UTF-8" `
        -Body ([System.Text.Encoding]::UTF8.GetBytes($bodyJson)) `
        -TimeoutSec $TimeoutSec

    $rawContent = [string]$response.Content
    $parsed = Parse-JsonValue $rawContent

    return [PSCustomObject]@{
        Parsed = $parsed
        Raw = $rawContent
        HttpStatus = [int]$response.StatusCode
    }
}

function Get-UnixDateText($seconds) {
    try {
        if ($null -eq $seconds -or [int64]$seconds -le 0) { return "" }
        return [DateTimeOffset]::FromUnixTimeSeconds([int64]$seconds).ToLocalTime().ToString("yyyy-MM-dd HH:mm:ss")
    }
    catch { return "" }
}

function Score-Job($job) {
    $title = [string]$job.work_name
    $company = [string]$job.com_id_name
    $score = 0
    $reasons = New-Object System.Collections.Generic.List[string]

    foreach ($term in $strongTitleTerms) {
        if ($title -like "*$term*") { $score += 5; $reasons.Add("岗位:$term") }
    }
    foreach ($term in $mediumTitleTerms) {
        if ($title -like "*$term*") { $score += 2; $reasons.Add("岗位广义:$term") }
    }
    foreach ($term in $companyTerms) {
        if ($company -like "*$term*") { $score += 4; $reasons.Add("公司:$term") }
    }
    foreach ($term in $negativeTitleTerms) {
        if ($title.ToLowerInvariant() -like "*$($term.ToLowerInvariant())*") {
            $score -= 4
            $reasons.Add("负向:$term")
        }
    }

    $category = [string]$job.dalei_id_name
    if ($category -match "物流|运输|交通|贸易|经营|管理|技术") {
        $score += 1
        $reasons.Add("类别:$category")
    }

    return [PSCustomObject]@{
        Score = $score
        Reason = ($reasons -join " | ")
    }
}

function Test-DetailEligible($job) {
    return (([string]$job.exttype).Trim().ToLowerInvariant() -ne "fair")
}

function Html-ToText([string]$html) {
    if ([string]::IsNullOrWhiteSpace($html)) { return "" }
    $text = $html
    $text = [regex]::Replace($text, '(?i)<br\s*/?>', "`n")
    $text = [regex]::Replace($text, '(?i)</p\s*>', "`n")
    $text = [regex]::Replace($text, '<[^>]+>', ' ')
    $text = [System.Net.WebUtility]::HtmlDecode($text)
    $text = [regex]::Replace($text, '[\t ]+', ' ')
    $text = [regex]::Replace($text, '(\r?\n\s*){2,}', "`n")
    return $text.Trim()
}

function Extract-LinesByKeyword([string]$text, [string[]]$keywords) {
    if ([string]::IsNullOrWhiteSpace($text)) { return "" }
    $pieces = [regex]::Split($text, "[`r`n。；;]+")
    $hits = New-Object System.Collections.Generic.List[string]
    foreach ($piece in $pieces) {
        $p = $piece.Trim()
        if ([string]::IsNullOrWhiteSpace($p)) { continue }
        foreach ($k in $keywords) {
            if ($p -match [regex]::Escape($k)) {
                if (-not $hits.Contains($p)) { $hits.Add($p) }
                break
            }
        }
    }
    return ($hits -join " | ")
}

function Fetch-Detail([string]$detailId) {
    if ([string]::IsNullOrWhiteSpace($detailId)) {
        return [PSCustomObject]@{ Status="missing_detail_id"; Code=$null; Msg="list row has no id"; Data=$null; Raw=""; HttpStatus=$null }
    }

    try {
        $wire = Invoke-WhutJsonPost -Uri $detailUri -TimeoutSec 30 -BodyObject @{
            id                      = $detailId
            login_user_id           = 1
            login_admin_school_code = 10497
            school_id               = $schoolId
            login_admin_school_id   = $schoolId
        }
        $r = $wire.Parsed

        if ($null -ne $r -and $r.code -eq 0 -and $null -ne $r.data) {
            return [PSCustomObject]@{
                Status="success"; Code=$r.code; Msg=[string]$r.msg; Data=$r.data;
                Raw=$wire.Raw; HttpStatus=$wire.HttpStatus
            }
        }

        $typeName = if ($null -eq $r) { "null" } else { $r.GetType().FullName }
        return [PSCustomObject]@{
            Status="api_error"; Code=$r.code; Msg=[string]$r.msg; Data=$r.data;
            Raw=$wire.Raw; HttpStatus=$wire.HttpStatus; ParsedType=$typeName
        }
    }
    catch {
        return [PSCustomObject]@{
            Status="request_error"; Code=$null; Msg=$_.Exception.Message; Data=$null; Raw=""; HttpStatus=$null
        }
    }
}

$allJobs = New-Object System.Collections.Generic.List[object]

Write-Host "WHUT Job Collector v0.2.1 - list + deterministic full JD parsing" -ForegroundColor Cyan
Write-Host "Pages=$Pages  PageSize=$PageSize  MinScore=$MinScore"
Write-Host ""

for ($page = 1; $page -le $Pages; $page++) {
    Write-Host "Fetching list page $page / $Pages ..." -ForegroundColor DarkCyan
    try {
        $wire = Invoke-WhutJsonPost -Uri $listUri -TimeoutSec 25 -BodyObject @{
            page                    = $page
            size                    = "$PageSize"
            jobtype                 = 1
            login_user_id           = 1
            login_admin_school_code = 10497
            school_id               = $schoolId
            login_admin_school_id   = $schoolId
        }
        $response = $wire.Parsed

        if ($null -eq $response -or $response.code -ne 0) {
            Write-Warning "getlist returned code=$($response.code), msg=$($response.msg)"
            continue
        }

        foreach ($job in $response.data.list) { $allJobs.Add($job) }
        if ($response.data.list.Count -lt $PageSize) { break }
    }
    catch {
        Write-Warning "Page $page failed: $($_.Exception.Message)"
    }

    Start-Sleep -Milliseconds 350
}

Write-Host ""
Write-Host "Fetched raw list rows: $($allJobs.Count)" -ForegroundColor Green

$seen = @{}
$candidateRows = New-Object System.Collections.Generic.List[object]
foreach ($job in $allJobs) {
    $key = if ($job.job_id) { [string]$job.job_id } else { "$($job.com_id_name)|$($job.work_name)" }
    if ($seen.ContainsKey($key)) { continue }
    $seen[$key] = $true

    $scored = Score-Job $job
    if ($scored.Score -lt $MinScore) { continue }

    $candidateRows.Add([PSCustomObject]@{
        Job=$job
        Score=$scored.Score
        Reason=$scored.Reason
        DetailEligible=(Test-DetailEligible $job)
    })
}

$eligibleCount = @($candidateRows | Where-Object { $_.DetailEligible }).Count
$fairSkipped = @($candidateRows | Where-Object { -not $_.DetailEligible }).Count

Write-Host "Relevant candidates: $($candidateRows.Count)" -ForegroundColor Green
Write-Host "Detail-eligible candidates: $eligibleCount" -ForegroundColor Green
Write-Host "Fair/special rows kept as summary-only: $fairSkipped" -ForegroundColor Yellow
Write-Host ""

$results = New-Object System.Collections.Generic.List[object]
$detailSuccess = 0
$detailFailed = 0
$detailSkipped = 0
$index = 0

foreach ($entry in $candidateRows) {
    $index++
    $job = $entry.Job
    $detailId = [string]$job.id

    if ($entry.DetailEligible) {
        Write-Host "[$index/$($candidateRows.Count)] Detail: $($job.com_id_name) / $($job.work_name)" -ForegroundColor DarkCyan
        $detail = Fetch-Detail $detailId
        if ($detail.Status -eq "success") { $detailSuccess++ } else { $detailFailed++ }
    }
    else {
        Write-Host "[$index/$($candidateRows.Count)] Summary only (fair): $($job.com_id_name) / $($job.work_name)" -ForegroundColor DarkYellow
        $detail = [PSCustomObject]@{
            Status="unsupported_fair_detail"
            Code=$null
            Msg="fair row is not sent to /mobile.php/job/detail"
            Data=$null
            Raw=""
            HttpStatus=$null
        }
        $detailSkipped++
    }

    $d = $detail.Data
    $jobInfo = if ($null -ne $d -and $null -ne $d.jobInfo) { $d.jobInfo } else { $null }

    $benefits = ""
    if ($job.tagsList) { $benefits = (($job.tagsList | ForEach-Object { $_.title }) -join "、") }
    if ([string]::IsNullOrWhiteSpace($benefits) -and $null -ne $jobInfo -and $jobInfo.tagsList) {
        $benefits = (($jobInfo.tagsList | ForEach-Object { $_.title }) -join "、")
    }

    $companySize = ""
    if ($job.com_id_info -and $job.com_id_info.guimo_id_name) { $companySize = [string]$job.com_id_info.guimo_id_name }
    if ([string]::IsNullOrWhiteSpace($companySize) -and $null -ne $d -and $d.comInfo -and $d.comInfo.guimo_id_name) {
        $companySize = [string]$d.comInfo.guimo_id_name
    }

    $jdHtml = if ($null -ne $jobInfo) { [string]$jobInfo.remarks } else { "" }
    $jdText = Html-ToText $jdHtml
    $majorRequirement = Extract-LinesByKeyword $jdText @("专业","航海技术","交通运输","物流","海商法")
    $languageRequirement = Extract-LinesByKeyword $jdText @("英语","CET","四级","六级","雅思","托福")

    $professionalListJson = ""
    if ($null -ne $d -and $null -ne $d.ProfessionalList) {
        try { $professionalListJson = $d.ProfessionalList | ConvertTo-Json -Depth 20 -Compress } catch {}
    }

    $results.Add([PSCustomObject]@{
        relevance_score       = $entry.Score
        relevance_reason      = $entry.Reason
        publish_time          = Get-UnixDateText $job.addtime
        company               = [string]$job.com_id_name
        job_title             = [string]$job.work_name
        job_category          = [string]$job.dalei_id_name
        province              = [string]$job.province_id_name
        city                  = [string]$job.city_id_name
        headcount             = [string]$job.person_count
        education             = [string]$job.xueli_id_name
        salary_min            = $job.salary_floor
        salary_max            = $job.salay_ceil
        company_size          = $companySize
        benefits              = $benefits
        detail_id             = $detailId
        job_id                = [string]$job.job_id
        com_id                = [string]$job.com_id
        exttype               = [string]$job.exttype
        school                = [string]$job.school_id_name
        school_platform_listed = 1
        on_campus_verified    = 0
        detail_status         = $detail.Status
        detail_code           = $detail.Code
        detail_msg            = $detail.Msg
        detail_http_status    = $detail.HttpStatus
        detail_job_title      = if ($null -ne $jobInfo) { [string]$jobInfo.work_name } else { "" }
        detail_company        = if ($null -ne $jobInfo) { [string]$jobInfo.com_id_name } else { "" }
        detail_address        = if ($null -ne $jobInfo) { [string]$jobInfo.address } else { "" }
        detail_business       = if ($null -ne $jobInfo) { [string]$jobInfo.business_name } else { "" }
        detail_category       = if ($null -ne $jobInfo) { [string]$jobInfo.dalei_id_name } else { "" }
        jd_html               = $jdHtml
        jd_text               = $jdText
        major_requirement_evidence = $majorRequirement
        language_requirement_evidence = $languageRequirement
        professional_list_json = $professionalListJson
        detail_raw_payload    = $detail.Raw
    })

    if ($entry.DetailEligible -and $DetailDelayMs -gt 0) { Start-Sleep -Milliseconds $DetailDelayMs }
}

$sorted = $results | Sort-Object @{Expression="relevance_score";Descending=$true}, @{Expression="publish_time";Descending=$true}
$csvPath = Join-Path (Get-Location) "whut_job_candidates_v021_enriched.csv"
$jsonPath = Join-Path (Get-Location) "whut_job_candidates_v021_enriched.json"

$sorted | Export-Csv -Path $csvPath -NoTypeInformation -Encoding UTF8
$sorted | ConvertTo-Json -Depth 20 | Set-Content -Path $jsonPath -Encoding UTF8

Write-Host ""
Write-Host "Collector V0.2.1 complete." -ForegroundColor Green
Write-Host "Candidates: $($results.Count)"
Write-Host "Detail eligible: $eligibleCount"
Write-Host "Detail success: $detailSuccess" -ForegroundColor Green
Write-Host "Detail failed : $detailFailed" -ForegroundColor $(if ($detailFailed -gt 0) { 'Yellow' } else { 'Green' })
Write-Host "Detail skipped: $detailSkipped" -ForegroundColor Yellow
Write-Host "CSV : $csvPath" -ForegroundColor Yellow
Write-Host "JSON: $jsonPath" -ForegroundColor Yellow
Write-Host ""
Write-Host "Top enriched candidates:" -ForegroundColor Cyan
$sorted | Select-Object -First 20 relevance_score, company, job_title, city, exttype, detail_status, detail_code, language_requirement_evidence | Format-Table -Wrap -AutoSize
