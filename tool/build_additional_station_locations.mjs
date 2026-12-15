// Reviewed code membership only; never resolve a composite code to its first name.
import { resolve } from 'node:path'
import { loadStations, readJson } from './lib/station_coordinate_data.mjs'
import { writeFile } from 'node:fs/promises'
const root = resolve(import.meta.dirname, '..')
const stations = await loadStations(root)
const asset = await readJson(resolve(root, 'assets/data/stations/station_coordinates_by_code.json'))
const excluded = await readJson(resolve(root, 'tool/station_coordinate_exclusions.json'))
const points = new Map(asset.records.map((r) => [r.code.join('/'), r]))
const facilities = [
  ['0/96/255', 'Q24014029', 34.987222222, 135.7425, 'https://www.kyotorailwaymuseum.jp/'],
  ['0/170/99', 'Q3915461', 35.72436111, 139.8191667, 'https://www.tobu.co.jp/museum/guide/access/'],
  ['0/209/255', 'Q11660619', 35.587858, 139.592386, 'https://www.denbus.jp/info.html'],
  ['1/165/126', 'Q11105298', 35.19555556, 136.8675, 'https://www.meitetsu.co.jp/profile/news/2023/__icsFiles/afieldfile/2023/11/01/231101_biwajimahp.pdf'],
]
const members = {
  '0/127/72': ['0/24/12', '0/208/39'],
  '0/127/116': ['0/41/22', '0/169/14'],
  '0/127/117': ['0/41/31', '0/157/21'],
  '0/127/185': ['0/41/39', '0/182/5'],
  '0/127/226': ['0/3/34', '0/246/51'],
  '0/127/227': ['0/3/34', '0/246/53'],
  '0/128/15': ['0/35/9', '2/129/28', '2/130/28', '2/131/28', '2/147/1', '2/157/1'],
  '0/128/27': ['2/133/27', '2/147/5'],
  '0/128/28': ['0/1/232', '2/129/28', '2/130/28', '2/131/28', '2/147/1', '2/157/1'],
  '0/128/36': ['0/95/1', '2/129/36', '2/177/1', '2/231/1'],
  '0/128/42': ['0/12/12', '2/129/42', '2/227/1'],
  '0/128/60': ['0/1/251', '2/147/60', '2/157/34', '2/250/190', '2/255/181', '2/251/217'],
  '0/128/62': ['2/143/68', '2/143/70', '2/143/72', '2/143/73'],
  '0/128/80': ['2/143/73', '2/143/75', '2/143/77', '2/143/79'],
  '0/128/84': ['0/108/199', '2/159/11'],
  '0/128/85': ['2/197/86', '2/159/55'],
  '0/128/90': ['2/197/66', '2/233/7'],
  '0/128/94': ['2/139/163', '2/139/165', '2/139/166'],
  '0/128/95': ['2/200/138', '2/200/140', '2/200/142', '2/200/144', '2/200/146', '2/200/150', '2/201/152'],
  '0/128/182': ['0/1/144', '1/129/58', '1/140/1', '1/165/120', '2/239/1'],
  '0/128/241': ['0/48/91', '1/152/1'],
  '0/128/244': ['0/73/27', '1/152/75'],
}
const routeSources = {
  '0/128/62': 'https://www.hanshin.co.jp/global/korea/pdf/map.pdf',
  '0/128/80': 'https://www.hanshin.co.jp/global/korea/pdf/map.pdf',
  '0/128/94': 'https://www.city.kyoto.lg.jp/kotsu/page/0000009295.html',
  '0/128/95': 'https://www.keihan.co.jp/traffic/time-fare/time.html',
}
const records = facilities.map(([key, qid, lat, lon, source]) => {
  const station = stations.get(key)
  if (!station || !excluded.records.some((r) => r.code.join('/') === key)) throw new Error(`Unreviewed facility: ${key}`)
  return { ...station, qid, lat, lon, kind: 'facility', evidence: { method: 'named_facility_review', wikidataLabel: station.name.replace(/^\*\s*/, ''), country: 'Q17', reviewedAt: '2026-10-27', sources: [`https://www.wikidata.org/wiki/${qid}`, source] } }
})
const groups = Object.entries(members).map(([key, codes]) => {
  const station = stations.get(key)
  if (!station || !excluded.records.some((r) => r.code.join('/') === key && r.reason === 'composite_or_route_code')) throw new Error(`Unreviewed composite: ${key}`)
  const members = codes.map((code) => {
    const p = points.get(code)
    if (!p) throw new Error(`Missing composite member: ${code}`)
    return { code: p.code, name: p.name, operator: p.operator, line: p.line, qid: p.qid, lat: p.lat, lon: p.lon }
  })
  const names = new Set(members.map((p) => p.name))
  if (!routeSources[key] && station.name.split('、').some((n) => !names.has(n))) throw new Error(`Incomplete named membership: ${key}`)
  return { ...station, kind: routeSources[key] ? 'route_group' : 'station_complex', members, evidence: { method: 'explicit_code_membership', reviewedAt: '2026-10-27', sources: ['assets/data/stations/yoiko_station_codes.csv', ...(routeSources[key] ? [routeSources[key]] : []), ...members.map((p) => `https://www.wikidata.org/wiki/${p.qid}`)] } }
})
await writeFile(resolve(root, 'tool/station_coordinate_additional_locations.json'), `${JSON.stringify({ schema: 1, source: 'Wikidata P625 (CC0)', records, groups }, null, 2)}\n`)
console.log(JSON.stringify({ facilities: records.length, groups: groups.length, members: groups.reduce((n, g) => n + g.members.length, 0) }))
