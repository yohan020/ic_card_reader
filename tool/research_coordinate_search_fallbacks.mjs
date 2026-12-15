import { writeFile } from 'node:fs/promises'
import { resolve } from 'node:path'
import { readFile } from 'node:fs/promises'
import { readJson, sparql, loadStations, codeKey, nonPointReason, parseCsv, writeJsonAtomic } from './lib/station_coordinate_data.mjs'
import { selectCoordinateCandidate } from './lib/station_coordinate_matcher.mjs'
const root = resolve(import.meta.dirname, '..')
const path = resolve(root, 'tool/.cache/station_coordinate_candidates_v2.json')
const cache = await readJson(path)
const searches = await readJson(resolve(root, 'tool/.cache/station_coordinate_search_v1.json'), {})
const present = new Set((await readJson(resolve(root, 'assets/data/stations/station_coordinates_by_code.json'))).records.map((r) => codeKey(r.code)))
const auditNames = process.argv.includes('--audit-baseline') ? (await readJson(resolve(root, 'tool/.cache/baseline_coordinate_unresolved.json'), [])).map((r) => r.name) : []
const targets = [...new Set([...[...(await loadStations(root)).values()].filter((s) => !present.has(codeKey(s.code)) && !nonPointReason(s) && !selectCoordinateCandidate(s, cache[s.name] ?? [])).map((s) => s.name), ...auditNames])].filter((name) => name !== '京津線')
for (const name of targets) {
  if (searches[name]?.candidates) continue
  if (!searches[name]) {
    const url = new URL('https://www.wikidata.org/w/api.php')
    for (const [key, value] of Object.entries({ action: 'wbsearchentities', search: `${name.replaceAll('ケ', 'ヶ')}駅`, language: 'ja', uselang: 'ja', format: 'json', limit: '10', type: 'item' })) url.searchParams.set(key, value)
    const response = await fetch(url, { headers: { 'User-Agent': 'ICCardReaderCoordinateCoverage/2.0 (https://github.com/yohan020/ic_card_reader)' }, signal: AbortSignal.timeout(30000) })
    if (!response.ok) throw new Error(`Wikidata search HTTP ${response.status}`)
    const json = await response.json()
    searches[name] = json.search.map((r) => ({ qid: r.id, label: r.label, description: r.description ?? '' }))
    await writeJsonAtomic(resolve(root, 'tool/.cache/station_coordinate_search_v1.json'), searches)
    await new Promise((r) => setTimeout(r, 500))
  }
  const ids = searches[name].map((r) => r.qid)
  if (!ids.length) { console.log(`No search candidates: ${name}`); continue }
  const rows = await sparql(`SELECT DISTINCT ?item ?name ?description ?coordinate ?lineName ?operatorName WHERE {
    VALUES ?item { ${ids.map((id) => `wd:${id}`).join(' ')} }
    ?item wdt:P17 wd:Q17; wdt:P625 ?coordinate; rdfs:label ?name.
    FILTER(LANG(?name) = 'ja')
    OPTIONAL { ?item schema:description ?description. FILTER(LANG(?description) = 'ja') }
    OPTIONAL { ?item wdt:P81 ?line. ?line (rdfs:label|skos:altLabel) ?lineName. FILTER(LANG(?lineName) = 'ja') }
    OPTIONAL { ?item wdt:P137 ?operator. ?operator (rdfs:label|skos:altLabel) ?operatorName. FILTER(LANG(?operatorName) = 'ja') }
  }`)
  const candidates = new Map()
  for (const row of rows) {
    const point = /^Point\(([-\d.]+) ([-\d.]+)\)$/.exec(row.coordinate.value)
    if (!point) continue
    const qid = row.item.value.split('/').at(-1)
    const candidate = candidates.get(qid) ?? { qid, name: row.name.value, description: row.description?.value ?? '', points: [], lines: [], operators: [], discovery: `Wikidata search: ${name}駅` }
    const lat = Number(point[2]); const lon = Number(point[1])
    if (lat < 24 || lat > 46 || lon < 122 || lon > 154) continue
    if (!candidate.points.some((p) => p.lat === lat && p.lon === lon)) candidate.points.push({ lat, lon })
    if (row.lineName && !candidate.lines.includes(row.lineName.value)) candidate.lines.push(row.lineName.value)
    if (row.operatorName && !candidate.operators.includes(row.operatorName.value)) candidate.operators.push(row.operatorName.value)
    candidates.set(qid, candidate)
  }
  // Search candidates are not exact-label matches: a reviewed code mapping is
  // required before importing them; never silently mix into the exact cache.
  searches[name] = { hits: searches[name], candidates: [...candidates.values()] }
  await writeJsonAtomic(resolve(root, 'tool/.cache/station_coordinate_search_v1.json'), searches)
  console.log(`Search review ${name}: ${candidates.size} coordinate candidates`)
}
