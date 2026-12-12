// Research only: never generates application names, station IDs, or collection scope.
import fs from 'node:fs';
import assert from 'node:assert/strict';
import {normalizeLine} from './lib/contactless_station_names.mjs';
import {municipalOperators} from './station_stamp_scope.mjs';
const read=p=>JSON.parse(fs.readFileSync(p,'utf8'));
const base='docs/research/station-stamps-2026-11-15/';
const previous=read('docs/research/contactless-aliases-2026-11-01/ledger.json');
const catalog=read(base+'coverage.json');
const facts=read(base+'guidance-name-facts.json');
const lines=[{id:'yamanote',ja:'山手線',ko:'야마노테선',operator:'東日本旅客鉄道'},...catalog.lines];
const sources=new Map(previous.sources.map(s=>[s.id,s]));
const oldOperators=new Map(previous.operators.map(o=>[o.id,o.nameJa]));
const key=(op,name)=>op+'|'+normalizeLine(name);
const equivalentNames={
 '東京臨海高速鉄道|りんかい線':'臨海副都心線',
 '名古屋臨海高速鉄道|あおなみ線':'西名古屋港線',
 '首都圏新都市鉄道|つくばエクスプレス':'常磐新線',
 '北海道旅客鉄道|学園都市線（札沼線）':'札沼線',
 '相模鉄道|相鉄本線':'本線','相模鉄道|相鉄いずみ野線':'いずみ野線','相模鉄道|相鉄新横浜線':'相鉄新横浜線',
};
const normalizeOld=(op,name)=>normalizeLine(name)
 .replace(op==='東京地下鉄'||op==='東京都交通局'? /^\d+号線/ : /$^/,'');
const records=lines.map(l=>{
 const owner=municipalOperators[l.operator]??l.operator;
 const route=equivalentNames[l.operator+'|'+l.ja]??l.ja;
 const matched=previous.lines.filter(p=>oldOperators.get(p.operatorId)===owner&&
   (p.id===l.id||[p.originalNameJa,p.nameJa].some(n=>n&&normalizeOld(l.operator,n)===normalizeOld(l.operator,route))));
 const matchedIds=new Set(matched.map(m=>m.id));
 const inherited=previous.evidence.filter(e=>e.entity==='line'&&e.operator===owner&&
   (matchedIds.has(e.entityId)||e.route&&normalizeOld(l.operator,e.route)===normalizeOld(l.operator,route)));
 const evidence=inherited.map(e=>({id:e.id,nameJa:e.nameJa,nameKo:e.nameKo,relation:e.relation,
   scope:e.scope,level:e.evidenceLevel,observedOn:e.checkedOn,
   sources:e.sourceIds.map(id=>sources.get(id)).filter(Boolean).map(s=>({id:s.id,url:s.url,level:s.level,observation:s.observation,checkedOn:s.checkedOn}))}));
 const reviews=previous.documentedCompanyReviews.filter(r=>r.lineIds.some(id=>matchedIds.has(id)));
 const extra=facts.rows.filter(r=>r.operator===l.operator&&r.route===l.ja);
 const primary=evidence.filter(e=>e.level==='primary_body'&&!['historical_name','operator_service_brand'].includes(e.relation));
 const guidance=[...primary.map(e=>({name:e.nameJa,relation:e.relation,scope:e.scope,sources:e.sources.map(s=>s.url),evidenceId:e.id})),...extra.flatMap(r=>r.guidance)];
 const resolved=new Set(extra.flatMap(r=>r.resolvedCandidateNames??[]));
 const uncertain=[...evidence.filter(e=>e.level!=='primary_body'&&!resolved.has(e.nameJa)),...extra.flatMap(r=>r.candidates??[])];
 const reviewed=facts.operatorReviews.find(r=>r.operator===l.operator);
 return {id:l.id,operator:l.operator,catalogName:l.ja,catalogNameKo:l.ko,
   legacyLineIds:[...matchedIds],
   disposition:guidance.length?'guidance_difference_or_service_relation': reviewed?'name_retained_after_inventory_review':reviews.length?'name_retained_with_previous_sources':'needs_confirmation',
   reviewBasis:reviewed?'current_inventory_plus_previous_evidence':'previous_official_review_reused_and_catalog_compared',
   differentGuidanceNames:[...new Set(guidance.filter(g=>normalizeLine(g.name)!==normalizeLine(l.ja)).map(g=>g.name))],
   guidance,
   unresolvedCandidates:uncertain,
   previousEvidence:evidence,
   ...(reviewed?{inventoryReview:reviewed}:{}),
   previousReviews:reviews.map(r=>({document:r.document,referenceUrls:r.referenceUrls,note:r.authoredReviewMarkdown,exhaustiveAliasAuditComplete:false})),
   appChanged:false,
   caution:'Catalog/legal scope is not automatically equal to passenger service scope. Retained name does not prove that no other nickname exists. Previous evidence is not a claim of a fresh visit to every operator on 2026-11-15.'};
});
for(const r of facts.rows)assert(lines.some(l=>l.operator===r.operator&&l.ja===r.route),`Unmatched new fact ${key(r.operator,r.route)}`);
assert.equal(records.length,369);
assert.equal(new Set(records.map(r=>r.id)).size,369);
const summary={total:records.length,operators:new Set(records.map(r=>r.operator)).size,
 dispositions:Object.fromEntries([...new Set(records.map(r=>r.disposition))].map(s=>[s,records.filter(r=>r.disposition===s).length]))};
const result={checkedOn:'2026-11-15',scope:'All current stamp catalog records, not all Japanese railways or every historical/promotional nickname.',summary,records};
const labels={guidance_difference_or_service_relation:'별칭·계통 관계 있음',name_retained_after_inventory_review:'재열람 자료에서 추가 별칭 미확정',name_retained_with_previous_sources:'기존 공식자료 재사용·추가 별칭 미확정',needs_confirmation:'근거 확인 필요'};
const md='# 스탬프 안내명369노선 검토표\n\n자동 생성. [해설·한계](GUIDANCE_NAMES.md)를 먼저 읽는다. 이전 공식근거와 이번 인벤토리 대조를 구분한다. 앱 표시/역ID/수집 범위는 변경하지 않는다. 이름 유지가 다른 애칭의 부재를 인증하지 않는다. 동일한 이름의 여러 ID도 삭제하지 않는다.\n\n'+
 '|ID|회사|현재 스탬프명|대조 상태|확인 안내명/계통|미확정 후보|\n|---|---|---|---|---|---|\n'+records.map(r=>`|${r.id}|${r.operator}|${r.catalogName}|${labels[r.disposition]}|${r.guidance.map(g=>g.name+' ['+g.relation+']').join(' / ')||'—'}|${r.unresolvedCandidates.map(g=>g.nameJa).join(' / ')||'—'}|`).join('\n')+'\n';
for(const [path,value]of [[base+'guidance-names.json',JSON.stringify(result,null,2)+'\n'],[base+'GUIDANCE_NAME_LEDGER.md',md]]){
 if(process.argv.includes('--check'))assert.equal(fs.readFileSync(path,'utf8'),value);
 else fs.writeFileSync(path,value);
}
console.log(summary);
if(process.argv.includes('--pending'))for(const r of records.filter(r=>r.disposition==='needs_confirmation'||r.unresolvedCandidates.length))console.log(r.operator+'|'+r.catalogName);
