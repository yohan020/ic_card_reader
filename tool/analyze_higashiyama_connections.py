"""Offline research only. Conditional matching is NOT an official train ID/arrival.

Input: Nagoya CC BY departure ZIP, 2025-03-29 revision. No network, app export,
arrival imputation, or modification of source workbooks. Run from repo root.
"""
import argparse
from collections import Counter
from dataclasses import asdict, dataclass
import hashlib
import io
import json
from pathlib import Path
import re
import zipfile

STATIONS = '高畑 八田 岩塚 中村公園 中村日赤 本陣 亀島 名古屋 伏見 栄 新栄町 千種 今池 池下 覚王山 本山 東山公園 星ヶ丘 一社 上社 本郷 藤が丘'.split()
SHA256 = 'cf8e3adf3e77cbac3de56bee18e08d9ebf8da29f5509a3c59daedaf79f37d473'


@dataclass(frozen=True)
class Event:
    minute: int
    head: str
    cell: str = ''
    member: str = ''


def read_departures(path):
    import openpyxl
    raw = Path(path).read_bytes()
    if hashlib.sha256(raw).hexdigest() != SHA256:
        raise ValueError('Unreviewed input ZIP hash; re-review schema/revision first')
    result = {}
    with zipfile.ZipFile(io.BytesIO(raw)) as archive:
        members = [n for n in archive.namelist() if n.endswith('.xlsx')]
        assert len(members) == 22
        for member in members:
            book = openpyxl.load_workbook(io.BytesIO(archive.read(member)), data_only=False)
            for sheet in book:
                label = str(sheet.cell(1, 12).value).split('駅')[0]
                index = STATIONS.index(label)
                assert sheet.title in ('上り', '下り')
                for day, base in [('W', 2), ('H', 50)]:
                    values = []
                    hour = None
                    for row in range(4, 36):
                        value = sheet.cell(row, base).value
                        if isinstance(value, int) and 0 <= value <= 23:
                            hour = value
                        for col in range(base + 3, base + 46, 3):
                            cell = sheet.cell(row, col)
                            if isinstance(cell.value, str) and re.fullmatch(r'\d{2}', cell.value):
                                assert hour is not None and int(cell.value) < 60
                                flag = sheet.cell(row, col - 1).value
                                assert flag in (None, '星', '岩'), (member, cell.coordinate, flag)
                                head = {'星': '星ヶ丘', '岩': '岩塚'}.get(flag, '藤が丘' if sheet.title == '下り' else '高畑')
                                values.append(Event((hour + (24 if hour < 3 else 0)) * 60 + int(cell.value), head, cell.coordinate, member))
                    key = (index, sheet.title, day)
                    assert key not in result
                    values.sort(key=lambda e: e.minute)
                    assert len({e.minute for e in values}) == len(values)
                    result[key] = values
            book.close()
    assert len(result) == 84
    return result


def align(a, b, low=1, high=7):
    """All maximum-cardinality, noncrossing pairings, not one best-cost guess.

    Unmatched events allowed (intermediate starts/terminations/missing data).
    Reports if a source may be unmatched in ANY maximum solution. Uniqueness
    is conditional on max-cardinality/no-overtaking/headsign/time-window.
    """
    n, m = len(a), len(b)
    ok = [[x.head == y.head and low <= y.minute - x.minute <= high for y in b] for x in a]
    pre = [[0] * (m + 1) for _ in range(n + 1)]
    for i in range(n):
        for j in range(m):
            pre[i + 1][j + 1] = max(pre[i][j + 1], pre[i + 1][j], pre[i][j] + int(ok[i][j]))
    suf = [[0] * (m + 1) for _ in range(n + 1)]
    for i in range(n - 1, -1, -1):
        for j in range(m - 1, -1, -1):
            suf[i][j] = max(suf[i + 1][j], suf[i][j + 1], suf[i + 1][j + 1] + int(ok[i][j]))
    best = pre[n][m]
    rows = []
    for i in range(n):
        local = [j for j in range(m) if ok[i][j]]
        possible = [j for j in local if pre[i][j] + 1 + suf[i + 1][j + 1] == best]
        unmatched = any(pre[i][j] + suf[i + 1][j] == best for j in range(m + 1))
        rows.append({'local': local, 'possible': possible, 'unmatched_possible': unmatched,
                     'conditional_unique': len(possible) == 1 and not unmatched})
    return best, rows


def analyze(data, high, low=1):
    totals = Counter()
    groups = []
    samples = []
    mappings = {}
    for day in ('W', 'H'):
        for direction, step in [('下り', 1), ('上り', -1)]:
            order = list(range(22))[::step]
            group = Counter()
            # Terminal destination has no same-direction departures; do not invent.
            for src, dst in zip(order[:-2], order[1:-1]):
                a, b = data[src, direction, day], data[dst, direction, day]
                best, rows = align(a, b, low=low, high=high)
                group['pair_optimum_matches'] += best
                for event, row in zip(a, rows):
                    group['source_events'] += 1
                    group['local_unique' if len(row['local']) == 1 else 'local_multiple' if row['local'] else 'local_none'] += 1
                    status = 'conditional_unique' if row['conditional_unique'] else 'unmatched_all' if not row['possible'] else 'ambiguous_or_optional'
                    group[status] += 1
                    if status == 'unmatched_all' and event.head == STATIONS[dst]:
                        group['expected_terminal_without_departure'] += 1
                    mappings[day, direction, src, event.minute] = (dst, b[row['possible'][0]]) if row['conditional_unique'] else None
                    if day == 'W' and ((src, event.minute, direction) in [(7, 480, '下り'), (8, 483, '下り'), (9, 482, '上り'), (8, 484, '上り')] or status == 'unmatched_all'):
                        samples.append({'day': day, 'direction': direction, 'source': STATIONS[src], 'destination': STATIONS[dst], 'event': asdict(event), 'status': status, 'local': [b[j].minute for j in row['local']], 'possible': [b[j].minute for j in row['possible']], 'unmatched_possible': row['unmatched_possible']})
            totals.update(group)
            groups.append({'day': day, 'direction': direction, **group})
    checks = []
    for src, dst, minute, direction in [(7, 9, 480, '下り'), (9, 7, 482, '上り'), (0, 20, 724, '下り'), (21, 1, 723, '上り')]:
        path = [(STATIONS[src], minute)]
        current = src
        while current != dst:
            edge = mappings.get(('W', direction, current, minute))
            if edge is None:
                break
            current, event = edge
            minute = event.minute
            path.append((STATIONS[current], minute))
        checks.append({'path': path, 'reached_target': current == dst})
    edges = [[day, direction, src, minute, edge[0], edge[1].minute]
             for (day, direction, src, minute), edge in sorted(mappings.items()) if edge is not None]
    edge_lookup = {tuple(e[:4]): tuple(e[4:]) for e in edges}
    incoming = {(day, direction, dst, end) for day, direction, src, start, dst, end in edges}
    chains = []
    for (index, direction, day), events in sorted(data.items()):
        for event in events:
            key = (day, direction, index, event.minute)
            if key in incoming:
                continue
            path = [[index, event.minute]]
            current = key
            while current in edge_lookup:
                dst, minute = edge_lookup[current]
                path.append([dst, minute])
                current = (day, direction, dst, minute)
            chains.append({'day': day, 'direction': direction, 'head': event.head, 'path': path})
    return {'min_gap_minutes': low, 'max_gap_minutes': high, 'totals': dict(totals),
            'groups': groups, 'examples': samples, 'sample_paths': checks,
            'conditional_edges': edges, 'conditional_chains': chains}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--zip', default='tool/.cache/alighting_timer/nagoya/higashiyama.zip')
    parser.add_argument('--output', required=True)
    args = parser.parse_args()
    data = read_departures(args.zip)
    report = {'input_sha256': SHA256, 'departure_events': sum(map(len, data.values())),
              'warning': 'Research only: conditional uniqueness is not actual train identity or arrival accuracy.',
              'runs': [analyze(data, high) for high in (4, 7, 10)] + [analyze(data, 10, low=0)]}
    baseline = {tuple(e[:4]): tuple(e[4:]) for e in report['runs'][1]['conditional_edges']}
    report['sensitivity_against_1_to_7'] = []
    for run in report['runs']:
        comparison = {tuple(e[:4]): tuple(e[4:]) for e in run['conditional_edges']}
        report['sensitivity_against_1_to_7'].append({
            'window': [run['min_gap_minutes'], run['max_gap_minutes']],
            'same': sum(comparison.get(k) == v for k, v in baseline.items()),
            'changed': sum(k in comparison and comparison[k] != v for k, v in baseline.items()),
            'not_unique': sum(k not in comparison for k in baseline),
            'new': sum(k not in baseline for k in comparison)})
    Path(args.output).write_text(json.dumps(report, ensure_ascii=False, indent=2), encoding='utf-8')
    print(json.dumps({**{k: v for k, v in report.items() if k != 'runs'}, 'runs': [
        {k: v for k, v in r.items() if k not in ('examples', 'conditional_edges', 'conditional_chains', 'sample_paths')}
        for r in report['runs']]}, ensure_ascii=False, indent=2))


if __name__ == '__main__':
    main()
