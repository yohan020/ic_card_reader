// Reproducible conservative search boundaries. No network or article copying.
import fs from 'node:fs';
import assert from 'node:assert/strict';
const root = new URL('../', import.meta.url);
const dir = 'docs/research/coin-locker-links-2026-11-03/';
const read = p => JSON.parse(fs.readFileSync(new URL(p, root), 'utf8'));
const write = (p, value) => fs.writeFileSync(new URL(p, root), JSON.stringify(value, null, 2) + '\n');
const original = read(dir + 'search-hub-registry.json');
const queue = read(dir + 'search-hub-candidate-queue.json');
const crosswalk = read(dir + 'existing-evidence-crosswalk.json');
const targets = new Map();
for (const area of read(dir + 'station-count-baseline.json').areas) {
  for (const group of area.stationGroups) {
    if (!targets.has(group.groupId)) targets.set(group.groupId, {...group, prefecture: area.prefectureKo});
  }
}
for (const group of read(dir + 'approved-access-extension.json').groups) {
  if (!targets.has(group.source_group_id)) targets.set(group.source_group_id, {...group, groupId: group.source_group_id});
}
assert.equal(targets.size, 1971);
const parent = new Map([...targets.keys()].map(id => [id, id]));
function find(id) { assert.ok(parent.has(id), id); const p = parent.get(id); if (p !== id) parent.set(id, find(p)); return parent.get(id); }
function join(a, b) { parent.set(find(b), find(a)); }
for (const hub of original.hubs) for (const id of hub.source_group_ids.slice(1)) join(hub.source_group_ids[0], id);
const reviewDir = new URL(dir + 'boundary-review/', root);
const verdicts = new Map();
for (const file of fs.readdirSync(reviewDir).filter(f => /^batch-.*\.json$/.test(f)).sort()) {
  for (const v of read(dir + 'boundary-review/' + file).records) verdicts.set(v.a + '-' + v.b, {...v, review_file: 'boundary-review/' + file});
}
for (const v of read(dir + 'boundary-review/supplement-missing-eight.json').records) {
  verdicts.set(v.a + '-' + v.b, {...v, evidence_urls: v.url ? [v.url] : [], review_file: 'boundary-review/supplement-missing-eight.json'});
}
assert.equal(verdicts.size, 176, 'Unique official-search pairs, not number of saved rows');
const overrides = read(dir + 'boundary-review/followup-overrides.json').records;
for (const v of overrides) verdicts.set(v.a + '-' + v.b, {...v, review_file: 'boundary-review/followup-overrides.json'});
for (const v of verdicts.values()) {
  if (v.decision === 'merge') { assert.ok(v.evidence_urls?.length, JSON.stringify(v)); join(v.a, v.b); }
}
// Preserve EVERY partition of the 89 prior adjudications (including separate terminals).
for (const row of crosswalk.records) {
  const parts = row.reconciliation.member_partitions;
  for (const part of parts) assert.equal(new Set(part.map(find)).size, 1, row.source_candidate_id);
  assert.equal(new Set(parts.map(part => find(part[0]))).size, parts.length, 'Separate prior partitions: ' + row.source_candidate_id);
}
const audit = queue.pairs.map(p => {
  const v = verdicts.get(p.a + '-' + p.b);
  if (v) return {...p, ...v};
  if (p.hub_a === p.hub_b) return {...p, decision: 'preserve_existing_hub', note: '기존 확정 경계 보존'};
  const a = targets.get(p.a), b = targets.get(p.b);
  assert.ok(a.operators.some(o => b.operators.includes(o)) && a.lines.some(l => b.lines.includes(l)), JSON.stringify(p));
  return {...p, decision: 'keep_separate_distinct_line_stops', note: '같은 운영사·노선의 별도 원천 정차역. 가까운 거리만으로 병합하지 않음. 통로부재 확정 아님.'};
});
assert.equal(audit.length, 329);
const geo = read(read(dir + 'approved-access-extension.json').source.local_cached_source);
const coords = new Map();
for (const f of geo.features) {
  const id = f.properties.N02_005g;
  if (!targets.has(id)) continue;
  const points = f.geometry.type === 'LineString' ? f.geometry.coordinates : f.geometry.coordinates.flat();
  if (!coords.has(id)) coords.set(id, []);
  coords.get(id).push(...points);
}
for (const [id, points] of coords) coords.set(id, {lon: points.reduce((n, p) => n + p[0], 0) / points.length, lat: points.reduce((n, p) => n + p[1], 0) / points.length});
assert.equal(coords.size, 1971);
const norm = s => s.replace(/^(JR|ＪＲ|京成|京急|西鉄|近鉄|名鉄|阪急|阪神|地下鉄|新)/, '').replace(/[ヶケ]/g, 'ケ').replace(/[・･\s]/g, '');
const list = [...targets.values()], outside = [];
for (let i = 0; i < list.length; i++) for (let j = i + 1; j < list.length; j++) {
  const a = list[i], b = list[j];
  if (a.prefecture !== b.prefecture) continue;
  const ca = coords.get(a.groupId), cb = coords.get(b.groupId);
  const meters = Math.hypot((ca.lon - cb.lon) * Math.cos((ca.lat + cb.lat) / 2 * Math.PI / 180) * 111320, (ca.lat - cb.lat) * 111320);
  if (meters <= 400 || meters > 1200 || !a.names.some(x => b.names.some(y => norm(x) === norm(y)))) continue;
  const v = verdicts.get(a.groupId + '-' + b.groupId);
  outside.push({a: a.groupId, b: b.groupId, names: [a.names[0], b.names[0]], meters: Math.round(meters), ...(v || {
    decision: find(a.groupId) === find(b.groupId) ? 'preserve_existing_hub' : 'keep_separate_unconfirmed',
    note: '정규화 동명/접두사 유사성은 동일 일대 증거가 아님. 원천 구분과 기존 판정을 대조하여 근거 미확보인 경우 분리 유지. 연결 부재 확정 아님.',
  })});
}
const components = new Map();
for (const id of targets.keys()) { const key = find(id); if (!components.has(key)) components.set(key, []); components.get(key).push(id); }
const hubs = [...components.values()].map(ids => {
  const previous = original.hubs.filter(h => h.source_group_ids.some(id => ids.includes(id)));
  const preferred = previous.find(h => !h.hub_id.startsWith('source_')) || previous[0];
  const decisions = [...verdicts.values()].filter(v => v.decision === 'merge' && ids.includes(v.a) && ids.includes(v.b));
  return {
    hub_id: preferred.hub_id, prefecture: preferred.prefecture,
    display_name_ja: preferred.display_name_ja,
    aliases_ja: [...new Set(ids.flatMap(id => targets.get(id).names))], source_group_ids: ids,
    boundary_status: decisions.length ? 'reviewed_search_merge' : preferred.boundary_status === 'provisional_single_source' ? 'separate_conservative_unconfirmed' : preferred.boundary_status,
    boundary_evidence_refs: [...new Set([...previous.flatMap(h => h.boundary_evidence_refs), ...decisions.map(d => d.review_file)])],
    member_evidence: previous.flatMap(h => h.member_evidence), has_article: previous.some(h => h.has_article),
    scope_rule: '기사대상·운영사·시설없음·인접시설 범위는 각 원천 슬롯별로 보존. 다른 역에 시설존재 자동승계 금지.',
  };
});
const index = Object.fromEntries(hubs.flatMap(h => h.source_group_ids.map(id => [id, h.hub_id])));
assert.equal(Object.keys(index).length, 1971);
assert.equal(new Set(hubs.map(h => h.hub_id)).size, hubs.length);
assert.equal(index['003766'], index['003785']);
assert.notEqual(index['000227'], index['000233']);
assert.notEqual(index['000233'], index['000251']);
const result = {schema: 1, checked_on: '2026-11-04', status: 'conservative_search_boundaries_reviewed_unconfirmed_kept_separate', source_group_count: 1971, search_hub_count: hubs.length,
  note: '검색 경계 처리는 완료했으나 모든 물리 연결을 확정한 것은 아님. 근거 미확보는 미확정 분리유지. 거리 후보는 지리적 환승 전부의 포괄 증명이 아님.',
  parent_groups: original.parent_groups.map(g => ({...g, child_hub_ids: [...new Set(g.child_hub_ids.map(hid => index[original.hubs.find(h => h.hub_id === hid).source_group_ids[0]]))]})), hubs};
write(dir + 'search-hub-final-registry.json', result);
write(dir + 'search-hub-final-source-index.json', {schema: 1, source_to_hub: index});
write(dir + 'boundary-review/final-pair-audit.json', {schema: 1, checked_on: '2026-11-04', near_pair_count: audit.length, official_search_unique_pairs: 176, near_pairs: audit, outside_name_candidates: outside,
  outside_method: '全1,971座標・同県・400m超1200m以内・駅名同名/接頭辞正規化。既存判断/公式追加根拠以外は未確定分離。共有路線記事だけでは追加統合しない。'});
console.log(JSON.stringify({sources: targets.size, hubs: hubs.length, articleHubs: hubs.filter(h => h.has_article).length, nearPairs: audit.length, outsideNameCandidates: outside.length}));
