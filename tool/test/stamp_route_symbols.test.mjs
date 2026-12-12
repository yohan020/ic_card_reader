import test from 'node:test';
import assert from 'node:assert/strict';
import fs from 'node:fs';
import {execFileSync} from 'node:child_process';
const base='docs/research/station-stamps-2026-11-15/';
const read=p=>JSON.parse(fs.readFileSync(p,'utf8'));
const records=read(base+'route-symbols.json').records;
test('all catalog lines accounted for with no fake IDs or duplicate records',()=>{
 const ids=['yamanote',...read(base+'coverage.json').lines.map(l=>l.id)];
 assert.equal(records.length,ids.length);
 assert.deepEqual(new Set(records.map(r=>r.id)),new Set(ids));
 assert(records.every(r=>r.code ? r.status==='verified_prefix'&&r.source.startsWith('https://') : ['not_verified','multiple_prefixes'].includes(r.status)));
});
test('current merged identities and ambiguous routes are conservative',()=>{
 const row=(o,n)=>records.find(r=>r.operator===o&&r.route===n);
 assert.equal(row('京成電鉄','松戸線').code,'KS');
 assert.equal(row('南海電気鉄道','泉北線').code,'NK');
 assert.equal(row('名古屋鉄道','三河線').status,'multiple_prefixes');
 assert.equal(row('名古屋鉄道','尾西線').status,'multiple_prefixes');
 assert.equal(row('東武鉄道','伊勢崎線').code,undefined);
});
test('generated catalog and Dart are reproducible',()=>{
 execFileSync(process.execPath,['tool/build_stamp_route_symbols.mjs','--check']);
});
