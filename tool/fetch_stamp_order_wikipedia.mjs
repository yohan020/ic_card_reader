// Public independent station-table facts, supplementary to MLIT geometry.
// No Ekidata account, download gate, or credentials are used.
import fs from 'node:fs';
const titles=process.argv.length>2?process.argv.slice(2):[
 '神戸新交通ポートアイランド線','小田急江ノ島線','小田急箱根鉄道線','京王線','西武池袋線',
 '都営地下鉄大江戸線','東武伊勢崎線','東武小泉線','東武東上本線','東武野田線',
 '名鉄広見線','名鉄三河線','名鉄名古屋本線','近鉄橿原線','近鉄大阪線','南海本線','京阪本線',
 '土讃線','予讃線','佐世保線','鹿児島本線','筑肥線','長崎本線','日豊本線','豊肥本線',
 '関西本線','御殿場線','身延線','東海道本線','飯田線','武豊線','根室本線','室蘭本線','宗谷本線',
 '千歳線','函館本線','呉線','阪和線','山陰本線','山陽本線','草津線','伯備線','北陸本線','奥羽本線',
 '京葉線','篠ノ井線','上越線','常磐線','信越本線','水郡線','成田線','総武本線','中央本線','鶴見線',
 '東北本線','南武線','白新線','磐越西線','武蔵野線',
];
const folder='.dart_tool/stamp-station-order-source/wiki';fs.mkdirSync(folder,{recursive:true});
let count=0;
for(const title of titles){
 const path=folder+'/'+encodeURIComponent(title)+'.json';
 if(fs.existsSync(path)){count++;continue;}
 const url='https://ja.wikipedia.org/w/api.php?'+new URLSearchParams({action:'parse',page:title,prop:'wikitext',format:'json',redirects:'1'});
 const res=await fetch(url,{headers:{'User-Agent':'ICCardReaderStationOrderReview/1.0 (local source verification)'}});
 if(!res.ok)throw Error(`${title}: HTTP ${res.status}; stop, do not bypass`);
 const data=await res.json();if(!data.parse)throw Error(title+': '+JSON.stringify(data.error));
 fs.writeFileSync(path,JSON.stringify(data));count++;
 console.log(`${count}/${titles.length} ${data.parse.title} revision=${data.parse.revid}`);
 // A previous short-interval run was rate-limited. Resume only after a
 // cooling-off period, slowly and sequentially; stop again on any HTTP error.
 await new Promise(resolve=>setTimeout(resolve,5000));
}
console.log('Completed public station-table downloads: '+count);
