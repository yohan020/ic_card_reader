// Explicit reviews of station-table joins, branch rows, and switchbacks.
// Sources, snapshot dates, and derived paths are emitted in the order audit.
import {nameKey} from './stamp_station_order_sources.mjs';
const words=s=>s.split(' ');
export function reviewedPaths(operator,route,paths,graph){
 const k=operator+'|'+route;
 paths=paths.map(p=>[...p]);
 if(k==='神戸新交通|ポートアイランド線')
  return [paths[0],words('市民広場 南公園 中埠頭 北埠頭 中公園')];
 if(k==='京王電鉄|京王線')
  return [['新宿',...graph.paths[0]],words('新宿 初台 幡ヶ谷 笹塚')];
 if(k==='西武鉄道|池袋線'||k==='東武鉄道|東上本線')
  return [paths.flat()]; // One table split at a through-service header, not a branch.
 if(k==='東京都交通局|12号線大江戸線'){
  const i=paths[0].indexOf('西新宿五丁目');
  const loop=paths[0].slice(0,i); // Tocho-mae -> Shinjuku around the loop.
  return [[...paths[0].slice(i).reverse(),'都庁前',...loop.slice(1).reverse(),'都庁前']];
 }
 if(k==='東武鉄道|伊勢崎線'){
  const main=paths.flat().filter(n=>n!=='押上');
  return [[...new Set(main)],words('押上 曳舟')];
 }
 if(k==='東海旅客鉄道|関西線')
  return [words('名古屋 八田 春田 蟹江 永和 弥富 長島 桑名 朝日 富田 富田浜 四日市 南四日市 河原田 河曲 加佐登 井田川 亀山')];
 if(k==='北海道旅客鉄道|函館線'){
  const p=paths.find(p=>p.includes('新函館北斗'));
  p.splice(p.indexOf('新函館北斗')+1,0,'仁山'); // In the frozen MLIT 2025 catalog.
  const q=paths.find(p=>p.includes('長万部')&&p.includes('黒松内'));
  q.splice(q.indexOf('長万部')+1,0,'二股');
 }
 if(k==='東日本旅客鉄道|鶴見線')
  paths=paths.map(p=>p.includes('大川')?words('安善 大川'):p);
 if(k==='九州旅客鉄道|筑肥線')
  paths=paths.slice(0,2).map(p=>p.includes('伊万里')?p.filter(n=>n!=='唐津'):p);
 if(k==='北海道旅客鉄道|根室線')paths=paths.slice(0,3);
 if(k==='東日本旅客鉄道|信越線')paths=paths.slice(0,3);
 if(k==='東日本旅客鉄道|常磐線')paths=paths.slice(0,2);
 if(k==='東日本旅客鉄道|東北線')
  paths.push(words('岩切 新利府 利府'),words('塩釜 高城町'));
 if(k==='東日本旅客鉄道|武蔵野線')
  return [paths.reduce((a,b)=>a.length>b.length?a:b),words('西浦和 与野')];
 return paths;
}

export function reviewedPassengerPaths(id,paths){
 if(id==='service:metro:marunouchi')
  return [[...paths[0],...paths[1]],['中野坂上',...paths[2]]];
 if(id==='service:fujikyu')return [[...paths[0],...paths[1],...paths[2]]];
 if(id==='service:tobu:skytree')
  return [paths[0].filter(n=>n!=='押上'),words('押上 曳舟')];
 return paths;
}

// Remove redundant incidental/historical tables, then join tables only at a
// shared terminal overlap. Never join two sections by distance or sort order.
export function joinPaths(input){
 let paths=input.filter(p=>p.length).map(p=>p.filter((n,i)=>i===0||nameKey(n)!==nameKey(p[i-1])));
 paths=paths.filter((p,i)=>!paths.some((q,j)=>j!==i&&(q.length>p.length||(q.length===p.length&&j<i))&&p.every(n=>q.some(m=>nameKey(n)===nameKey(m)))));
 for(let changed=true;changed;){
  changed=false;
  outer:for(let i=0;i<paths.length;i++)for(let j=0;j<paths.length;j++)if(i!==j){
   const a=paths[i],b=paths[j];
   for(let overlap=Math.min(a.length,b.length);overlap>0;overlap--){
    if(a.slice(-overlap).every((n,k)=>nameKey(n)===nameKey(b[k]))){
     paths[i]=[...a,...b.slice(overlap)];paths.splice(j,1);changed=true;break outer;
    }
   }
  }
 }
 return paths;
}
