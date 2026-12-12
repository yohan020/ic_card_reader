// Read-only source audit. Never updates application data automatically.
import fs from 'node:fs';
import {createHash} from 'node:crypto';
import {parseCsv} from './lib/station_coordinate_data.mjs';
const base='https://ja.ysrl.org/atc/';
const clean=s=>s.replace(/<[^>]*>/g,'').replaceAll('&amp;','&').replaceAll('&nbsp;',' ').replaceAll('&#39;',"'").replaceAll('&quot;','"').trim();
const response=await fetch(base+'station-code.html');
if(!response.ok)throw Error('Index '+response.status);
const index=await response.text();
const urls=[...new Set([...index.matchAll(/href="([^"#]*code\.php\?[^"#]+)"/g)].map(m=>new URL(m[1].replaceAll('&amp;','&'),base).href))];
const primary=parseCsv(fs.readFileSync('assets/data/stations/yoiko_station_codes.csv','utf8'));
const key=r=>[r.region_code,r.line_code,r.station_code].map(Number).join('/');
const old=new Map(primary.map(r=>[key(r),r]));
const pages=[],newRows=[],changedRows=[],uncoded=[];
let next=0;
await Promise.all([0,1].map(async()=>{
 while(next<urls.length){
  const url=urls[next++];
  try{
   const r=await fetch(url,{signal:AbortSignal.timeout(15000)});
   if(!r.ok){pages.push({url,status:r.status});continue;}
   const body=await r.text(),region=new URL(url).searchParams.get('region');
   let count=0;
   for(const table of body.matchAll(/<table\b[^>]*>([\s\S]*?)<\/table>/g)){
    const operator=clean(table[1].match(/<caption[^>]*>([\s\S]*?)<\/caption>/)?.[1]??'');
    if(!operator)continue;
    for(const tr of table[1].matchAll(/<tr[^>]*>([\s\S]*?)<\/tr>/g)){
     const cells=[...tr[1].matchAll(/<td[^>]*>([\s\S]*?)<\/td>/g)].map(m=>clean(m[1]));
     if(cells.length!==4)continue;
     const code=cells[0].match(/^(\d{3})-(\d{3})$/);
     if(!code){uncoded.push({operator,line:cells[1],station:cells[2],url});continue;}
     if(cells[2].includes('*')||/廃止/.test(cells[3]))continue;
     const row={region_code:String(+region),line_code:String(+code[1]),station_code:String(+code[2]),operator_name:operator,line_name:cells[1],station_name:cells[2],remarks:cells[3],source_url:url};
     count++;
     const previous=old.get(key(row));
     if(!previous)newRows.push(row);
     else if(['operator_name','line_name','station_name'].some(k=>previous[k]!==row[k]))changedRows.push({key:key(row),previous:{operator:previous.operator_name,line:previous.line_name,station:previous.station_name},current:row});
    }
   }
   pages.push({url,status:200,rows:count,sha256:createHash('sha256').update(body).digest('hex')});
  }catch(e){pages.push({url,status:'unavailable',reason:String(e)});}
  if(pages.length%25===0)console.log('audited '+pages.length+'/'+urls.length);
  await new Promise(resolve=>setTimeout(resolve,150));
 }
}));
const result={checkedAt:new Date().toISOString(),indexUrl:base+'station-code.html',pages,newRows,changedRows,uncoded};
fs.mkdirSync('.dart_tool',{recursive:true});
fs.writeFileSync('.dart_tool/stamps-yoiko-audit.json',JSON.stringify(result,null,2)+'\n');
console.log(JSON.stringify({pages:pages.length,newRows:newRows.length,changed:changedRows.length,uncoded:uncoded.length,unavailable:pages.filter(p=>p.status!==200).length}));
