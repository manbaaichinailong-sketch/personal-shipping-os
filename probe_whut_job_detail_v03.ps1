param(
    [Parameter(Mandatory = $true)]
    [string]$JobId,

    [Parameter(Mandatory = $true)]
    [string]$RowId,

    [Parameter(Mandatory = $true)]
    [string]$Vid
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

$common = @{
    login_user_id           = 1
    login_admin_school_code = 10497
    school_id               = $schoolId
    login_admin_school_id   = $schoolId
}

$tests = @(
    @{ label = "id=row_id";          body = $common + @{ id = $RowId } },
    @{ label = "job_id=job_id";     body = $common + @{ job_id = $JobId } },
    @{ label = "id=job_id";         body = $common + @{ id = $JobId } },
    @{ label = "job_id=row_id";     body = $common + @{ job_id = $RowId } },
    @{ label = "vid=vid";            body = $common + @{ vid = $Vid } },
    @{ label = "id=vid";             body = $common + @{ id = $Vid } },
    @{ label = "all_ids";            body = $common + @{ id = $RowId; job_id = $JobId; vid = $Vid } }
)

function Preview($obj) {
    try {
        $json = $obj | ConvertTo-Json -Depth 40 -Compress
        if ($json.Length -gt 3000) { return $json.Substring(0,3000) + "..." }
        return $json
    }
    catch { return [string]$obj }
}

$results = New-Object System.Collections.Generic.List[object]

Write-Host "WHUT focused detail probe v0.3" -ForegroundColor Cyan
Write-Host "JobId=$JobId"
Write-Host "RowId=$RowId"
Write-Host "Vid=$Vid"
Write-Host ""

foreach ($t in $tests) {
    $json = $t.body | ConvertTo-Json -Compress

    foreach ($method in @("POST", "GET")) {
        try {
            if ($method -eq "POST") {
                $r = Invoke-RestMethod `
                    -Uri $uri `
                    -Method POST `
                    -Headers $headers `
                    -ContentType "application/json;charset=UTF-8" `
                    -Body ([System.Text.Encoding]::UTF8.GetBytes($json)) `
                    -TimeoutSec 15
            }
            else {
                $query = ($t.body.GetEnumerator() | ForEach-Object {
                    "{0}={1}" -f [uri]::EscapeDataString([string]$_.Key), [uri]::EscapeDataString([string]$_.Value)
                }) -join "&"

                $r = Invoke-RestMethod `
                    -Uri "$uri`?$query" `
                    -Method GET `
                    -Headers $headers `
                    -TimeoutSec 15
            }

            $success = ($r.code -eq 0 -and $null -ne $r.data)
            $preview = Preview $r
            $results.Add([PSCustomObject]@{
                label = $t.label
                method = $method
                success = $success
                code = $r.code
                msg = [string]$r.msg
                data_present = ($null -ne $r.data)
                preview = $preview
            })
        }
        catch {
            $results.Add([PSCustomObject]@{
                label = $t.label
                method = $method
                success = $false
                code = $null
                msg = $_.Exception.Message
                data_present = $false
                preview = $_.Exception.Message
            })
        }
    }
}

$ranked = $results | Sort-Object @{Expression="success";Descending=$true}, label, method
$ranked | Select-Object label, method, success, code, msg, data_present | Format-Table -AutoSize

$best = $ranked | Where-Object { $_.success } | Select-Object -First 1
Write-Host ""
if ($null -ne $best) {
    Write-Host "DETAIL_ENDPOINT_CONFIRMED" -ForegroundColor Green
    Write-Host "label=$($best.label) method=$($best.method) code=$($best.code)"
    Write-Host "Preview:" -ForegroundColor Yellow
    Write-Host $best.preview
}
else {
    Write-Host "NO_DETAIL_SUCCESS" -ForegroundColor Red
    Write-Host "The endpoint responded, but none of row id / job id / vid mappings produced code=0 with data."
}

$outPath = Join-Path (Get-Location) "whut_job_detail_probe_v03.json"
$ranked | ConvertTo-Json -Depth 15 | Set-Content -Path $outPath -Encoding UTF8
Write-Host ""
Write-Host "Saved full output: $outPath" -ForegroundColor DarkCyan
