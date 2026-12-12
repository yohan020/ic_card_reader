import { writeFile } from 'node:fs/promises'
import { resolve } from 'node:path'
import { loadStations, readJson, codeKey, nonPointReason, normalizeStationName } from './lib/station_coordinate_data.mjs'
import { selectCoordinateCandidate, selectPoint } from './lib/station_coordinate_matcher.mjs'
const root = resolve(import.meta.dirname, '..')
const stations = await loadStations(root)
const exact = await readJson(resolve(root, 'tool/.cache/station_coordinate_candidates_v2.json'))
const countries = await readJson(resolve(root, 'tool/.cache/station_coordinate_countries_v1.json'))
const search = await readJson(resolve(root, 'tool/.cache/station_coordinate_search_v1.json'), {})
const wiki = await readJson(resolve(root, 'tool/.cache/station_coordinate_wikipedia_links_v1.json'), { links: {}, candidates: [] })
const reviews = await readJson(resolve(root, 'tool/station_coordinate_reviews.json'), { records: [] })
const japaneseIds = new Set([
  ...Object.entries(countries).filter(([, values]) => values.includes('Q17')).map(([id]) => id),
  ...Object.values(search).flatMap((v) => v.candidates ?? []).map((c) => c.qid),
  ...wiki.candidates.map((c) => c.qid),
])
const allCandidates = new Map()
for (const c of [...Object.values(exact).flat(), ...Object.values(search).flatMap((v) => v.candidates ?? []), ...wiki.candidates]) {
  if (!allCandidates.has(c.qid)) allCandidates.set(c.qid, c)
}
// Read-only baseline is pinned by the pre-supplement entity mapping; the
// generator combines it with this independently generated supplement.
const current = await readJson(resolve(root, 'assets/data/stations/station_coordinates_by_code.json'))
const withheld = await readJson(resolve(root, 'tool/station_coordinate_withheld.json'), { records: [] })
const baseline = new Set([...current.records.filter((r) => !r.evidence || r.replacesQid), ...withheld.records].map((r) => codeKey(r.code)))
const reviewed = new Map(reviews.records.map((r) => [codeKey(r.code), r]))
if (reviewed.size !== reviews.records.length) throw new Error('Duplicate review key')
const records = []; const residual = []
for (const station of stations.values()) {
  const key = codeKey(station.code)
  if (baseline.has(key)) continue
  const review = reviewed.get(key)
  const special = nonPointReason(station)
  if (special && !review) { residual.push({ ...station, reason: special }); continue }
  const candidates = new Map((exact[station.name] ?? []).filter((c) => countries[c.qid]?.includes('Q17')).map((c) => [c.qid, c]))
  for (const c of search[station.name]?.candidates ?? []) {
    if (normalizeStationName(c.name) === normalizeStationName(station.name)) candidates.set(c.qid, c)
  }
  for (const c of wiki.candidates) {
    if (normalizeStationName(c.name) === normalizeStationName(station.name)) candidates.set(c.qid, c)
  }
  let selection = selectCoordinateCandidate(station, [...candidates.values()])
  let evidence
  if (review) {
    if (review.name !== station.name || review.operator !== station.operator || review.line !== station.line || !review.note || !review.sources?.length) throw new Error(`Stale/incomplete review: ${key}`)
    const candidate = allCandidates.get(review.qid)
    if (!candidate) throw new Error(`Missing reviewed entity ${review.qid}`)
    if (!japaneseIds.has(review.qid)) throw new Error(`Reviewed entity lacks Japan evidence: ${key}`)
    const point = review.point ? candidate.points.find((p) => p.lat === review.point.lat && p.lon === review.point.lon) : selectPoint(candidate.points)
    if (!point) throw new Error(`Reviewed point requires explicit source selection: ${key}`)
    selection = { candidate, point }
    evidence = { method: 'code_scoped_review', note: review.note, sources: review.sources }
  } else if (selection) {
    evidence = { method: 'japanese_label_alias_and_identity', matchedLine: selection.line ?? null, matchedOperator: selection.operator ?? null, pointRule: selection.point.pointEvidence, sources: [`https://www.wikidata.org/wiki/${selection.candidate.qid}`] }
  }
  if (!selection) { residual.push({ ...station, reason: candidates.size ? 'identity_or_point_review_required' : 'no_matching_coordinate_candidate' }); continue }
  const { candidate, point } = selection
  records.push({ ...station, lat: point.lat, lon: point.lon, qid: candidate.qid, evidence: { ...evidence, wikidataLabel: candidate.name, country: 'Q17', reviewedAt: '2026-10-27' } })
}
const output = { schema: 1, source: 'Wikidata P625 (CC0)', records }
if (!process.argv.includes('--inspect-only')) {
  if (residual.some((r) => !['area_code', 'non_station_special_code', 'composite_or_route_code'].includes(r.reason))) throw new Error('Unreviewed station targets remain; do not finalize exclusions')
  await writeFile(resolve(root, 'tool/station_coordinate_supplement.json'), `${JSON.stringify(output, null, 2)}\n`)
  await writeFile(resolve(root, 'tool/station_coordinate_exclusions.json'), `${JSON.stringify({ schema: 1, records: residual }, null, 2)}\n`)
}
if (process.argv.includes('--residual')) console.log(JSON.stringify(residual))
else console.log(JSON.stringify({ supplemental: records.length, residual: residual.length, byReason: Object.fromEntries([...new Set(residual.map((r) => r.reason))].map((reason) => [reason, residual.filter((r) => r.reason === reason).length])) }))
