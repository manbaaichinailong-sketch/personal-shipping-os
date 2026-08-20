param(
    [Parameter(Mandatory = $true)]
    [string]$JobId
)

$ErrorActionPreference = "Stop"

$base = "https://scc.whut.edu.cn"
$schoolId = "b525083d-b83c-4c7e-892f-29909421d961"

$headers = @{
    "Accept"     = "application/json, text/plain, */*"
    "Origin"     = "https://scc.whut.edu.cn"
    "Referer"    = "https://scc.whut.edu.cn/"
    "auth"       = "Baisc MTAyNDY6MTAyNDY="
    "User-Agent" = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 Chrome/151 Safari/537.36"
}

# Read-only endpoint candidates only. We first discover the actual detail endpoint/shape,
# then wire the confirmed shape into Collector V0.2.
$candidates = @(
    "/mobile.php/job/getdetail",
    "/mobile.php/job/getinfo",
    "/mobile.php/job/getone",
    "/mobile.php/job/detail"
)

# The list endpoint requires login_user_id. The first probe showed the detail candidates
# also reject requests without it, so every serious shape now includes the same school/login context.
$common = @{
    login_user_id = 1
    login_admin_school_code = 10497
    school_id = $schoolId
    login_admin_school_id = $schoolId
}

$bodyShapes = @(
    @{
        job_id = $JobId
        login_user_id = 1
        login_admin_school_code = 10497
        school_id = $schoolId
        login_admin_school_id = $schoolId
    },
    @{
        id = $JobId
        login_user_id = 1
        login_admin_school_code = 10497
        school_id = $schoolId
        login_admin_school_id = $schoolId
    },
    @{ job_id = $JobId; login_user_id = 1 },
    @{ id = $JobId; login_user_id = 1 }
)

function Get-Preview([object]$obj) {
    try {
        $json = $obj | ConvertTo-Json -Depth 30 -Compress
        if ($json.Length -gt 2000) { return $json.Substring(0,2000) + "..." }
        return $json
    }
    catch {
        return [string]$obj
    }
}

function Get-Richness([object]$obj) {
    try {
        if ($null -eq $obj) { return 0 }
        $json = $obj | ConvertTo-Json -Depth 30 -Compress
        $score = [Math]::Min([int]($json.Length / 500), 20)
        foreach ($term in @(
            "岗位职责","任职要求","职位描述","工作内容","专业","英语","四级","六级",
            "description","requirement","content","work_content","work_requirement","major"
        )) {
            if ($json -match [Regex]::Escape($term)) { $score += 5 }
        }
        return $score
    }
    catch { return 0 }
}

function Test-ApiSuccess([object]$r) {
    if ($null -eq $r) { return $false }

    # WHUT API often returns HTTP 200 even for application-level errors.
    # Only code=0 with non-null data counts as a working detail response.
    if ($null -ne $r.PSObject.Properties['code']) {
        if ([int]$r.code -ne 0) { return $false }
        if ($null -eq $r.data) { return $false }
    }

    return $true
}

function Add-Result(
    [string]$endpoint,
    [string]$method,
    [string]$body,
    [object]$response,
    [string]$transportError = ""
) {
    if ($transportError) {
        return [PSCustomObject]@{
            endpoint = $endpoint
            method = $method
            ok = $false
            api_code = $null
            api_msg = $transportError
            richness = 0
            body = $body
            preview = $transportError
        }
    }

    $apiCode = if ($null -ne $response.PSObject.Properties['code']) { $response.code } else { $null }
    $apiMsg = if ($null -ne $response.PSObject.Properties['msg']) { [string]$response.msg } else { "" }
    $ok = Test-ApiSuccess $response

    return [PSCustomObject]@{
        endpoint = $endpoint
        method = $method
        ok = $ok
        api_code = $apiCode
        api_msg = $apiMsg
        richness = if ($ok) { Get-Richness $response } else { 0 }
        body = $body
        preview = Get-Preview $response
    }
}

$results = New-Object System.Collections.Generic.List[object]

Write-Host "WHUT job detail endpoint probe v0.2" -ForegroundColor Cyan
Write-Host "JobId=$JobId"
Write-Host ""

foreach ($path in $candidates) {
    $uri = "$base$path"

    foreach ($shape in $bodyShapes) {
        $shapeJson = $shape | ConvertTo-Json -Compress

        # POST JSON
        try {
            $r = Invoke-RestMethod `
                -Uri $uri `
                -Method POST `
                -Headers $headers `
                -ContentType "application/json;charset=UTF-8" `
                -Body ([System.Text.Encoding]::UTF8.GetBytes($shapeJson)) `
                -TimeoutSec 12

            $results.Add((Add-Result -endpoint $path -method "POST" -body $shapeJson -response $r))
        }
        catch {
            $results.Add((Add-Result -endpoint $path -method "POST" -body $shapeJson -response $null -transportError $_.Exception.Message))
        }

        # GET query
        try {
            $query = ($shape.GetEnumerator() | ForEach-Object {
                "{0}={1}" -f [uri]::EscapeDataString([string]$_.Key), [uri]::EscapeDataString([string]$_.Value)
            }) -join "&"

            $r = Invoke-RestMethod `
                -Uri "$uri`?$query" `
                -Method GET `
                -Headers $headers `
                -TimeoutSec 12

            $results.Add((Add-Result -endpoint $path -method "GET" -body $shapeJson -response $r))
        }
        catch {
            $results.Add((Add-Result -endpoint $path -method "GET" -body $shapeJson -response $null -transportError $_.Exception.Message))
        }
    }
}

$ranked = $results | Sort-Object `
    @{Expression="ok";Descending=$true}, `
    @{Expression="richness";Descending=$true}, `
    @{Expression="endpoint";Descending=$false}

Write-Host "Probe results (best first):" -ForegroundColor Cyan
$ranked |
    Select-Object endpoint, method, ok, api_code, richness, api_msg, body |
    Format-Table -AutoSize

$best = $ranked | Where-Object { $_.ok -eq $true } | Select-Object -First 1

Write-Host ""
if ($null -eq $best) {
    Write-Host "NO_WORKING_DETAIL_ENDPOINT" -ForegroundColor Red
    Write-Host "No candidate endpoint returned application-level success (code=0 with data)."
    Write-Host "Review api_msg values before adding more endpoint candidates."
}
else {
    Write-Host "BEST_CANDIDATE" -ForegroundColor Green
    Write-Host "endpoint=$($best.endpoint) method=$($best.method) richness=$($best.richness)"
    Write-Host "body=$($best.body)"
    Write-Host ""
    Write-Host "Preview:" -ForegroundColor Yellow
    Write-Host $best.preview
}

$outPath = Join-Path (Get-Location) "whut_job_detail_probe_v01.json"
$ranked | ConvertTo-Json -Depth 10 | Set-Content -Path $outPath -Encoding UTF8
Write-Host ""
Write-Host "Saved full probe output: $outPath" -ForegroundColor DarkCyan
