param(
    [Parameter(Mandatory)][string]$GtfsZip,
    [ValidateSet('Mita','Shinjuku','Asakusa','Oedo')][string]$Line = 'Mita',
    [string[]]$UnverifiedDates = @(),
    [switch]$Check
)

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.IO.Compression.FileSystem
$source = (Resolve-Path -LiteralPath $GtfsZip).Path
$spec = if ($Line -eq 'Mita') {
    @{ name='三田線'; prefix='I'; count=27; suffix='mita'; skips=$false }
} elseif ($Line -eq 'Shinjuku') {
    @{ name='新宿線'; prefix='S'; count=21; suffix='shinjuku'; skips=$true }
} elseif ($Line -eq 'Asakusa') {
    @{ name='浅草線'; prefix='A'; count=20; suffix='asakusa'; skips=$true }
} else {
    @{ name='大江戸線'; prefix='E'; count=38; suffix='oedo'; skips=$false }
}
$explicitOrder = $Line -in 'Asakusa','Oedo'
$zip = [IO.Compression.ZipFile]::OpenRead($source)
function Read-FeedCsv([string]$name) {
    $entry = $zip.GetEntry("$name.txt")
    if (!$entry) { throw "Missing GTFS table: $name" }
    $reader = [IO.StreamReader]::new($entry.Open())
    try { ConvertFrom-Csv -InputObject ($reader.ReadToEnd()) }
    finally { $reader.Dispose() }
}

function Read-DateKey([string]$value) {
    $date = [datetime]::ParseExact($value, 'yyyyMMdd', [cultureinfo]::InvariantCulture)
    return [int]$date.ToString('yyyyMMdd', [cultureinfo]::InvariantCulture)
}

function Read-ServiceMinute([string]$value) {
    if ($value -notmatch '^(\d{1,2}):([0-5]\d):00$' -or [int]$Matches[1] -ge 48) {
        throw "Expected an exact minute within two service-day dates: $value"
    }
    return (60 * [int]$Matches[1] + [int]$Matches[2])
}

try {
    $info = @(Read-FeedCsv 'feed_info')
    $agency = @(Read-FeedCsv 'agency')
    $route = @(Read-FeedCsv 'routes' | Where-Object route_long_name -eq $spec.name)
    if ($info.Count -ne 1 -or $agency.Count -ne 1 -or
        $agency[0].agency_timezone -ne 'Asia/Tokyo' -or $route.Count -ne 1 -or
        $route[0].agency_id -ne $agency[0].agency_id) { throw 'Unexpected Toei feed metadata' }

    $from = Read-DateKey $info[0].feed_start_date
    $to = Read-DateKey $info[0].feed_end_date
    if ($from -gt $to -or !$info[0].feed_version) { throw 'Invalid Toei feed validity' }
    $unverified = @($UnverifiedDates | ForEach-Object { Read-DateKey $_ } |
        Sort-Object -Unique)
    if ($unverified | Where-Object { $_ -lt $from -or $_ -gt $to }) {
        throw 'Unverified date outside feed validity'
    }
    $stops = @(Read-FeedCsv 'stops' | Where-Object stop_code -match ('^{0}-\d{{2}}$' -f $spec.prefix) | Sort-Object stop_code)
    if ($stops.Count -ne $spec.count) { throw "Unexpected $Line Line stop count" }
    $stopIndexes = @{}
    $stations = @($i = 0; foreach ($stop in $stops) {
        if ($stop.stop_code -ne ('{0}-{1:00}' -f $spec.prefix, ($i + 1)) -or !$stop.stop_name -or
            $stopIndexes.ContainsKey($stop.stop_id)) { throw "Unexpected $Line stop: $($stop.stop_code)" }
        $stopIndexes[$stop.stop_id] = $i++
        ,@($stop.stop_code, $stop.stop_name)
    })
    $trips = @(Read-FeedCsv 'trips' | Where-Object route_id -eq $route[0].route_id | Sort-Object trip_id)
    if (!$trips.Count) { throw "No $Line Line trips" }
    $tripStops = @{}
    foreach ($trip in $trips) {
        if ($tripStops.ContainsKey($trip.trip_id)) { throw "Duplicate trip: $($trip.trip_id)" }
        $tripStops[$trip.trip_id] = [Collections.Generic.List[object]]::new()
    }
    Read-FeedCsv 'stop_times' | ForEach-Object {
        if ($tripStops.ContainsKey($_.trip_id)) { $tripStops[$_.trip_id].Add($_) }
    }

    $services = @($trips.service_id | Sort-Object -Unique)
    $calendar = @{}
    foreach ($row in (Read-FeedCsv 'calendar' | Where-Object service_id -in $services)) {
        if ($calendar.ContainsKey($row.service_id)) { throw "Duplicate service: $($row.service_id)" }
        $bits = 0; $bit = 1
        foreach ($day in 'monday','tuesday','wednesday','thursday','friday','saturday','sunday') {
            if ($row.$day -notin '0','1') { throw "Invalid weekday: $($row.$day)" }
            if ($row.$day -eq '1') { $bits += $bit }
            $bit *= 2
        }
        $first = Read-DateKey $row.start_date; $last = Read-DateKey $row.end_date
        if ($first -gt $last) { throw 'Invalid calendar range' }
        $calendar[$row.service_id] = @($first, $last, $bits)
    }
    if ($calendar.Count -ne $services.Count) { throw 'Trip service missing from calendar' }
    $exceptions = @(Read-FeedCsv 'calendar_dates' | Where-Object service_id -in $services |
        Sort-Object date,service_id | ForEach-Object {
            if ($_.exception_type -notin '1','2') { throw 'Invalid exception type' }
            ,@((Read-DateKey $_.date), $_.service_id, [int]$_.exception_type)
        })
    $tripRows = @(foreach ($trip in $trips) {
        $rows = @($tripStops[$trip.trip_id] | Sort-Object { [int]$_.stop_sequence })
        if ($rows.Count -lt 2 -or $trip.direction_id -notin '0','1') { throw "Invalid trip: $($trip.trip_id)" }
        $direction = [int]$trip.direction_id
        $step = 1 - 2 * $direction
        $base = $stopIndexes[$rows[0].stop_id]
        $previous = -1; $sequence = -1; $index = 0
        $orderedStops = [Collections.Generic.List[int]]::new()
        $previousStation = $null
        $times = @(foreach ($row in $rows) {
            $pass = $spec.skips -and $row.timepoint -eq '0' -and
                $row.pickup_type -eq '1' -and $row.drop_off_type -eq '1' -and
                !$row.arrival_time -and !$row.departure_time
            if (!$stopIndexes.ContainsKey($row.stop_id) -or
                [int]$row.stop_sequence -le $sequence -or ($row.timepoint -ne '1' -and !$pass) -or
                $row.pickup_type -notin '0','1' -or $row.drop_off_type -notin '0','1') {
                throw "Unverified stop time or route geometry in $($trip.trip_id)"
            }
            $position = ($stopIndexes[$row.stop_id] - $base) * $step
            if (!$explicitOrder -and ($position -lt $index -or (!$spec.skips -and $position -ne $index))) {
                throw "Unexpected station order in $($trip.trip_id)"
            }
            $stationIndex = $stopIndexes[$row.stop_id]
            if ($explicitOrder) {
                if ($null -ne $previousStation) {
                    $delta = [math]::Abs($stationIndex - $previousStation)
                    if (($Line -eq 'Oedo' -and $delta -ne 1 -and
                        !(($previousStation -eq 0 -and $stationIndex -eq 27) -or
                          ($previousStation -eq 27 -and $stationIndex -eq 0))) -or
                        ($Line -eq 'Asakusa' -and ($stationIndex - $previousStation) * $step -le 0)) {
                        throw "Unexpected route adjacency in $($trip.trip_id)"
                    }
                }
                $orderedStops.Add($stationIndex)
                $previousStation = $stationIndex
            }
            # Preserve the lookup offset for skipped stations without inventing
            # a time or allowing passengers to board/alight there.
            while (!$explicitOrder -and $index -lt $position) { 0; 0; 0; $index++ }
            $sequence = [int]$row.stop_sequence; $index++
            if ($pass) { 0; 0; 0; continue }
            $arrival = Read-ServiceMinute $row.arrival_time
            $departure = Read-ServiceMinute $row.departure_time
            if ($arrival -lt $previous -or $departure -lt $arrival) { throw "Nonmonotonic time in $($trip.trip_id)" }
            $flags = [int]($row.pickup_type -eq '0') + 2 * [int]($row.drop_off_type -eq '0')
            $arrival; $departure; $flags
            $previous = $departure
        })
        if ($explicitOrder) {
            ,@($trip.trip_id, $trip.service_id, $direction, $trip.trip_headsign, $base, $times, @($orderedStops.ToArray()))
        } else {
            ,@($trip.trip_id, $trip.service_id, $direction, $trip.trip_headsign, $base, $times)
        }
    })
    $calendarRows = @(foreach ($id in $services) { ,@($id, $calendar[$id][0], $calendar[$id][1], $calendar[$id][2]) })
    $payload = [ordered]@{
        schema = $(if ($explicitOrder) { 2 } else { 1 }); route = "Toei.$Line"; timezone = 'Asia/Tokyo'; version = $info[0].feed_version
        sourceSha256 = (Get-FileHash -LiteralPath $source).Hash.ToLowerInvariant()
        from = $from; to = $to; stations = $stations; calendar = $calendarRows
        exceptions = $exceptions; unverified = $unverified; trips = $tripRows
    }
    $json = (ConvertTo-Json -InputObject $payload -Depth 10 -Compress) + "`n"
    $out = Join-Path (Split-Path $PSScriptRoot -Parent) "assets/data/alighting_timer/toei_$($spec.suffix).json"
    if ($Check) {
        if (![IO.File]::Exists($out) -or [IO.File]::ReadAllText($out) -cne $json) {
            throw 'Generated timetable is not up to date'
        }
    } else {
        [IO.Directory]::CreateDirectory((Split-Path $out -Parent)) | Out-Null
        [IO.File]::WriteAllText($out, $json, [Text.UTF8Encoding]::new($false))
    }
    "$($stations.Count) stations, $($tripRows.Count) trips; feed $($payload.version), $from-$to"
}
finally { $zip.Dispose() }
