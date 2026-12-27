param(
    [Parameter(Mandatory = $true)]
    [string]$JobId,
    [int]$Pages = 3,
    [int]$PageSize = 50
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

Write-Host "WHUT list-item inspector v0.1" -ForegroundColor Cyan
Write-Host "Target JobId=$JobId"
Write-Host ""

$found = $null

for ($page = 1; $page -le $Pages; $page++) {
    $body = @{
        page                    = $page
        size                    = "$PageSize"
        type                    = 1
        login_user_id           = 1
        login_admin_school_code = 10497
        school_id               = $schoolId
        login_admin_school_id   = $schoolId
    } | ConvertTo-Json -Compress

    $response = Invoke-RestMethod `
        -Uri $uri `
        -Method POST `
        -Headers $headers `
        -ContentType "application/json;charset=UTF-8" `
        -Body ([System.Text.Encoding]::UTF8.GetBytes($body)) `
        -TimeoutSec 25

    if ($response.code -ne 0) {
        throw "List API failed: code=$($response.code) msg=$($response.msg)"
    }

    foreach ($job in $response.data.list) {
        if ([string]$job.job_id -eq $JobId) {
            $found = $job
            break
        }
    }

    if ($null -ne $found) { break }
    if ($response.data.list.Count -lt $PageSize) { break }
}

if ($null -eq $found) {
    Write-Host "JOB_NOT_FOUND_IN_CURRENT_LIST" -ForegroundColor Red
    exit 2
}

Write-Host "FOUND_CURRENT_LIST_ITEM" -ForegroundColor Green
Write-Host ""

# Show all top-level fields so we can identify the real detail identifier / route metadata.
$props = $found.PSObject.Properties | Sort-Object Name
$props | ForEach-Object {
    [PSCustomObject]@{
        field = $_.Name
        value = if ($null -eq $_.Value) { "<null>" } elseif ($_.Value -is [string] -or $_.Value -is [ValueType]) { [string]$_.Value } else { ($_.Value | ConvertTo-Json -Depth 20 -Compress) }
    }
} | Format-Table -Wrap -AutoSize

Write-Host ""
Write-Host "Likely identifier / route fields:" -ForegroundColor Yellow
$props |
    Where-Object { $_.Name -match '(?i)(^id$|id$|url|link|href|detail|route|work|job|com|school|source)' } |
    ForEach-Object {
        [PSCustomObject]@{
            field = $_.Name
            value = if ($null -eq $_.Value) { "<null>" } else { [string]$_.Value }
        }
    } | Format-Table -AutoSize

$outPath = Join-Path (Get-Location) "whut_job_list_item_$JobId.json"
$found | ConvertTo-Json -Depth 30 | Set-Content -Path $outPath -Encoding UTF8

Write-Host ""
Write-Host "Saved exact list item: $outPath" -ForegroundColor DarkCyan
