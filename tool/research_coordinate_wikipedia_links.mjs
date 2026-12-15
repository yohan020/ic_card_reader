// Wikipedia supplies item identifiers only; all positions remain CC0 Wikidata.
import { writeFile } from 'node:fs/promises'
import { resolve } from 'node:path'
import { readJson, sparql } from './lib/station_coordinate_data.mjs'
const root = resolve(import.meta.dirname, '..')
const input = await readJson(resolve(root, 'tool/.cache/station_coordinate_search_v1.json'))
const targetNames = Object.entries(input).filter(([, value]) => Array.isArray(value) ? !value.length : !value.candidates.length).map(([name]) => name)
const manualTitles = ['学門駅', '大和田駅 (北海道)', '鶴ヶ島駅', '須ヶ口駅', '巽ヶ丘駅', '苧ヶ瀬駅', '尼ヶ坂駅', '四天王寺前夕陽ヶ丘駅', '動物園駅 (愛知県)', '住吉駅 (神戸新交通)', '新富士駅 (北海道)', '石原駅 (埼玉県)', '永田駅 (埼玉県)', '一本松駅 (埼玉県)', '村上駅 (千葉県)', '万博記念公園駅 (茨城県)', '浦安駅 (千葉県)', '井野駅 (千葉県)', '学校前駅 (岐阜県)']
const titles = [...new Set([...targetNames.flatMap((name) => [`${name}駅`, `${name.replaceAll('ケ', 'ヶ')}駅`, `${name}停留場`]), ...manualTitles])]
const path = resolve(root, 'tool/.cache/station_coordinate_wikipedia_links_v1.json')
const cache = await readJson(path, { links: {}, candidates: [] })
for (let offset = 0; offset < titles.length; offset += 40) {
  const batch = titles.slice(offset, offset + 40).filter((title) => cache.links[title] === undefined)
  if (!batch.length) continue
  const url = new URL('https://ja.wikipedia.org/w/api.php')
  for (const [key, value] of Object.entries({ action: 'query', prop: 'pageprops', ppprop: 'wikibase_item', titles: batch.join('|'), redirects: '1', format: 'json', formatversion: '2' })) url.searchParams.set(key, value)
  const response = await fetch(url, { headers: { 'User-Agent': 'ICCardReaderCoordinateCoverage/2.0 (https://github.com/yohan020/ic_card_reader)' }, signal: AbortSignal.timeout(30000) })
  if (!response.ok) throw new Error(`Wikipedia identifiers HTTP ${response.status}`)
  const json = await response.json()
  const lookup = new Map((json.query?.pages ?? []).map((p) => [p.title, p.pageprops?.wikibase_item ?? null]))
  for (const redirect of json.query?.redirects ?? []) lookup.set(redirect.from, lookup.get(redirect.to) ?? null)
  for (const normalized of json.query?.normalized ?? []) lookup.set(normalized.from, lookup.get(normalized.to) ?? null)
  for (const title of batch) cache.links[title] = lookup.get(title) ?? null
  await writeFile(path, JSON.stringify(cache))
  console.log(`Wikipedia item links: ${Object.keys(cache.links).length}/${titles.length}`)
}
const ids = [...new Set(Object.values(cache.links).filter(Boolean))]
for (let offset = 0; offset < ids.length; offset += 50) {
  const batch = ids.slice(offset, offset + 50)
  const rows = await sparql(`SELECT DISTINCT ?item ?name ?description ?coordinate ?lineName ?operatorName WHERE {
    VALUES ?item { ${batch.map((id) => `wd:${id}`).join(' ')} }
    ?item wdt:P17 wd:Q17; wdt:P625 ?coordinate; rdfs:label ?name. FILTER(LANG(?name) = 'ja')
    OPTIONAL { ?item schema:description ?description. FILTER(LANG(?description) = 'ja') }
    OPTIONAL { ?item wdt:P81 ?line. ?line (rdfs:label|skos:altLabel) ?lineName. FILTER(LANG(?lineName) = 'ja') }
    OPTIONAL { ?item wdt:P137 ?operator. ?operator (rdfs:label|skos:altLabel) ?operatorName. FILTER(LANG(?operatorName) = 'ja') }
  }`)
  const candidates = new Map(cache.candidates.map((c) => [c.qid, c]))
  for (const row of rows) {
    const p = /^Point\(([-\d.]+) ([-\d.]+)\)$/.exec(row.coordinate.value); if (!p) continue
    const qid = row.item.value.split('/').at(-1)
    const candidate = candidates.get(qid) ?? { qid, name: row.name.value, description: row.description?.value ?? '', points: [], lines: [], operators: [], discovery: 'jawiki pageprops -> Wikidata P625' }
    const lat = Number(p[2]); const lon = Number(p[1])
    if (!candidate.points.some((v) => v.lat === lat && v.lon === lon)) candidate.points.push({ lat, lon })
    if (row.lineName && !candidate.lines.includes(row.lineName.value)) candidate.lines.push(row.lineName.value)
    if (row.operatorName && !candidate.operators.includes(row.operatorName.value)) candidate.operators.push(row.operatorName.value)
    candidates.set(qid, candidate)
  }
  cache.candidates = [...candidates.values()]
  await writeFile(path, JSON.stringify(cache))
}
console.log(JSON.stringify({ links: Object.entries(cache.links).filter(([, q]) => q), candidateCount: cache.candidates.length }))
