param(
    [string]$ChunkDir = ".\whut_import_chunks_v024_10",
    [int]$StartChunk = 6,
    [int]$EndChunk = 13,
    [int]$StartingCount = 50,
    [int]$TotalRows = 129,
    [int]$VerifyRetries = 5,
    [int]$ImportRetries = 3
)

$ErrorActionPreference = "Stop"
$env:NODE_NO_WARNINGS = "1"

function Get-WhutCount {
    for ($i = 1; $i -le $VerifyRetries; $i++) {
        Write-Host "Verifying WHUT job count (attempt $i/$VerifyRetries)..." -ForegroundColor Cyan

        $oldPreference = $ErrorActionPreference
        $ErrorActionPreference = "Continue"
        try {
            $output = & npx -y node@22 .\node_modules\wrangler\bin\wrangler.js d1 execute shipping-career-history --remote `
                --command="SELECT COUNT(*) AS whut_jobs FROM career_job_postings WHERE source='whut';" 2>&1
        }
        finally {
            $ErrorActionPreference = $oldPreference
        }

        $output | ForEach-Object { Write-Host $_ }

        $text = ($output | ForEach-Object { "$_" }) -join "`n"

        # Wrangler may print either a table or JSON-like output depending on the execution path.
        # Prefer explicit field matching first.
        $jsonMatch = [regex]::Match($text, '"whut_jobs"\s*:\s*(\d+)')
        if ($jsonMatch.Success) {
            return [int]$jsonMatch.Groups[1].Value
        }

        $tableMatches = [regex]::Matches($text, '(?m)^\s*│\s*(\d+)\s*│\s*$')
        if ($tableMatches.Count -gt 0) {
            return [int]$tableMatches[$tableMatches.Count - 1].Groups[1].Value
        }

        Start-Sleep -Seconds 5
    }

    return $null
}

$currentExpected = $StartingCount

Write-Host ""
Write-Host "Preflight: verifying current remote WHUT job count..." -ForegroundColor Yellow
$preflight = Get-WhutCount
if ($null -eq $preflight) {
    throw "Could not verify current WHUT job count after retries. No import was started."
}
if ($preflight -ne $StartingCount) {
    throw "Preflight count is $preflight, expected $StartingCount. No import was started."
}
Write-Host "Preflight OK: $preflight jobs." -ForegroundColor Green

for ($chunk = $StartChunk; $chunk -le $EndChunk; $chunk++) {
    $chunkText = "{0:00}" -f $chunk
    $file = Join-Path $ChunkDir ("chunk_{0}_of_13.sql" -f $chunkText)

    if (-not (Test-Path $file)) {
        throw "Chunk file not found: $file"
    }

    $rowsInChunk = if ($chunk -eq 13) { $TotalRows - 120 } else { 10 }
    $targetCount = $currentExpected + $rowsInChunk

    Write-Host ""
    Write-Host "==================================================" -ForegroundColor DarkGray
    Write-Host "Chunk $chunkText/13 | expected count after success: $targetCount" -ForegroundColor Yellow
    Write-Host "==================================================" -ForegroundColor DarkGray

    $done = $false

    for ($attempt = 1; $attempt -le $ImportRetries -and -not $done; $attempt++) {
        Write-Host "Import attempt $attempt/$ImportRetries..." -ForegroundColor Cyan

        & npx -y node@22 .\node_modules\wrangler\bin\wrangler.js d1 execute shipping-career-history --remote --file="$file"
        $exit = $LASTEXITCODE

        $count = Get-WhutCount

        if ($null -ne $count) {
            Write-Host "Remote WHUT jobs: $count" -ForegroundColor Green

            if ($count -ge $targetCount) {
                Write-Host "Chunk $chunkText confirmed." -ForegroundColor Green
                $done = $true
                $currentExpected = $targetCount
                break
            }

            if ($count -gt $currentExpected -and $count -lt $targetCount) {
                throw "Partial/unexpected state: count=$count, expected either $currentExpected or >=$targetCount. Stop for inspection."
            }

            if ($count -eq $currentExpected) {
                Write-Host "Chunk $chunkText not applied yet. Will retry." -ForegroundColor DarkYellow
            }
        }
        else {
            Write-Host "Verification request also timed out. Waiting before retry..." -ForegroundColor DarkYellow
        }

        Start-Sleep -Seconds 8
    }

    if (-not $done) {
        throw "Could not confirm chunk $chunkText after $ImportRetries import attempts. Stopped safely."
    }
}

Write-Host ""
Write-Host "All requested chunks confirmed." -ForegroundColor Green
Write-Host "Expected WHUT job count: $currentExpected" -ForegroundColor Green
Write-Host "Do NOT run finalize_run.sql until final count is verified as 129." -ForegroundColor Yellow
