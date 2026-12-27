param(
    [Parameter(Mandatory = $true)]
    [string]$Id
)

$ErrorActionPreference = "Stop"

$uri = "https://scc.whut.edu.cn/mobile.php/job/detail"
$schoolId = "b525083d-b83c-4c7e-892f-29909421d961"

$headers = @{
    "Accept"     = "application/json, text/plain, */*"
    "Origin"     = "https://scc.whut.edu.cn"
    "Referer"    = "https://scc.whut.edu.cn/"
    "auth"       = "Baisc MTAyNDY6MTAyNDY="
    "User-Agent" = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 Chrome/151 Safari/537.36"
}

function Normalize-ApiResponse([object]$value) {
    $current = $value
    for ($i = 0; $i -lt 3; $i++) {
        if ($current -isnot [string]) { break }
        $text = ([string]$current).Trim()
        if ([string]::IsNullOrWhiteSpace($text)) { break }
        try {
            $current = $text | ConvertFrom-Json
        }
        catch {
            break
        }
    }
    return $current
}

$bodyObj = @{
    id                      = $Id
    login_user_id           = 1
    login_admin_school_code = 10497
    school_id               = $schoolId
    login_admin_school_id   = $schoolId
}

$bodyJson = $bodyObj | ConvertTo-Json -Compress
$utf8Body = [System.Text.Encoding]::UTF8.GetBytes($bodyJson)

Write-Host "WHUT exact job detail fetch" -ForegroundColor Cyan
Write-Host "endpoint=/mobile.php/job/detail"
Write-Host "id=$Id"
Write-Host ""

$raw = Invoke-RestMethod `
    -Uri $uri `
    -Method POST `
    -Headers $headers `
    -ContentType "application/json;charset=UTF-8" `
    -Body $utf8Body `
    -TimeoutSec 25

$r = Normalize-ApiResponse $raw

Write-Host "code=$($r.code)" -ForegroundColor Yellow
Write-Host "msg=$($r.msg)" -ForegroundColor Yellow
Write-Host "data_present=$($null -ne $r.data)" -ForegroundColor Yellow

if ($r.code -eq 0 -and $null -ne $r.data) {
    $job = $r.data.jobInfo
    Write-Host "company=$($job.com_id_name)" -ForegroundColor Green
    Write-Host "job_title=$($job.work_name)" -ForegroundColor Green
    Write-Host "address=$($job.address)"
    Write-Host "remarks_present=$(-not [string]::IsNullOrWhiteSpace([string]$job.remarks))"
}
Write-Host ""

$json = $r | ConvertTo-Json -Depth 60
Write-Output $json

$outPath = Join-Path (Get-Location) ("whut_job_detail_exact_" + $Id + ".json")
$json | Set-Content -Path $outPath -Encoding UTF8
Write-Host ""
Write-Host "Saved: $outPath" -ForegroundColor Green
