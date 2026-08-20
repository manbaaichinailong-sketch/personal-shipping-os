param(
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

$rows = New-Object System.Collections.Generic.List[object]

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

    $r = Invoke-RestMethod `
        -Uri $uri `
        -Method Post `
        -Headers $headers `
        -ContentType "application/json;charset=UTF-8" `
        -Body ([System.Text.Encoding]::UTF8.GetBytes($body)) `
        -TimeoutSec 25

    if ($r.code -ne 0) {
        throw "getlist failed: code=$($r.code) msg=$($r.msg)"
    }

    foreach ($job in $r.data.list) {
        $rows.Add($job)
    }

    if ($r.data.list.Count -lt $PageSize) { break }
    Start-Sleep -Milliseconds 300
}

$standard = $rows | Where-Object {
    $ext = [string]$_.exttype
    $status = [string]$_.status
    $exam = [string]$_.examine

    # Avoid fair-derived / special listing rows. Prefer ordinary active approved jobs.
    ($ext -ne "fair") -and ($status -eq "1") -and ($exam -eq "1") -and $_.job_id
}

Write-Host "Fetched rows: $($rows.Count)" -ForegroundColor Cyan
Write-Host "Standard active candidates: $($standard.Count)" -ForegroundColor Green
Write-Host ""

$standard |
    Select-Object -First 20 `
        @{n="company";e={$_.com_id_name}},
        @{n="job_title";e={$_.work_name}},
        exttype,
        id,
        job_id,
        vid,
        status,
        examine |
    Format-Table -AutoSize

$pick = $standard | Select-Object -First 1

if ($null -eq $pick) {
    Write-Host "NO_STANDARD_JOB_FOUND" -ForegroundColor Red
    exit 1
}

Write-Host ""
Write-Host "PICKED_STANDARD_JOB" -ForegroundColor Green
Write-Host "company=$($pick.com_id_name)"
Write-Host "job_title=$($pick.work_name)"
Write-Host "exttype=$($pick.exttype)"
Write-Host "id=$($pick.id)"
Write-Host "job_id=$($pick.job_id)"
Write-Host "vid=$($pick.vid)"
