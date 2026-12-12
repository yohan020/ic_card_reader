import fs from 'node:fs';
import {stationAliases} from '../station_stamp_identity_reviews.mjs';
export const nameKey=s=>String(s).replace(/\s/g,'').replaceAll('ヶ','ケ').replaceAll('ヵ','ケ').replaceAll('塚','塚');
export function stationKey(operator,name){
 const alias=stationAliases.find(a=>a[0]===operator&&nameKey(a[1])===nameKey(name));
 return nameKey(alias?.[2]??name);
}
export const wikiTitles={
 'ポートアイランド線':'神戸新交通ポートアイランド線','小田急電鉄|江ノ島線':'小田急江ノ島線',
 '小田急箱根|鉄道線':'小田急箱根鉄道線','京王線':'京王線','池袋線':'西武池袋線',
 '12号線大江戸線':'都営地下鉄大江戸線','伊勢崎線':'東武伊勢崎線','小泉線':'東武小泉線',
 '東上本線':'東武東上本線','野田線':'東武野田線','広見線':'名鉄広見線','三河線':'名鉄三河線',
 '名古屋本線':'名鉄名古屋本線','橿原線':'近鉄橿原線','大阪線':'近鉄大阪線','南海本線':'南海本線',
 '京阪本線':'京阪本線','土讃線':'土讃線','予讃線':'予讃線','佐世保線':'佐世保線',
 '鹿児島線':'鹿児島本線','筑肥線':'筑肥線','長崎線':'長崎本線','日豊線':'日豊本線',
 '豊肥線':'豊肥本線','関西線':'関西本線','御殿場線':'御殿場線','身延線':'身延線',
 '東海道線':'東海道本線','飯田線':'飯田線','武豊線':'武豊線','根室線':'根室本線',
 '室蘭線':'室蘭本線','宗谷線':'宗谷本線','千歳線':'千歳線','函館線':'函館本線',
 '呉線':'呉線','阪和線':'阪和線','山陰線':'山陰本線','山陽線':'山陽本線','草津線':'草津線',
 '伯備線':'伯備線','北陸線':'北陸本線','奥羽線':'奥羽本線','京葉線':'京葉線','篠ノ井線':'篠ノ井線',
 '上越線':'上越線','常磐線':'常磐線','信越線':'信越本線','水郡線':'水郡線','成田線':'成田線',
 '総武線':'総武本線','中央線':'中央本線','鶴見線':'鶴見線','東北線':'東北本線',
 '南武線':'南武線','白新線':'白新線','磐越西線':'磐越西線','武蔵野線':'武蔵野線',
};

// Extract only ordered station tables in current station-list sections. The
// first station link of a row is its station; transfer-column links cannot add
// extra stops. Every output still needs membership/graph/manual validation.
export function wikiStationPaths(title,knownNames){
 const path='.dart_tool/stamp-station-order-source/wiki/'+encodeURIComponent(title)+'.json';
 if(!fs.existsSync(path))return null;
 const parsed=JSON.parse(fs.readFileSync(path,'utf8')).parse;
 const text=parsed.wikitext['*'];
 const headings=[...text.matchAll(/^(={2,6})\s*(.*?)\s*\1\s*$/gm)];
 const sections=[];
 for(let i=0;i<headings.length;i++){
  const h=headings[i];if(!/駅一覧|駅リスト/.test(h[2])||/廃|過去/.test(h[2]))continue;
  const end=headings.slice(i+1).find(x=>x[1].length<=h[1].length)?.index??text.length;
  sections.push(text.slice(h.index+h[0].length,end));
 }
 const known=new Map(knownNames.map(n=>[nameKey(n),n]));
 const stationLink=link=>{
  const [target,label]=link.split('|');
  const values=[label??target,target].map(s=>s.replace(/#.*$/,'').replace(/\s*\([^)]*\)\s*$/,'').replace(/駅$/,''));
  for(const value of values)if(known.has(nameKey(value)))return known.get(nameKey(value));
  return null;
 };
 const paths=[];
 for(const section of sections){
  const tables=[...section.matchAll(/\{\|[\s\S]*?\n\|\}/g)].map(m=>m[0]);
  for(const table of tables){
   let current=[];
   function flush(){if(current.length)paths.push([...new Set(current)]);current=[];}
   for(const row of table.split(/\n\|-/)){
    if(/\n!.*colspan/.test(row)&&!row.includes('駅名')){flush();}
    const links=[...row.matchAll(/\[\[([^\]\n]+)\]\]/g)].map(m=>m[1]);
    let found=null;
    for(const link of links){
      // Only a station link, not an incidental matching word in a route name.
      if(!/駅(?:\s*\([^)]*\))?(?:\||$)/.test(link)&&!/駅\|/.test(link))continue;
      const candidate=stationLink(link);if(candidate){found=candidate;break;}
    }
    if(found){if(current.at(-1)!==found)current.push(found);}
   }
   flush();
  }
 }
 return {title:parsed.title,pageid:parsed.pageid,paths};
}

export function declaredPassengerNames(){
 const text=fs.readFileSync('tool/station_stamp_archive/stamp_passenger_lines.dart','utf8');
 const content=text.split('const _passengerLineSpecs = <_PassengerLineSpec>[')[1].split('\n];')[0];
 const rows=new Map();
 for(const match of content.matchAll(/_PassengerLineSpec\(\s*'([^']+)'([\s\S]*?)(?=\n\s*_PassengerLineSpec\(|$)/g)){
   const names=match[2].match(/names:\s*'([^']+)'/)?.[1];if(names)rows.set(match[1],[names.split(' ')]);
 }
 return rows;
}
