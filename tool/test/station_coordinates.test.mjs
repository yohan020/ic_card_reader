import assert from 'node:assert/strict'
import test from 'node:test'
import { resolve } from 'node:path'
import { loadStations, parseCsv, normalizeStationName, nonPointReason, readJson } from '../lib/station_coordinate_data.mjs'
import { selectCoordinateCandidate, selectPoint, linesMatch } from '../lib/station_coordinate_matcher.mjs'
import { validateCoordinateEntry, validateCoverage } from '../lib/station_coordinate_validation.mjs'

const station = { code: [0, 1, 2], name: '東京', operator: 'JR東日本', line: '東海道線' }
const entry = { ...station, lat: 35.68, lon: 139.76, qid: 'Q123' }
const candidate = { qid: 'Q123', name: '東京駅', description: '', points: [{ lat: 35.68, lon: 139.76 }], operators: ['JR東日本'], lines: ['東海道本線'] }

test('CSV preserves quoted commas, escaped quotes and multiline fields', () => {
  assert.deepEqual(parseCsv('a,b\r\n1,"two,three"\r\n2,"a""b\nline"\n'), [{ a: '1', b: 'two,three' }, { a: '2', b: 'a"b\nline' }])
  assert.throws(() => parseCsv('a,b\n1,"unclosed'), /Unclosed/)
})
test('station suffixes, qualifiers and small-ke spelling normalize for offline matching only', () => {
  assert.equal(normalizeStationName('長谷駅 (神奈川県)'), '長谷')
  assert.equal(normalizeStationName('鶴ヶ島駅'), '鶴ケ島')
  assert.equal(normalizeStationName('大和川停留場'), '大和川')
})
test('generic main-line and numbered-only strings cannot resolve a station', () => {
  assert.equal(linesMatch('本線', '別の鉄道本線'), false)
  assert.equal(linesMatch('1号線 浅草線', '都営浅草線'), true)
})
test('operator evidence and contradictions disambiguate names', () => {
  const wrong = { ...candidate, qid: 'Q456', operators: ['別会社'] }
  assert.equal(selectCoordinateCandidate(station, [candidate, wrong]).candidate.qid, 'Q123')
  assert.equal(selectCoordinateCandidate(station, [wrong]), null)
})
test('exact current station name wins over a former-name alias, not arbitrary first item', () => {
  const oldAlias = { ...candidate, name: '東東京駅', qid: 'Q456' }
  assert.equal(selectCoordinateCandidate(station, [oldAlias, candidate]).candidate.qid, 'Q123')
  assert.equal(selectCoordinateCandidate(station, [candidate, { ...candidate, qid: 'Q456' }]), null)
})
test('description identity can explain incomplete operator statements', () => {
  const described = { ...candidate, operators: ['前の会社'], description: 'JR東日本の駅' }
  assert.equal(selectCoordinateCandidate(station, [described]).candidate.qid, 'Q123')
  assert.equal(selectCoordinateCandidate(station, [{ ...candidate, operators: [], lines: [] }]), null)
})
test('small coordinate differences retain a real source point; separated platforms require review', () => {
  const a = { lat: 35.68, lon: 139.76 }; const b = { lat: 35.68001, lon: 139.76001 }
  const selected = selectPoint([a, b])
  assert.ok(selected.lat === a.lat || selected.lat === b.lat)
  assert.equal(selectPoint([a, { lat: 36, lon: 140 }]), null)
})
test('coordinate guard rejects stale identities, non-numbers and missing source evidence', () => {
  validateCoordinateEntry(station, entry)
  for (const changed of [{ ...entry, operator: '別' }, { ...entry, lat: NaN }, { ...entry, lon: 180 }, { ...entry, lat: '35' }, { ...entry, qid: 'bad' }, { ...entry, evidence: { country: 'Q17' } }]) {
    assert.throws(() => validateCoordinateEntry(station, changed))
  }
})
test('coverage guard rejects unreviewed omissions and fake area exclusions', () => {
  const stations = new Map([['0/1/2', station]])
  assert.deepEqual(validateCoverage(stations, [entry], []), { total: 1, coordinates: 1, excluded: 0 })
  assert.throws(() => validateCoverage(stations, [], []), /Unreviewed/)
  assert.throws(() => validateCoverage(stations, [entry, entry], []), /Duplicate/)
  assert.throws(() => validateCoverage(stations, [], [{ ...station, reason: 'area_code' }]), /exclusion/)
  assert.throws(() => validateCoverage(stations, [], [{ ...station, reason: null }]), /exclusion/)
})
test('area, pass and multi-station codes are never assigned an arbitrary station point', () => {
  assert.equal(nonPointReason({ ...station, code: [0, 0, 240] }), 'area_code')
  assert.equal(nonPointReason({ ...station, name: '* 全線' }), 'non_station_special_code')
  assert.equal(nonPointReason({ ...station, name: '1日フリー乗車券' }), 'non_station_special_code')
  assert.equal(nonPointReason({ ...station, operator: '連絡駅', name: '京津線' }), 'composite_or_route_code')
  assert.equal(nonPointReason({ ...station, operator: '連絡駅', name: 'A、B' }), 'composite_or_route_code')
})
test('shipped complete code partition and all supplemental source snapshots validate', async () => {
  const root = resolve(import.meta.dirname, '../..')
  const stations = await loadStations(root)
  const asset = await readJson(resolve(root, 'assets/data/stations/station_coordinates_by_code.json'))
  const supplement = await readJson(resolve(root, 'tool/station_coordinate_supplement.json'))
  const excluded = await readJson(resolve(root, 'tool/station_coordinate_exclusions.json'))
  const withheld = await readJson(resolve(root, 'tool/station_coordinate_withheld.json'))
  const corrections = await readJson(resolve(root, 'tool/station_coordinate_corrections.json'))
  const additional = await readJson(resolve(root, 'tool/station_coordinate_additional_locations.json'))
  const addedKeys = new Set([...additional.records, ...additional.groups].map((r) => r.code.join('/')))
  const remaining = excluded.records.filter((r) => !addedKeys.has(r.code.join('/')))
  assert.deepEqual(validateCoverage(stations, asset.records, [...remaining, ...withheld.records], asset.groups), { total: 8567, coordinates: 8488, excluded: 57, groups: 22 })
  assert.equal(additional.records.length, 4)
  assert.equal(additional.groups.length, 22)
  assert.equal(asset.groups.reduce((n, g) => n + g.members.length, 0), 72)
  for (const group of asset.groups) {
    assert.equal(group.lat, undefined)
    assert.equal(group.lon, undefined)
    const corrupt = structuredClone(asset.groups)
    corrupt.find((g) => g.code.join('/') === group.code.join('/')).members[0].lat += 1
    assert.throws(() => validateCoverage(stations, asset.records, [...remaining, ...withheld.records], corrupt), /member/)
  }
  assert.equal(asset.groups.find((r) => r.code.join('/') === '0/128/27').members.some((m) => m.operator === '西日本旅客鉄道'), false)
  assert.equal(corrections.records.length, 164)
  assert.equal(withheld.records.length, 1)
  assert.equal(supplement.records.length, 444)
  for (const record of supplement.records) {
    validateCoordinateEntry(stations.get(record.code.join('/')), record)
    assert.equal(record.evidence.country, 'Q17')
  }
  const byKey = new Map(asset.records.map((r) => [r.code.join('/'), r]))
  assert.equal(byKey.get('3/215/101').qid, 'Q901130')
  assert.equal(byKey.get('0/143/23').qid, 'Q858830')
  assert.equal(byKey.get('0/24/8').lat, 35.576666666)
  assert.equal(byKey.get('0/42/12').lat, 35.574722222)
  assert.equal(byKey.get('0/206/20').lat, 35.575694444)
  assert.equal(byKey.get('2/201/170').lat, 34.97963889)
  for (const record of corrections.records) {
    validateCoordinateEntry(stations.get(record.code.join('/')), record)
    assert.deepEqual(byKey.get(record.code.join('/')), record)
  }
  assert.equal(byKey.get('0/240/62').qid, 'Q905732') // Tokyo Mita, not Hyogo Sanda.
  assert.equal(byKey.get('0/108/3').qid, 'Q11659999') // Kumoi, not Korea's Unjeong.
  assert.equal(byKey.get('0/228/87').qid, 'Q1077988') // Tokyo Metro Urayasu.
  assert.equal(byKey.get('2/184/59').qid, 'Q11614031') // Hankai Funao.
  assert.equal(byKey.has('1/182/22'), false) // Wrong homonym withheld, not guessed.
})
