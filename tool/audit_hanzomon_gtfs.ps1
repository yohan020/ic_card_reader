param([string]$SourceDirectory = 'tool/.cache/alighting_timer/hanzomon')
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.IO.Compression.FileSystem
$zip = [IO.Compression.ZipFile]::OpenRead((Resolve-Path (Join-Path $SourceDirectory 'TokyoMetro-Train-GTFS.zip')))
function Read-Table([string]$Name) {
    $entry = $zip.GetEntry("$Name.txt")
    if (!$entry) { throw "Missing GTFS table: $Name" }
    $reader = [IO.StreamReader]::new($entry.Open())
    try { ConvertFrom-Csv -InputObject ($reader.ReadToEnd()) }
    finally { $reader.Dispose() }
}
function Minute([string]$Time) {
    if ($Time -notmatch '^(\d{2}):([0-5]\d):00$' -or [int]$Matches[1] -ge 48) { throw 'Unexpected GTFS time' }
    60 * [int]$Matches[1] + [int]$Matches[2]
}
try {
    $source = Get-Content -Raw (Join-Path $SourceDirectory 'source.json') | ConvertFrom-Json
    $feed = @(Read-Table 'feed_info')
    $agency = @(Read-Table 'agency')
    $route = @(Read-Table 'routes' | Where-Object route_long_name -eq '半蔵門線')
    if ($route.Count -ne 1 -or $agency[0].agency_timezone -ne 'Asia/Tokyo') { throw 'Unexpected route/timezone' }
    $trips = @(Read-Table 'trips' | Where-Object route_id -eq $route[0].route_id)
    $tripIds = @{}; foreach ($trip in $trips) { $tripIds[$trip.trip_id] = $trip }
    $stops = @(Read-Table 'stops')
    $stopById = @{}; foreach ($stop in $stops) { $stopById[$stop.stop_id] = $stop }
    $rows = @(Read-Table 'stop_times' | Where-Object { $tripIds.ContainsKey($_.trip_id) })
    $order = @($source.railways[0].'odpt:stationOrder' | Sort-Object 'odpt:index')
    $codes = @{}; $odptIds = @{}
    foreach ($station in $source.stations) { $odptIds[$station.'owl:sameAs'] = $station.'odpt:stationCode' }
    for ($i = 0; $i -lt $order.Count; $i++) { $codes[$odptIds[$order[$i].'odpt:station']] = $i }
    $jsonSignatures = @{}
    foreach ($train in $source.trains) {
        $service = if ($train.'odpt:calendar' -eq 'odpt.Calendar:Weekday') { '0' } else { '1' }
        $parts = @(); $previous = -1
        foreach ($stop in $train.'odpt:trainTimetableObject') {
            $stationId = if ($stop.'odpt:departureStation') { $stop.'odpt:departureStation' } else { $stop.'odpt:arrivalStation' }
            $time = if ($stop.'odpt:departureTime') { $stop.'odpt:departureTime' } else { $stop.'odpt:arrivalTime' }
            $minute = Minute ($time + ':00')
            while ($previous -ge 0 -and $minute -lt $previous) { $minute += 1440 }
            $parts += "$($odptIds[$stationId]):$minute"; $previous = $minute
        }
        $key = "$service|" + ($parts -join ',')
        if (!$jsonSignatures.ContainsKey($key)) { $jsonSignatures[$key] = 0 }
        $jsonSignatures[$key]++
    }
    $groups = $rows | Group-Object trip_id
    $arrivalEqualsDeparture = 0; $afterMidnight = 0; $samples = @(); $counts = @{}; $matched = 0; $unmatched = @(); $midnightNormalized = 0
    foreach ($group in $groups) {
        $trip = $tripIds[$group.Name]
        $countsKey = "$($trip.service_id)/$($trip.direction_id)"
        if (!$counts.ContainsKey($countsKey)) { $counts[$countsKey] = 0 }; $counts[$countsKey]++
        $times = @($group.Group | Sort-Object { [int]$_.stop_sequence })
        $parts = @(); $previousIndex = -1; $previousDeparture = -1; $direction = 0
        foreach ($row in $times) {
            $code = $stopById[$row.stop_id].stop_code
            if (!$codes.ContainsKey($code)) { throw 'GTFS station outside Hanzomon' }
            $position = $codes[$code]; $arrival = Minute $row.arrival_time; $departure = Minute $row.departure_time
            if ($row.timepoint -ne '1' -or $arrival -gt $departure -or $arrival -lt $previousDeparture) { throw 'Inexact or reversed GTFS times' }
            if ($previousIndex -ge 0) {
                $delta = $position - $previousIndex
                if ([Math]::Abs($delta) -ne 1 -or ($direction -ne 0 -and [Math]::Sign($delta) -ne $direction)) { throw 'GTFS station order mismatch' }
                $direction = [Math]::Sign($delta)
            }
            if ($arrival -eq $departure) { $arrivalEqualsDeparture++ }
            if ($departure -ge 1440) { $afterMidnight++ }
            $parts += "$($code):$departure"
            $previousIndex = $position; $previousDeparture = $departure
        }
        $key = "$($trip.service_id)|" + ($parts -join ',')
        # Comparison only: JSON may start at 00:xx while GTFS retains 24:xx.
        # Never apply this normalization to the GTFS data used for scheduling.
        if ((!$jsonSignatures.ContainsKey($key) -or $jsonSignatures[$key] -eq 0) -and (Minute $times[0].departure_time) -ge 1440) {
            $shifted = @($times | ForEach-Object { "$($stopById[$_.stop_id].stop_code):$((Minute $_.departure_time) - 1440)" })
            $candidate = "$($trip.service_id)|" + ($shifted -join ',')
            if ($jsonSignatures.ContainsKey($candidate) -and $jsonSignatures[$candidate] -gt 0) { $key = $candidate; $midnightNormalized++ }
        }
        if (!$jsonSignatures.ContainsKey($key) -or $jsonSignatures[$key] -eq 0) {
            $unmatched += [ordered]@{ trip = $group.Name; signature = $key }
        } else { $jsonSignatures[$key]--; $matched++ }
        if ($samples.Count -lt 3 -and $trip.service_id -eq '0' -and $times[0].departure_time -ge '09:00:00' -and $times[0].departure_time -lt '10:00:00') {
            $samples += [ordered]@{ trip = $group.Name; from = $stopById[$times[0].stop_id].stop_name; departure = $times[0].departure_time; to = $stopById[$times[-1].stop_id].stop_name; arrival = $times[-1].arrival_time }
        }
    }
    [ordered]@{ version = $feed[0].feed_version; validFrom = $feed[0].feed_start_date; validThrough = $feed[0].feed_end_date;
        stationCount = $codes.Count; trips = $trips.Count; stopTimes = $rows.Count; matchedWithJson = $matched;
        comparisonOnlyMidnightShifts = $midnightNormalized;
        unmatchedGtfsCount = $unmatched.Count; unmatchedGtfsExamples = @($unmatched | Select-Object -First 3); counts = $counts;
        arrivalEqualsDeparture = $arrivalEqualsDeparture; afterMidnightStopTimes = $afterMidnight;
        calendar = @(Read-Table 'calendar'); exceptions = @(Read-Table 'calendar_dates'); samples = $samples } | ConvertTo-Json -Depth 8
} finally { $zip.Dispose() }
