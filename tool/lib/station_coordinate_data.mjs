import { readFile, writeFile, rename } from 'node:fs/promises'
import { resolve } from 'node:path'

export function parseCsv(text) {
  const rows = []; let row = []; let field = ''; let quoted = false
  for (let i = 0; i < text.length; i++) {
    const c = text[i]
    if (c === '"') {
      if (quoted && text[i + 1] === '"') { field += '"'; i++ } else quoted = !quoted
    } else if (c === ',' && !quoted) { row.push(field); field = '' }
    else if ((c === '\n' || c === '\r') && !quoted) {
      if (c === '\r' && text[i + 1] === '\n') i++
      row.push(field); if (row.some((v) => v.trim())) rows.push(row)
      row = []; field = ''
    } else field += c
  }
  if (row.length || field) { row.push(field); rows.push(row) }
  if (quoted) throw new Error('Unclosed CSV field')
  const headers = rows.shift().map((s) => s.replace(/^\uFEFF/, '').trim())
  return rows.map((r) => Object.fromEntries(headers.map((h, i) => [h, (r[i] ?? '').trim()])))
}

export const normalizeStationName = (name) => name.normalize('NFKC').replace(/\s*\([^)]*\)/g, '').replace(/\s/g, '').replaceAll('ヶ', 'ケ').replace(/(駅|停留場|停留所|信号場)$/, '')
export const codeKey = (code) => code.join('/')
export async function readJson(path, fallback) {
  try { return JSON.parse(await readFile(path, 'utf8')) }
  catch (error) { if (error.code === 'ENOENT' && fallback !== undefined) return fallback; throw error }
}
export async function writeJsonAtomic(path, value) {
  const temporary = `${path}.tmp`
  await writeFile(temporary, JSON.stringify(value))
  await rename(temporary, path)
}
export async function loadStations(root) {
  const stations = new Map()
  for (const file of ['yoiko_station_codes.csv', 'verified_station_overrides.csv']) {
    for (const row of parseCsv(await readFile(resolve(root, 'assets/data/stations', file), 'utf8'))) {
      const code = [row.region_code, row.line_code, row.station_code].map(Number)
      if (!code.every((n) => Number.isInteger(n) && n >= 0 && n <= 255)) throw new Error('Invalid station code')
      stations.set(codeKey(code), { code, operator: row.operator_name, line: row.line_name, name: row.station_name })
    }
  }
  return stations
}
export function nonPointReason(station) {
  if (station.code[0] === 0 && station.code[1] === 0) return 'area_code'
  if (/^\*/.test(station.name) || /乗車券|きっぷ|回数券|定期券/.test(station.name)) return 'non_station_special_code'
  if (station.operator === '連絡駅' && /、|線\(|線$/.test(station.name)) return 'composite_or_route_code'
  return null
}
export async function sparql(query) {
  for (let attempt = 0; attempt < 3; attempt++) {
    try {
      const response = await fetch('https://query.wikidata.org/sparql', {
        method: 'POST',
        headers: { Accept: 'application/sparql-results+json', 'Content-Type': 'application/sparql-query; charset=utf-8', 'User-Agent': 'ICCardReaderCoordinateCoverage/2.0 (https://github.com/yohan020/ic_card_reader)' },
        body: query,
        signal: AbortSignal.timeout(45000),
      })
      if (!response.ok) throw new Error(`Wikidata HTTP ${response.status}`)
      return (await response.json()).results.bindings
    } catch (error) {
      if (attempt === 2) throw error
      await new Promise((r) => setTimeout(r, 1500 * (attempt + 1)))
    }
  }
}
