"""Validate official TWR GTFS and emit an app model, never a public plaintext asset."""
import csv
import hashlib
import io
import json
from datetime import datetime
from pathlib import Path
import sys
import zipfile

DIRECTORY = Path('tool/.cache/alighting_timer/rinkai')
NAMES = ['新木場', '東雲', '国際展示場', '東京テレポート', '天王洲アイル', '品川シーサイド', '大井町', '大崎']


def build(directory=DIRECTORY):
    directory = Path(directory)
    archive = directory / 'TWR-Train-GTFS.zip'
    data = archive.read_bytes()
    provenance = json.loads((directory / 'gtfs-retrieval.json').read_text(encoding='utf-8'))
    digest = hashlib.sha256(data).hexdigest()
    assert provenance['schema'] == 1 and provenance['sourceSha256'] == digest
    assert provenance['bytes'] == len(data)
    assert provenance['sourceUrl'] == 'https://api.odpt.org/api/v4/files/TWR/data/TWR-Train-GTFS.zip'
    assert datetime.fromisoformat(provenance['fetchedAt'].replace('Z', '+00:00')).utcoffset().total_seconds() == 0
    with zipfile.ZipFile(archive) as z:
        def table(name):
            return list(csv.DictReader(io.TextIOWrapper(z.open(name + '.txt'), encoding='utf-8-sig')))
        feed, = table('feed_info')
        agency, = table('agency')
        assert agency['agency_timezone'] == 'Asia/Tokyo'
        route, = table('routes')
        assert route['route_long_name'] == 'りんかい線'
        stops = sorted(table('stops'), key=lambda s: int(s['stop_code'][1:]))
        assert [s['stop_name'] for s in stops] == NAMES
        assert [s['stop_code'] for s in stops] == [f'R{i}' for i in range(1, 9)]
        indexes = {s['stop_id']: i for i, s in enumerate(stops)}
        services = table('calendar')
        calendar = [[s['service_id'], int(s['start_date']), int(s['end_date']),
            sum(int(s[d]) << i for i, d in enumerate(['monday','tuesday','wednesday','thursday','friday','saturday','sunday']))]
            for s in services]
        exceptions = [[int(s['date']), s['service_id'], int(s['exception_type'])] for s in table('calendar_dates')]
        trips = table('trips')
        assert len({t['trip_id'] for t in trips}) == len(trips)
        groups = {t['trip_id']: [] for t in trips}
        for row in table('stop_times'):
            groups[row['trip_id']].append(row)
        def minute(value):
            h, m, s = map(int, value.split(':'))
            assert 0 <= h < 48 and 0 <= m < 60 and s == 0
            return h * 60 + m
        compact = []
        for trip in trips:
            assert trip['route_id'] == route['route_id']
            assert trip['service_id'] in {s['service_id'] for s in services}
            rows = sorted(groups[trip['trip_id']], key=lambda r: int(r['stop_sequence']))
            assert len(rows) >= 2
            positions = [indexes[r['stop_id']] for r in rows]
            direction = int(trip['direction_id'])
            assert direction in (0, 1)
            assert all(b-a == (1 if direction == 0 else -1) for a,b in zip(positions,positions[1:]))
            times, previous = [], -1
            for row in rows:
                assert row['timepoint'] == '1'
                arrival, departure = minute(row['arrival_time']), minute(row['departure_time'])
                assert previous <= arrival <= departure
                previous = departure
                flags = (0 if row['pickup_type'] == '1' else 1) | (0 if row['drop_off_type'] == '1' else 2)
                times.extend([arrival, departure, flags])
            compact.append([trip['trip_id'],trip['service_id'],direction,trip['trip_headsign'],positions[0],times,positions])
        return dict(schema=2,route='TWR.Rinkai',timezone='Asia/Tokyo',version=feed['feed_version'],
            sourceSha256=digest,fetchedAt=provenance['fetchedAt'],
            **{'from':int(feed['feed_start_date']),'to':int(feed['feed_end_date'])},
            stations=[[f'R-{i:02}',s['stop_name']] for i,s in enumerate(stops,1)],
            calendar=calendar,exceptions=exceptions,
            unverified=[20261229,20261230,20261231,20270101,20270102,20270103,20270104],trips=compact)


if __name__ == '__main__':
    sys.stdout.reconfigure(encoding='utf-8')
    model = build()
    if '--audit' in sys.argv:
        print(json.dumps(dict(route=model['route'],version=model['version'],stations=len(model['stations']),
            trips=len(model['trips']),stopRows=sum(len(t[6]) for t in model['trips']),
            fetchedAt=model['fetchedAt'],sourceSha256=model['sourceSha256'],
            validFrom=model['from'],validThrough=model['to']),ensure_ascii=False))
    else:
        print(json.dumps(model,ensure_ascii=False,separators=(',',':')))
