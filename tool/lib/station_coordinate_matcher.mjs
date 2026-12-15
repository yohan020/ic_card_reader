// Deliberately independent from Korean localization. Exact label/alias hits are
// discovered separately, then line/operator evidence must disambiguate them.
import { normalizeStationName } from './station_coordinate_data.mjs'
export const normalizeOperator = (s) => s.normalize('NFKC').replace(/株式会社|[\s・･]/g, '').replaceAll('鉃', '鉄')
export const normalizeLine = (s) => s.normalize('NFKC').replace(/[\s・･()（）]/g, '').replace(/第?\d+号線/g, '').replace(/線$/, '')
export function linesMatch(expected, actual) {
  const a = normalizeLine(expected); const b = normalizeLine(actual)
  return a.length >= 2 && b.length >= 2 && (a === b || a.includes(b) || b.includes(a))
}
export function distanceMeters(a, b) {
  const rad = Math.PI / 180
  const x = Math.sin((b.lat - a.lat) * rad / 2) ** 2 + Math.cos(a.lat * rad) * Math.cos(b.lat * rad) * Math.sin((b.lon - a.lon) * rad / 2) ** 2
  return 6371000 * 2 * Math.atan2(Math.sqrt(x), Math.sqrt(1 - x))
}
export function selectPoint(points) {
  const unique = [...new Map(points.map((p) => [`${p.lat},${p.lon}`, p])).values()]
  if (!unique.length) return null
  const maxDistance = Math.max(...unique.flatMap((p) => unique.map((q) => distanceMeters(p, q))))
  if (maxDistance > 50) return null
  // Keep an actual source point, never average different station locations.
  const selected = unique.toSorted((a, b) => (String(b.lat).length + String(b.lon).length) - (String(a.lat).length + String(a.lon).length) || a.lat - b.lat || a.lon - b.lon)[0]
  return { ...selected, pointEvidence: unique.length === 1 ? 'unique_P625' : `P625_cluster_max_${Math.ceil(maxDistance)}m` }
}
export function selectCoordinateCandidate(station, candidates) {
  const scored = candidates.map((candidate) => {
    const operator = candidate.operators.find((o) => normalizeOperator(o) === normalizeOperator(station.operator)) ??
      (station.operator !== '連絡駅' && candidate.description.includes(station.operator) ? `description:${station.operator}` : null)
    const line = candidate.lines.find((l) => linesMatch(station.line, l))
    const operatorContradiction = candidate.operators.length > 0 && !operator && station.operator !== '連絡駅'
    const point = selectPoint(candidate.points)
    const currentName = normalizeStationName(candidate.name) === normalizeStationName(station.name)
    return { candidate, point, operator, line, score: operatorContradiction || (!operator && !line) ? -1 : (operator ? 4 : 0) + (line ? 4 : 0) + (currentName ? 1 : 0) }
  }).filter((r) => r.point && r.score > 0)
  if (!scored.length) return null
  const score = Math.max(...scored.map((r) => r.score))
  const best = scored.filter((r) => r.score === score)
  if (best.length !== 1) return null
  return best[0]
}
