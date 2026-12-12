import test from 'node:test';
import assert from 'node:assert/strict';
import fs from 'node:fs';
import {spawnSync} from 'node:child_process';
import {createStationNameMapping,normalizeName} from '../lib/contactless_station_names.mjs';
const audit=JSON.parse(fs.readFileSync('docs/release/contactless-station-name-mapping-2026-11-02.json','utf8'));
const headers='region_code,line_code,station_code,operator_name,line_name,station_name\n';
const koHeaders='region_code,line_code,station_code,station_name_ja,station_name_ko\n';
function fixture({rows='0,1,1,Operator,Main本線,Same\n',ko='0,1,1,Same,역이름역\n',manual='',overrides='',members=[{lineId:'L'}]}={}){
 return {catalog:{operators:[{id:'O',nameJa:'Operator'}],lines:[{id:'L',operatorId:'O',nameJa:'Main線'},{id:'J',operatorId:'O',nameJa:'Junction線'}]},conditions:{stations:[{id:'S',operator:'Operator',namesJa:['Same'],memberRefs:members}],lines:[{id:'L',stations:[{stationId:'S',nameJa:'Same'}]}]},primaryCsv:headers+rows,overrideCsv:headers+overrides,koreanCsv:koHeaders+ko,manualCsv:koHeaders+manual};
}
test('919 station rows are accounted for, generated labels match current CSV inputs',()=>{
 const check=spawnSync(process.execPath,['tool/build_contactless_station_names.mjs','--check'],{encoding:'utf8'});
 assert.equal(check.status,0,check.stderr);
 assert.deepEqual(audit.summary,{rows:919,mapped:891,unresolved:28,uniqueMappedStations:854});
 assert.equal(new Set([...audit.mappings,...audit.unresolved].map(m=>m.lineId+'/'+m.stationId)).size,919);
 assert(audit.mappings.every(m=>m.codes.length&&m.ko.trim()===m.ko&&m.ko.length));
 assert(audit.unresolved.every(m=>['no_operator_line_station_match','no_matching_korean_label','conflicting_korean_labels'].includes(m.reason)));
});
test('matching requires same operator, registered line and station, not station name alone',()=>{
 assert.equal(createStationNameMapping(fixture()).mappings[0].ko,'역이름');
 for(const rows of ['0,1,1,Other,Main線,Same\n','0,1,1,Operator,Other線,Same\n','0,1,1,Operator,Main線,NewSame\n']){
  const result=createStationNameMapping(fixture({rows}));assert.equal(result.mappings.length,0);assert.equal(result.unresolved.length,1);
 }
});
test('junction matching only accepts explicitly shared station member line',()=>{
 const rows='0,1,1,Operator,Junction線,Same\n';
 assert.equal(createStationNameMapping(fixture({rows})).mappings.length,0);
 assert.equal(createStationNameMapping(fixture({rows,members:[{lineId:'L'},{lineId:'J'}]})).mappings.length,1);
});
test('manual labels and primary identity overrides follow existing reader precedence',()=>{
 const result=createStationNameMapping(fixture({manual:'0,1,1,Same,수동표기\n'}));assert.equal(result.mappings[0].ko,'수동표기');
 assert.equal(createStationNameMapping(fixture({overrides:'0,1,1,Other,Main線,Same\n'})).mappings.length,0);
 assert.equal(createStationNameMapping(fixture({ko:'0,1,1,OldName,잘못된이름\n'})).mappings.length,0);
});
test('conflicting Korean labels remain unresolved without picking first record',()=>{
 const r=createStationNameMapping(fixture({rows:'0,1,1,Operator,Main線,Same\n0,1,2,Operator,Main線,Same\n',ko:'0,1,1,Same,하나\n0,1,2,Same,둘\n'}));
 assert.equal(r.mappings.length,0);assert.equal(r.unresolved[0].reason,'conflicting_korean_labels');
 assert.notEqual(normalizeName('新清水'),normalizeName('清水'));
 assert.equal(normalizeName('狐ヶ崎'),normalizeName('狐ケ崎'));
});
