import test from 'node:test';
import assert from 'node:assert/strict';
import fs from 'node:fs';
import {execFileSync} from 'node:child_process';
const read=p=>JSON.parse(fs.readFileSync(p,'utf8'));
const base='docs/research/station-stamps-2026-11-15/';
test('all 369 routes have reproducible ranked facts or explicit fallback',()=>{
 const records=read(base+'line-order/catalog.json').records;
 const expected=['yamanote',...read(base+'coverage.json').lines.map(l=>l.id)];
 assert.equal(records.length,369);
 assert.deepEqual(new Set(records.map(r=>r.id)),new Set(expected));
 for(const r of records){
  if(r.method==='stable_name_fallback'){assert.equal(r.value,undefined); assert.ok(r.note);}
  else {assert.ok(Number.isFinite(r.value)&&r.value>=0);assert.match(r.source,/^https:\/\//);assert.ok(r.fiscalYear>=2023);}
 }
 execFileSync(process.execPath,['tool/build_stamp_line_order.mjs','--check']);
});
