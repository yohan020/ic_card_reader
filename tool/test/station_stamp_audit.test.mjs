import test from 'node:test';
import assert from 'node:assert/strict';
import fs from 'node:fs';
import {additionalReviews} from '../station_stamp_additional_reviews.mjs';
import {scopes} from '../station_stamp_scope.mjs';
import {parseCsv} from '../lib/station_coordinate_data.mjs';
import {isStampExcludedTram} from '../station_stamp_exclusions.mjs';
const read=p=>fs.readFileSync(p,'utf8');
test('streetcar exclusion is enforced in catalog and holds, not all legal tramway classes',()=>{
 const c=JSON.parse(read('docs/research/station-stamps-2026-11-15/coverage.json'));
 const baseline=JSON.parse(read('docs/research/contactless-national-2026-10-29/national-lines.json'));
 const excluded=new Set(baseline.lines.filter(isStampExcludedTram).map(l=>l.id));
 assert(excluded.size>40);
 assert.equal(c.excludedTramLines.length,excluded.size);
 assert(c.lines.every(l=>!excluded.has(l.id)));
 assert(c.held.every(h=>!excluded.has(h.line)));
 for(const [operator,route] of [['伊予鉄道','高浜線'],['伊予鉄道','郡中線'],['伊予鉄道','横河原線'],['豊橋鉄道','渥美線'],['東京地下鉄','3号線銀座線'],['大阪市高速電気軌道','1号線(御堂筋線)'],['京阪電気鉄道','京阪本線']]){
  assert(!isStampExcludedTram({operator,route}));
  const line=baseline.lines.find(l=>l.operator===operator&&l.route===route);
  assert(line&&c.lines.some(l=>l.id===line.id),`${operator} ${route} retained`);
 }
 for(const route of ['花園線','城南線','城北線','大手町線','本町線','連絡線'])assert(isStampExcludedTram({operator:'伊予鉄道',route}));
});
test('all national baseline operators have an explicit review',()=>{
 const a=JSON.parse(read('docs/research/station-stamps-2026-11-15/second-audit.json'));
 assert.equal(a.operatorReviews.length,176);
 assert.equal(new Set(a.operatorReviews.map(r=>r.operator)).size,176);
 assert(a.operatorReviews.every(r=>r.url.startsWith('https://')&&r.status&&r.note));
 assert.equal(additionalReviews.length,114);
});
test('unconfirmed, local-only and future operators do not become scopes',()=>{
 for(const r of additionalReviews.filter(r=>!['supported_full','supported_partial'].includes(r.status)))
  assert(!scopes.some(s=>s.operator===r.operator),r.operator);
 assert.deepEqual(scopes.find(s=>s.operator==='三岐鉄道').routes,['北勢線']);
 assert(!scopes.find(s=>s.operator==='富山地方鉄道').routes.includes('本線'));
});
test('licensed code additions have unique keys, source and honest review date',()=>{
 const rows=parseCsv(read('assets/data/stations/yoiko_station_codes.csv'));
 const key=r=>[r.region_code,r.line_code,r.station_code].join('/');
 assert.equal(rows.length,8546);
 assert.equal(new Set(rows.map(key)).size,rows.length);
 const added=rows.filter(r=>r.fetched_at==='2026-11-15');
 assert.equal(added.length,9);
 assert(added.every(r=>r.source_url.startsWith('https://ja.ysrl.org/atc/code.php')));
});
test('every current mapping hold has a concrete post-review assessment',()=>{
 const a=JSON.parse(read('docs/research/station-stamps-2026-11-15/second-audit.json'));
 const c=JSON.parse(read('docs/research/station-stamps-2026-11-15/coverage.json'));
 assert.equal(a.heldReviews.length,c.held.length);
 assert(a.heldReviews.every(r=>r.assessment));
 assert(!c.held.some(r=>r.reason==='same_operator_same_name_multiple_places'));
 assert.equal(a.quarantinedCodes.length,4);
});
