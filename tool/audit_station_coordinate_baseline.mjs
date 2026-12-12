import { readFile, writeFile } from 'node:fs/promises'
import { resolve } from 'node:path'
import { loadStations, parseCsv, readJson, codeKey, normalizeStationName } from './lib/station_coordinate_data.mjs'
import { selectCoordinateCandidate, distanceMeters } from './lib/station_coordinate_matcher.mjs'
const root = resolve(import.meta.dirname, '..')
const stations = await loadStations(root)
const ko = parseCsv(await readFile(resolve(root, 'assets/data/stations/station_names_ko_by_code.csv'), 'utf8'))
const asset = await readJson(resolve(root, 'assets/data/stations/station_coordinates_by_code.json'))
const existing = new Map(asset.records.filter((r) => !r.evidence || r.replacesQid).map((r) => [codeKey(r.code), r]))
const withheld = await readJson(resolve(root, 'tool/station_coordinate_withheld.json'), { records: [] })
for (const r of withheld.records) existing.set(codeKey(r.code), r)
const originalEntities = await readJson(resolve(root, 'tool/.cache/station_coordinate_entities_v1.json'))
const exact = await readJson(resolve(root, 'tool/.cache/station_coordinate_candidates_v2.json'))
const countries = await readJson(resolve(root, 'tool/.cache/station_coordinate_countries_v1.json'))
const search = await readJson(resolve(root, 'tool/.cache/station_coordinate_search_v1.json'), {})
const wiki = await readJson(resolve(root, 'tool/.cache/station_coordinate_wikipedia_links_v1.json'), { candidates: [] })
const changed = []; const unresolved = []; let unchanged = 0
const operatorsByName = new Map()
for (const s of stations.values()) { const ops = operatorsByName.get(s.name) ?? new Set(); ops.add(s.operator); operatorsByName.set(s.name, ops) }
for (const row of ko.filter((r) => r.match_evidence === 'station_name_only' || operatorsByName.get(r.station_name_ja)?.size > 1)) {
  const key = [row.region_code, row.line_code, row.station_code].join('/')
  const station = stations.get(key)
  if (!station || !existing.has(key)) continue
  const originalPoints = [...new Map((originalEntities[row.wikidata_id] ?? []).map((p) => [`${p.lat},${p.lon}`, p])).values()]
  if (originalPoints.length !== 1) continue
  const old = { ...originalPoints[0], qid: row.wikidata_id }
  const pool = new Map((exact[station.name] ?? []).filter((c) => countries[c.qid]?.includes('Q17')).map((c) => [c.qid, c]))
  for (const c of [...(search[station.name]?.candidates ?? []), ...wiki.candidates]) {
    if (normalizeStationName(c.name) === normalizeStationName(station.name)) pool.set(c.qid, c)
  }
  const selected = selectCoordinateCandidate(station, [...pool.values()])
  if (!selected) { unresolved.push({ ...station, oldQid: old.qid, candidates: [...pool.values()].map((c) => ({ qid: c.qid, name: c.name, lines: c.lines, operators: c.operators, description: c.description, points: c.points })) }); continue }
  if (old.qid === selected.candidate.qid && distanceMeters(old, selected.point) < 50) { unchanged++; continue }
  changed.push({ ...station, qid: selected.candidate.qid, lat: selected.point.lat, lon: selected.point.lon, replacesQid: old.replacesQid ?? old.qid, distanceKm: +(distanceMeters(old, selected.point) / 1000).toFixed(3), evidence: { method: 'baseline_identity_recheck', matchedLine: selected.line ?? null, matchedOperator: selected.operator ?? null, pointRule: selected.point.pointEvidence, wikidataLabel: selected.candidate.name, country: 'Q17', reviewedAt: '2026-10-27', sources: [`https://www.wikidata.org/wiki/${selected.candidate.qid}`] } })
}
const mode = process.argv.find((arg) => arg.startsWith('--mode='))?.slice(7)
if (process.argv.includes('--write-corrections')) await writeFile(resolve(root, 'tool/station_coordinate_corrections.json'), `${JSON.stringify({ schema: 1, source: 'Wikidata P625 (CC0)', records: changed }, null, 2)}\n`)
if (process.argv.includes('--write-unresolved')) await writeFile(resolve(root, 'tool/.cache/baseline_coordinate_unresolved.json'), JSON.stringify(unresolved))
console.log(JSON.stringify(mode === 'changed' ? changed : mode === 'unresolved' ? unresolved : { checked: changed.length + unresolved.length + unchanged, changed: changed.length, unchanged, unresolved: unresolved.length, farChanges: changed.filter((r) => r.distanceKm > 5).map(({ evidence, ...r }) => r) }))
