"""Additional eight Metro timetables; stdout only, source cache stays private."""
import csv
import hashlib
import io
import json
from pathlib import Path
import sys
import zipfile

ROUTES = {
    '1': 'Ginza', '2': 'Marunouchi', '3': 'Hibiya', '4': 'Tozai',
    '5': 'Chiyoda', '6': 'Yurakucho', '8': 'Namboku', '9': 'Fukutoshin',
}


def build(directory='tool/.cache/alighting_timer/hanzomon'):
    directory = Path(directory)
    archive = directory / 'TokyoMetro-Train-GTFS.zip'
    provenance = json.loads((directory / 'gtfs-retrieval.json').read_text(encoding='utf-8-sig'))
    digest = hashlib.sha256(archive.read_bytes()).hexdigest()
    assert provenance['schema'] == 1 and provenance['sourceSha256'] == digest
    assert provenance['bytes'] == archive.stat().st_size
    from datetime import datetime
    assert datetime.fromisoformat(provenance['fetchedAt'].replace('Z', '+00:00')).utcoffset().total_seconds() == 0
    with zipfile.ZipFile(archive) as z:
        def table(name):
            return list(csv.DictReader(io.TextIOWrapper(z.open(name + '.txt'), encoding='utf-8-sig')))

        feed, = table('feed_info')
        agency, = table('agency')
        assert agency['agency_timezone'] == 'Asia/Tokyo'
        stops = {s['stop_id']: s for s in table('stops')}
        route_rows = {r['route_id']: r for r in table('routes')}
        trips = table('trips')
        groups = {t['trip_id']: [] for t in trips}
        for row in table('stop_times'):
            groups[row['trip_id']].append(row)
        calendar = []
        for row in table('calendar'):
            mask = sum(int(row[d]) << i for i, d in enumerate(
                ['monday', 'tuesday', 'wednesday', 'thursday', 'friday', 'saturday', 'sunday']))
            calendar.append([row['service_id'], int(row['start_date']), int(row['end_date']), mask])
        exceptions = [[int(r['date']), r['service_id'], int(r['exception_type'])] for r in table('calendar_dates')]

        def minute(value):
            h, m, s = map(int, value.split(':'))
            assert 0 <= h < 48 and 0 <= m < 60 and s == 0
            return h * 60 + m

        models, audit = [], []
        for route_id, slug in ROUTES.items():
            chosen = [t for t in trips if t['route_id'] == route_id]
            ids = sorted({r['stop_id'] for t in chosen for r in groups[t['trip_id']]}, key=lambda id_: stops[id_]['stop_code'])
            indexes = {id_: i for i, id_ in enumerate(ids)}
            compact, pass_rows, stop_rows = [], 0, 0
            for trip in chosen:
                rows = sorted(groups[trip['trip_id']], key=lambda r: int(r['stop_sequence']))
                times, positions, previous = [], [], -1
                for row in rows:
                    # GTFS explicitly marks rapid pass points with both permissions off.
                    if row['timepoint'] != '1':
                        assert row['pickup_type'] == row['drop_off_type'] == '1'
                        pass_rows += 1
                        continue
                    arrival, departure = minute(row['arrival_time']), minute(row['departure_time'])
                    assert previous <= arrival <= departure
                    previous = departure
                    flags = (0 if row['pickup_type'] == '1' else 1) | (0 if row['drop_off_type'] == '1' else 2)
                    positions.append(indexes[row['stop_id']])
                    times.extend([arrival, departure, flags])
                    stop_rows += 1
                # Five Chiyoda records have only Ayase inside the Metro segment.
                # Keep them as supplied; two-station journey matching cannot select them.
                assert len(positions) >= 1 and len(positions) == len(set(positions))
                direction = int(trip['direction_id'])
                assert direction in (0, 1)
                compact.append([trip['trip_id'], trip['service_id'], direction, trip['trip_headsign'], positions[0], times, positions])
            models.append(dict(schema=2, route=f'TokyoMetro.{slug}', timezone='Asia/Tokyo',
                version=feed['feed_version'], sourceSha256=digest, fetchedAt=provenance['fetchedAt'],
                **{'from': int(feed['feed_start_date']), 'to': int(feed['feed_end_date'])},
                stations=[[f"TM-{stops[id_]['stop_code']}", stops[id_]['stop_name']] for id_ in ids],
                calendar=calendar, exceptions=exceptions,
                unverified=[20261229,20261230,20261231,20270101,20270102,20270103,20270104], trips=compact))
            audit.append(dict(route=f'TokyoMetro.{slug}', japanese=route_rows[route_id]['route_long_name'],
                stations=len(ids), trips=len(compact), stopRows=stop_rows, excludedPassRows=pass_rows))
        return models, audit


if __name__ == '__main__':
    sys.stdout.reconfigure(encoding='utf-8')
    models, audit = build()
    print(json.dumps(audit if '--audit' in sys.argv else models, ensure_ascii=False, separators=(',', ':')))
