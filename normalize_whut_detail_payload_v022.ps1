param(
    [string]$InputCsv = ".\whut_job_candidates_v021_enriched.csv",
    [string]$OutputCsv = ".\whut_job_candidates_v022_enriched.csv",
    [string]$OutputJson = ".\whut_job_candidates_v022_enriched.json"
)

$ErrorActionPreference = "Stop"

if (-not (Test-Path $InputCsv)) {
    throw "Input CSV not found: $InputCsv"
}

# Windows PowerShell 5.1 ConvertFrom-Json treats property names case-insensitively.
# WHUT detail payloads can contain both isdeliver and isDeliver in the same object,
# so ConvertFrom-Json can fail even though the JSON is valid. JavaScriptSerializer
# deserializes to Dictionary[string,object] and preserves these case variants.
Add-Type -AssemblyName System.Web.Extensions
$serializer = New-Object System.Web.Script.Serialization.JavaScriptSerializer
$serializer.MaxJsonLength = [int]::MaxValue
$serializer.RecursionLimit = 300

function Parse-WhutJson([string]$Raw) {
    if ([string]::IsNullOrWhiteSpace($Raw)) { return $null }
    $current = $Raw.Trim()
    if ($current.Length -gt 0 -and [int][char]$current[0] -eq 65279) {
        $current = $current.Substring(1)
    }

    for ($i = 0; $i -lt 4; $i++) {
        $obj = $serializer.DeserializeObject($current)
        if ($obj -is [string]) {
            $current = ([string]$obj).Trim()
            continue
        }
        return $obj
    }
    return $null
}

function Dict-Get($Dict, [string]$Key) {
    if ($null -eq $Dict) { return $null }
    if ($Dict -is [System.Collections.IDictionary]) {
        if ($Dict.Contains($Key)) { return $Dict[$Key] }
    }
    return $null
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

function Get-TagsText($TagsList) {
    if ($null -eq $TagsList) { return "" }
    $titles = New-Object System.Collections.Generic.List[string]
    foreach ($tag in @($TagsList)) {
        $title = [string](Dict-Get $tag "title")
        if (-not [string]::IsNullOrWhiteSpace($title)) { $titles.Add($title) }
    }
    return ($titles -join "、")
}

$rows = Import-Csv $InputCsv
$out = New-Object System.Collections.Generic.List[object]
$success = 0
$failed = 0
$skipped = 0

foreach ($r in $rows) {
    $status = [string]$r.detail_status
    $code = $r.detail_code
    $msg = [string]$r.detail_msg
    $jdHtml = [string]$r.jd_html
    $jdText = [string]$r.jd_text
    $majorEvidence = [string]$r.major_requirement_evidence
    $languageEvidence = [string]$r.language_requirement_evidence
    $detailJobTitle = [string]$r.detail_job_title
    $detailCompany = [string]$r.detail_company
    $detailAddress = [string]$r.detail_address
    $detailBusiness = [string]$r.detail_business
    $detailCategory = [string]$r.detail_category
    $benefits = [string]$r.benefits
    $companySize = [string]$r.company_size
    $professionalListJson = [string]$r.professional_list_json

    if ([string]$r.exttype -eq "fair") {
        $skipped++
    }
    elseif (-not [string]::IsNullOrWhiteSpace([string]$r.detail_raw_payload)) {
        try {
            $root = Parse-WhutJson ([string]$r.detail_raw_payload)
            $code = Dict-Get $root "code"
            $msg = [string](Dict-Get $root "msg")
            $data = Dict-Get $root "data"

            if ($code -eq 0 -and $null -ne $data) {
                $status = "success"
                $success++

                $jobInfo = Dict-Get $data "jobInfo"
                if ($null -ne $jobInfo) {
                    $detailJobTitle = [string](Dict-Get $jobInfo "work_name")
                    $detailCompany = [string](Dict-Get $jobInfo "com_id_name")
                    $detailAddress = [string](Dict-Get $jobInfo "address")
                    $detailBusiness = [string](Dict-Get $jobInfo "business_name")
                    $detailCategory = [string](Dict-Get $jobInfo "dalei_id_name")
                    $jdHtml = [string](Dict-Get $jobInfo "remarks")
                    $jdText = Html-ToText $jdHtml
                    $majorEvidence = Extract-LinesByKeyword $jdText @("专业","航海技术","交通运输","物流","海商法")
                    $languageEvidence = Extract-LinesByKeyword $jdText @("英语","CET","四级","六级","雅思","托福")

                    $detailTags = Dict-Get $jobInfo "tagsList"
                    $detailBenefits = Get-TagsText $detailTags
                    if ([string]::IsNullOrWhiteSpace($benefits) -and -not [string]::IsNullOrWhiteSpace($detailBenefits)) {
                        $benefits = $detailBenefits
                    }
                }

                $comInfo = Dict-Get $data "comInfo"
                if ($null -ne $comInfo) {
                    $detailSize = [string](Dict-Get $comInfo "guimo_id_name")
                    if (-not [string]::IsNullOrWhiteSpace($detailSize)) { $companySize = $detailSize }
                }

                $professionalList = Dict-Get $data "ProfessionalList"
                if ($null -ne $professionalList) {
                    $professionalListJson = $serializer.Serialize($professionalList)
                }
            }
            else {
                $status = "api_error"
                $failed++
            }
        }
        catch {
            $status = "parse_error"
            $msg = $_.Exception.Message
            $failed++
        }
    }
    else {
        $failed++
    }

    $copy = [ordered]@{}
    foreach ($p in $r.PSObject.Properties) { $copy[$p.Name] = $p.Value }
    $copy["detail_status"] = $status
    $copy["detail_code"] = $code
    $copy["detail_msg"] = $msg
    $copy["detail_job_title"] = $detailJobTitle
    $copy["detail_company"] = $detailCompany
    $copy["detail_address"] = $detailAddress
    $copy["detail_business"] = $detailBusiness
    $copy["detail_category"] = $detailCategory
    $copy["jd_html"] = $jdHtml
    $copy["jd_text"] = $jdText
    $copy["major_requirement_evidence"] = $majorEvidence
    $copy["language_requirement_evidence"] = $languageEvidence
    $copy["professional_list_json"] = $professionalListJson
    $copy["benefits"] = $benefits
    $copy["company_size"] = $companySize

    $out.Add([PSCustomObject]$copy)
}

$out | Export-Csv -Path $OutputCsv -NoTypeInformation -Encoding UTF8
$out | ConvertTo-Json -Depth 20 | Set-Content -Path $OutputJson -Encoding UTF8

Write-Host ""
Write-Host "WHUT detail normalization v0.2.2 complete." -ForegroundColor Green
Write-Host "Rows: $($out.Count)"
Write-Host "Detail success: $success" -ForegroundColor Green
Write-Host "Detail failed : $failed" -ForegroundColor $(if ($failed -gt 0) { 'Yellow' } else { 'Green' })
Write-Host "Detail skipped: $skipped" -ForegroundColor Yellow
Write-Host "CSV : $OutputCsv" -ForegroundColor Yellow
Write-Host "JSON: $OutputJson" -ForegroundColor Yellow
Write-Host ""
Write-Host "Parsed detail evidence:" -ForegroundColor Cyan
$out | Where-Object { $_.detail_status -eq "success" } |
    Select-Object company,job_title,detail_code,detail_address,language_requirement_evidence,major_requirement_evidence |
    Format-Table -Wrap -AutoSize
