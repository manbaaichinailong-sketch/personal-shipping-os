$ErrorActionPreference = "Stop"

$uri = "https://scc.whut.edu.cn/mobile.php/Article/getlist"
$schoolId = "b525083d-b83c-4c7e-892f-29909421d961"

$categoryIds = @(
    "f14fd2e7-b52e-e8b4-6c6b-409108523ffa",
    "70838c64-27ef-0aa5-95c1-4b0f0d1dabce",
    "3ff65ef3-6a39-23bd-2858-7d0fbd6ccef9"
)

$headers = @{
    "Accept"     = "application/json, text/plain, */*"
    "Origin"     = "https://scc.whut.edu.cn"
    "Referer"    = "https://scc.whut.edu.cn/"
    "auth"       = "Baisc MTAyNDY6MTAyNDY="
    "User-Agent" = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 Chrome/151 Safari/537.36"
}

foreach ($cateId in $categoryIds) {
    Write-Host ""
    Write-Host "==============================" -ForegroundColor Cyan
    Write-Host "CATEGORY: $cateId" -ForegroundColor Yellow

    $body = @{
        cate_id               = $cateId
        cate_type             = "zidingyi"
        type                  = 1
        page                  = "1"
        size                  = "2"
        login_user_id         = 1
        login_admin_school_code = 10497
        school_id             = $schoolId
        login_admin_school_id = $schoolId
    } | ConvertTo-Json -Compress

    try {
        $response = Invoke-RestMethod `
            -Uri $uri `
            -Method Post `
            -Headers $headers `
            -ContentType "application/json;charset=UTF-8" `
            -Body $body

        $response | ConvertTo-Json -Depth 10
    }
    catch {
        Write-Host "REQUEST FAILED:" -ForegroundColor Red
        Write-Host $_.Exception.Message
    }
}
