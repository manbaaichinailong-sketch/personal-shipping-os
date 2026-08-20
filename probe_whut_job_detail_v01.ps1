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

# Read-only endpoint candidates only. This probe is deliberately separate from the collector:
# we first discover the actual detail endpoint/shape, then wire it into Collector V0.2.
$candidates = @(
    "/mobile.php/job/getdetail",
    "/mobile.php/job/getinfo",
    "/mobile.php/job/getone",
    "/mobile.php/job/detail"
)

$bodyShapes = @(
    @{ job_id = $JobId; school_id = $schoolId; login_admin_school_code = 10497; login_admin_school_id = $schoolId },
    @{ id = $JobId; school_id = $schoolId; login_admin_school_code = 10497; login_admin_school_id = $schoolId },
    @{ job_id = $JobId },
    @{ id = $JobId }
)

function Get-Preview([object]$obj) {
    try {
        $json = $obj | ConvertTo-Json -Depth 30 -Compress
        if ($json.Length -gt 1500) { return $json.Substring(0,1500) + "..." }
        return $json
    }
    catch {
        return [string]$obj
    }
}

function Get-Richness([object]$obj) {
    try {
        $json = $obj | ConvertTo-Json -Depth 30 -Compress
        $score = [Math]::Min([int]($json.Length / 500), 20)
        foreach ($term in @("岗位职责","任职要求","职位描述","工作内容","专业","英语","四级","六级","description","requirement","content")) {
            if ($json -match [Regex]::Escape($term)) { $score += 5 }
        }
        return $score
    }
    catch { return 0 }
}

$results = New-Object System.Collections.Generic.List[object]

Write-Host "WHUT job detail endpoint probe" -ForegroundColor Cyan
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
                -TimeoutSec 15

            $results.Add([PSCustomObject]@{
                endpoint = $path
                method = "POST"
                body = $shapeJson
                ok = $true
                richness = Get-Richness $r
                preview = Get-Preview $r
            })
        }
        catch {
            $results.Add([PSCustomObject]@{
                endpoint = $path
                method = "POST"
                body = $shapeJson
                ok = $false
                richness = 0
                preview = $_.Exception.Message
            })
        }

        # GET query (some deployments expose detail as GET rather than POST)
        try {
            $query = ($shape.GetEnumerator() | ForEach-Object {
                "{0}={1}" -f [uri]::EscapeDataString([string]$_.Key), [uri]::EscapeDataString([string]$_.Value)
            }) -join "&"

            $r = Invoke-RestMethod `
                -Uri "$uri`?$query" `
                -Method GET `
                -Headers $headers `
                -TimeoutSec 15

            $results.Add([PSCustomObject]@{
                endpoint = $path
                method = "GET"
                body = $shapeJson
                ok = $true
                richness = Get-Richness $r
                preview = Get-Preview $r
            })
        }
        catch {
            $results.Add([PSCustomObject]@{
                endpoint = $path
                method = "GET"
                body = $shapeJson
                ok = $false
                richness = 0
                preview = $_.Exception.Message
            })
        }
    }
}

$ranked = $results | Sort-Object @{Expression="ok";Descending=$true}, @{Expression="richness";Descending=$true}

Write-Host "Probe results (best first):" -ForegroundColor Cyan
$ranked | Select-Object endpoint, method, ok, richness, body | Format-Table -AutoSize

$best = $ranked | Where-Object { $_.ok -eq $true } | Select-Object -First 1

Write-Host ""
if ($null -eq $best) {
    Write-Host "NO_WORKING_DETAIL_ENDPOINT" -ForegroundColor Red
    Write-Host "No candidate endpoint returned JSON. Do not guess the Collector V0.2 detail API yet."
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
