param(
    [int]$Pages = 20,
    [int]$PageSize = 50,
    [int]$MinScore = 4
)

$ErrorActionPreference = "Stop"

$uri = "https://scc.whut.edu.cn/mobile.php/job/getlist"
$schoolId = "b525083d-b83c-4c7e-892f-29909421d961"

$headers = @{
    "Accept"     = "application/json, text/plain, */*"
    "Origin"     = "https://scc.whut.edu.cn"
    "Referer"    = "https://scc.whut.edu.cn/"
    "auth"       = "Baisc MTAyNDY6MTAyNDY="
    "User-Agent" = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 Chrome/151 Safari/537.36"
}

# Strong shipping/maritime terms in the job title.
$strongTitleTerms = @(
    "航运","海运","船舶","船务","船代","港口","港务","码头",
    "船厂","造船","船级社","船检","海事","集装箱","干散货","油运","租船"
)

# Broader terms can be relevant, but need more context.
$mediumTitleTerms = @(
    "物流","货运","供应链","大宗商品","贸易","运营","调度","报关","单证","外贸"
)

# Employer-name clues. This catches broad titles such as "供应链管培生"
# when the employer itself is clearly maritime/shipping-related.
$companyTerms = @(
    "航运","海运","船舶","船务","船代","港口","港务","码头","船厂","造船",
    "船级社","海事","集装箱","物流","货运",
    "中远海运","招商轮船","招商港口","中国船舶","中船","上港","宁波舟山港","山东港口"
)

# Obvious unrelated-title terms. These do NOT automatically delete a record
# if the employer has a strong maritime signal; they only reduce the score.
$negativeTitleTerms = @(
    "教师","教务","保险","置业顾问","房地产","主播","客服","电话销售",
    "java","前端","后端","算法工程师","c++","pcb","嵌入式","芯片"
)

function Get-UnixDateText($seconds) {
    try {
        if ($null -eq $seconds -or [int64]$seconds -le 0) { return "" }
        return [DateTimeOffset]::FromUnixTimeSeconds([int64]$seconds).ToLocalTime().ToString("yyyy-MM-dd HH:mm:ss")
    }
    catch {
        return ""
    }
}

function Score-Job($job) {
    $title = [string]$job.work_name
    $company = [string]$job.com_id_name

    $score = 0
    $reasons = New-Object System.Collections.Generic.List[string]

    foreach ($term in $strongTitleTerms) {
        if ($title -like "*$term*") {
            $score += 5
            $reasons.Add("岗位:$term")
        }
    }

    foreach ($term in $mediumTitleTerms) {
        if ($title -like "*$term*") {
            $score += 2
            $reasons.Add("岗位广义:$term")
        }
    }

    foreach ($term in $companyTerms) {
        if ($company -like "*$term*") {
            $score += 4
            $reasons.Add("公司:$term")
        }
    }

    foreach ($term in $negativeTitleTerms) {
        if ($title.ToLower() -like "*$($term.ToLower())*") {
            $score -= 4
            $reasons.Add("负向:$term")
        }
    }

    # Small bonus for job categories that look operational/technical rather than generic.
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

$allJobs = New-Object System.Collections.Generic.List[object]

Write-Host "WHUT Job Collector v0.1" -ForegroundColor Cyan
Write-Host "Pages=$Pages  PageSize=$PageSize  MinScore=$MinScore"
Write-Host ""

for ($page = 1; $page -le $Pages; $page++) {
    Write-Host "Fetching page $page / $Pages ..." -ForegroundColor DarkCyan

    $body = @{
        page                    = $page
        size                    = "$PageSize"
        type                    = 1
        login_user_id           = 1
        login_admin_school_code = 10497
        school_id               = $schoolId
        login_admin_school_id   = $schoolId
    } | ConvertTo-Json -Compress

    try {
        $response = Invoke-RestMethod `
            -Uri $uri `
            -Method Post `
            -Headers $headers `
            -ContentType "application/json;charset=UTF-8" `
            -Body $body `
            -TimeoutSec 25

        if ($response.code -ne 0) {
            Write-Warning "API returned code=$($response.code), msg=$($response.msg)"
            continue
        }

        foreach ($job in $response.data.list) {
            $allJobs.Add($job)
        }

        if ($response.data.list.Count -lt $PageSize) {
            Write-Host "Reached end of available results." -ForegroundColor Yellow
            break
        }
    }
    catch {
        Write-Warning "Page $page failed: $($_.Exception.Message)"
    }

    Start-Sleep -Milliseconds 400
}

Write-Host ""
Write-Host "Fetched raw jobs: $($allJobs.Count)" -ForegroundColor Green

# De-duplicate on stable job_id where available, otherwise on company + title.
$seen = @{}
$candidates = New-Object System.Collections.Generic.List[object]

foreach ($job in $allJobs) {
    $key = if ($job.job_id) {
        [string]$job.job_id
    } else {
        "$($job.com_id_name)|$($job.work_name)"
    }

    if ($seen.ContainsKey($key)) { continue }
    $seen[$key] = $true

    $scored = Score-Job $job
    if ($scored.Score -lt $MinScore) { continue }

    $benefits = ""
    if ($job.tagsList) {
        $benefits = (($job.tagsList | ForEach-Object { $_.title }) -join "、")
    }

    $companySize = ""
    if ($job.com_id_info -and $job.com_id_info.guimo_id_name) {
        $companySize = [string]$job.com_id_info.guimo_id_name
    }

    $candidates.Add([PSCustomObject]@{
        relevance_score = $scored.Score
        relevance_reason = $scored.Reason
        publish_time = Get-UnixDateText $job.addtime
        company = [string]$job.com_id_name
        job_title = [string]$job.work_name
        job_category = [string]$job.dalei_id_name
        province = [string]$job.province_id_name
        city = [string]$job.city_id_name
        headcount = [string]$job.person_count
        education = [string]$job.xueli_id_name
        salary_min = $job.salary_floor
        salary_max = $job.salay_ceil
        company_size = $companySize
        benefits = $benefits
        job_id = [string]$job.job_id
        com_id = [string]$job.com_id
        school = [string]$job.school_id_name
        school_platform_listed = 1
        on_campus_verified = 0
    })
}

$sorted = $candidates | Sort-Object `
    @{Expression="relevance_score"; Descending=$true}, `
    @{Expression="publish_time"; Descending=$true}

$csvPath = Join-Path (Get-Location) "whut_job_candidates_v01.csv"
$jsonPath = Join-Path (Get-Location) "whut_job_candidates_v01.json"

$sorted | Export-Csv -Path $csvPath -NoTypeInformation -Encoding UTF8
$sorted | ConvertTo-Json -Depth 8 | Set-Content -Path $jsonPath -Encoding UTF8

Write-Host ""
Write-Host "Candidate jobs: $($candidates.Count)" -ForegroundColor Green
Write-Host "CSV : $csvPath" -ForegroundColor Yellow
Write-Host "JSON: $jsonPath" -ForegroundColor Yellow
Write-Host ""
Write-Host "Top candidates:" -ForegroundColor Cyan

$sorted |
    Select-Object -First 30 relevance_score, company, job_title, city, salary_min, salary_max, relevance_reason |
    Format-Table -AutoSize
