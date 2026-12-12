import fs from 'node:fs';
import crypto from 'node:crypto';
import test from 'node:test';
import assert from 'node:assert/strict';
import {reviewedStationMapLine} from '../lib/station_map_line_labels.mjs';
const file='docs/research/station-maps-2026-11-13/phase3/prepared-catalog.json';
const prepared=JSON.parse(fs.readFileSync(file));
const app=JSON.parse(fs.readFileSync('assets/data/station_maps/catalog.json'));
test('app asset consists exclusively of phase3 validated map identities and URLs',()=>{
 const expected=prepared.places.flatMap(p=>p.maps).sort((a,b)=>a.id.localeCompare(b.id));
 const actual=app.places.flatMap(p=>p.maps).sort((a,b)=>a.id.localeCompare(b.id));
 assert.equal(app.places.length,881);assert.equal(actual.length,1090);
 assert.equal(app.sourceSha256,crypto.createHash('sha256').update(fs.readFileSync(file)).digest('hex'));
 assert.deepEqual(actual.map(m=>[m.id,m.url,m.operatorJa,m.stationJa]),expected.map(m=>[m.id,m.url,m.operatorJa,m.stationNameJa]));
 assert.ok(actual.every(m=>m.operatorKo&&m.operatorEn&&m.url.startsWith('https:')));
});
test('existing station names remain language data, no original code table or map bytes copied',()=>{
 const maps=app.places.flatMap(p=>p.maps);
 assert.ok(maps.filter(m=>m.stationKo).length>1000);assert.ok(maps.filter(m=>m.stationEn).length>1000);
 assert.ok(maps.every(m=>!('html' in m)&&!('imageData' in m)&&!('station_code' in m)));
 const tokyo=maps.find(m=>m.stationJa==='東京');assert.equal(tokyo.stationKo,'도쿄');assert.equal(tokyo.stationEn,'Tokyo');
});

test('line labels are paired reviewed metadata; multi-line or unreviewed maps fall back',()=>{
 for(const p of prepared.places)for(const m of p.maps){
  const actual=app.places.find(a=>a.placeId===p.placeId)?.maps.find(a=>a.id===m.id);
  if(!actual)continue;
  const line=reviewedStationMapLine(m);
  assert.equal(actual.lineKo,line?.ko);assert.equal(actual.lineEn,line?.en);
 }
 const maps=app.places.flatMap(p=>p.maps);
 assert.equal(maps.find(m=>m.operatorJa==='京王電鉄'&&m.stationJa==='渋谷').lineKo,'이노카시라선');
 for(const [op,station] of [['京王電鉄','明大前'],['東京地下鉄','渋谷'],['東急電鉄','渋谷'],['東日本旅客鉄道','渋谷']]){
  assert.equal(maps.find(m=>m.operatorJa===op&&m.stationJa===station).lineKo,undefined);
 }
 assert.ok(maps.filter(m=>m.lineKo).length>50);
});
