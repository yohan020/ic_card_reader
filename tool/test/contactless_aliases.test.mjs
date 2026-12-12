import test from 'node:test';
import assert from 'node:assert/strict';
import fs from 'node:fs';
import {spawnSync} from 'node:child_process';
import {operatorIds,lineIds,sections,operatorLabels} from '../contactless_alias_approvals.mjs';
const ledger=JSON.parse(fs.readFileSync('docs/research/contactless-aliases-2026-11-01/ledger.json','utf8'));
const ids=[...operatorIds,...lineIds,...Object.keys(sections)];
test('explicit approved181 observations have exact primary evidence and allowed relations',()=>{
  assert.equal(ids.length,181);assert.equal(new Set(ids).size,181);
  assert.equal(operatorIds.length,91);assert.equal(lineIds.length,72);assert.equal(Object.keys(sections).length,18);
  for(const id of ids){
    const a=ledger.evidence.find(a=>a.id===`ALIAS-${id}`);assert(a);assert.equal(a.evidenceLevel,'primary_body');
    assert(a.sourceIds.every(id=>ledger.sources.some(s=>s.id===id&&s.level==='primary_body')));
    assert.equal(a.entity,operatorIds.includes(id)?'operator':'line');
    if(id in sections){assert.equal(a.relation,'partial_route');assert(sections[id].includes('~'));}
    else if(a.entity==='line')assert.equal(a.relation,'same_route');
    else assert(['operator_abbreviation','operator_name_variant','operator_service_brand'].includes(a.relation));
  }
  for(const a of ledger.evidence.filter(a=>['multi_route_service','broader_service','train_name','historical_name','naming_rights'].includes(a.relation)))assert(!ids.includes(a.id.slice(6)));
  assert(operatorLabels['020'].includes('아라시야마·기타노선'));
});
test('generated Dart has exact approved labels, scoped sections and no silent drift',()=>{
  const run=spawnSync(process.execPath,['tool/build_contactless_aliases.mjs','--check'],{encoding:'utf8'});
  assert.equal(run.status,0,run.stderr);
  assert.equal(ledger.evidence.filter(a=>ids.includes(a.id.slice(6))&&a.scopeReviewComplete).length,0);
  // The research is still a historical evidence snapshot, not rewritten as
  // complete just because a separate user-approved app overlay now exists.
  assert.equal(ledger.summary.wholeSurveyComplete,false);
});
