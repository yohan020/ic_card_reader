"""Read official Excel (never edit it), generate conservative alert assets.

Requires openpyxl and xlrd. Use --check to reproduce without writing.
Times remain seconds; flag 4 means arrival inferred from standard dwell.
"""
import argparse
import collections
import datetime as dt
import hashlib
import json
from pathlib import Path

import openpyxl
import xlrd

CACHE = Path('tool/.cache/alighting_timer/fukuoka')
OUTPUT = Path('assets/data/alighting_timer')
FROM, THROUGH = 20261121, 20270312  # Latest revision / local review horizon.
STATIONS = {
    'K': '姪浜 室見 藤崎 西新 唐人町 大濠公園 赤坂 天神 中洲川端 祇園 博多 東比恵 福岡空港'.split(),
    'H': '中洲川端 呉服町 千代県庁口 馬出九大病院前 箱崎宮前 箱崎九大前 貝塚'.split(),
    'N': '橋本 次郎丸 賀茂 野芥 梅林 福大前 七隈 金山 茶山 別府 六本松 桜坂 薬院大通 薬院 渡辺通 天神南 櫛田神社前 博多'.split(),
}
# Official R8 business overview, PDF page40 / printed32, standard dwell seconds.
DWELL = dict(zip(STATIONS['K'], [0,20,20,30,20,20,30,40,30,20,40,20,0]))
DWELL.update(dict(zip(STATIONS['H'][1:], [20,20,20,20,20,0])))
DWELL.update(dict(zip(STATIONS['N'][1:-1], [20,20,20,20,30,20,20,20,25,25,25,25,40,25,40,25])))
DWELL['橋本'] = 0  # Origin-only arrival placeholder is never alightable.

def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()

def sheets(path):
    if path.suffix == '.xls':
        book = xlrd.open_workbook(path)
        return [(s.name, [s.row_values(r) for r in range(s.nrows)]) for s in book.sheets()]
    book = openpyxl.load_workbook(path, data_only=True)
    return [(s.title, list(s.values)) for s in book]

def seconds(value):
    if value is None or value == '':
        return None
    if isinstance(value, (dt.time, dt.datetime)):
        result = value.hour*3600 + value.minute*60 + value.second
    elif isinstance(value, dt.timedelta):
        result = round(value.total_seconds())
    elif isinstance(value, (int, float)):
        result = round(value*86400)
    else:
        raise ValueError(f'Unexpected Excel time: {value!r}')
    # Japanese service-day convention: midnight belongs to preceding service.
    if result < 3*3600:
        result += 86400
    assert 3*3600 <= result < 27*3600, result
    return result

def extract(path, group):
    result = []
    pages = sheets(path)
    assert len(pages) == 6
    for sheet_index, (name, rows) in enumerate(pages):
        service = 'W' if '平日' in name else 'S' if '土曜' in name else 'H'
        direction = int('姪浜方面' in name or '橋本方面' in name)
        headers = [r for r, row in enumerate(rows) if row[0] == '始発']
        assert len(headers) == 2, name
        for header in headers:
            for col in range(2, len(rows[header])):
                origin = rows[header][col]
                headsign = rows[header+1][col]
                if not origin and not headsign:
                    continue
                visits = {}
                for r in range(header+3, len(rows)):
                    station, kind = rows[r][:2]
                    if kind not in ('発', '着'):
                        break
                    station = station.removesuffix('(福岡県)')
                    value = seconds(rows[r][col]) if col < len(rows[r]) else None
                    if value is None:
                        continue
                    visit = visits.setdefault(station, {})
                    assert kind not in visit, (name, header, col, station)
                    visit[kind] = value
                assert len(visits) >= 2, (name, header, col)
                route = 'nanakuma' if group == 'N' else (
                    'hakozaki' if set(visits) & set(STATIONS['H'][1:]) else 'airport')
                result.append(dict(id=f'F{group}-{sheet_index}-{header}-{col}',
                                   service=service, direction=direction,
                                   headsign=headsign, visits=visits, route=route))
    return result

def generate(check):
    sources = [CACHE/'kukohakozaki_timetable.xls', CACHE/'nanakuma_timetable.xlsx']
    hashes = {p.name: digest(p) for p in sources}
    assert hashes == {
        'kukohakozaki_timetable.xls': 'e1f66ee91fb800bcfdee6372730bdbd01a4effae6dae9970cc4d2e20639150fa',
        'nanakuma_timetable.xlsx': '174526ea3c6c9174ab41d410735b91bd5ec27c1b1fa6143bbc1128857b70987d',
    }, 'Source changed: re-audit revision, layout and official samples first'
    standard_hash = digest(CACHE/'subway_all.pdf')
    assert standard_hash == '3103a00849286be49279275b5ebbb1b898e5bcbed2508c0252eeb30a47469cff', 'Re-audit standard dwell table'
    trips = extract(sources[0], 'K') + extract(sources[1], 'N')
    base = dict(schema=3, timezone='Asia/Tokyo', version='20261208',
                sourceSha256=hashlib.sha256(''.join(hashes.values()).encode()).hexdigest(),
                sourceFiles=hashes, fromDate=FROM,
                standardDwellSource='https://subway.city.fukuoka.lg.jp/subway/about/pdf/subway_all.pdf#page=40',
                standardDwellSha256=standard_hash,
                timeUnit='seconds', arrivalPolicy='standard-dwell-estimate',
                to=THROUGH, calendar=[['W',FROM,THROUGH,31], ['S',FROM,THROUGH,32], ['H',FROM,THROUGH,64]],
                exceptions=[[day,s,int(s=='H')] for day in [20261123,20270101,20270111,20270211,20270223]
                            for s in ['W','S','H']],
                unverified=[20261229,20261230,20261231,20270101,20270102,20270103,20270104])
    base['from'] = base.pop('fromDate')
    for route, prefix in [('airport','K'), ('hakozaki','H'), ('nanakuma','N')]:
        codes = [(f'{prefix}-{i+1:02}', n) for i,n in enumerate(STATIONS[prefix])]
        if route == 'hakozaki':
            codes = [(f'K-{i+1:02}', n) for i,n in enumerate(STATIONS['K'][:9])] + codes[1:]
        indices = {name:i for i,(_,name) in enumerate(codes)}
        encoded = []
        counts = collections.Counter()
        inferred = 0
        for trip in (t for t in trips if t['route'] == route):
            sequence = [indices[n] for n in trip['visits']]
            expected_step = -1 if trip['direction'] else 1
            assert all(b-a == expected_step for a,b in zip(sequence,sequence[1:])), trip
            times = []
            previous = -1
            for position, (name, fields) in enumerate(trip['visits'].items()):
                arrival, departure = fields.get('着'), fields.get('発')
                flags = (1 if departure is not None else 0) | (2 if position else 0)
                if position == len(trip['visits'])-1:
                    flags &= ~1  # No boarding beyond the bundled train segment.
                if arrival is None:
                    assert departure is not None and name in DWELL
                    arrival = departure - DWELL[name]
                    flags |= 4
                    inferred += bool(position)
                if departure is None:
                    departure = arrival
                assert previous <= arrival <= departure, (trip['id'],name,previous,arrival,departure)
                previous = departure
                times.extend([arrival,departure,flags])
            encoded.append([trip['id'],trip['service'],trip['direction'],trip['headsign'],sequence[0],times,sequence])
            counts[trip['service']] += 1
        asset = dict(base, route='Fukuoka.'+route.title(), stations=codes, trips=encoded)
        raw = json.dumps(asset,ensure_ascii=False,separators=(',',':'))+'\n'
        path = OUTPUT/f'fukuoka_{route}.json'
        if check:
            assert path.read_text(encoding='utf-8') == raw, path
        else:
            path.write_text(raw,encoding='utf-8',newline='\n')
        print(route, 'stations',len(codes),'trips',len(encoded),dict(counts),'estimated-arrivals',inferred,'bytes',len(raw.encode()))

if __name__ == '__main__':
    parser = argparse.ArgumentParser()
    parser.add_argument('--check', action='store_true')
    generate(parser.parse_args().check)
