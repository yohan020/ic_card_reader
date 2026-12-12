"""Offline audit of bundled data against typed source cells + current PDF.

Requires the original downloads, pypdf, openpyxl and xlrd. Does not run third
party conversion code. A successful audit establishes conversion fidelity,
not a measured error bound for estimated arrivals.
"""
import collections
import json
import re
from pypdf import PdfReader
from build_fukuoka_timetables import CACHE, OUTPUT, DWELL, STATIONS, sheets, seconds, generate

generate(check=True)
books = {'K': sheets(CACHE/'kukohakozaki_timetable.xls'),
         'N': sheets(CACHE/'nanakuma_timetable.xlsx')}
checked = collections.Counter()
seen = set()
for route in ['airport','hakozaki','nanakuma']:
    asset = json.loads((OUTPUT/f'fukuoka_{route}.json').read_text(encoding='utf-8'))
    for trip in asset['trips']:
        identity, _, _, _, _, times, indices = trip
        group, sheet, header, column = identity[1:].split('-')
        name, rows = books[group][int(sheet)]
        header, column = int(header), int(column)
        seen.add((group,int(sheet),header,column))
        stops = {asset['stations'][i][1]: pos for pos,i in enumerate(indices)}
        explicit = set()
        for row in rows[header+3:]:
            station, kind = row[:2]
            if kind not in ('発','着'):
                break
            value = seconds(row[column])
            if value is None:
                continue
            station = station.removesuffix('(福岡県)')
            pos = stops[station]
            assert times[3*pos+(kind=='発')] == value, (identity,station,kind)
            checked[kind] += 1
            if kind == '着':
                explicit.add(station)
        for station,pos in stops.items():
            inferred = bool(times[3*pos+2] & 4)
            assert inferred == (station not in explicit)
            if inferred:
                assert times[3*pos] == times[3*pos+1]-DWELL[station]
                checked['estimated'] += 1
# No non-empty source train column silently dropped or duplicated across assets.
expected=set()
for group,pages in books.items():
    for si,(_,rows) in enumerate(pages):
        for hi,row in enumerate(rows):
            if row[0] != '始発': continue
            for col in range(2,len(row)):
                if row[col] or rows[hi+1][col]: expected.add((group,si,hi,col))
assert seen == expected
print('Source cells verified:',dict(checked),'trains:',len(seen))

# Independent publisher PDF: all Nanakuma weekday and Saturday displayed clocks.
# The combined weekend PDF includes the Saturday-only last train; Sunday is
# independently checked against its own Excel service, never copied from Sat.
names = '|'.join(r'\s*'.join(re.escape(c) for c in n) for n in STATIONS['N'])
pattern = re.compile(r'('+names+r')\s*(発|着)\s*((?:\d{1,2}:\d{2}\s*)+)')
pdf = {'W':collections.Counter(),'S':collections.Counter()}
for page_index,page in enumerate(PdfReader(CACHE/'nanakuma-current.pdf').pages):
    service='W' if page_index<8 else 'S'
    for match in pattern.finditer(page.extract_text()):
        station=re.sub(r'\s','',match[1])
        for clock in re.findall(r'\d{1,2}:\d{2}',match[3]):
            h,m=map(int,clock.split(':'))
            # PDF's embedded text labels disagree with the visible glyphs in
            # several right-hand Kushida rows. Audit displayed clock values,
            # not inferred arrival/departure semantics from that text layer.
            pdf[service][station,(60*h+m)%1440]+=1
for service, sheet_ids in [('W',[0,1]),('S',[2,3])]:
    source=collections.Counter()
    for si in sheet_ids:
        _,rows=books['N'][si]
        for row in rows:
            if row[1] not in ('発','着'): continue
            for value in row[2:]:
                sec=seconds(value)
                if sec is not None:
                    source[row[0].removesuffix('(福岡県)'),(sec//60)%1440]+=1
    assert source == pdf[service], (service,'source-only',list((source-pdf[service]).items())[:8],
                                    'pdf-only',list((pdf[service]-source).items())[:8])
    print('Current Nanakuma PDF',service,'clocks matched:',sum(source.values()))
