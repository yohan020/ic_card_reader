import fs from 'node:fs';
import {topology} from './inspect_stamp_station_topology.mjs';
import {wikiTitles, wikiStationPaths, declaredPassengerNames, stationKey} from './lib/stamp_station_order_sources.mjs';
import {reviewedPaths, reviewedPassengerPaths, joinPaths} from './lib/stamp_station_order_reviews.mjs';

const catalog=JSON.parse(fs.readFileSync('.dart_tool/stamp-station-order-source/catalog.json'));
const baseline=JSON.parse(fs.readFileSync('docs/research/contactless-national-2026-10-29/national-lines.json'));
const declared=declaredPassengerNames();
const rawPaths=new Map(),audit=[];
for(const line of catalog.raw){
 if(line.id==='yamanote'){rawPaths.set(line.id,[line.stations.map(s=>s.name)]);continue;}
 const legal=baseline.lines.find(l=>l.id===line.id);
 const graph=topology(line.operator,legal.route);
 const title=wikiTitles[line.operator+'|'+legal.route]??wikiTitles[legal.route];
 const wiki=title?wikiStationPaths(title,graph.paths.flat()):null;
 const complex=graph.components!==1||graph.branches>0;
 let paths=complex&&wiki?.paths.length?wiki.paths:graph.paths;
 if(legal.route==='東海道線'&&line.operator==='東海旅客鉄道'){
  paths=['東海道線 (静岡地区)','東海道線 (名古屋地区)'].flatMap(t=>wikiStationPaths(t,graph.paths.flat())?.paths??[]);
  paths=paths.map(p=>p[0]==='浜松'&&p[1]==='豊橋'?p.slice(1):p);
  paths.push(['大垣','荒尾','美濃赤坂']);
 }
 if(legal.route==='東海道線'&&line.operator==='東日本旅客鉄道'){
  paths=[...declared.get('service:jr-east:tokaido')];
  // Parallel local and Yokosuka services are already reviewed by the official
  // passenger boundary audit; the Hazawa link is a separate branch.
  paths.push(['武蔵小杉','羽沢横浜国大']);
  for(const id of ['service:jr-east:keihin-negishi','service:jr-east:yokosuka'])
   paths.push(...declared.get(id));
 }
 paths=reviewedPaths(line.operator,legal.route,paths,graph);
 // Passenger specs already cite the exact official service boundaries. They
 // fill portions delegated to separate articles (Yamatoji, Sagano, etc.).
 const known=new Set([...line.stations,...line.excluded].map(s=>stationKey(line.operator,s.name)));
 if(complex){
  for(const service of catalog.passenger.filter(s=>s.sourceIds.includes(line.id))){
   const more=declared.get(service.id);
   if(more){
    const extra=reviewedPassengerPaths(service.id,more).map(p=>p.filter(n=>known.has(stationKey(line.operator,n))));
    const covered=new Set(paths.flat().map(n=>stationKey(line.operator,n)));
    for(const p of extra)if(p.some(n=>!covered.has(stationKey(line.operator,n))))paths.push(p);
   }
  }
 }
 paths=joinPaths(paths.map(p=>p.filter(n=>known.has(stationKey(line.operator,n)))));
 rawPaths.set(line.id,paths);
 const found=new Set(paths.flat().map(n=>stationKey(line.operator,n)));
 const missing=[...line.stations,...line.excluded].filter(s=>!found.has(stationKey(line.operator,s.name)));
 audit.push({id:line.id,operator:line.operator,route:legal.route,complex,source:complex?'MLIT+station-list+explicit-review':'MLIT',missing:missing.map(s=>s.name),paths});
}
for(const line of catalog.passenger.filter(l=>l.id.startsWith('service:'))){
 const all=[...line.stations,...line.excluded];
 let paths=declared.get(line.id);
 if(!paths){const routes=line.sourceIds.map(id=>baseline.lines.find(l=>l.id===id)?.route).filter(Boolean);paths=topology(line.operator,routes)?.paths??[];}
 paths=reviewedPassengerPaths(line.id,paths);
 const found=new Set(paths.flat().map(n=>stationKey(line.operator,n)));
 audit.push({id:line.id,operator:line.operator,route:line.name,complex:paths.length>1,source:declared.has(line.id)?'declared':'MLIT-union',missing:all.filter(s=>!found.has(stationKey(line.operator,s.name))).map(s=>s.name),paths});
}
fs.writeFileSync('.dart_tool/stamp-station-order-source/order-draft.json',JSON.stringify(audit,null,2));
for(const a of audit.filter(a=>a.missing.length))console.log(a.operator+' '+a.route+' '+a.source+' MISSING '+a.missing.join(' '));
console.log('Audit '+audit.length+'; missing '+audit.filter(a=>a.missing.length).length+'; complex '+audit.filter(a=>a.complex).length);
