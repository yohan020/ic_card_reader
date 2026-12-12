"""Build a DEPARTURE-reference alert asset, never an arrival timetable.

Uses only the Nagoya CC BY pocket timetable and independently reviewed matcher.
No commercial API or restricted first/last-train website data is included.
"""
import argparse
import json
from pathlib import Path
from analyze_higashiyama_connections import SHA256, STATIONS, analyze, read_departures


def generate(check=False):
    data = read_departures('tool/.cache/alighting_timer/nagoya/higashiyama.zip')
    narrow, broad = analyze(data, 7), analyze(data, 10)
    assert narrow['conditional_edges'] == broad['conditional_edges']
    trips, excluded = [], []
    for i, chain in enumerate(narrow['conditional_chains']):
        path = chain['path']
        assert len(path) >= 2
        # Exclude a WHOLE candidate if any interval can hide a long dwell.
        # 4 minutes is a conservative screening rule, not an official dwell bound.
        if any(b[1] - a[1] > 4 for a, b in zip(path, path[1:])):
            excluded.append(i)
            continue
        times = []
        for j, (station, minute) in enumerate(path):
            assert 0 <= station < 22
            flags = (1 if j < len(path)-1 else 0) | (2 if j else 0) | 8
            times.extend([minute, minute, flags])
        # Last recorded station is BEFORE the terminus. Do not invent its arrival.
        assert STATIONS[path[-1][0]] != chain['head']
        trips.append([f'NGH-{chain["day"]}-{i:04}', chain['day'],
                      int(chain['direction'] == '上り'), chain['head'],
                      path[0][0], times, [p[0] for p in path]])
    first, last = 20261209, 20270312  # App review horizon, not source expiry.
    asset = dict(schema=4, route='Nagoya.Higashiyama', timezone='Asia/Tokyo',
                 version='20261209', sourceSha256=SHA256,
                 sourceUrl='https://data.bodik.jp/dataset/231002_7107070000_subway-timetable/resource/46beb3f0-6707-46ee-9d9d-2b3bb2567965',
                 timeUnit='minutes', arrivalPolicy='destination-departure-reference',
                 maxDepartureGapMinutes=4, excludedLongGapCandidates=len(excluded),
                 stations=[[f'NG-H-{i+1:02}', n] for i, n in enumerate(STATIONS)],
                 calendar=[['W',first,last,31],['H',first,last,96]],
                 exceptions=[[d,s,int(s=='H')] for d in (20270101,20270111,20270211,20270223) for s in ('W','H')],
                 unverified=[20261229,20261230,20261231,20270101,20270102,20270103,20270104],
                 trips=trips)
    asset['from'], asset['to'] = first, last
    raw = json.dumps(asset,ensure_ascii=False,separators=(',',':'))+'\n'
    output = Path('assets/data/alighting_timer/nagoya_higashiyama.json')
    if check:
        assert output.read_text(encoding='utf-8') == raw
    else:
        output.write_text(raw,encoding='utf-8',newline='\n')
    print('trips',len(trips),'excluded-long-gap',len(excluded),'bytes',len(raw.encode()))


if __name__ == '__main__':
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument('--check',action='store_true')
    generate(p.parse_args().check)
