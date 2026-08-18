param(
    [int]$Year = 2026,
    [int]$PageSize = 100
)

$ErrorActionPreference = "Stop"

$ApiUrl = "https://scc.whut.edu.cn/mobile.php/preach/getlist"
$Proxy  = "http://127.0.0.1:11719"

$SchoolId = "b525083d-b83c-4c7e-892f-29909421d961"

$Headers = @{
    "Accept"  = "application/json, text/plain, */*"
    "Origin"  = "https://scc.whut.edu.cn"
    "Referer" = "https://scc.whut.edu.cn/"
    "auth"    = "Baisc MTAyNDY6MTAyNDY="
}

$allRows = @()
$page = 1
$allPages = 1

Write-Host ""
Write-Host "WHUT Preach Collector v0.1" -ForegroundColor Cyan
Write-Host "Target year: $Year"
Write-Host ""

do {

    $requestObject = @{
        page = $page
        size = $PageSize
        login_user_id = 1
        login_admin_school_code = 10497
        school_id = $SchoolId
        login_admin_school_id = $SchoolId
    }

    $body = $requestObject | ConvertTo-Json -Compress

    Write-Host "Fetching page $page / $allPages ..."

    $response = Invoke-RestMethod `
        -Uri $ApiUrl `
        -Method Post `
        -Headers $Headers `
        -ContentType "application/json;charset=UTF-8" `
        -Body $body `
        -Proxy $Proxy

    if ($response.code -ne 0) {
        throw "API error: $($response.msg)"
    }

    if ($page -eq 1) {
        $allPages = [int]$response.data.allpage

        Write-Host "Total records on source: $($response.data.count)"
        Write-Host "Total pages: $allPages"
        Write-Host ""
    }

    foreach ($item in $response.data.list) {

        if (-not $item.hold_date) {
            continue
        }

        if ($item.hold_date -like "$Year-*") {

            $location = $item.address

            if ([string]::IsNullOrWhiteSpace($location)) {
                $location = $item.tmp_field_name
            }

            $mode = "unknown"

            if ($item.air_type -eq 0) {
                $mode = "physical_or_offline"
            }
            elseif ($item.air_type -eq 4) {
                $mode = "online_or_air"
            }

            $allRows += [PSCustomObject]@{
                event_id         = $item.id
                company_id       = $item.com_id
                company_name     = $item.com_id_name
                title            = $item.title

                hold_date        = $item.hold_date
                start_time       = $item.hold_starttime
                end_time         = $item.hold_endtime

                address          = $item.address
                venue_normalized = $location

                publish_type     = $item.publish_type
                preach_type      = $item.preach_type
                air_type         = $item.air_type
                event_mode       = $mode

                view_count       = $item.viewcount
                enroll_count     = $item.enroll_count

                school_name      = $item.school_id_name
                school_code      = $item.school_id_code

                is_cancel        = $item.is_cancel
                publish_status   = $item.publish_status
                examine          = $item.examine
                timestatus       = $item.timestatus
            }
        }
    }

    # If the whole page is already older than the target year,
    # later pages should also be older because the source is ordered
    # from newer records to older records.
    $datedRows = @(
        $response.data.list |
        Where-Object { $_.hold_date }
    )

    if ($datedRows.Count -gt 0) {

        $newerOrTarget = @(
            $datedRows |
            Where-Object {
                $_.hold_date -ge "$Year-01-01"
            }
        )

        if ($newerOrTarget.Count -eq 0) {
            Write-Host ""
            Write-Host "Reached records older than $Year. Stopping."
            break
        }
    }

    $page++

    Start-Sleep -Milliseconds 150

}
while ($page -le $allPages)


$allRows = @(
    $allRows |
    Sort-Object event_id -Unique
)


$csvPath  = ".\whut_preach_$Year.csv"
$jsonPath = ".\whut_preach_$Year.json"


$allRows |
    Sort-Object hold_date -Descending |
    Export-Csv `
        -Path $csvPath `
        -NoTypeInformation `
        -Encoding UTF8


$jsonText = $allRows |
    Sort-Object hold_date -Descending |
    ConvertTo-Json -Depth 6


[System.IO.File]::WriteAllText(
    "$PWD\whut_preach_$Year.json",
    $jsonText,
    (New-Object System.Text.UTF8Encoding($false))
)


$physical = @(
    $allRows |
    Where-Object {
        $_.event_mode -eq "physical_or_offline"
    }
).Count


$online = @(
    $allRows |
    Where-Object {
        $_.event_mode -eq "online_or_air"
    }
).Count


Write-Host ""
Write-Host "Collection complete." -ForegroundColor Green
Write-Host ""
Write-Host "2026 events: $($allRows.Count)"
Write-Host "physical_or_offline: $physical"
Write-Host "online_or_air: $online"
Write-Host ""
Write-Host "CSV:"
Write-Host $csvPath
Write-Host ""
Write-Host "JSON:"
Write-Host $jsonPath
Write-Host ""