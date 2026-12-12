import { resolve } from 'node:path'
import { loadStations, readJson, codeKey, nonPointReason } from './lib/station_coordinate_data.mjs'
import { selectCoordinateCandidate } from './lib/station_coordinate_matcher.mjs'
const root = resolve(import.meta.dirname, '..')
const stations = await loadStations(root)
const current = await readJson(resolve(root, 'assets/data/stations/station_coordinates_by_code.json'))
const present = new Set(current.records.map((r) => codeKey(r.code)))
const cache = await readJson(resolve(root, 'tool/.cache/station_coordinate_candidates_v2.json'))
const selected = []; const unresolved = []
for (const station of stations.values()) {
  if (present.has(codeKey(station.code)) || nonPointReason(station)) continue
  const result = selectCoordinateCandidate(station, cache[station.name] ?? [])
  if (result) selected.push({ key: codeKey(station.code), ...station, qid: result.candidate.qid, label: result.candidate.name, lat: result.point.lat, lon: result.point.lon, lineEvidence: result.line ?? null, operatorEvidence: result.operator ?? null, pointEvidence: result.point.pointEvidence })
  else unresolved.push({ key: codeKey(station.code), ...station, candidates: (cache[station.name] ?? []).map((c) => ({ qid: c.qid, label: c.name, lines: c.lines.filter((l) => l.length > 2).slice(0, 7), operators: c.operators.filter((o) => o.length > 2).slice(0, 3), points: c.points })) })
}
const only = process.argv.find((arg) => arg.startsWith('--only='))?.slice(7)
const report = only ? unresolved.filter((r) => r.name === only) : process.argv.includes('--brief') ? unresolved.map(({ candidates, ...r }) => ({ ...r, candidates: candidates.map((c) => `${c.qid}:${c.label}`) })) : process.argv.includes('--selected') ? selected : process.argv.includes('--unresolved') ? unresolved : { selected: selected.length, unresolved: unresolved.length, missingName: unresolved.filter((r) => !r.candidates.length).length }
console.log(JSON.stringify(report))
