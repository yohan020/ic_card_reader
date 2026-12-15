// Code-scoped coordinate follow-up for nine licensed source additions.
// Existing JR Hokuriku points are reused only for the explicitly reviewed
// same physical stations now operated by IR, never by name-only lookup.
export function stampCoordinateAdditions(records) {
 const reviewed = [[72,37,'大聖寺'],[78,40,'動橋'],[81,41,'粟津'],[87,44,'明峰'],[93,46,'小舞子'],[96,48,'美川'],[99,49,'加賀笠間']];
 const result=reviewed.map(([station,oldCode,name])=>{
  const old=records.get(`0-9-${oldCode}`);
  if(!old||old.name!==name||old.operator!=='西日本旅客鉄道'||old.line!=='北陸線')throw new Error(`Stale reviewed IR identity ${name}`);
  return {...old,code:[0,46,station],operator:'IRいしかわ鉄道',line:'IRいしかわ鉄道線',
   evidence:{method:'reviewed_hokuriku_operator_transfer',country:'Q17',reviewedAt:'2026-11-15',
    sources:[`https://www.wikidata.org/wiki/${old.qid}`,'https://www.ishikawa-railway.jp/ticket/icoca/index.html','https://ja.ysrl.org/atc/code.php?line=046&region=0'],
    note:'Same physical station, old JR Hokuriku coordinate retained; explicit code and operator transfer checked.'}};
 });
 for(const r of [
  {code:[0,46,102],operator:'IRいしかわ鉄道',line:'IRいしかわ鉄道線',name:'西松任',lat:36.51768888888889,lon:136.54891111111112,qid:'Q111179802',url:'https://www.ishikawa-railway.jp/station/nishi_matto/'},
  {code:[2,224,9],operator:'近江鉄道',line:'八日市線',name:'太郎坊宮前',lat:35.1084,lon:136.184,qid:'Q7687071',url:'https://www.ohmitetudo.co.jp/railway/ride/station/tarobou/'},
 ]){
  const {url,...record}=r;
  result.push({...record,evidence:{method:'code_scoped_official_station_and_wikidata',country:'Q17',reviewedAt:'2026-11-15',sources:[`https://www.wikidata.org/wiki/${r.qid}`,url],note:'Japanese label and railway membership checked against operator station page; Wikidata P625 unique Earth point, station-level only.'}});
 }
 return result;
}
