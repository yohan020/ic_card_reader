// Metadata only: no map images, original code table, or page bodies are bundled.
import fs from 'node:fs';
import crypto from 'node:crypto';
import {parseCsv} from './lib/station_coordinate_data.mjs';
import {reviewedStationMapLine} from './lib/station_map_line_labels.mjs';
const source='docs/research/station-maps-2026-11-13/phase3/prepared-catalog.json';
const prepared=JSON.parse(fs.readFileSync(source,'utf8'));
const ko=new Map();
for(const file of ['station_names_ko_by_code.csv','manual_station_names_ko_by_code.csv']){
 for(const r of parseCsv(fs.readFileSync('assets/data/stations/'+file,'utf8'))){
  const key=[r.region_code,r.line_code,r.station_code].join('/');
  if(r.station_name_ko)ko.set(key,r.station_name_ko.replace(/역$/,''));
 }
}
const en=JSON.parse(fs.readFileSync('assets/data/stations/station_names_en_by_code.json','utf8'));
const norm=s=>s.normalize('NFKC').replace(/[\s]/g,'').replace(/ヶ/g,'ケ');
const spellings={'麹町':['麴町'],'我孫子':['あびこ'],'難波':['なんば'],'中百舌鳥':['なかもず'],'三ツ沢下町':['三ッ沢下町'],'三ツ沢上町':['三ッ沢上町']};
function nameFor(name,op,language){
 const names=[name,...(spellings[name]||[])].map(norm);
 const all=Object.entries(en).filter(([key,row])=>names.includes(norm(row[0]))).map(([key,row])=>({operator:row[1],value:language==='en'?row[3]:ko.get(key)}));
 const exact=all.filter(r=>norm(r.operator)===norm(op));
 const unique=[...new Set((exact.length?exact:all).map(r=>r.value).filter(Boolean))];
 return unique.length===1?unique[0]:null;
}
const operators={
 '東日本旅客鉄道':['JR 동일본','JR East'],'東海旅客鉄道':['JR 도카이','JR Central'],'西日本旅客鉄道':['JR 서일본','JR West'],
 '九州旅客鉄道':['JR 규슈','JR Kyushu'],'北海道旅客鉄道':['JR 홋카이도','JR Hokkaido'],'東京地下鉄':['도쿄메트로','Tokyo Metro'],
 '大阪市高速電気軌道':['오사카메트로','Osaka Metro'],'名古屋市':['나고야시 지하철','Nagoya Subway'],'札幌市':['삿포로시 지하철','Sapporo Subway'],
 '横浜市':['요코하마시 지하철','Yokohama Subway'],'福岡市':['후쿠오카시 지하철','Fukuoka Subway'],'京都市':['교토시 지하철','Kyoto Subway'],
 '東急電鉄':['도큐 전철','Tokyu'],'京王電鉄':['게이오 전철','Keio'],'小田急電鉄':['오다큐 전철','Odakyu'],'西武鉄道':['세이부 철도','Seibu'],
 '東武鉄道':['도부 철도','Tobu'],'京成電鉄':['게이세이 전철','Keisei'],'相模鉄道':['소테츠','Sotetsu'],
 '阪急電鉄':['한큐 전철','Hankyu'],'阪神電気鉄道':['한신 전철','Hanshin'],'京阪電気鉄道':['게이한 전철','Keihan'],'南海電気鉄道':['난카이 전철','Nankai'],
 '名古屋鉄道':['메이테쓰','Meitetsu'],'沖縄都市モノレール':['유이레일','Yui Rail'],'ゆりかもめ':['유리카모메','Yurikamome'],
 '東京臨海高速鉄道':['린카이선','Rinkai Line'],'首都圏新都市鉄道':['쓰쿠바 익스프레스','Tsukuba Express'],'東京モノレール':['도쿄 모노레일','Tokyo Monorail'],
 '横浜高速鉄道':['미나토미라이선','Minatomirai Line'],'江ノ島電鉄':['에노덴','Enoden'],'大阪モノレール':['오사카 모노레일','Osaka Monorail'],
 '横浜シーサイドライン':['요코하마 시사이드라인','Yokohama Seaside Line'],'湘南モノレール':['쇼난 모노레일','Shonan Monorail'],
 '千葉都市モノレール':['지바 모노레일','Chiba Monorail'],'WILLER　TRAINS':['교토 단고 철도','Kyoto Tango Railway'],'道南いさりび鉄道':['도난 이사리비 철도','Donan Isaribi Railway']};
const places=prepared.places.filter(p=>p.maps.length).map(p=>({placeId:p.placeId,maps:p.maps.map(m=>{
 if(!operators[m.operatorJa])throw Error('Missing operator translation '+m.operatorJa);
 const line=reviewedStationMapLine(m);
 return {id:m.id,operatorJa:m.operatorJa,operatorKo:operators[m.operatorJa][0],operatorEn:operators[m.operatorJa][1],
  ...(line?{lineKo:line.ko,lineEn:line.en}:{}),
  stationJa:m.stationNameJa,stationKo:nameFor(m.stationNameJa,m.operatorJa,'ko'),stationEn:nameFor(m.stationNameJa,m.operatorJa,'en'),
  url:m.url,kind:m.kind,language:m.language,scope:m.scope};
})}));
const output={schema:1,reviewedOn:prepared.reviewedOn,sourceSha256:crypto.createHash('sha256').update(fs.readFileSync(source)).digest('hex'),places};
const destination='assets/data/station_maps/catalog.json';fs.mkdirSync('assets/data/station_maps',{recursive:true});
fs.writeFileSync(destination,JSON.stringify(output)+'\n');
console.log(JSON.stringify({places:places.length,maps:places.flatMap(p=>p.maps).length,bytes:fs.statSync(destination).size}));
