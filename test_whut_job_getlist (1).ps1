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

$payloads = @(
    @{
        name = "type=1"
        body = @{
            page = 1
            size = "2"
            type = 1
            login_user_id = 1
            login_admin_school_code = 10497
            school_id = $schoolId
            login_admin_school_id = $schoolId
        }
    },
    @{
        name = "jobtype=1"
        body = @{
            page = 1
            size = "2"
            jobtype = 1
            login_user_id = 1
            login_admin_school_code = 10497
            school_id = $schoolId
            login_admin_school_id = $schoolId
        }
    }
)

foreach ($p in $payloads) {
    Write-Host ""
    Write-Host "==============================" -ForegroundColor Cyan
    Write-Host "TEST: $($p.name)" -ForegroundColor Yellow

    $json = $p.body | ConvertTo-Json -Compress

    try {
        $response = Invoke-RestMethod `
            -Uri $uri `
            -Method Post `
            -Headers $headers `
            -ContentType "application/json;charset=UTF-8" `
            -Body $json `
            -TimeoutSec 20

        $response | ConvertTo-Json -Depth 12
        break
    }
    catch {
        Write-Host "REQUEST FAILED:" -ForegroundColor Red
        Write-Host $_.Exception.Message
    }
}
