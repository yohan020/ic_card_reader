// Build app-local English labels; use --check to verify generated outputs.
import assert from 'node:assert/strict'
import { createHash } from 'node:crypto'
import fs from 'node:fs'
import { fileURLToPath } from 'node:url'
import { parseCsv, loadStations, nonPointReason, codeKey } from './lib/station_coordinate_data.mjs'

const root = new URL('../', import.meta.url)
const text = p => fs.readFileSync(new URL(p, root), 'utf8')
const json = p => JSON.parse(text(p))
const cache = 'tool/.cache/'
const assets = 'assets/data/stations/'
const lockerResearch = 'docs/research/coin-locker-links-2026-11-03/'
const conditionsPath = 'docs/research/contactless-conditions-2026-10-30/conditions.draft.json'
const snapshot = 'ad5f8ab54a0db239dca5be556482eacbf56464d0'
const masterPath = cache + 'english-station-master.csv'
const memberPath = cache + 'english-station-members.csv'
const asCode = s => String(s).padStart(6, '0')
const norm = s => s.normalize('NFKC').replace(/[\s・･]/gu, '').replaceAll('ヶ', 'ケ').replace(/(駅|停留場|停留所)$/u, '')
const route = s => norm(s).replace(/^[0-9]+号線/u, '').replace(/[()（）]/gu, '').replace(/本線$/u, '線')
const aliases = {
  東京都: '東京都交通局', 京都市: '京都市交通局', 名古屋市: '名古屋市交通局',
  札幌市: '札幌市交通局', 福岡市: '福岡市交通局', 横浜市: '横浜市交通局', 神戸市: '神戸市交通局',
  'JR East': '東日本旅客鉄道', 'JR Central': '東海旅客鉄道', 'JR West': '西日本旅客鉄道',
  'Tokyo Metro': '東京地下鉄', 'Toei Transportation': '東京都交通局',
  'Transportation Bureau, City of Yokohama': '横浜市交通局',
  'Odakyu Electric Railway': '小田急電鉄', 'Sagami Railway': '相模鉄道',
  'Keio Corporation': '京王電鉄', 'Keisei Electric Railway': '京成電鉄',
  'Keikyu Corporation': '京浜急行電鉄', 'Seibu Railway': '西武鉄道',
  'Tobu Railway': '東武鉄道', 'Tokyu Railways': '東急電鉄',
  'Tokyo Monorail': '東京モノレール', 'Tokyo Waterfront Area Rapid Transit': '東京臨海高速鉄道',
  'Yurikamome': 'ゆりかもめ', 'Metropolitan Intercity Railway Company': '首都圏新都市鉄道',
}
const operator = s => norm(aliases[s] ?? s)
const reviewSource = url => {
  const host = new URL(url).hostname
  if (host.endsWith('.wikipedia.org')) return 'wikipedia_line_review'
  if (host.endsWith('.wikidata.org')) return 'wikidata_direct'
  return 'official'
}
const reviews=json('tool/english_station_name_review.json')
const tramReviews=json('tool/english_station_name_tram_review.json')
const reviewedRail=new Map([...reviews.rail,...tramReviews.rail].map(([op,line,ja,en,url])=>[
  [operator(op),route(line),norm(ja)].join('/'),
  {en,method:'operator_line_name_review',source:reviewSource(url),id:url},
]))
const reviewedLocker=new Map(reviews.locker.map(([key,ja,en,url,aliases=[]])=>[
  key,{ja,en,method:'hub_id_review',source:reviewSource(url),id:url,aliases},
]))
// Reuse the licensed, operator-verified station numbering already bundled
// with the Fukuoka Subway pass; line prefixes are not inferred from the name.
const fukuokaPath='assets/data/pass_comparison/fukuoka_city_subway_1day_stations_2026.csv'
const fukuokaLines={K:'空港線',H:'箱崎線',N:'七隈線'}
for (const station of parseCsv(text(fukuokaPath))) {
  if (!station.source_quality.includes('official_open_data') || station.operator!=='福岡市交通局') continue
  for (const code of station.station_codes.split(/[,;\s|]+/u)) {
    const line=fukuokaLines[code[0]]
    if (!line) continue
    const key=[operator(station.operator),route(line),norm(station.name_ja)].join('/')
    reviewedRail.set(key,{en:station.name_en,method:'existing_fukuoka_pass_station_number',source:'official',id:station.source_url})
  }
}
const rawLabel = s => s?.normalize('NFC').trim().replace(/\s+(?:railway |train )?station$/iu, '')
const validLabel = s => typeof s === 'string' && /^[\p{Script=Latin}\d][\p{Script=Latin}\d\p{M} .,'’()&+\/\-–]*$/u.test(s)
const meters = (a,b) => Math.hypot((a.lat-b.lat)*111320,(a.lon-b.lon)*111320*Math.cos((a.lat+b.lat)*Math.PI/360))
const bucket = (map,key,val) => { if (!map.has(key)) map.set(key, []); map.get(key).push(val) }
const rows = new Map()
const byName = new Map()
const sourceRows = parseCsv(text(masterPath))
for (const r of sourceRows) {
  const en = rawLabel(r.name)
  if (!['odpt','wikidata'].includes(r.name_source) || !validLabel(en) || !r.name_ja) continue
  const row = {id:r.station_id, ja:r.name_ja, en, source:r.name_source, lat:r.lat ? +r.lat : NaN, lon:r.lng ? +r.lng : NaN, members:[]}
  rows.set(row.id,row)
  bucket(byName,norm(row.ja),row)
}
for (const m of parseCsv(text(memberPath))) {
  const row=rows.get(m.station_id)
  if (!row || norm(m.operator_station_name_ja) !== norm(row.ja)) continue
  const member = {operator:operator(m.operator), lines:m.line_names.split(';').map(route), n02:m.odpt_id.split(';').filter(id=>id.startsWith('n02:')).map(id=>asCode(id.slice(4)))}
  row.members.push(member)
}

function match({ja, op, line, point, n02Code}) {
  const reviewed=reviewedRail.get([operator(op),route(line),norm(ja)].join('/'))
  if (reviewed) return reviewed
  const nameRows=byName.get(norm(ja))??[]
  const memberRows=nameRows.map(r=>({r,m:r.members.filter(m=>m.operator===operator(op))}))
  const dist = r => point ? meters(point,r) : Infinity
  const ranked = memberRows.flatMap(({r,m}) => {
    const d = dist(r)
    const near = Number.isFinite(d) && d <= 650
    const exactLine = m.some(x=>x.lines.includes(route(line)))
    const exactId = n02Code && near && m.some(x=>x.n02.includes(asCode(n02Code)))
    if (exactId) return [{r, tier:0, d, method:'n02_member_operator_name_position'}]
    if (near && m.length) return [{r, tier:exactLine?1:2, d, method:'operator_name_position'}]
    if (!point && exactLine) return [{r,tier:3,d,method:'operator_line_name'}]
    // The two datasets may use different operator labels or have a reviewed
    // transfer complex: only allow this route with a unique nearby same name.
    if (near && d <= 250 && nameRows.filter(other=>dist(other)<=650).length===1) {
      return [{r,tier:4,d,method:'unique_name_position'}]
    }
    return []
  }).sort((a,b)=>a.tier-b.tier || a.d-b.d || a.r.id.localeCompare(b.r.id))
  if (!ranked.length) return null
  const best=ranked[0]
  if (ranked.some(a=>a.tier===best.tier && a.r.id!==best.r.id)) return null
  return {en:best.r.en, method:best.method, source:best.r.source, id:best.r.id}
}

const sourceHistory=await loadStations(fileURLToPath(root))
const coordinates=json(assets+'station_coordinates_by_code.json')
const points=new Map(coordinates.records.map(r=>[codeKey(r.code),r]))
const entityPath=cache+'english-station-wikidata.json'
const entities=fs.existsSync(new URL(entityPath, root)) ? json(entityPath) : {}
const wikipediaPath='tool/english_station_wikipedia_titles.json'
const wikipedia=json(wikipediaPath)
const qids=new Set()
const history={}
const report={history:[],contactless:[],locker:[]}
for (const [key,s] of sourceHistory) {
  if (nonPointReason(s) || !s.name || s.name==='-') continue
  const point=points.get(key)
  const reviewed=point?.name===s.name && point.operator===s.operator && point.line===s.line ? point : null
  let hit=match({ja:s.name,op:s.operator,line:s.line,point:reviewed})
  if (!hit && /^Q\d+$/u.test(reviewed?.qid??'')) {
    qids.add(reviewed.qid)
    const en=rawLabel(entities[reviewed.qid]?.en)
    if (validLabel(en)) hit={en,id:reviewed.qid,method:'reviewed_coordinate_qid',source:'wikidata_direct'}
    if (!hit) {
      const wiki=wikipedia[reviewed.qid]
      const title=wiki?.en?.replace(/\s*\([^()]+\)$/u,'').trim()
      const label=title?.match(/^(.+?)\s+(?:(?:railway|train|tram)\s+)?(?:station|stop|signal box)$/iu)?.[1]
      if (validLabel(label)) {
        hit={en:label,id:reviewed.qid,method:'wikipedia_sitelink_reviewed_qid',source:'wikipedia_title',url:'https://en.wikipedia.org/wiki/'+encodeURIComponent(wiki.en.replaceAll(' ','_'))}
      }
    }
  }
  if (hit) history[key]=[s.name,s.operator,s.line,hit.en]
  report.history.push({key, ...(hit??{reason:'no_unique_verified_english_label'})})
}

const extension=json(lockerResearch+'approved-access-extension.json')
const geo=json(extension.source.local_cached_source)
const byCode=new Map()
const byGroup=new Map()
for (const f of geo.features) {
  const p=f.properties
  const positions=f.geometry.type==='LineString'?f.geometry.coordinates:f.geometry.coordinates.flat()
  if (!positions.length) continue
  const [lon,lat]=positions.reduce(([x,y],[a,b])=>[x+a/positions.length,y+b/positions.length],[0,0])
  const row={ja:p.N02_005,op:p.N02_004,line:p.N02_003,n02Code:p.N02_005c,point:{lat,lon}}
  bucket(byCode,asCode(p.N02_005c),row)
  bucket(byGroup,asCode(p.N02_005g),row)
}
const validGeo = (r,ja,op) => r && norm(r.ja)===norm(ja) && operator(r.op)===operator(op)
const contactless={}
const conditions=json(conditionsPath)
for (const l of conditions.lines) for (const s of l.stations) {
  const key=l.id+'/'+s.stationId
  const code=s.n02Code && byCode.get(asCode(s.n02Code))
  const candidates=(code??[]).filter(r=>validGeo(r,s.nameJa,l.operator))
  const point=candidates.length===1 ? candidates[0].point : undefined
  const hit=match({ja:s.nameJa,op:l.operator,line:l.route,point,n02Code:s.n02Code})
  if (hit) contactless[key]=[s.nameJa,hit.en]
  report.contactless.push({key,...(hit??{reason:'no_unique_verified_english_label'})})
}
const places=json('assets/data/coin_locker/catalog.json').places
const hubs=new Map(json(lockerResearch+'search-hub-final-registry.json').hubs.map(h=>[h.hub_id,h]))
const locker={}
const operatorQualifier = {
  大阪市高速電気軌道:'Osaka Metro', 西日本旅客鉄道:'JR West',
  京阪電気鉄道:'Keihan', 北海道旅客鉄道:'JR Hokkaido',
}
for (const p of places) {
  const hub=hubs.get(p.id)
  const hits=new Map()
  for (const id of hub?.source_group_ids??[]) {
    for(const r of byGroup.get(asCode(id))??[]) {
      const hit=match(r)
      if (!hit) continue
      bucket(hits,norm(r.ja),hit)
    }
  }
  const englishByName=new Map([...hits].flatMap(([ja,options]) => new Set(options.map(x=>x.en)).size===1 ? [[ja,options[0]]] : []))
  const manual=reviewedLocker.get(p.id)
  assert.ok(!manual || manual.ja===p.nameJa, 'Stale locker review: '+p.id)
  let main=manual??englishByName.get(norm(p.nameJa))
  if (!main) {
    const components=p.nameJa.split('・').map(ja=>englishByName.get(norm(ja)))
    if (components.length>1 && components.every(Boolean)) {
      main={en:[...new Set(components.map(x=>x.en))].join(' / '), method:'verified_hub_members', source:'multiple', id:components.map(x=>x.id).join(';')}
    }
    const qualified=p.nameJa.match(/^(.+)[（(]([^()（）]+)[）)]$/u)
    if (!main && qualified && operatorQualifier[qualified[2]]) {
      const hit=englishByName.get(norm(qualified[1]))
      if (hit) main={...hit,en:hit.en+' ('+operatorQualifier[qualified[2]]+')',method:'verified_hub_operator_qualifier'}
    }
  }
  const labels=[...new Set([...englishByName.values()].map(h=>h.en).concat(manual?.aliases??[]))]
  if (main || labels.length) locker[p.id]=[p.nameJa,main?.en??'',...labels.filter(x=>x!==main?.en)]
  report.locker.push({key:p.id,...(main??{reason:'no_unique_primary_label'}),englishAliases:labels})
}

const check=process.argv.includes('--check')
const groupPoints={}
let groupPointsConsidered=0
let groupPointsMapped=0
for (const group of coordinates.groups) for (const point of group.members) {
  if (!point.code) continue
  groupPointsConsidered++
  const key=codeKey(point.code)
  const label=history[key]
  if (label?.[0]===point.name && label[1]===point.operator && label[2]===point.line) {
    groupPoints[key]=label
    groupPointsMapped++
  }
}
const sha=p=>createHash('sha256').update(text(p)).digest('hex')
function emit(p,data, ignored=false) {
  const file=new URL(p,root)
  if (check && !ignored) assert.equal(fs.readFileSync(file,'utf8').replace(/\r\n/g,'\n'),data,p)
  else if (!check) fs.writeFileSync(file,data)
}
const quote=s=>"'"+s.replaceAll('\\','\\\\').replaceAll("'","\\'").replaceAll('$','\\$')+"'"
function dartMap(p,part,name,map) {
  const lines=Object.entries(map).sort(([a],[b])=>a.localeCompare(b)).map(([k,v])=>'  '+quote(k)+': ['+v.map(quote).join(', ')+'],')
  // dart format may break long rows. For verification compare only tokens.
  const result="// Generated by tool/build_english_station_names.mjs. Do not edit.\npart of '"+part+"';\n\nconst "+name+" = <String, List<String>>{\n"+lines.join('\n')+"\n};\n"
  if (check) {
    const tokens=s=>s.match(/'(?:\\.|[^'\\])*'|[A-Za-z_]\w*|[^\s,]/g)
    assert.deepEqual(tokens(text(p)),tokens(result),p)
  } else emit(p,result)
}
const summary={
  history:{mapped:Object.keys(history).length,considered:report.history.length,allCodeKeys:sourceHistory.size},
  contactless:{mapped:Object.keys(contactless).length,considered:report.contactless.length},
  locker:{primary:Object.values(locker).filter(r=>r[1]).length,searchable:Object.keys(locker).length,considered:report.locker.length},
  groupMapPins:{mappedUniqueCodeKeys:Object.keys(groupPoints).length,mappedCodeReferences:groupPointsMapped,consideredCodeReferences:groupPointsConsidered},
  nationalSource:{rows:sourceRows.length,eligible:rows.size,excludedRomanized:sourceRows.filter(r=>r.name_source==='romanized').length},
}
emit(assets+'station_names_en_by_code.json',JSON.stringify(history)+'\n')
dartMap('lib/src/features/contactless/domain/contactless_station_names_en.g.dart','contactless_station_name.dart','_englishStationNames',contactless)
dartMap('lib/src/features/coin_locker/domain/coin_locker_station_names_en.g.dart','coin_locker_catalog.dart','_englishPlaceNames',locker)
dartMap('lib/src/features/station_resolver/data/station_map_group_names_en.g.dart','station_coordinate_repository.dart','_englishGroupPointNames',groupPoints)
emit('docs/release/english-station-name-coverage.json',JSON.stringify({snapshot,inputs:{masterSha256:sha(masterPath),memberSha256:sha(memberPath),coordinateSha256:sha(assets+'station_coordinates_by_code.json'),n02Sha256:sha(extension.source.local_cached_source),fukuokaSha256:sha(fukuokaPath),entitySha256:fs.existsSync(new URL(entityPath,root))?sha(entityPath):null,wikipediaSha256:fs.existsSync(new URL(wikipediaPath,root))?sha(wikipediaPath):null},summary,...report})+'\n')
emit(cache+'english-station-pending-qids.json',JSON.stringify([...qids].sort())+'\n',true)
console.log(JSON.stringify(summary,null,2))
