import { nonPointReason } from './station_coordinate_data.mjs'

export function validateCoordinateEntry(station, entry) {
  if (!station || !entry || !Array.isArray(entry.code) || entry.code.length !== 3 ||
      entry.code.some((n, i) => !Number.isInteger(n) || n < 0 || n > 255 || n !== station.code[i]) ||
      entry.operator !== station.operator || entry.line !== station.line || entry.name !== station.name) {
    throw new Error('Coordinate source identity mismatch')
  }
  if (typeof entry.lat !== 'number' || typeof entry.lon !== 'number' ||
      !Number.isFinite(entry.lat) || !Number.isFinite(entry.lon) ||
      entry.lat < 24 || entry.lat > 46 || entry.lon < 122 || entry.lon > 154 ||
      !/^Q\d+$/.test(entry.qid)) throw new Error('Invalid coordinate or source item')
  if (entry.evidence && (entry.evidence.country !== 'Q17' || !entry.evidence.method ||
      !entry.evidence.sources?.includes(`https://www.wikidata.org/wiki/${entry.qid}`))) {
    throw new Error('Missing coordinate provenance')
  }
}

export function validateCoverage(stations, records, exclusions, groups = []) {
  const included = new Map()
  const omitted = new Set()
  for (const record of records) {
    const key = record.code.join('/')
    if (included.has(key)) throw new Error(`Duplicate coordinate: ${key}`)
    validateCoordinateEntry(stations.get(key), record)
    included.set(key, record)
  }
  const pointCount = included.size
  for (const group of groups) {
    const key = group.code.join('/')
    const station = stations.get(key)
    if (!station || included.has(key) || group.lat !== undefined || group.lon !== undefined ||
        ['name', 'operator', 'line'].some((f) => station[f] !== group[f]) ||
        !['station_complex', 'route_group'].includes(group.kind) ||
        nonPointReason(station) !== 'composite_or_route_code' ||
        !Array.isArray(group.members) || group.members.length < 2 || group.members.length > 32 ||
        !group.evidence?.reviewedAt || group.evidence?.method !== 'explicit_code_membership') throw new Error(`Invalid location group: ${key}`)
    const memberKeys = new Set()
    for (const member of group.members) {
      const memberKey = member.code.join('/')
      const source = included.get(memberKey)
      if (!source || memberKeys.has(memberKey) ||
          ['name', 'operator', 'line', 'qid', 'lat', 'lon'].some((f) => source[f] !== member[f]) ||
          !group.evidence.sources?.includes(`https://www.wikidata.org/wiki/${member.qid}`)) throw new Error(`Stale/unverified group member: ${key} -> ${memberKey}`)
      memberKeys.add(memberKey)
    }
    included.set(key, group)
  }
  for (const record of exclusions) {
    const key = record.code.join('/')
    const station = stations.get(key)
    if (!station || included.has(key) || omitted.has(key) ||
        ['name', 'operator', 'line'].some((field) => station[field] !== record[field]) ||
        !((nonPointReason(station) !== null && nonPointReason(station) === record.reason) ||
          (record.reason === 'verified_identity_without_coordinate' &&
            !nonPointReason(station) && /^Q\d+$/.test(record.verifiedQid) &&
            /^Q\d+$/.test(record.replacesQid) && record.note && record.reviewedAt &&
            record.sources?.includes(`https://www.wikidata.org/wiki/${record.verifiedQid}`)))) {
      throw new Error(`Invalid/stale exclusion: ${key}`)
    }
    omitted.add(key)
  }
  for (const key of stations.keys()) {
    if (!included.has(key) && !omitted.has(key)) throw new Error(`Unreviewed missing coordinate: ${key}`)
  }
  return { total: stations.size, coordinates: pointCount, excluded: omitted.size, ...(groups.length ? { groups: groups.length } : {}) }
}
