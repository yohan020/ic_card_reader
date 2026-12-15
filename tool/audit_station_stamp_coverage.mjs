// Derived review ledger: no standalone third-party code table redistribution.
import fs from 'node:fs';
import assert from 'node:assert/strict';
import {parseCsv} from './lib/station_coordinate_data.mjs';
import {normalizeName} from './lib/contactless_station_names.mjs';
import {scopes,sources,municipalOperators,checkedOn} from './station_stamp_scope.mjs';
import {additionalReviews} from './station_stamp_additional_reviews.mjs';
import {stationAliases,identityMerges,quarantinedCodes} from './station_stamp_identity_reviews.mjs';
const read=p=>fs.readFileSync(p,'utf8');
const baseline=JSON.parse(read('docs/research/contactless-national-2026-10-29/national-lines.json'));
const coverage=JSON.parse(read('docs/research/station-stamps-2026-11-15/coverage.json'));
const primary=parseCsv(read('assets/data/stations/yoiko_station_codes.csv'));
const overrides=parseCsv(read('assets/data/stations/verified_station_overrides.csv'));
const operators=[...new Set(baseline.lines.map(l=>l.operator))];
assert.equal(operators.length,176);
assert.equal(additionalReviews.length,114);
assert.equal(new Set(additionalReviews.map(r=>r.operator)).size,114);
const operatorReviews=operators.map(operator=>{
 const scope=scopes.find(s=>(municipalOperators[s.operator]??s.operator)===operator);
 const review=additionalReviews.find(r=>r.operator===operator);
 assert(scope||review,`Unreviewed ${operator}`);
 return {operator,status:review?.status??'supported_reviewed_scope',url:review?.url??sources[scope.source],note:review?.note??'既存公式IC範囲の限定ポリシーを維持。全駅/全カード保証ではない。',
  availableAppLines:coverage.lines.filter(l=>(municipalOperators[l.operator]??l.operator)===operator).length,
  stampExcludedTramRoutes:coverage.excludedTramLines.filter(l=>l.operator===operator).map(l=>l.route),
  publicCodeRows:primary.filter(r=>r.operator_name===(scope?.operator??operator)).length};
});
const heldReviews=coverage.held.map(h=>{
 const line=baseline.lines.find(l=>l.id===h.line);
 if(!h.station)return {...h,operator:line?.operator,assessment:'line_without_verified_targets'};
 const sameName=primary.filter(r=>normalizeName(r.station_name)===normalizeName(h.station));
 const owner=Object.keys(municipalOperators).find(k=>municipalOperators[k]===line.operator)??line.operator;
 const exact=sameName.filter(r=>r.operator_name===owner);
 const inferred=overrides.some(r=>r.operator_name===owner&&r.station_name===h.station&&r.evidence!=='verified_fixture');
 let assessment=inferred?'unverified_inferred_override':exact.some(r=>quarantinedCodes.includes([r.region_code,r.line_code,r.station_code].map(Number).join('/')))?'conflicting_source_quarantined':sameName.length?'different_or_shared_operator_code':'no_published_exact_code';
 return {...h,operator:line.operator,route:line.route,assessment,note:'IC不可の意味ではない。357公開ページとのコード比較/運営社・駅同一性の照合後も推測しない。'};
});
const result={checkedOn,baselineOperators:operators.length,additionalReviewed:additionalReviews.length,
 statusCounts:Object.fromEntries([...new Set(operatorReviews.map(r=>r.status))].map(s=>[s,operatorReviews.filter(r=>r.status===s).length])),
 heldAssessmentCounts:Object.fromEntries([...new Set(heldReviews.map(r=>r.assessment))].map(s=>[s,heldReviews.filter(r=>r.assessment===s).length])),
 operatorReviews,heldReviews,excludedTramLines:coverage.excludedTramLines,stationAliases,identityMerges,quarantinedCodes,
 limitations:['176 operators is N02 2025 baseline, not every newly opened operator/station in real time.','scope_unconfirmed does not mean unsupported.','No fabricated codes or new name-only awards.','No claim of all actual cards tested.']};
const path='docs/research/station-stamps-2026-11-15/second-audit.json';
if(process.argv.includes('--check'))assert.deepEqual(JSON.parse(read(path)),result);
else fs.writeFileSync(path,JSON.stringify(result,null,2)+'\n');
console.log(JSON.stringify({operators:operatorReviews.length,status:result.statusCounts,held:result.heldAssessmentCounts}));
