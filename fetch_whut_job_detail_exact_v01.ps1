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

$r = Invoke-RestMethod `
    -Uri $uri `
    -Method POST `
    -Headers $headers `
    -ContentType "application/json;charset=UTF-8" `
    -Body $utf8Body `
    -TimeoutSec 25

Write-Host "code=$($r.code)" -ForegroundColor Yellow
Write-Host "msg=$($r.msg)" -ForegroundColor Yellow
Write-Host "data_present=$($null -ne $r.data)" -ForegroundColor Yellow
Write-Host ""

$json = $r | ConvertTo-Json -Depth 50
Write-Output $json

$outPath = Join-Path (Get-Location) ("whut_job_detail_exact_" + $Id + ".json")
$json | Set-Content -Path $outPath -Encoding UTF8
Write-Host ""
Write-Host "Saved: $outPath" -ForegroundColor Green
