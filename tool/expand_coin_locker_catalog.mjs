// Expand only independently reviewed link metadata. No scraping at runtime.
import fs from 'node:fs';
import assert from 'node:assert/strict';
import {createHash} from 'node:crypto';
import {parseCsv} from './lib/station_coordinate_data.mjs';
const root = new URL('../', import.meta.url);
const research = 'docs/research/coin-locker-links-2026-11-03/';
const text = p => fs.readFileSync(new URL(p, root), 'utf8');
const read = p => JSON.parse(text(p));
const outputs = {};
const output = (p, data) => {outputs[p] = JSON.stringify(data, null, 2) + '\n';};
const registry = read(research + 'search-hub-final-registry.json');
const index = read(research + 'search-hub-final-source-index.json').source_to_hub;
const crosswalk = read(research + 'existing-evidence-crosswalk.json');
const seed = read(research + 'catalog-seed-44.json');
const records = new Map();
for (const b of read(research + 'survey-progress.json').batches) for (const r of read(research + b.file).records) {
  assert.ok(!records.has(r.source_group_id)); records.set(r.source_group_id, {...r, record_ref: b.file});
}
assert.equal(records.size, 1971);
const targets = new Map();
for (const a of read(research + 'station-count-baseline.json').areas) for (const g of a.stationGroups) targets.set(g.groupId, g);
for (const g of read(research + 'approved-access-extension.json').groups) if (!targets.has(g.source_group_id)) targets.set(g.source_group_id, {...g, groupId: g.source_group_id});
const norm = s => s.normalize('NFKC').replace(/\s/g, '').replaceAll('ヶ', 'ケ');
const operatorAliases = {東京都:'東京都交通局',京都市:'京都市交通局',名古屋市:'名古屋市交通局',札幌市:'札幌市交通局',福岡市:'福岡市交通局',横浜市:'横浜市交通局'};
const sameOperator = (a,b) => a === b || operatorAliases[a] === b || operatorAliases[b] === a;
const lineName = s => norm(s).replace(/^\d+号線/, '').replace(/[()（）]/g, '').replace(/本線$/, '線');
const code = r => [r.region_code,r.line_code,r.station_code].map(Number).join('/');
const stationData = new Map();
for (const file of ['yoiko_station_codes.csv','verified_station_overrides.csv']) for (const r of parseCsv(text('assets/data/stations/' + file))) {
  const key = code(r);
  if (file.startsWith('verified')) stationData.set(key, [r]);
  else { if (!stationData.has(key)) stationData.set(key, []); stationData.get(key).push(r); }
}
const translations = new Map();
for (const file of ['station_names_ko_by_code.csv','manual_station_names_ko_by_code.csv']) for (const r of parseCsv(text('assets/data/stations/' + file))) translations.set(code(r), {ja:r.station_name_ja,ko:r.station_name_ko.replace(/역$/, '').trim()});
const contactNames = read('docs/release/contactless-station-name-mapping-2026-11-02.json').mappings;
const nameAudit = [];
function korean(id, ja) {
  const g = targets.get(id), candidates = new Set();
  // Existing contactless identity mappings already checked operator/line/name.
  for (const c of contactNames) if (norm(c.ja) === norm(ja) && g.operators.some(o=>sameOperator(o,c.operator))) candidates.add(c.ko.replace(/역$/, ''));
  for (const [key, rows] of stationData) {
    const t = translations.get(key);
    if (!t?.ko || norm(t.ja) !== norm(ja)) continue;
    if (rows.some(r => norm(r.station_name) === norm(ja) && g.operators.some(o=>sameOperator(o,r.operator_name)) &&
      r.line_name.split(/[、,]/).some(line => g.lines.some(l => lineName(l) === lineName(line))))) candidates.add(t.ko);
  }
  const ko = candidates.size === 1 ? [...candidates][0] : null;
  nameAudit.push({source_group_id:id, ja, ko, status:ko?'existing_identity_mapping':'japanese_fallback', reason:ko?null:candidates.size?'conflicting_labels':'no_exact_operator_line_name_mapping'});
  return ko;
}
const names = new Map();
for (const [id,g] of targets) names.set(id, g.names.map(ja => ({ja,ko:korean(id,ja)})));
const regionNames = {도쿄:'도쿄도',오사카:'오사카부',교토:'교토부',가나가와:'가나가와현',아이치:'아이치현',후쿠오카:'후쿠오카현',홋카이도:'홋카이도',지바:'지바현',오이타:'오이타현',오키나와:'오키나와현'};
const hosts = {miitsuketa:'coin-locker.net',shiori:'coinlocker-shiori.com',guide:'coinlocker.click'};
const seedByHub = new Map(), seedIds = new Set(seed.places.map(p=>p.id));
const retiredSeed = new Map();
const owner = id => retiredSeed.has(id) ? owner(retiredSeed.get(id)) : id;
for (const p of seed.places) {
  const row = crosswalk.records.find(r=>r.source_candidate_id===p.id);
  assert.ok(row, p.id);
  for (const id of row.source_group_ids) {
    const hid=index[id]; assert.ok(hid, id);
    if(seedByHub.has(hid)&&owner(seedByHub.get(hid))!==owner(p.id)) retiredSeed.set(owner(p.id),owner(seedByHub.get(hid)));
    else seedByHub.set(hid,p.id);
  }
}
const entries = new Map();
for(const old of seed.places){const id=owner(old.id);if(!entries.has(id))entries.set(id,{...structuredClone(seed.places.find(p=>p.id===id)),_ids:[],_links:new Map()});
  const p=entries.get(id);
  p.aliases=[...new Set([...p.aliases,old.nameJa,old.nameKo,...old.aliases])];
  if(id!==old.id)for(const s of old.sources){const dest=p.sources.find(x=>x.id===s.id);if(dest)dest.links.push(...structuredClone(s.links));else p.sources.push(structuredClone(s));}
}
const linkAssignments = [], excluded = [], common = new Map();
const boilerplate = new Set(['본문의 해당 역·운영사 범위를 확인. 현재 설치/전구역 보증 아님.','공개 기사 본문에서 대상 역·운영사를 확인. 전 구역·현행 설치 보증 아님.']);
boilerplate.add('해당역/운영사/구역 본문 대조. 시설최신성/전운영사 포함 보증 아님.');
for (const h of registry.hubs) {
  const pid=owner(seedByHub.get(h.hub_id)||h.hub_id);
  if (!entries.has(pid)) {
    const identity=names.get(h.source_group_ids[0])[0];
    entries.set(pid,{id:pid,region:regionNames[h.prefecture],nameKo:identity.ko||identity.ja,nameJa:h.aliases_ja.join('・'),kind:'station_area',aliases:[],sources:[],_ids:[],_links:new Map()});
  }
  const p=entries.get(pid); p._ids.push(...h.source_group_ids);
  p.aliases=[...new Set([...p.aliases,...h.source_group_ids.flatMap(id=>names.get(id).flatMap(n=>[n.ja,...(n.ko?[n.ko]:[])]))])];
  for (const id of h.source_group_ids) {
    const r=records.get(id);
    for (const s of r.sites) {
      if(s.status!=='article_found') {excluded.push({source_group_id:id,site:s.site_id,status:s.status});continue;}
      for(const l of s.links) {
        const u=new URL(l.url); assert.equal(u.protocol,'https:');assert.equal(u.host,hosts[s.site_id]);assert.ok(!u.search&&!u.hash&&!u.username&&!u.password);assert.ok(l.verification);
        if (!common.has(l.url)) common.set(l.url, new Set()); common.get(l.url).add(id);
        const existing=p._links.get(l.url);
        const scope=l.scope_note||s.note;
        if(existing){existing.ids.add(id);if(scope&&!boilerplate.has(scope))existing.scopes.add(scope);}
        else p._links.set(l.url,{site:s.site_id,url:l.url,ids:new Set([id]),scopes:new Set(scope&&!boilerplate.has(scope)?[scope]:[])});
        linkAssignments.push({place_id:pid,source_group_id:id,site:s.site_id,url:l.url,record_ref:r.record_ref,verification:l.verification,scope_note:l.scope_note||null,slot_note:s.note});
      }
    }
  }
}
const priorUrlSet=new Set(seed.places.flatMap(p=>p.sources.flatMap(s=>s.links.map(l=>l.url))));
const places=[];
for(const p of entries.values()){
  if(!p._links.size)continue;
  const oldLinks=new Map(p.sources.flatMap(s=>s.links.map(l=>[l.url,l])));
  p.sources=Object.keys(hosts).flatMap(site=>{
    const links=[...p._links.values()].filter(l=>l.site===site).map(l=>{
      const old=oldLinks.get(l.url), ids=[...l.ids];
      const subjects=[...new Set(ids.flatMap(id=>names.get(id).map(n=>n.ko||n.ja)))];
      const operators=[...new Set(ids.flatMap(id=>targets.get(id).operators))];
      const label=old?.label||subjects.join(' · ')+(operators.length===1?' · '+operators[0]:'')+' 안내';
      const extra=[...l.scopes];
      const caution=[old?.caution,...extra].filter(Boolean).filter((v,i,a)=>a.indexOf(v)===i).join('\n');
      return {label,url:l.url,...(caution?{caution}:{})};
    });return links.length?[{id:site,links}]:[];
  });
  delete p._links;delete p._ids;places.push(p);
}
// Distinct stations with identical labels stay distinguishable, not merged.
for(const p of places){const duplicates=places.filter(o=>o.id!==p.id&&o.region===p.region&&o.nameKo===p.nameKo);if(duplicates.length&&!seedIds.has(p.id)){
  const h=registry.hubs.find(h=>h.hub_id===p.id);const op=[...new Set(h.source_group_ids.flatMap(id=>targets.get(id).operators))].join('・');
  p.nameKo+=' · '+op;p.nameJa+='（'+op+'）';
}}
const regions=seed.places.map(p=>p.region).filter((x,i,a)=>a.indexOf(x)===i);
places.sort((a,b)=>regions.indexOf(a.region)-regions.indexOf(b.region)||(seedIds.has(a.id)?0:1)-(seedIds.has(b.id)?0:1)||a.nameKo.localeCompare(b.nameKo,'ko'));
assert.equal(new Set(places.map(p=>p.id)).size,places.length);
const urls=new Set(places.flatMap(p=>p.sources.flatMap(s=>s.links.map(l=>l.url))));
assert.equal(urls.size,1934);for(const url of priorUrlSet)assert.ok(urls.has(url),url);
assert.ok(!urls.has('https://coin-locker.net/toyotashi/'));
const coverage={schema:1,checked_on:'2026-11-04',source_groups:records.size,search_hubs:registry.hubs.length,app_places:places.length,unique_urls:urls.size,link_buttons:places.reduce((n,p)=>n+p.sources.reduce((n,s)=>n+s.links.length,0),0),preserved_seed_coverage:seed.places.length,merged_seed_ids:Object.fromEntries([...retiredSeed].map(([k])=>[k,owner(k)])),preserved_seed_urls:priorUrlSet.size,accepted_assignments:linkAssignments.length,excluded_slots:excluded.length,korean_name_rows:nameAudit.filter(n=>n.ko).length,japanese_fallback_rows:nameAudit.filter(n=>!n.ko).length,regions:Object.fromEntries(regions.map(r=>[r,places.filter(p=>p.region===r).length]))};
output('assets/data/coin_locker/catalog.json',{schema:1,reviewedOn:'2026-11-04',description:'검증된 외부 안내 링크. 시설존재·공실·예약·현행요금 목록이 아님. 확인 불가 링크는 제외.',places});
output(research+'app-catalog-coverage.json',coverage);
output(research+'app-link-provenance.json',{schema:1,scope:'원천별 기사대상 범위 유지. 앱 부모항목이 원천역의 물리적 병합을 뜻하지 않음.',assignments:linkAssignments,excluded_slots:excluded});
output(research+'app-name-mapping-audit.json',{schema:1,method:'기존 contactless 역식별 매핑 + 코드자료 운영사/노선/일문명 정확대응. 한글 후보가 유일할 때만 사용. 이름/코드/접두사 유사성만으로 번역하지 않음. 원천CSV/코드표 재배포 없음.',rows:nameAudit});
output(research+'shared-article-boundary-audit.json',{schema:1,method:'공유URL 전부의 원천소속/기존·공식경계 대조. 동일 기사만으로 다른 역/장거리망을 추가 병합하지 않음.',records:[...common].filter(([,ids])=>ids.size>1).map(([url,ids])=>({url,source_group_ids:[...ids],hub_ids:[...new Set([...ids].map(id=>index[id]))],decision:'retain_reviewed_source_scopes_no_additional_merge'}))});
output(research+'app-generator-inputs.json',{schema:1,inputs:['search-hub-final-registry.json','search-hub-final-source-index.json','catalog-seed-44.json','survey-progress.json'].map(f=>({path:research+f,sha256:createHash('sha256').update(text(research+f)).digest('hex')}))});
for(const [path,value] of Object.entries(outputs)) {
  if(process.argv.includes('--check'))assert.deepEqual(read(path),JSON.parse(value),path);
  else fs.writeFileSync(new URL(path,root),value);
}
console.log(JSON.stringify(coverage));
