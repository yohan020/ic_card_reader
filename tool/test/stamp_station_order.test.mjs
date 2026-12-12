import test from 'node:test';
import assert from 'node:assert/strict';
import fs from 'node:fs';
import {joinPaths,reviewedPaths} from '../lib/stamp_station_order_reviews.mjs';
const manifest=JSON.parse(fs.readFileSync('docs/research/station-stamps-2026-11-16-order/order.json'));

test('all 382 services, 412 connected sections and 5304 targets are retained',()=>{
 assert.equal(manifest.lines.length,382);
 assert.equal(new Set(manifest.lines.map(l=>l.id)).size,382);
 assert.equal(manifest.lines.reduce((n,l)=>n+l.paths.length,0),412);
 assert.equal(new Set(manifest.lines.flatMap(l=>l.paths.flat().filter(s=>!s.reason).map(s=>s.id))).size,5304);
 for(const l of manifest.lines)for(const p of l.paths){assert.ok(p.length);for(const s of p){assert.ok(s.id);assert.ok(s.name);}}
});
test('source snapshots have article attribution and integrity hashes',()=>{
 assert.equal(manifest.wiki.length,62);
 for(const s of manifest.wiki){assert.match(s.url,/^https:\/\/ja.wikipedia.org\/wiki\//);assert.match(s.sha256,/^[a-f0-9]{64}$/);assert.ok(s.pageid>0);}
 assert.match(manifest.mlit.sha256,/^[A-F0-9]{64}$/);
});
test('shared terminals join but branches never join by name sorting or distance',()=>{
 assert.deepEqual(joinPaths([['A','B','C'],['C','D'],['B','E']]),[['A','B','C','D'],['B','E']]);
 assert.deepEqual(joinPaths([['Z','A'],['Y','B']]),[['Z','A'],['Y','B']]);
 assert.deepEqual(joinPaths([['A','B','C','A']]),[['A','B','C','A']]);
});
test('incidental historical shortcuts cannot leak into Musashino order',()=>{
 const main=['府中本町','北府中','西国分寺','新小平','新秋津','東所沢','新座','北朝霞','西浦和','武蔵浦和','南浦和','東浦和','東川口','南越谷','越谷レイクタウン','吉川','吉川美南','新三郷','三郷','南流山','新松戸','新八柱','東松戸','市川大野','船橋法典','西船橋'];
 assert.deepEqual(reviewedPaths('東日本旅客鉄道','武蔵野線',[['府中本町'],main,['新小平','西浦和','与野','武蔵浦和','南流山']],{}),[main,['西浦和','与野']]);
 const row=manifest.lines.find(l=>l.name==='武蔵野線');
 assert.deepEqual(row.paths[0].map(s=>s.name),main);
});
test('every generated app identity is exactly the committed reviewed identity',()=>{
 const dart=fs.readFileSync('tool/station_stamp_archive/stamp_station_order.g.dart','utf8');
 const generated=[...dart.matchAll(/^  '(.*?)': \[([\s\S]*?)^  \],/gm)];
 assert.equal(generated.length,381);
 for(const [,id,body]of generated){
  const expected=manifest.lines.find(l=>l.id===id).paths.flat().map(s=>s.id);
  const actual=[...body.matchAll(/'([^']+)'/g)].map(m=>m[1]);
  assert.deepEqual(actual,expected,id);
 }
});
