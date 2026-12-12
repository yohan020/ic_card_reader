import fs from 'node:fs';
import {municipalOperators} from './station_stamp_scope.mjs';
const root='.dart_tool/stamp-station-order-source/N02-25/N02-25_GML/UTF-8/';
const load=s=>JSON.parse(fs.readFileSync(root+'N02-25_'+s+'.geojson','utf8')).features;
const rail=load('RailroadSection'), station=load('Station');
const grouped=new Map();
for(const [kind,features]of [['rail',rail],['station',station]])for(const f of features){
 const p=f.properties,k=p.N02_004+'|'+p.N02_003;
 const group=grouped.get(k)??{rail:[],station:[]};group[kind].push(f);grouped.set(k,group);
}
export function topology(operator,route){
 const routes=Array.isArray(route)?route:[route];
 const gs=routes.map(r=>grouped.get((municipalOperators[operator]??operator)+'|'+r)).filter(Boolean);
 if(!gs.length)return null;
 const g={rail:gs.flatMap(g=>g.rail),station:gs.flatMap(g=>g.station)};
 const parent=new Map(),point=new Map();
 const key=p=>p.map(x=>x.toFixed(5)).join(',');
 function add(p){let k=key(p);if(!parent.has(k)){parent.set(k,k);point.set(k,p);}return k;}
 function find(a){let p=parent.get(a);if(p!==a){p=find(p);parent.set(a,p);}return p;}
 function union(a,b){a=find(a);b=find(b);if(a!==b)parent.set(b,a);}
 const endpoints=f=>[f.geometry.coordinates[0],f.geometry.coordinates.at(-1)].map(add);
 for(const f of [...g.rail,...g.station])endpoints(f);
 const stationNodes=new Map();
 for(const f of g.station){const [a,b]=endpoints(f);union(a,b);const id=f.properties.N02_005g;
  const old=stationNodes.get(id);if(old)union(a,old);else stationNodes.set(id,a);}
 const labels=new Map();
 for(const f of g.station){const [a]=endpoints(f),node=find(a);const map=labels.get(node)??new Map();
  map.set(f.properties.N02_005g,f.properties.N02_005);labels.set(node,map);}
 const graph=new Map();const edge=(a,b)=>{if(a===b)return;(graph.get(a)??graph.set(a,new Set()).get(a)).add(b);(graph.get(b)??graph.set(b,new Set()).get(b)).add(a);};
 for(const f of g.rail){const [a,b]=endpoints(f).map(find);edge(a,b);}
 for(const node of labels.keys())if(!graph.has(node))graph.set(node,new Set());
 // Discard non-station dead-end geometry (sidings/overrun), never a station.
 const pruning=[...graph].filter(([n,e])=>e.size<=1&&!labels.has(n)).map(([n])=>n);
 while(pruning.length){const n=pruning.pop(),edges=graph.get(n);if(!edges||edges.size>1||labels.has(n))continue;
  graph.delete(n);for(const other of edges){graph.get(other)?.delete(n);if(graph.get(other)?.size<=1&&!labels.has(other))pruning.push(other);}}
 const seen=new Set(),components=[];
 for(const node of graph.keys())if(!seen.has(node)){const todo=[node],nodes=[];seen.add(node);while(todo.length){let a=todo.pop();nodes.push(a);for(const b of graph.get(a))if(!seen.has(b)){seen.add(b);todo.push(b);}}components.push(nodes);}
 const used=new Set(),paths=[];const ekey=(a,b)=>[a,b].sort().join('/');
 function walk(a,b){const path=[a];used.add(ekey(a,b));let previous=a,current=b;
  for(let guard=0;guard<=graph.size;guard++){path.push(current);const next=[...graph.get(current)].filter(n=>n!==previous);
   if(graph.get(current).size!==2||!next.length||used.has(ekey(current,next[0])))break;
   const n=next[0];used.add(ekey(current,n));previous=current;current=n;}
  paths.push(path.flatMap(n=>[...(labels.get(n)?.values()??[])]));
 }
 for(const [a,neighbors]of graph)if(neighbors.size!==2)for(const b of neighbors)if(!used.has(ekey(a,b)))walk(a,b);
 for(const [a,neighbors]of graph)for(const b of neighbors)if(!used.has(ekey(a,b)))walk(a,b);
 for(const [a,neighbors]of graph)if(neighbors.size===0)paths.push([...(labels.get(a)?.values()??[])]);
 const adjacent=[];
 for(const [start,names]of labels){
  const visited=new Set([start]),queue=[...graph.get(start)??[]];
  while(queue.length){const n=queue.shift();if(visited.has(n))continue;visited.add(n);
   if(labels.has(n)){for(const a of names.values())for(const b of labels.get(n).values())if(a!==b)adjacent.push([a,b]);}
   else queue.push(...graph.get(n)??[]);
  }
 }
 return {operator,route,stations:g.station.length,uniqueStations:stationNodes.size,nodes:graph.size,
  components:components.length,ends:[...graph].filter(([,v])=>v.size===1).length,
  branches:[...graph].filter(([,v])=>v.size>2).length,paths:paths.filter(p=>p.length),
  absent: g.station.filter(f=>!labels.has(find(endpoints(f)[0]))).length,adjacent};
}
if(process.argv[1]?.replaceAll('\\','/').endsWith('/inspect_stamp_station_topology.mjs')){
 const coverage=JSON.parse(fs.readFileSync('docs/research/station-stamps-2026-11-15/coverage.json'));
 const baseline=JSON.parse(fs.readFileSync('docs/research/contactless-national-2026-10-29/national-lines.json'));
 const rows=coverage.lines.map(l=>{const b=baseline.lines.find(b=>b.id===l.id);return {id:l.id,...topology(l.operator,b.route)};});
 const selected=process.argv.slice(2);
 if(selected.length)for(const row of rows.filter(r=>selected.some(s=>r.route?.includes(s))))console.log(JSON.stringify(row));
 else console.log(JSON.stringify({total:rows.length,singleComponent:rows.filter(r=>r.components===1).length,linear:rows.filter(r=>r.components===1&&r.branches===0).length,complex:rows.filter(r=>r.components!==1||r.branches>0).map(r=>({id:r.id,operator:r.operator,route:r.route,components:r.components,branches:r.branches,paths:r.paths?.map(p=>p.length)}))}));
}
