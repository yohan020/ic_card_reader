import assert from 'node:assert/strict';
import fs from 'node:fs';
import { parseCsv } from './lib/station_coordinate_data.mjs';

const root = new URL('../', import.meta.url);
const read = (path) => fs.readFileSync(new URL(path, root), 'utf8');
const id = 'N02-7693ee9aa33e';
const operator = '大阪市高速電気軌道';
const routeMap = 'https://subway.osakametro.co.jp/guide/page/osakametro_routemap_d/routemap_2025.pdf';
const icScope = 'https://subway.osakametro.co.jp/guide/page/pitapa_icoca_goriyou.php';

// Operator-facing names are separate from the IC resolver's exact names.
// Motifs are creative briefs, not factual assertions about each station.
const stops = [
  ['江坂', 'Esaka', '에사카', 21, 'esaka-terrace', '도시 테라스', 'Urban terrace'],
  ['東三国', 'Higashimikuni', '히가시미쿠니', 22, 'higashimikuni-bicycle', '동네 자전거', 'Neighborhood bicycle'],
  ['新大阪', 'Shin-Osaka', '신오사카', 23, 'shin-osaka-express', '고속열차 앞모습', 'High-speed train front'],
  ['西中島南方', 'Nishinakajima-Minamigata', '니시나카지마미나미가타', 24, 'nishinakajima-river', '강변 산책길', 'Riverside path'],
  ['中津', 'Nakatsu', '나카쓰', 27, 'metro-nakatsu-alley', '골목의 작은 등', 'Alley lantern'],
  ['梅田', 'Umeda', '우메다', 28, 'umeda-towers', '쌍둥이 전망 타워', 'Twin observation towers'],
  ['淀屋橋', 'Yodoyabashi', '요도야바시', 31, 'yodoyabashi-bridge', '아치 다리', 'Arch bridge'],
  ['本町', 'Hommachi', '혼마치', 33, 'hommachi-textile', '천 두루마리', 'Textile roll'],
  ['心斎橋', 'Shinsaibashi', '신사이바시', 35, 'shinsaibashi-arcade', '아치형 상점가', 'Covered shopping arcade'],
  ['なんば', 'Namba', '난바', 36, 'metro-namba-boat', '운하의 유람선', 'Canal boat'],
  ['大国町', 'Daikokucho', '다이코쿠초', 37, 'daikokucho-rice', '쌀과 작은 망치', 'Rice and a small mallet'],
  ['動物園前', 'Dobutsuen-mae', '도부쓰엔마에', 40, 'dobutsuen-giraffe', '기린', 'Giraffe'],
  ['天王寺', 'Tennoji', '덴노지', 42, 'osaka-loop-tennoji', '시텐노지 오층탑', 'Shitennoji five-story pagoda'],
  ['昭和町', 'Showacho', '쇼와초', 44, 'showacho-retro-shop', '복고풍 가게', 'Retro storefront'],
  ['西田辺', 'Nishitanabe', '니시타나베', 45, 'nishitanabe-kettle', '동네 카페 주전자', 'Neighborhood café kettle'],
  ['長居', 'Nagai', '나가이', 46, 'nagai-track', '경기장 트랙', 'Stadium track'],
  ['あびこ', 'Abiko', '아비코', 47, 'abiko-temple-bell', '절의 종', 'Temple bell'],
  ['北花田', 'Kitahanada', '기타하나다', 48, 'kitahanada-flower', '꽃밭의 꽃', 'Flower from a garden'],
  ['新金岡', 'Shinkanaoka', '신카나오카', 49, 'shinkanaoka-park', '공원의 나무와 벤치', 'Park tree and bench'],
  ['なかもず', 'Nakamozu', '나카모즈', 50, 'metro-nakamozu-shrike', '나뭇가지의 때까치', 'Shrike on a branch'],
];
const mappingAliases = { 'なんば': '難波', 'あびこ': '我孫子', 'なかもず': '中百舌鳥' };
const catalog = read('tool/station_stamp_archive/station_stamp_catalog.g.dart');
const order = read('tool/station_stamp_archive/stamp_station_order.g.dart');
const expectedOrder = [...order.match(new RegExp(`'${id}':\\s*\\[\\s*\\[([\\s\\S]*?)\\]`))[1]
  .matchAll(/'(stamp:[a-f\d]+)'/g)].map((m) => m[1]);
const codes = new Map([...catalog.matchAll(/'(\d+\/\d+\/\d+)':\s*\(\s*id:\s*'([^']+)',\s*operator:\s*'([^']+)',\s*japanese:\s*'([^']+)'/g)]
  .map(([, code, stationId, owner, name]) => [code, {stationId, owner, name}]));
const stations = parseCsv(read('assets/data/stations/yoiko_station_codes.csv'));
const overrides = parseCsv(read('assets/data/stations/verified_station_overrides.csv'));
const coordinateAsset = JSON.parse(read('assets/data/stations/station_coordinates_by_code.json'));
const keyFor = (row) => [row.region_code, row.line_code, row.station_code].map(Number).join('/');

const rows = stops.map(([japanese, english, korean, code, art, motifKo, motifEn], index) => {
  const cardCode = [2, 129, code];
  const key = cardCode.join('/');
  const recordedName = mappingAliases[japanese] ?? japanese;
  const override = overrides.filter((r) => keyFor(r) === key);
  const records = override.length ? override : stations.filter((r) => keyFor(r) === key);
  assert.equal(records.length, 1, key);
  assert.equal(records[0].operator_name, operator, key);
  assert.equal(records[0].station_name, recordedName, key);
  const match = codes.get(key);
  assert.deepEqual(match, {stationId: expectedOrder[index], owner: operator, name: recordedName}, key);
  const exact = coordinateAsset.records.filter((r) => r.code.join('/') === key &&
    r.operator === operator && r.name === recordedName && Number.isFinite(r.lat) && Number.isFinite(r.lon));
  assert(exact.length <= 1, `Ambiguous coordinate ${key}`);
  const point = exact[0];
  return {stationNumber: `M${index + 11}`, id: match.stationId, japanese, english, korean,
    cardCode, recordedName, coordinate: point ? {lat: point.lat, lon: point.lon, qid: point.qid} : null,
    art, motifKo, motifEn};
});
assert.equal(rows.length, 20);
assert.equal(expectedOrder.length, rows.length);
assert.equal(new Set(rows.map((r) => r.id)).size, rows.length);
const report = {checked: '2026-11-18', id, operator, closed: false, routeMap, icScope,
  coordinateSource: coordinateAsset.source,
  coordinateHolds: rows.filter((row) => row.coordinate == null).map((row) => row.stationNumber),
  scope: 'Osaka Metro M11–M30 only; Kita-Osaka Kyuko through-service excluded', rows};
const target = new URL('docs/design/stamp-book-midosuji-2026-11-18/stations.json', root);
const output = JSON.stringify(report, null, 2) + '\n';
const q = (s) => JSON.stringify(s).replaceAll('$', '\\$');
const dart = new URL('lib/src/features/station_stamps/domain/stamp_book_midosuji.g.dart', root);
assert.deepEqual(report.coordinateHolds, [], 'Do not export incomplete coordinates');
const dartOutput = `// Generated by tool/audit_stamp_book_midosuji.mjs.\npart of 'stamp_book_catalog.dart';\n
const midosujiBookStations = <StampStation>[
${rows.map((r) => `  StampStation(${q(r.id)}, ${q(r.japanese)}, ${q(r.korean)}, ${q(r.english)}),`).join('\n')}
];

const midosujiBookCoordinates = <(double, double)>[
${rows.map((r) => `  (${r.coordinate.lat}, ${r.coordinate.lon}),`).join('\n')}
];

const midosujiBookArt = <({String id, String asset, String ko, String en})>[
${rows.map((r) => `  (id: ${q(r.id)}, asset: ${q(r.art)}, ko: ${q(r.motifKo)}, en: ${q(r.motifEn)}),`).join('\n')}
];

const midosujiBookStationAliases = <String, String>{
${rows.filter((r) => r.japanese !== r.recordedName).map((r) => `  ${q(r.id)}: ${q(r.recordedName)},`).join('\n')}
};
`;
if (process.argv.includes('--check')) {
  assert.deepEqual(JSON.parse(fs.readFileSync(target, 'utf8')), report);
  const tokens = (value) => value.match(/"(?:\\.|[^"\\])*"|'(?:\\.|[^'\\])*'|\w+|[^\s,]/g);
  assert.deepEqual(tokens(fs.readFileSync(dart, 'utf8')), tokens(dartOutput));
} else {
  fs.mkdirSync(new URL('./', target), {recursive: true});
  fs.writeFileSync(target, output);
  fs.writeFileSync(dart, dartOutput);
}
console.log(JSON.stringify({official: 20, verifiedCode: rows.length, exactCoordinates: 20 - report.coordinateHolds.length, holds: report.coordinateHolds}));
