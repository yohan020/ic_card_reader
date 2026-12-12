import { writeFile } from 'node:fs/promises'
import { resolve } from 'node:path'
import { readJson, sparql, writeJsonAtomic } from './lib/station_coordinate_data.mjs'
const root = resolve(import.meta.dirname, '..')
const candidates = await readJson(resolve(root, 'tool/.cache/station_coordinate_candidates_v2.json'))
const path = resolve(root, 'tool/.cache/station_coordinate_countries_v1.json')
const cache = await readJson(path, {})
const ids = [...new Set(Object.values(candidates).flat().map((c) => c.qid))].filter((id) => cache[id] == null)
for (let offset = 0; offset < ids.length; offset += 100) {
  const selected = ids.slice(offset, offset + 100)
  const rows = await sparql(`SELECT DISTINCT ?item ?country WHERE { VALUES ?item { ${selected.map((id) => `wd:${id}`).join(' ')} } OPTIONAL { ?item wdt:P17 ?country } }`)
  for (const id of selected) cache[id] = []
  for (const row of rows) { const id = row.item.value.split('/').at(-1); if (row.country) cache[id].push(row.country.value.split('/').at(-1)) }
  await writeJsonAtomic(path, cache)
  console.log(`Station country cross-check: ${Math.min(offset + 100, ids.length)}/${ids.length}`)
  await new Promise((r) => setTimeout(r, 700))
}
console.log(JSON.stringify({ total: Object.keys(cache).length, japan: Object.values(cache).filter((r) => r.includes('Q17')).length, noCountry: Object.values(cache).filter((r) => !r.length).length }))
