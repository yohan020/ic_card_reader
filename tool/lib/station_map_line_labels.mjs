// Reviewed display metadata only. Never infer a line from an operator's name,
// an arbitrary URL substring, or incomplete station-code matches.
export const stationMapLineReview = {
  reviewedOn: '2026-11-13',
  singleLineOperators: {
    '首都圏新都市鉄道': {ko:'쓰쿠바 익스프레스',en:'Tsukuba Express',source:'https://www.mir.co.jp/route_map/'},
    '東京臨海高速鉄道': {ko:'린카이선',en:'Rinkai Line',source:'https://www.twr.co.jp/'},
    '横浜高速鉄道': {ko:'미나토미라이선',en:'Minatomirai Line',source:'https://www.mm21railway.co.jp/info/route_map.html'},
    '江ノ島電鉄': {ko:'에노덴선',en:'Enoden Line',source:'https://www.enoden.co.jp/train/map/'},
    '沖縄都市モノレール': {ko:'유이레일',en:'Yui Rail',source:'https://www.yui-rail.co.jp/routemap/'},
  },
  keioInokashira: {
    ko:'이노카시라선',en:'Inokashira Line',
    source:'https://www.keio.co.jp/train/station/',
    // Meidaimae is deliberately absent: its operator map covers both lines.
    stations:['渋谷','神泉','駒場東大前','池ノ上','下北沢','新代田','東松原','永福町','西永福','浜田山','高井戸','富士見ヶ丘','久我山','三鷹台','井の頭公園','吉祥寺'],
  },
};
export function reviewedStationMapLine(map) {
  if(map.scope!=='operator_station_map_not_entire_interchange')return null;
  const known=stationMapLineReview.singleLineOperators[map.operatorJa];
  if(known)return known;
  const keio=stationMapLineReview.keioInokashira;
  if(map.operatorJa==='京王電鉄'&&keio.stations.includes(map.stationNameJa))return keio;
  return null;
}
