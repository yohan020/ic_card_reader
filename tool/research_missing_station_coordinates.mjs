// Fetch public station metadata only; never send user/card information.
import { mkdir, writeFile } from 'node:fs/promises'
import { resolve } from 'node:path'
import { readFile } from 'node:fs/promises'
import { loadStations, readJson, codeKey, nonPointReason, sparql, parseCsv, writeJsonAtomic } from './lib/station_coordinate_data.mjs'

const root = resolve(import.meta.dirname, '..')
const stations = await loadStations(root)
const current = await readJson(resolve(root, 'assets/data/stations/station_coordinates_by_code.json'))
const present = new Set(current.records.map((r) => codeKey(r.code)))
const missing = [...stations.values()].filter((r) => !present.has(codeKey(r.code)) && !nonPointReason(r))
const operatorsByName = new Map()
for (const s of stations.values()) { const ops = operatorsByName.get(s.name) ?? new Set(); ops.add(s.operator); operatorsByName.set(s.name, ops) }
const auditNames = process.argv.includes('--audit-baseline') ? parseCsv(await readFile(resolve(root, 'assets/data/stations/station_names_ko_by_code.csv'), 'utf8')).filter((r) => r.match_evidence === 'station_name_only' || operatorsByName.get(r.station_name_ja)?.size > 1).map((r) => r.station_name_ja) : []
const names = [...new Set([...missing.map((r) => r.name), ...auditNames])]
const cachePath = resolve(root, 'tool/.cache/station_coordinate_candidates_v2.json')
await mkdir(resolve(root, 'tool/.cache'), { recursive: true })
const cache = await readJson(cachePath, {})
const pending = names.filter((name) => cache[name] == null)
const maxBatches = Number(process.argv.find((v) => v.startsWith('--max-batches='))?.split('=')[1] ?? Infinity)
const escape = (s) => JSON.stringify(s)
for (let offset = 0, batch = 0; offset < pending.length && batch < maxBatches; offset += 20, batch++) {
  const selected = pending.slice(offset, offset + 20)
  const values = selected.flatMap((name) => [name, `${name}駅`, `${name}停留場`, `${name}停留所`, `${name}信号場`].map((label) => `(${escape(name)} ${escape(label)}@ja)`)).join(' ')
  const query = `SELECT DISTINCT ?source ?item ?name ?description ?coordinate ?lineName ?operatorName WHERE {
    VALUES (?source ?matched) { ${values} }
    ?item (rdfs:label|skos:altLabel) ?matched; wdt:P625 ?coordinate; rdfs:label ?name.
    FILTER(LANG(?name) = 'ja')
    VALUES ?type { wd:Q55488 wd:Q2175765 wd:Q928830 }
    ?item wdt:P31/wdt:P279* ?type.
    OPTIONAL { ?item schema:description ?description. FILTER(LANG(?description) = 'ja') }
    OPTIONAL { ?item wdt:P81 ?line. ?line (rdfs:label|skos:altLabel) ?lineName. FILTER(LANG(?lineName) = 'ja') }
    OPTIONAL { ?item wdt:P137 ?operator. ?operator (rdfs:label|skos:altLabel) ?operatorName. FILTER(LANG(?operatorName) = 'ja') }
  }`
  const rows = await sparql(query)
  const result = Object.fromEntries(selected.map((name) => [name, new Map()]))
  for (const row of rows) {
    const point = /^Point\(([-\d.]+) ([-\d.]+)\)$/.exec(row.coordinate.value)
    if (!point) continue
    const lon = Number(point[1]); const lat = Number(point[2])
    if (!(lat >= 24 && lat <= 46 && lon >= 122 && lon <= 154)) continue
    const qid = row.item.value.split('/').at(-1)
    const byId = result[row.source.value]
    if (!byId) continue
    const candidate = byId.get(qid) ?? { qid, name: row.name.value, description: row.description?.value ?? '', points: [], lines: [], operators: [] }
    if (!candidate.points.some((p) => p.lat === lat && p.lon === lon)) candidate.points.push({ lat, lon })
    if (row.lineName && !candidate.lines.includes(row.lineName.value)) candidate.lines.push(row.lineName.value)
    if (row.operatorName && !candidate.operators.includes(row.operatorName.value)) candidate.operators.push(row.operatorName.value)
    byId.set(qid, candidate)
  }
  for (const name of selected) cache[name] = [...result[name].values()]
  await writeJsonAtomic(cachePath, cache)
  console.log(`Public coordinate candidates: ${Object.keys(cache).length}/${names.length}`)
  await new Promise((r) => setTimeout(r, 800))
}
let none = 0; let one = 0; let multiple = 0
for (const name of names) { const candidates = cache[name]; if (!candidates) continue; if (!candidates.length) none++; else if (candidates.length === 1) one++; else multiple++ }
console.log(JSON.stringify({ missingCodeTargets: missing.length, uniqueNameTargets: names.length, cachedNames: Object.keys(cache).length, none, one, multiple }))
