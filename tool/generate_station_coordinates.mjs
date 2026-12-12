import { readFile, writeFile, mkdir } from 'node:fs/promises'
import { resolve } from 'node:path'
import { fileURLToPath } from 'node:url'
import { dirname } from 'node:path'
import { validateCoverage } from './lib/station_coordinate_validation.mjs'
import { stampCoordinateAdditions } from './lib/stamp_coordinate_additions.mjs'
import { parseCsv, loadStations, readJson } from './lib/station_coordinate_data.mjs'

const root = resolve(dirname(fileURLToPath(import.meta.url)), '..')
const normalizedName = (name) => name.normalize('NFKC').replace(/\s*\([^)]*\)/g, '').replace(/\s/g, '').replace(/駅$/, '')
const cachePath = resolve(root, 'tool/.cache/station_coordinate_entities_v1.json')
const cache = await readJson(cachePath, {})
const stations = new Map([...(await loadStations(root)).values()].map((s) => [s.code.join('-'), s]))
const mapped = parseCsv(await readFile(resolve(root, 'assets/data/stations/station_names_ko_by_code.csv'), 'utf8'))
const ids = [...new Set(mapped.map((row) => row.wikidata_id).filter((id) => /^Q\d+$/.test(id)))]
await mkdir(dirname(cachePath), { recursive: true })
const pending = ids.filter((id) => cache[id] == null)
for (let start = 0; start < pending.length; start += 200) {
  const batch = pending.slice(start, start + 200)
  const query = `SELECT ?item ?label ?coordinate WHERE { VALUES ?item { ${batch.map((id) => `wd:${id}`).join(' ')} } ?item wdt:P625 ?coordinate; rdfs:label ?label. FILTER(LANG(?label)="ja") }`
  let response
  for (let attempt = 0; attempt < 3; attempt++) {
    try {
      response = await fetch(`https://query.wikidata.org/sparql?format=json&query=${encodeURIComponent(query)}`, {
        headers: { Accept: 'application/sparql-results+json', 'User-Agent': 'ICCardReaderStationCoordinateBuilder/1.0 (https://github.com/yohan020/ic_card_reader)' },
        signal: AbortSignal.timeout(45000),
      })
      if (response.ok) break
      if (![429, 502, 503, 504].includes(response.status)) throw new Error(`Wikidata HTTP ${response.status}`)
    } catch (error) { if (attempt === 2) throw error }
    await new Promise((resolve) => setTimeout(resolve, 2500 * (attempt + 1)))
  }
  if (!response?.ok) throw new Error(`Wikidata request did not succeed: ${response?.status}`)
  const json = await response.json()
  const entries = Object.fromEntries(batch.map((id) => [id, []]))
  for (const row of json.results.bindings) {
    const id = row.item.value.split('/').at(-1)
    const point = /^Point\(([-\d.]+) ([-\d.]+)\)$/.exec(row.coordinate.value)
    if (!point || !entries[id]) continue
    const lon = Number(point[1]); const lat = Number(point[2])
    if (!(lat >= 24 && lat <= 46 && lon >= 122 && lon <= 154)) continue
    entries[id].push({ name: row.label.value, lat, lon })
  }
  Object.assign(cache, entries)
  await writeFile(cachePath, JSON.stringify(cache))
  console.log(`Wikidata coordinate batches: ${Math.min(start + 200, pending.length)}/${pending.length}`)
  await new Promise((resolve) => setTimeout(resolve, 750))
}
const records = new Map()
let skipped = 0
for (const row of mapped) {
  const key = [row.region_code, row.line_code, row.station_code].join('-')
  const station = stations.get(key)
  const points = cache[row.wikidata_id] ?? []
  const unique = [...new Map(points.map((p) => [`${p.lat},${p.lon}`, p])).values()]
  if (!station || unique.length !== 1 || normalizedName(station.name) !== normalizedName(row.station_name_ja) || normalizedName(station.name) !== normalizedName(unique[0].name)) { skipped++; continue }
  // A prior code-scoped QID match is required. No runtime geocoding or fuzzy search.
  records.set(key, { ...station, lat: unique[0].lat, lon: unique[0].lon, qid: row.wikidata_id })
}
const output = { schema: 1, source: 'Wikidata P625 (CC0)', generatedAt: new Date().toISOString(), records: [...records.values()] }
const supplement = JSON.parse(await readFile(resolve(root, 'tool/station_coordinate_supplement.json'), 'utf8'))
const exclusions = JSON.parse(await readFile(resolve(root, 'tool/station_coordinate_exclusions.json'), 'utf8'))
const corrections = JSON.parse(await readFile(resolve(root, 'tool/station_coordinate_corrections.json'), 'utf8'))
const withheld = JSON.parse(await readFile(resolve(root, 'tool/station_coordinate_withheld.json'), 'utf8'))
const additional = await readJson(resolve(root, 'tool/station_coordinate_additional_locations.json'))
if (supplement.schema !== 1 || exclusions.schema !== 1) throw new Error('Unsupported coordinate supplement schema')
if (corrections.schema !== 1 || withheld.schema !== 1) throw new Error('Unsupported coordinate correction schema')
const correctionKeys = new Set()
for (const record of [...corrections.records, ...withheld.records]) {
  const key = record.code.join('-')
  const previous = records.get(key)
  if (correctionKeys.has(key) || !previous || previous.qid !== record.replacesQid ||
      ['name', 'operator', 'line'].some((field) => previous[field] !== record[field])) throw new Error(`Stale/duplicate coordinate correction: ${key}`)
  correctionKeys.add(key)
  if (record.reason) records.delete(key)
  else records.set(key, record)
}
for (const record of supplement.records) {
  const key = record.code.join('-')
  if (records.has(key)) throw new Error(`Supplement overlaps original mapping: ${key}`)
  records.set(key, record)
}
if (additional.schema !== 1) throw new Error('Unsupported additional locations schema')
for (const record of additional.records) {
  const key = record.code.join('-')
  if (records.has(key) || record.kind !== 'facility' || record.evidence?.method !== 'named_facility_review') throw new Error(`Invalid additional facility: ${key}`)
  records.set(key, record)
}
output.groups = additional.groups
for (const record of stampCoordinateAdditions(records)) {
  const key = record.code.join('-')
  if (records.has(key)) throw new Error(`Stamp coordinate overlaps existing code: ${key}`)
  records.set(key, record)
}
output.records = [...records.values()].sort((a, b) => a.code[0] - b.code[0] || a.code[1] - b.code[1] || a.code[2] - b.code[2])
const addedKeys = new Set([...additional.records, ...additional.groups].map((r) => r.code.join('/')))
const remaining = exclusions.records.filter((r) => !addedKeys.has(r.code.join('/')))
const coverage = validateCoverage(new Map([...stations.values()].map((s) => [s.code.join('/'), s])), output.records, [...remaining, ...withheld.records], output.groups)
await writeFile(resolve(root, 'assets/data/stations/station_coordinates_by_code.json'), `${JSON.stringify(output)}\n`)
console.log(`Coordinate asset: ${records.size} code-scoped records; ${skipped} unmatched/missing/non-unique skipped`)
console.log(JSON.stringify(coverage))
