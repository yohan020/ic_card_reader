import assert from 'node:assert/strict';
import fs from 'node:fs';
import {createHash} from 'node:crypto';
import {parseCsv} from './lib/station_coordinate_data.mjs';

const root = new URL('../', import.meta.url);
const design = 'docs/design/stamp-book-fukuoka-nanakuma-2026-11-20/';
const read = (path) => fs.readFileSync(new URL(path, root), 'utf8');
const json = (path) => JSON.parse(read(path));
const check = process.argv.includes('--check');
const id = 'N02-5a6263f34a45';
const operator = '福岡市交通局';
const order = '橋本 次郎丸 賀茂 野芥 梅林 福大前 七隈 金山 茶山 別府 六本松 桜坂 薬院大通 薬院 渡辺通 天神南 櫛田神社前 博多'.split(' ');
const catalog = read('tool/station_stamp_archive/station_stamp_catalog.g.dart');
const members = new Set([...catalog.split("id: '" + id + "',")[1].split('excludedStations:')[0]
  .matchAll(/_expandedStations\['(stamp:[a-f\d]+)'\]/g)].map((m) => m[1]));
assert.equal(members.size, order.length);
const codes = [...catalog.matchAll(
  /'(\d+\/\d+\/\d+)':\s*\(\s*id:\s*'([^']+)',\s*operator:\s*'([^']+)',\s*japanese:\s*'([^']+)'/g,
)].filter(([, , id]) => members.has(id));
const keyOf = (r) => [r.region_code, r.line_code, r.station_code].map(Number).join('/');
const actual = new Map();
for (const row of parseCsv(read('assets/data/stations/yoiko_station_codes.csv'))) {
  const k = keyOf(row);
  (actual.get(k) ?? actual.set(k, []).get(k)).push(row);
}
for (const row of parseCsv(read('assets/data/stations/verified_station_overrides.csv'))) {
  actual.set(keyOf(row), [row]);
}
const coordinates = json('assets/data/stations/station_coordinates_by_code.json');
const points = new Map(coordinates.records.map((p) => [p.code.join('/'), p]));
const generation = json(design + 'generation.json');
const assets = new Map(json(design + 'asset-check.json').assets.map((a) => [a.id, a]));
const airportHakata = json('docs/design/stamp-book-fukuoka-airport-2026-11-20/stations.json')
  .rows.find((r) => r.japanese === '博多');
assert.deepEqual(generation.stations.map((r) => r.japanese), order);
assert.deepEqual(airportHakata.cardCodes, ['3/231/21']);
const rows = generation.stations.map((s, i) => {
  const shared = i === 17;
  assert.equal(Boolean(s.reuse), shared);
  const key = shared ? airportHakata.cardCodes[0] : '3/233/' + (i * 2 + 1);
  assert.equal(s.number, 'N' + String(i + 1).padStart(2, '0'));
  const matches = codes.filter(([, k, , op, ja]) => k === key && op === operator && ja === s.japanese);
  assert.equal(matches.length, 1, key);
  const stationId = matches[0][2];
  assert.deepEqual(codes.filter(([, , id]) => id === stationId).map(([, k]) => k), [key]);
  const raw = actual.get(key);
  assert.equal(raw?.length, 1, key);
  assert.equal(raw[0].operator_name, operator, key);
  assert.equal(raw[0].station_name, s.japanese, key);
  const p = points.get(key);
  assert(p && p.operator === operator && p.name === s.japanese && p.qid &&
    Number.isFinite(p.lat) && Number.isFinite(p.lon), key);
  const asset = assets.get(s.id);
  const art = shared ? airportHakata.art : 'fukuoka-nanakuma-' + s.id;
  const target = new URL('assets/images/stamp_book_simple/' + art + '.webp', root);
  if (shared) {
    assert(assets.get(s.id).reused);
    assert.deepEqual([stationId, s.korean, s.english], [s.reuse.stationId, airportHakata.korean, airportHakata.english]);
    assert.equal(stationId, airportHakata.id);
    assert.deepEqual([p.lat, p.lon, p.qid], [airportHakata.coordinate.lat, airportHakata.coordinate.lon, airportHakata.coordinate.qid]);
  } else {
    assert.equal(asset.asset, art + '.webp');
    assert.deepEqual([asset.width, asset.height, asset.hasAlpha], [512, 344, true]);
    const bits = fs.readFileSync(new URL(design + 'webp/' + asset.asset, root));
    assert.equal(createHash('sha256').update(bits).digest('hex'), asset.sha256);
    if (!check && !fs.existsSync(target)) fs.writeFileSync(target, bits, {flag: 'wx'});
    assert.deepEqual(fs.readFileSync(target), bits);
  }
  assert.equal(createHash('sha256').update(fs.readFileSync(target)).digest('hex'), asset.sha256);
  return {number: s.number, id: stationId, japanese: s.japanese, korean: s.korean, english: s.english,
    cardCodes: [key], coordinate: {lat: p.lat, lon: p.lon, qid: p.qid}, art, motifKo: s.motifKo, motifEn: s.motifEn,
    ...(shared ? {sharedAirportStation: true} : {})};
});
assert.equal(new Set(rows.map((r) => r.id)).size, 18);
assert.equal(new Set(rows.map((r) => r.coordinate.qid)).size, 18);
const excludedCodes = ['0/6/39', '0/70/100', '0/128/251', '3/215/103', '3/233/35'];
assert(!actual.has('3/233/35'), 'Review newly available N18 evidence before inclusion');
for (const key of excludedCodes) assert(!codes.some(([, mapped]) => mapped === key), key);
const report = {
  checked: '2026-11-20', id, operator, closed: false, officialOrder: generation.orderSource,
  colorSource: 'https://subway.city.fukuoka.lg.jp/subway/about/pdf/subway_all.pdf',
  hakataTransferSource: 'https://subway.city.fukuoka.lg.jp/utility/qa.php',
  coordinateSource: coordinates.source, excludedCodes, rows,
};
const q = (s) => JSON.stringify(s).replaceAll('$', '\\$');
const dart = [
  '// Generated by tool/audit_stamp_book_fukuoka_nanakuma.mjs.',
  "part of 'stamp_book_catalog.dart';",
  '',
  'const fukuokaNanakumaBookStations = <StampStation>[',
  ...rows.map((r) => '  StampStation(' + [r.id, r.japanese, r.korean, r.english].map(q).join(', ') + '),'),
  '];', '',
  'const fukuokaNanakumaBookCoordinates = <(double, double)>[',
  ...rows.map((r) => '  (' + r.coordinate.lat + ', ' + r.coordinate.lon + '),'),
  '];', '',
  'const fukuokaNanakumaBookArt = <({String id, String asset, String ko, String en})>[',
  ...rows.filter((r) => !r.sharedAirportStation).map((r) =>
    '  (id: ' + q(r.id) + ', asset: ' + q(r.art) + ', ko: ' + q(r.motifKo) + ', en: ' + q(r.motifEn) + '),'),
  '];', '',
].join('\n');
const tokens = (s) => s.match(/"(?:\\.|[^"\\])*"|'(?:\\.|[^'\\])*'|\w+|[^\s,]/g);
for (const [path, content] of [
  [design + 'stations.json', JSON.stringify(report, null, 2) + '\n'],
  ['lib/src/features/station_stamps/domain/stamp_book_fukuoka_nanakuma.g.dart', dart],
]) {
  if (check) assert.deepEqual(tokens(read(path)), tokens(content));
  else fs.writeFileSync(new URL(path, root), content);
}
console.log('18 stations; 17 new WebPs and exact codes, one shared Airport Line station');
