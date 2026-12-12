import fs from 'node:fs';
import test from 'node:test';
import assert from 'node:assert/strict';
const read=p=>JSON.parse(fs.readFileSync(p));
const data=read('docs/research/station-stamps-2026-11-16-order/operators.json');
const stats=read('docs/research/contactless-operator-order-2026-10-31/ridership.json');
const catalog=read('docs/research/contactless-app-data-2026-10-30/catalog.draft.json');
test('all 79 stamp companies reuse exact reviewed operator totals',()=>{
 assert.equal(data.operators.length,79);
 const expected=new Set(read('docs/research/station-stamps-2026-11-16-order/order.json').lines.map(l=>l.operator));
 assert.deepEqual(new Set(data.operators.map(o=>o.name)),expected);
 assert.equal(data.fiscalYear,2023);
 assert.equal(data.sourceSha256,stats.sourceSha256);
 for(const o of data.operators){
  const source=stats.operators.find(s=>s.operatorId===o.operatorId);
  assert.equal(o.annualPassengersThousand,source.annualPassengersThousand);
  assert.equal(o.sourceRow,source.sourceRow);
 }
});
test('Tokyo-area priority explicitly uses existing Kanto membership',()=>{
 assert.equal(data.operators.filter(o=>o.tokyoArea).length,32);
 for(const o of data.operators)assert.equal(o.tokyoArea,catalog.operators.find(c=>c.id===o.operatorId).regionIds.includes('kanto'));
});
test('generated totals match every source value without summing line data',()=>{
 const dart=fs.readFileSync('tool/station_stamp_archive/stamp_operator_order.g.dart','utf8');
 const rows=[...dart.matchAll(/'([^']+)': (\d+),/g)].map(m=>[m[1],Number(m[2])]);
 assert.deepEqual(new Map(rows),new Map(data.operators.map(o=>[o.name,o.annualPassengersThousand])));
});
