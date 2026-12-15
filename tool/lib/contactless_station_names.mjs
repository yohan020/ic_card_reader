import {parseCsv} from './station_coordinate_data.mjs';

// Only orthographic variants. Never drop qualifiers such as 新/本/市/駅前.
export const normalizeName=s=>s.normalize('NFKC').replace(/\s/g,'').replaceAll('ヶ','ケ');
export const normalizeLine=s=>normalizeName(s).replace(/本線$/,'線');
const code=r=>[r.region_code,r.line_code,r.station_code].map(Number).join('/');
const operatorNames = op => op==='小田急箱根' ? ['小田急箱根','箱根登山鉄道'] : [op];
const linesOf=r=>r.line_name.split(/[、,]/).map(normalizeLine);

export function createStationNameMapping({catalog,conditions,primaryCsv,overrideCsv,koreanCsv,manualCsv}) {
  const records=new Map();
  for(const r of parseCsv(primaryCsv)) (records.get(code(r))??records.set(code(r),[]).get(code(r))).push(r);
  for(const r of parseCsv(overrideCsv)) records.set(code(r),[r]);
  const ko=new Map();
  for(const r of parseCsv(koreanCsv))ko.set(code(r),{ja:r.station_name_ja,ko:r.station_name_ko.replace(/역$/,'').trim()});
  for(const r of parseCsv(manualCsv))ko.set(code(r),{ja:r.station_name_ja,ko:r.station_name_ko});
  const ops=new Map(catalog.operators.map(o=>[o.id,o.nameJa]));
  const lineMap=new Map(catalog.lines.map(l=>[l.id,l]));
  const stationMap=new Map(conditions.stations.map(s=>[s.id,s]));
  const mappings=[],unresolved=[];
  for(const line of conditions.lines){
    const route=lineMap.get(line.id);if(!route)throw Error(`Unknown line ${line.id}`);
    const operator=ops.get(route.operatorId);
    for(const station of line.stations){
      const sid=station.stationId,ja=station.nameJa;
      const identity=stationMap.get(sid);
      if(!identity||identity.operator!==operator||!identity.namesJa.some(n=>normalizeName(n)===normalizeName(ja)))throw Error(`Station identity mismatch ${sid}`);
      const lineNames=new Set([normalizeLine(route.nameJa)]);
      // A junction may be coded on another line. Only use other lines explicitly
      // belonging to this same contactless station identity, never operator-only.
      for(const ref of identity.memberRefs){
        const member=lineMap.get(ref.lineId);
        if(member?.operatorId===route.operatorId)lineNames.add(normalizeLine(member.nameJa));
      }
      const matches=[...records].flatMap(([key,rs])=>rs.filter(r=>
        operatorNames(operator).includes(r.operator_name)&&normalizeName(r.station_name)===normalizeName(ja)&&
        linesOf(r).some(n=>lineNames.has(n))
      ).map(r=>({code:key,record:r,translation:ko.get(key)})));
      const valid=matches.filter(m=>m.translation?.ko&&normalizeName(m.translation.ja)===normalizeName(ja));
      const names=[...new Set(valid.map(m=>m.translation.ko))];
      const entry={lineId:line.id,stationId:sid,ja,operator,route:route.nameJa};
      if(names.length===1)mappings.push({...entry,ko:names[0],codes:[...new Set(valid.map(m=>m.code))]});
      else unresolved.push({...entry,reason:names.length>1?'conflicting_korean_labels':matches.length?'no_matching_korean_label':'no_operator_line_station_match',candidates:names});
    }
  }
  return {mappings,unresolved};
}
