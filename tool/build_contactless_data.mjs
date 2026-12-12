import fs from 'node:fs';
import path from 'node:path';
import {gzipSync} from 'node:zlib';
import assert from 'node:assert/strict';
const base='docs/research/';
const read=p=>JSON.parse(fs.readFileSync(base+p,'utf8'));
const catalog=read('contactless-app-data-2026-10-30/catalog.draft.json');
const conditions=read('contactless-conditions-2026-10-30/conditions.draft.json');
const original=read('contactless-national-2026-10-29/national-lines.json');
const ridership=read('contactless-operator-order-2026-10-31/ridership.json');
assert.equal(ridership.fiscalYear,2023);
const operatorPassengers=new Map(ridership.operators.map(o=>[o.operatorId,o.annualPassengersThousand]));
assert.equal(operatorPassengers.size,ridership.operators.length);
assert(ridership.operators.every(o=>catalog.operators.some(c=>c.id===o.operatorId)&&Number.isFinite(o.annualPassengersThousand)&&o.annualPassengersThousand>=0));
const decisions=fs.readFileSync(base+'contactless-national-2026-10-29/DECISIONS.md','utf8');
const sourceText=fs.readFileSync(base+'contactless-national-2026-10-29/SOURCES.md','utf8');
const sources=new Map([...sourceText.matchAll(/^\| ([^|]+) \| \[([^\]]+)\]\(([^\s]+)\) \| ([^|]+) \|/gm)].map(m=>[m[1].trim(),{title:m[2],date:m[4].trim()}]));
for(const s of conditions.sources) sources.set(s.id,{title:'공식 터치결제 안내 · '+new URL(s.url).hostname+new URL(s.url).pathname,date:s.checkedOn});
const notes=new Map([...decisions.matchAll(/^## (\S+) — [^\n]+\n([\s\S]*?)(?=^## |$(?![\s\S]))/gm)].map(m=>[m[1],m[2].split('\n').filter(x=>x.startsWith('- ')&&!/^\- (상태|범위|확인 브랜드|별도로 명시된|출처)/.test(x)).map(x=>x.slice(2))]));
const reasons={supported:'공식 터치결제 안내의 노선 적용 범위를 기준으로 정리했어요.',partial:'공식 대상역 안내와 해당 운영사·노선을 대조했어요.',explicit:'공식 결제 안내에서 직접 터치 승차 대상이 아닌 것으로 확인했어요.',inferred:'공식 일반 승차 지불수단 안내에 직접 터치 승차가 없어 미지원으로 추정했어요. 명시적인 미지원 확인은 아니에요.',unknown:'확보한 공식 안내만으로 직접 터치 승차 지원 여부를 확인하지 못했어요.'};
const lines=catalog.lines.map(l=>{
 const raw=original.lines.find(r=>r.id===l.id);assert(raw);
 const c=conditions.lines.find(c=>c.id===l.id);
 if(c) for(const station of c.stations) {
   assert(['eligible_at_designated_reader','not_in_official_station_scope'].includes(station.eligibility));
   for(const gate of station.gates) assert(['entry_and_exit','entry_only','exit_only'].includes(gate.direction));
 }
 const op=catalog.operators.find(o=>o.id===l.operatorId);assert(op);
 const s=l.contactlessSnapshot;
 const status=s.status==='supported'?'supported':s.status==='partial'?'partial':s.status==='unsupported'?(s.nonSupportBasis==='payment_methods_inferred'?'inferred':'unsupported'):'unknown';
 const sourceIds=c?.sourceIds??s.sourceIds;
 const records=sourceIds.map(id=>sources.get(id)).filter(Boolean);
 return {id:l.id,operatorId:l.operatorId,name:l.nameKo,nameJa:l.nameJa,operator:op.nameKo,
  operatorAnnualPassengersThousand:operatorPassengers.get(l.operatorId)??null,
  aliases:[...new Set([...l.searchNames,...op.searchNames])],regions:l.regionIds,archived:l.lifecycle.defaultVisibility==='archived',status,
  checkedOn:c?.checkedOn??s.checkedOn,reason:reasons[status==='unsupported'?'explicit':status==='inferred'?'inferred':status],
  sources:[...new Map(records.map(s=>[s.title+'|'+s.date,s])).values()],
  conditions:(c?.conditions??notes.get(raw.decisionId)??[]).filter(s=>!s.includes('보존')&&!s.includes('규칙을 철도')&&!s.includes('허가')),
  verifiedTotal:c?.route==='静岡清水線' && c.stations.length===15 ? 15 : null,
  connectionOnly:c?.coverageInterpretation==='single_connection_station_only_no_internal_endpoint_pair',
  stations:c?.stations.map(s=>({id:s.stationId,name:s.nameJa,eligible:s.eligibility==='eligible_at_designated_reader',
   gateKnown:s.gateCoverage==='named_gates_verified',gates:s.gates.map(g=>({name:g.nameJa,direction:g.direction}))}))??[],
  brands:c?.physicalBrands??raw.brands??[],mobileSupported:c?.mobileSupported??null,mobileBrands:c?.mobileBrands??raw.mobileBrands??null,
  unresolved:c?.unresolved.filter(s=>!s.includes('허가'))??[],
  effectiveOn:c?.effectiveOn??null,effectiveMeaning:c?.effectiveDateMeaning??null};
});
assert.equal(lines.length,596);assert.equal(lines.filter(l=>!l.archived).length,595);
const counts=lines.filter(l=>!l.archived).reduce((a,l)=>(a[l.status]=(a[l.status]||0)+1,a),{});
assert.deepEqual(counts,{inferred:235,supported:176,partial:42,unsupported:125,unknown:17});
assert.equal(lines.filter(l=>l.connectionOnly).length,22);
assert(conditions.lines.every(l=>l.appReady===false));
const payload={schema:1,checkedOn:'2026-10-30',releaseReviewPending:true,
 operatorOrder:{fiscalYear:ridership.fiscalYear,metric:ridership.metric,source:ridership.sourcePage},
 attribution:'국토교통성 국토수치정보 철도 데이터(2025), 2025-12-31 기준, CC BY 4.0 가공. 명칭 보완: Wikidata CC0. 터치결제 조건은 공식 안내를 바탕으로 독립 정리.',lines};
const target='assets/data/contactless/catalog.bin';fs.mkdirSync(path.dirname(target),{recursive:true});
fs.writeFileSync(target,gzipSync(Buffer.from(JSON.stringify(payload)),{level:9}));
console.log(JSON.stringify({target,bytes:fs.statSync(target).size,lines:lines.length,counts,conditions:lines.filter(l=>l.stations.length).length,decisionNotes:notes.size,releaseReviewPending:true}));
