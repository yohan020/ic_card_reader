"""Developer-only GTFS conversion. Writes the app model to stdout, never an asset.

Raw inputs stay in ignored tool/.cache. No API token is read by this converter.
"""
import csv
import hashlib
import io
import json
from pathlib import Path
import sys
import zipfile


def build(directory):
    directory = Path(directory)
    archive = directory / 'TokyoMetro-Train-GTFS.zip'
    with zipfile.ZipFile(archive) as z:
        def table(name):
            return list(csv.DictReader(io.TextIOWrapper(z.open(name + '.txt'), encoding='utf-8-sig')))

        route, = [r for r in table('routes') if r['route_long_name'] == '半蔵門線']
        feed, = table('feed_info')
        source = json.loads((directory / 'source.json').read_text(encoding='utf-8-sig'))
        report = json.loads((directory / 'gtfs-retrieval.json').read_text(encoding='utf-8-sig'))
        source_hash = hashlib.sha256(archive.read_bytes()).hexdigest()
        assert report['schema'] == 1 and report['sourceSha256'] == source_hash, 'GTFS retrieval hash mismatch; reacquire GTFS'
        assert report['bytes'] == archive.stat().st_size
        from datetime import datetime
        assert datetime.fromisoformat(report['fetchedAt'].replace('Z', '+00:00')).utcoffset().total_seconds() == 0
        ordered = sorted(source['railways'][0]['odpt:stationOrder'], key=lambda x: x['odpt:index'])
        station_by_id = {s['owl:sameAs']: s for s in source['stations']}
        stations = [station_by_id[s['odpt:station']] for s in ordered]
        code_indexes = {s['odpt:stationCode']: i for i, s in enumerate(stations)}
        assert len(stations) == 14 and list(code_indexes) == [f'Z{i:02}' for i in range(1, 15)]
        stops = {s['stop_id']: s for s in table('stops')}
        trips = {t['trip_id']: t for t in table('trips') if t['route_id'] == route['route_id']}
        grouped = {key: [] for key in trips}
        for row in table('stop_times'):
            if row['trip_id'] in grouped:
                grouped[row['trip_id']].append(row)

        def minute(value):
            h, m, s = map(int, value.split(':'))
            assert 0 <= h < 48 and 0 <= m < 60 and s == 0
            return h * 60 + m

        compact = []
        count = 0
        for id_, trip in sorted(trips.items()):
            rows = sorted(grouped[id_], key=lambda r: int(r['stop_sequence']))
            indexes = [code_indexes[stops[r['stop_id']]['stop_code']] for r in rows]
            assert len(indexes) >= 2
            direction = 0 if indexes[-1] > indexes[0] else 1
            step = 1 if direction == 0 else -1
            assert indexes == list(range(indexes[0], indexes[-1] + step, step))
            times = []
            previous = -1
            for i, row in enumerate(rows):
                arrival, departure = minute(row['arrival_time']), minute(row['departure_time'])
                assert row['timepoint'] == '1' and previous <= arrival <= departure
                # Preserve the published GTFS minute; do not invent dwell/arrival seconds.
                flags = (0 if row.get('pickup_type') == '1' or i == len(rows)-1 else 1)
                flags |= (0 if row.get('drop_off_type') == '1' or i == 0 else 2)
                times.extend([arrival, departure, flags])
                previous = departure
            compact.append([id_, trip['service_id'], direction, trip['trip_headsign'], indexes[0], times])
            count += len(rows)
        assert len(compact) == 994 and count == 13742
        calendar = []
        for row in table('calendar'):
            mask = sum(int(row[d]) << i for i, d in enumerate(
                ['monday', 'tuesday', 'wednesday', 'thursday', 'friday', 'saturday', 'sunday']))
            calendar.append([row['service_id'], int(row['start_date']), int(row['end_date']), mask])
        return dict(schema=1, route='TokyoMetro.Hanzomon', timezone='Asia/Tokyo',
                    version=feed['feed_version'], sourceSha256=source_hash,
                    fetchedAt=report['fetchedAt'], source='Tokyo Metro / ODPT GTFS',
                    **{'from': int(feed['feed_start_date']), 'to': int(feed['feed_end_date'])},
                    stations=[[s['odpt:stationCode'].replace('Z', 'Z-'), s['odpt:stationTitle']['ja']] for s in stations],
                    calendar=calendar,
                    exceptions=[[int(r['date']), r['service_id'], int(r['exception_type'])] for r in table('calendar_dates')],
                    unverified=[20261229, 20261230, 20261231, 20270101, 20270102, 20270103, 20270104],
                    trips=compact)


if __name__ == '__main__':
    sys.stdout.reconfigure(encoding='utf-8')
    print(json.dumps(build(sys.argv[1] if len(sys.argv) > 1 else 'tool/.cache/alighting_timer/hanzomon'),
                     ensure_ascii=False, separators=(',', ':')))
