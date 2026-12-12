import fs from 'node:fs';
import {createHash} from 'node:crypto';
import assert from 'node:assert/strict';
import {parseCsv} from './lib/station_coordinate_data.mjs';
import {normalizeName,normalizeLine} from './lib/contactless_station_names.mjs';
import {scopes,sources,checkedOn,municipalOperators} from './station_stamp_scope.mjs';
import {stationAliases,quarantinedCodes,identityMerges} from './station_stamp_identity_reviews.mjs';
import {isStampExcludedTram,tramPolicySource} from './station_stamp_exclusions.mjs';

const read=p=>fs.readFileSync(p,'utf8');
const root='assets/data/stations/';
const baseline=JSON.parse(read('docs/research/contactless-national-2026-10-29/national-lines.json'));
const localized=JSON.parse(read('docs/research/contactless-app-data-2026-10-30/catalog.draft.json'));
const english=read('lib/src/features/contactless/domain/contactless_english_names.dart');
const enNames=new Map([...english.matchAll(/'([^']+)':\s*'((?:\\.|[^'])*)'/g)].map(m=>[m[1],m[2].replaceAll("\\'","'")]));
const stationSource=read('lib/src/features/station_stamps/domain/station_stamp_session.dart');
const legacy=[...stationSource.matchAll(/StampStation\(\s*'([^']+)',\s*'([^']+)',\s*'([^']+)',\s*'([^']+)'/g)].map(m=>({id:m[1],ja:m[2],ko:m[3],en:m[4]}));
assert.equal(legacy.length,30);
const hash=s=>createHash('sha256').update(s).digest('hex').slice(0,16);
const q=s=>"'"+String(s).replaceAll('\\','\\\\').replaceAll("'","\\'").replaceAll('$','\\$')+"'";
const key=r=>[r.region_code,r.line_code,r.station_code].map(Number).join('/');
const opNames=op=>op==='小田急箱根'?['小田急箱根','箱根登山鉄道']:[op];
const primary=parseCsv(read(root+'yoiko_station_codes.csv'));
const byCode=new Map();
for(const row of primary)(byCode.get(key(row))??byCode.set(key(row),[]).get(key(row))).push(row);
for(const row of parseCsv(read(root+'verified_station_overrides.csv')))byCode.set(key(row),[row]);
const ko=new Map();
for(const file of ['station_names_ko_by_code.csv','manual_station_names_ko_by_code.csv'])
 for(const r of parseCsv(read(root+file)))ko.set(key(r),r);
const en=JSON.parse(read(root+'station_names_en_by_code.json'));
const clean=s=>String(s??'').trim().replace(/역$/,'');
const candidatesByOpName=new Map();
const canonical=(operator,name)=>normalizeName(stationAliases.find(a=>a[0]===operator&&normalizeName(a[1])===normalizeName(name))?.[2]??name);
for(const [k,rs]of byCode) {
  if(quarantinedCodes.includes(k))continue;
  // A duplicated/conflicting code cannot be turned into an award.
  const distinct=new Map(rs.map(r=>[r.operator_name+'|'+r.station_name,r]));
  if(distinct.size!==1)continue;
  const row=[...distinct.values()][0];
  if(row.evidence && row.evidence!=='verified_fixture')continue;
  let owner=row.operator_name;
  // A combined JR heading is not itself a station's operator. Only resolve it
  // when official legal-route membership + name identify exactly one owner.
  if(owner==='東日本旅客鉄道、東海旅客鉄道'){
    const owners=[...new Set(baseline.lines.filter(l=>owner.split('、').includes(l.operator)&&row.line_name.split('、').map(normalizeLine).includes(normalizeLine(l.route))&&l.stations.some(s=>normalizeName(s.name)===normalizeName(row.station_name))).map(l=>l.operator))];
    if(owners.length!==1)continue;
    owner=owners[0];
  }
  const nk=owner+'|'+canonical(owner,row.station_name);
  (candidatesByOpName.get(nk)??candidatesByOpName.set(nk,[]).get(nk)).push({key:k,row});
}
const identities=new Map();
for(const line of baseline.lines) for(const s of line.stations){
  const k=line.operator+'|'+canonical(line.operator,s.name);
  (identities.get(k)??identities.set(k,new Set()).get(k)).add(s.group);
}
const added=new Map(),codeMap=new Map(),lines=[],held=[];
for(const scope of scopes){
 const baselineOperator=municipalOperators[scope.operator]??scope.operator;
 const allowed=new Set(scope.includeNames??[]);
 if(scope.fullRoutes){
  for(const l of baseline.lines.filter(l=>l.operator===baselineOperator&&scope.fullRoutes.includes(normalizeLine(l.route))))
   for(const s of l.stations)allowed.add(s.name);
  for(const [route,from,to]of scope.ranges??[]){
   const rows=primary.filter(r=>r.operator_name===scope.operator&&r.line_name.split('、').some(n=>normalizeLine(n)===normalizeLine(route)));
   const a=rows.find(r=>r.station_name===from),b=rows.find(r=>r.station_name===to);
   if(!a||!b||a.line_code!==b.line_code){held.push({operator:scope.operator,range:[route,from,to],reason:'range_endpoints_need_review'});continue;}
   const lo=Math.min(+a.station_code,+b.station_code),hi=Math.max(+a.station_code,+b.station_code);
   for(const r of rows)if(r.line_code===a.line_code&&+r.station_code>=lo&&+r.station_code<=hi)allowed.add(r.station_name);
  }
 }
 for(const line of baseline.lines.filter(l=>l.operator===baselineOperator)){
  if(isStampExcludedTram(line))continue;
  const meta=localized.lines.find(l=>l.id===line.id);
  if(!meta || meta.lifecycle.defaultVisibility==='archived')continue;
  if(scope.routes&&!scope.routes.includes(line.route))continue;
  // IC-capable junction stations do not establish IC travel on another line.
  if(scope.fullRoutes && ![...scope.fullRoutes,...(scope.ranges??[]).map(r=>r[0]),...(scope.extraRoutes??[])].includes(normalizeLine(line.route)))continue;
  if(scope.excludeRoutes?.includes(line.route))continue;
  // Ropeways, special excursions and rail replacement buses are not inferred
  // from a company's conventional-rail IC acceptance.
  if(/新幹線|索道|ロープウェイ|鋼索|ケーブル/.test(line.route))continue;
  if(scope.operator==='東日本旅客鉄道'&&normalizeLine(line.route)==='山手線')continue;
  const stations=[],excludedStations=[];let excluded=0;
  const exclude=(s,reason)=>excludedStations.push({id:'excluded:'+hash(line.id+'|'+s.code),ja:s.name,ko:'',en:'',reason});
  for(const station of line.stations){
   if(scope.fullRoutes&&!allowed.has(station.name)){excluded++;exclude(station,'scope');continue;}
   if(scope.onlyNames&&!scope.onlyNames.includes(station.name)){excluded++;exclude(station,'ic');continue;}
   if(scope.excludeNames?.includes(station.name)){excluded++;exclude(station,'ic');continue;}
   const identity=baselineOperator+'|'+canonical(scope.operator,station.name);
   const curated=(scope.operator==='東日本旅客鉄道'?legacy.find(s=>s.ja===station.name):null)||identityMerges.some(r=>r[0]===scope.operator&&r[1]===station.name);
   // Existing curated Yamanote identities include connected JR Tokyo platforms.
   const multiPlace=identities.get(identity)?.size!==1&&!curated;
   let matches=opNames(scope.operator).flatMap(op=>candidatesByOpName.get(op+'|'+canonical(scope.operator,station.name))??[]);
   if(multiPlace){
    // Same-name distant stations have different legal routes and code rows.
    // Only use the exact route when it identifies one N02 station group.
    const groups=new Set(line.stations.filter(s=>canonical(scope.operator,s.name)===canonical(scope.operator,station.name)).map(s=>s.group));
    matches=matches.filter(m=>m.row.line_name.split('、').map(normalizeLine).includes(normalizeLine(line.route)));
    if(groups.size!==1||!matches.length){held.push({line:line.id,station:station.name,reason:'same_operator_same_name_multiple_places'});exclude(station,'mapping');continue;}
   }
   if(!matches.length){held.push({line:line.id,station:station.name,reason:'no_unambiguous_station_code'});exclude(station,'mapping');continue;}
   const kos=[...new Set(matches.flatMap(m=>{const t=ko.get(m.key);return t&&normalizeName(t.station_name_ja)===normalizeName(station.name)?[clean(t.station_name_ko)]:[]}).filter(Boolean))];
   const ens=[...new Set(matches.flatMap(m=>{const t=en[m.key];return t&&normalizeName(t[0])===normalizeName(station.name)&&t[1]===m.row.operator_name?[t[3]]:[]}).filter(Boolean))];
   const old=scope.operator==='東日本旅客鉄道'?legacy.find(s=>s.ja===station.name):null;
   const id=old?.id??'stamp:'+hash(scope.operator+'|'+(multiPlace?station.group:[...identities.get(identity)][0])+'|'+normalizeName(station.name));
   const row={id,ja:station.name,ko:kos.length===1?kos[0]:'',en:ens.length===1?ens[0]:'',codes:matches.map(m=>m.key)};
   added.set(id,row);stations.push(row);
   for(const m of matches){
     const entry={id,operator:m.row.operator_name,ja:m.row.station_name};
     assert(!codeMap.has(m.key)||codeMap.get(m.key).id===id,`Code collision ${m.key}`);
     codeMap.set(m.key,entry);
   }
  }
  if(!stations.length){held.push({line:line.id,reason:'no_eligible_resolvable_station'});continue;}
  const operator=localized.operators.find(o=>o.id===meta.operatorId);
  lines.push({id:line.id,ja:meta.nameJa,ko:meta.nameKo,en:enNames.get(line.id)??meta.nameJa,
   operator:scope.operator,operatorKo:operator.nameKo,operatorEn:enNames.get(meta.operatorId)??scope.operator,
   regions:meta.regionIds,stations:[...new Map(stations.map(s=>[s.id,s])).values()].sort((a,b)=>a.ja.localeCompare(b.ja,'ja')),
   partial:stations.length<line.stations.length,baselineCount:line.stations.length,excluded,excludedStations,source:sources[scope.source]});
 }
}
// Remove station/code records that occurred only on withheld lines.
const used=new Set(lines.flatMap(l=>l.stations.map(s=>s.id)));
for(const [k,v]of codeMap)if(!used.has(v.id))codeMap.delete(k);
for(const id of added.keys())if(!used.has(id))added.delete(id);
const sorted=[...added.values()].sort((a,b)=>a.id.localeCompare(b.id));
let dart="// Generated by tool/build_station_stamps.mjs; IC scope, NOT EMV status.\npart of 'catalog.dart';\n\nconst _expandedStations = <String, StampStation>{\n";
for(const s of sorted)dart+=`  ${q(s.id)}: StampStation(${[s.id,s.ja,s.ko,s.en].map(q).join(', ')}),\n`;
dart+='};\n\nfinal expandedStampLines = <StampLine>[\n';
for(const l of lines)dart+=`  StampLine(id: ${q(l.id)}, japanese: ${q(l.ja)}, korean: ${q(l.ko)}, english: ${q(l.en)}, operator: ${q(l.operator)}, operatorKorean: ${q(l.operatorKo)}, operatorEnglish: ${q(l.operatorEn)}, regions: [${l.regions.map(q)}], partial: ${l.partial}, orderVerified: false, source: ${q(l.source)}, stations: [${l.stations.map(s=>`_expandedStations[${q(s.id)}]!`).join(', ')}], excludedStations: [${l.excludedStations.map(s=>`StampStation(${[s.id,s.ja,s.ko,s.en].map(q)}, exclusion: ${q(s.reason)})`).join(', ')}]),\n`;
dart+=' ];\n\nconst _expandedCodeStations = <String, ({String id, String operator, String japanese})>{\n';
for(const [k,v]of [...codeMap].sort())dart+=`  ${q(k)}: (id: ${q(v.id)}, operator: ${q(v.operator)}, japanese: ${q(v.ja)}),\n`;
dart+='};\n';
const audit={checkedOn,baseline:'MLIT N02 2025 / 2025-12-31 snapshot',sources,
 summary:{operators:new Set(lines.map(l=>l.operator)).size,lines:lines.length,stations:added.size,totalLines:lines.length+1,totalStations:new Set([...added.keys(),...legacy.map(s=>s.id)]).size,codes:codeMap.size,partial:lines.filter(l=>l.partial).length,held:held.length},
 operatorsWithoutEligibleScope:[...new Set(baseline.lines.map(l=>l.operator))].filter(op=>!scopes.some(s=>(municipalOperators[s.operator]??s.operator)===op)),
 excludedTramLines:baseline.lines.filter(isStampExcludedTram).map(l=>({id:l.id,operator:l.operator,route:l.route,reason:'user_scope_excludes_streetcars',source:tramPolicySource})),
 lines:lines.map(({stations,...l})=>({...l,eligible:stations.length,stationIds:stations.map(s=>s.id)})),held,
 limitations:['Not nationwide completeness; operators without eligible IC scope are withheld; see second-audit.json for reviewed statuses.','Alphabetic station list, not geographical train order, except curated Yamanote.','N02 legal-route memberships may differ from passenger service lines.','Missing local translations fall back to Japanese; never machine-transliterate identities.','No new official line logo reproduction; generic rail icon for expanded routes.']};
const targets={
 'tool/station_stamp_archive/station_stamp_catalog.g.dart':dart,
 'docs/research/station-stamps-2026-11-15/coverage.json':JSON.stringify(audit,null,2)+'\n',
};
for(const [p,body]of Object.entries(targets)){
 if(process.argv.includes('--check')){
  if(p.endsWith('.dart'))assert.deepEqual(read(p).match(/'(?:\\.|[^'\\])*'|[A-Za-z_]\w*|[^\s,]/g),body.match(/'(?:\\.|[^'\\])*'|[A-Za-z_]\w*|[^\s,]/g));
  else assert.deepEqual(JSON.parse(read(p)),JSON.parse(body));
 }else{fs.mkdirSync(p.slice(0,p.lastIndexOf('/')),{recursive:true});fs.writeFileSync(p,body);}
}
console.log(JSON.stringify(audit.summary));
