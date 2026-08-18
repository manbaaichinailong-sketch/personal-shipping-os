param(
    [string]$InputCsv = ".\whut_job_candidates_v01.csv"
)

$ErrorActionPreference = "Stop"

if (-not (Test-Path $InputCsv)) {
    throw "Input file not found: $InputCsv"
}

$rows = Import-Csv $InputCsv

$priorityCities = @(
    "上海市","上海","宁波市","宁波","青岛市","青岛",
    "武汉市","武汉","广州市","广州","舟山市","舟山",
    "天津市","天津","市辖区"
)

function Classify-Track($row) {
    $title = [string]$row.job_title
    $company = [string]$row.company

    $isShippingCompany = $company -match "航运|海运|船务|船舶管理|中远海运|中谷海运|轮船|航运经纪"
    $isShipyardCompany = $company -match "修造船|造船|船厂|船舶工业|海洋工程|海工|中船|中国船舶"
    $isPortCompany = $company -match "港口|港务|码头|港集团|舟山港|天津港|上港"

    # 1. Shore-based crew / vessel management
    if ($title -match "船员操作|船员管理|船员调度|船员主管|船员运营|船员招聘|船舶管理" -and
        $title -notmatch "三副|三管轮|驾驶员|轮机员|实习三副|实习三管轮") {
        return "船舶管理岸基"
    }

    # 2. Explicit tug/harbor craft
    if ($title -match "拖轮") {
        return "港作船/拖轮岗位"
    }

    # 3. Generic port-company onboard jobs, exact craft unknown
    if (($title -match "^船舶驾驶员$|^船舶轮机员$") -and $isPortCompany) {
        return "港口船舶岗位（船型待核验）"
    }

    # 4. Clearly oceangoing / shipboard
    if ($title -match "三副|三管轮|实习三副|实习三管轮|实习电子电气员|值班水手|值班机工") {
        return "远洋船上岗位"
    }

    # 5. Core shipping operations / commercial
    if (
        $title -match "租船|Chartering|航线运营|航运运营|航运调度|航运管理|船舶运营|海运经理|海运商务|船务操作|集装箱管理" -or
        ($isShippingCompany -and $title -match "商务管理|商务|外贸市场商务|市场商务|经营|管培生")
    ) {
        return "航运运营/经营"
    }

    # 6. Port operations/business
    if (
        $title -match "码头运营|港口运营|港口业务|交通运输管理|现场调度|港务|港口" -or
        ($isPortCompany -and $title -match "运营|调度|业务")
    ) {
        return "港口运营/业务"
    }

    # 7. Shipping agency / documentation
    if ($title -match "船代|代理|报关|单证") {
        return "船代/船务操作"
    }

    # 8. Shipyard supply chain / procurement
    if ($isShipyardCompany -and $title -match "采购|供应链|物资|供应商") {
        return "船厂供应链/采购"
    }

    # 9. Shipyard / offshore project & commercial management
    if ($isShipyardCompany -and $title -match "项目管理|项目经理|商务|经营|合同|市场") {
        return "船厂/海工经营项目"
    }

    # 10. Class / survey
    if ($title -match "船舶检验|船检|监理|验船") {
        return "船级社/检验"
    }

    # 11. Shipyard production
    if ($isShipyardCompany -and $title -match "船舶生产管理|生产管理") {
        return "船厂生产管理"
    }

    # 12. Design / technical
    if ($title -match "船舶设计|船体|轮机设计|电气设计|舾装设计|技术设计|船舶电气工程师|助理研究员") {
        return "船舶设计/技术"
    }

    # 13. Logistics / supply chain outside shipyard
    if ($title -match "物流|货运|国际物流|供应链") {
        return "物流/供应链"
    }

    return "其他相关"
}

function Get-JobNature($track) {
    switch ($track) {
        "远洋船上岗位" { return "shipboard_oceangoing" }
        "港作船/拖轮岗位" { return "shipboard_port_tug" }
        "港口船舶岗位（船型待核验）" { return "shipboard_port_unknown" }
        "船舶设计/技术" { return "technical_design" }
        default { return "shore_based" }
    }
}

function Get-PersonalFit($row, $track) {
    $score = 50
    $reasons = New-Object System.Collections.Generic.List[string]

    $company = [string]$row.company
    $city = [string]$row.city
    $education = [string]$row.education

    $salaryMin = 0
    $salaryMax = 0
    [void][int]::TryParse([string]$row.salary_min, [ref]$salaryMin)
    [void][int]::TryParse([string]$row.salary_max, [ref]$salaryMax)

    switch ($track) {
        "航运运营/经营" {
            $score += 36
            $reasons.Add("核心目标:航运运营/经营")
        }
        "港口运营/业务" {
            $score += 30
            $reasons.Add("核心目标:港口运营/业务")
        }
        "船代/船务操作" {
            $score += 30
            $reasons.Add("核心目标:船代/船务操作")
        }
        "船舶管理岸基" {
            $score += 30
            $reasons.Add("核心目标:船舶管理岸基")
        }
        "船厂供应链/采购" {
            $score += 30
            $reasons.Add("核心目标:船厂供应链/采购")
        }
        "船厂/海工经营项目" {
            $score += 28
            $reasons.Add("核心目标:船厂经营/项目")
        }
        "船级社/检验" {
            $score += 24
            $reasons.Add("重点方向:船级社/检验")
        }
        "船厂生产管理" {
            $score += 18
            $reasons.Add("相邻方向:船厂生产管理")
        }
        "物流/供应链" {
            $score += 14
            $reasons.Add("相邻方向:物流/供应链")
        }
        "船舶设计/技术" {
            $score -= 18
            $reasons.Add("专业匹配风险:偏船舶设计技术")
        }
        "港作船/拖轮岗位" {
            $score -= 20
            $reasons.Add("船上岗位:港作拖轮，非岸基主线")
        }
        "港口船舶岗位（船型待核验）" {
            $score -= 28
            $reasons.Add("船上岗位:港口所属船舶，具体船型待核验")
        }
        "远洋船上岗位" {
            $score -= 55
            $reasons.Add("当前主线不符:远洋船上岗位")
        }
    }

    if ($priorityCities -contains $city) {
        $score += 8
        $reasons.Add("目标城市")
    }

    if ($education -match "本科") {
        $score += 3
        $reasons.Add("学历门槛可匹配")
    }

    if ($salaryMin -gt 0 -and $salaryMax -gt 0) {
        if ($salaryMax -ge 7000 -and $salaryMin -le 11000) {
            $score += 5
            $reasons.Add("薪资区间与目标有交集")
        }
    }

    if ($company -match "中远海运|招商|港务|港口|船级社|中国船舶|中船|海洋工程|中谷海运") {
        $score += 6
        $reasons.Add("平台/行业资源加分")
    }

    if ($score -gt 100) { $score = 100 }
    if ($score -lt 0) { $score = 0 }

    [PSCustomObject]@{
        Score = $score
        Reason = ($reasons -join " | ")
    }
}

function Get-Recommendation($score, $nature) {
    switch ($nature) {
        "shipboard_oceangoing" { return "市场样本-远洋船上" }
        "shipboard_port_tug" { return "低优先级-港作船" }
        "shipboard_port_unknown" { return "待核验-港口船舶" }
    }

    if ($score -ge 85) { return "A-重点关注" }
    elseif ($score -ge 70) { return "B-值得跟踪" }
    elseif ($score -ge 55) { return "C-相邻方向" }
    else { return "D-低优先级" }
}

$result = foreach ($row in $rows) {
    $track = Classify-Track $row
    $nature = Get-JobNature $track
    $fit = Get-PersonalFit $row $track

    [PSCustomObject]@{
        market_relevance_score = $row.relevance_score
        personal_fit_score = $fit.Score
        recommendation = Get-Recommendation $fit.Score $nature
        target_track = $track
        job_nature = $nature
        company = $row.company
        job_title = $row.job_title
        city = $row.city
        salary_min = $row.salary_min
        salary_max = $row.salary_max
        education = $row.education
        headcount = $row.headcount
        company_size = $row.company_size
        benefits = $row.benefits
        publish_time = $row.publish_time
        market_reason = $row.relevance_reason
        personal_fit_reason = $fit.Reason
        job_id = $row.job_id
        com_id = $row.com_id
        school = $row.school
        school_platform_listed = $row.school_platform_listed
        on_campus_verified = $row.on_campus_verified
    }
}

$sorted = $result | Sort-Object `
    @{Expression="personal_fit_score"; Descending=$true}, `
    @{Expression="market_relevance_score"; Descending=$true}, `
    @{Expression="publish_time"; Descending=$true}

$outCsv = ".\whut_job_candidates_v022_scored.csv"
$outJson = ".\whut_job_candidates_v022_scored.json"

$sorted | Export-Csv $outCsv -NoTypeInformation -Encoding UTF8
$sorted | ConvertTo-Json -Depth 8 | Set-Content $outJson -Encoding UTF8

Write-Host ""
Write-Host "WHUT Job Scorer v0.2.2 complete" -ForegroundColor Cyan
Write-Host "Rows: $($sorted.Count)"
Write-Host "CSV : $outCsv" -ForegroundColor Yellow
Write-Host "JSON: $outJson" -ForegroundColor Yellow
Write-Host ""

Write-Host "Top personal-fit shore-based roles:" -ForegroundColor Green
$sorted |
    Where-Object { $_.job_nature -eq "shore_based" } |
    Select-Object -First 35 personal_fit_score, recommendation, target_track, company, job_title, city, salary_min, salary_max |
    Format-Table -AutoSize

Write-Host ""
Write-Host "Port tug / harbor craft roles:" -ForegroundColor DarkYellow
$sorted |
    Where-Object { $_.job_nature -eq "shipboard_port_tug" } |
    Select-Object personal_fit_score, company, job_title, city, salary_min, salary_max |
    Format-Table -AutoSize

Write-Host ""
Write-Host "Port-company onboard roles, craft unknown:" -ForegroundColor DarkYellow
$sorted |
    Where-Object { $_.job_nature -eq "shipboard_port_unknown" } |
    Select-Object personal_fit_score, company, job_title, city, salary_min, salary_max |
    Format-Table -AutoSize

Write-Host ""
Write-Host "Oceangoing shipboard roles retained as market samples:" -ForegroundColor DarkYellow
$sorted |
    Where-Object { $_.job_nature -eq "shipboard_oceangoing" } |
    Select-Object personal_fit_score, company, job_title, city, salary_min, salary_max |
    Format-Table -AutoSize
