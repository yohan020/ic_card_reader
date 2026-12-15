import test from 'node:test';
import assert from 'node:assert/strict';
import fs from 'node:fs';
import {execFileSync} from 'node:child_process';
const read=p=>JSON.parse(fs.readFileSync(p,'utf8'));
const root='docs/research/station-stamps-2026-11-15/';
const audit=read(root+'guidance-names.json');
const catalog=read(root+'coverage.json');
const find=(op,name)=>audit.records.find(r=>r.operator===op&&r.catalogName===name);
test('all 369 existing routes and 79 companies have a traceable research row',()=>{
 assert.equal(audit.records.length,369);
 assert.equal(new Set(audit.records.map(r=>r.id)).size,369);
 assert.equal(new Set(audit.records.map(r=>r.operator)).size,79);
 for(const id of ['yamanote',...catalog.lines.map(l=>l.id)])assert(audit.records.some(r=>r.id===id));
 for(const r of audit.records){assert.equal(r.appChanged,false);assert(r.previousReviews.length);assert(r.legacyLineIds.length);assert.notEqual(r.disposition,'needs_confirmation');}
});
test('no whole-route replacement is inferred for Akabane or blue-line components',()=>{
 const ak=find('東日本旅客鉄道','赤羽線');
 assert(ak.guidance.some(g=>g.name==='埼京線'&&g.relation==='multi_route_service'));
 for(const n of ['ブルーライン（1号線）','ブルーライン（3号線）'])assert(find('横浜市交通局',n).guidance.some(g=>g.name==='ブルーライン'&&g.relation==='multi_route_service'));
 assert.equal(audit.records.filter(r=>r.operator==='名古屋市交通局'&&r.catalogName==='名城線').length,2);
 assert(find('京王電鉄','京王線').guidance.some(g=>g.name==='京王新線'&&g.relation==='partial_route'));
});
test('new body evidence and provisional candidates stay separate',()=>{
 assert(find('小田急箱根','鉄道線').guidance.some(g=>g.name==='箱根登山電車'));
 assert(find('九州旅客鉄道','豊肥本線').guidance.some(g=>g.name==='阿蘇高原線'));
 const ohmi=find('近江鉄道','本線');
 assert.equal(ohmi.guidance.length,0);
 assert(ohmi.unresolvedCandidates.some(g=>g.nameJa.includes('湖東近江路線')));
 const keisei=find('京成電鉄','成田空港線');
 assert(keisei.guidance.some(g=>g.name==='成田スカイアクセス'));
 assert(!keisei.unresolvedCandidates.some(g=>g.nameJa==='成田スカイアクセス'));
 for(const r of audit.records)for(const g of r.guidance){assert(g.sources.length);assert(g.scope);assert(g.relation);}
 const counts=Object.values(audit.summary.dispositions).reduce((a,b)=>a+b,0);
 assert.equal(counts,369);
});
test('research generation is reproducible and cannot write app assets',()=>{
 execFileSync(process.execPath,['tool/audit_stamp_guidance_names.mjs','--check']);
 const script=fs.readFileSync('tool/audit_stamp_guidance_names.mjs','utf8');
 assert(!script.includes('assets/data/'));
 assert(!script.includes('lib/src/'));
});
