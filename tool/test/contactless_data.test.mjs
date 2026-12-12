import {test} from 'node:test';
import assert from 'node:assert/strict';
import fs from 'node:fs';
import {gunzipSync} from 'node:zlib';
import {createHash} from 'node:crypto';
const data=JSON.parse(gunzipSync(fs.readFileSync('assets/data/contactless/catalog.bin')));
const original=JSON.parse(fs.readFileSync('docs/research/contactless-national-2026-10-29/national-lines.json'));
const catalog=JSON.parse(fs.readFileSync('docs/research/contactless-app-data-2026-10-30/catalog.draft.json'));
const conditions=JSON.parse(fs.readFileSync('docs/research/contactless-conditions-2026-10-30/conditions.draft.json'));
test('official common-year ridership maps 175 operators without dropping the unmatched one',()=>{
 const snapshot=JSON.parse(fs.readFileSync('docs/research/contactless-operator-order-2026-10-31/ridership.json'));
 assert.equal(snapshot.fiscalYear,2023);
 assert.equal(snapshot.metric,'annual_passengers_thousand_operator_total');
 assert.equal(snapshot.operators.length,175);
 assert.equal(snapshot.unmatched.length,1);
 const counts=new Map(snapshot.operators.map(o=>[o.operatorId,o.annualPassengersThousand]));
 assert.equal(counts.size,175);
 for(const line of data.lines) assert.equal(line.operatorAnnualPassengersThousand,counts.get(line.operatorId)??null);
 const allIds=new Set(data.lines.map(l=>l.operatorId));
 assert.equal(allIds.size,176);
 assert(snapshot.unmatched.every(o=>allIds.has(o.operatorId)&&!counts.has(o.operatorId)));
 assert(snapshot.operators.every(o=>Number.isFinite(o.annualPassengersThousand)&&o.annualPassengersThousand>=0&&Number.isInteger(o.sourceRow)));
 assert.equal(data.operatorOrder.fiscalYear,2023);
 assert.equal(data.operatorOrder.source,snapshot.sourcePage);
 assert.equal(snapshot.operators[0].nameKo,'JR 동일본');
 assert.equal(snapshot.operators[0].annualPassengersThousand,5697444);
});
test('all original identities and archive decisions retained with regional mapping',()=>{
 assert.equal(data.lines.length,596);
 assert.deepEqual(data.lines.map(l=>l.id).sort(),original.lines.map(l=>l.id).sort());
 for(const line of data.lines){
  const c=catalog.lines.find(c=>c.id===line.id);
  assert.equal(line.operatorId,c.operatorId);assert.deepEqual(line.regions,c.regionIds);
  assert.equal(line.archived,c.lifecycle.defaultVisibility==='archived');
 }
});
test('every status matches source without promoting inference or unknown',()=>{
 for(const line of data.lines){
  const raw=original.lines.find(l=>l.id===line.id);
  const expected=raw.status==='unconfirmed'?'unknown':raw.status==='unsupported'&&raw.nonSupportBasis==='payment_methods_inferred'?'inferred':raw.status;
  assert.equal(line.status,expected,line.id);
 }
});
test('42 station mappings and 24 gate records keep directions and scope',()=>{
 for(const c of conditions.lines){
  const line=data.lines.find(l=>l.id===c.id);
  assert.equal(line.connectionOnly,c.coverageInterpretation==='single_connection_station_only_no_internal_endpoint_pair');
  assert.equal(line.stations.length,c.stations.length);
  for(const s of c.stations){
   const mapped=line.stations.find(x=>x.id===s.stationId);
   assert.equal(mapped.name,s.nameJa);assert.equal(mapped.eligible,s.eligibility==='eligible_at_designated_reader');
   assert.deepEqual(mapped.gates,s.gates.map(g=>({name:g.nameJa,direction:g.direction})));
  }
 }
});
test('release limitations remain separate, no raw research flags promoted or URL actions included',()=>{
 assert.equal(data.releaseReviewPending,true);
 assert(conditions.lines.every(l=>l.appReady===false));
 assert(catalog.lines.every(l=>l.appReady===false));
 assert(conditions.usageReviews.every(l=>l.appLinkPolicyApproved===false));
 assert(data.lines.every(l=>!('appReady' in l)&&l.sources.every(s=>!('url' in s))));
 assert.equal(createHash('sha256').update(fs.readFileSync('docs/research/contactless-national-2026-10-29/national-lines.json')).digest('hex'),'8d06438a33dbb44c2cf214d7014da9d3cc009dce055887a84a2dadc0e7380a12');
});
