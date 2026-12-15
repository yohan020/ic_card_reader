import fs from 'node:fs'

// Reuses verified code-based names only after matching the known pass operator.
// Ambiguous or unmatched rows remain Japanese; no transliteration is invented.
const base = 'assets/data/pass_comparison/'
const read = name => JSON.parse(fs.readFileSync(base + name, 'utf8'))
const names = Object.entries(JSON.parse(fs.readFileSync('assets/data/stations/station_names_en_by_code.json', 'utf8')))
const operatorNames = {
  'Osaka Metro': '大阪市高速電気軌道', 'Hankyu Railway': '阪急電鉄',
  'Hanshin Electric Railway': '阪神電気鉄道', 'Keihan Electric Railway': '京阪電気鉄道',
  'Kintetsu Railway': '近畿日本鉄道', 'Nankai Electric Railway': '南海電気鉄道',
  'Enoshima Electric Railway': '江ノ島電鉄', 'Odakyu Electric Railway': '小田急電鉄',
  '京阪電鉄': '京阪電気鉄道', '南海電鉄': '南海電気鉄道',
  '近鉄': '近畿日本鉄道', '阪神電鉄': '阪神電気鉄道',
}
const rows = []
const add = (scope,id,ja,operator,line = '') => {
  const metroAliases = {'あびこ':'我孫子','なかもず':'中百舌鳥','なんば':'難波','四天王寺前夕陽ヶ丘':'四天王寺前夕陽ケ丘'}
  const sourceName = operator === '大阪市高速電気軌道' ? metroAliases[ja] ?? ja : ja
  const matches = names.filter(([,v]) => v[0] === sourceName && v[1] === operator && v[3])
  const english = [...new Set(matches.map(([,v]) => v[3]))]
  rows.push({scope,id,japanese:ja,operator,line,english:english.length === 1 ? english[0] : '',status:english.length === 1 ? 'matched_operator_and_station' : english.length ? 'ambiguous_english' : 'unmatched',sourceCodes:matches.map(([code])=>code)})
}
for (const s of read('enoden_noriorikun_2026.json').stations) add('enoden',s.id,s.ja,'江ノ島電鉄')
const enokama = read('enokama_2026.json')
for (const s of enokama.stations) add('enokama',s.id,s.ja,operatorNames[s.operator] ?? s.operator,s.line)
for (const s of enokama.origins) add('enokama-origin',s.id,s.ja,'小田急電鉄',s.line)
for (const s of read('hankyu_1day_2026.json').stations) add('hankyu',s.id,s.ja,'阪急電鉄')
for (const s of read('kyoto_subway_bus_1day_2026.json').stations) add('kyoto',s[0],s[1],'京都市交通局',s[3])
for (const s of read('osaka_amazing_pass_fares_2026.json').stations) add('osaka',s.id,s.name_ja,operatorNames[s.operator] ?? s.operator,s.lines.join(' / '))
for (const row of fs.readFileSync(base+'hokkaido_rail_pass_stations_2026.csv','utf8').trim().split(/\r?\n/).slice(1)) {
  const [id,ja] = row.split(','); add('hokkaido',id,ja,'北海道旅客鉄道')
}
const dart = '// Generated from operator-checked existing station names. See the coverage ledger.\nconst passStationEnglish = <String, String>{\n' + rows.filter(r=>r.english).map(r=>`  ${JSON.stringify(r.scope+':'+r.id)}: ${JSON.stringify(r.english)},`).join('\n') + '\n};\n'
function addFile(file,text) {
  if (!fs.existsSync(file)) return `*** Add File: ${file}\n`+text.trimEnd().split('\n').map(l=>'+'+l).join('\n')+'\n'
  const old=fs.readFileSync(file,'utf8'); if(old===text)return ''
  if (file.endsWith('station-coverage.json')) {
    const a=JSON.parse(old), b=JSON.parse(text)
    let patch=`*** Update File: ${file}\n@@\n-  "matched": ${a.matched},\n+  "matched": ${b.matched},\n`
    for(let i=0;i<a.rows.length;i++) {
      if(JSON.stringify(a.rows[i])===JSON.stringify(b.rows[i]))continue
      const lines = r => JSON.stringify(r,null,2).split('\n').map(l=>'    '+l)
      patch+='@@\n'+lines(a.rows[i]).map(l=>'-'+l).join('\n')+'\n'+lines(b.rows[i]).map(l=>'+'+l).join('\n')+'\n'
    }
    // Row closing braces have commas except for the last entry.
    return patch.replace(/^-    \}$/gm,'-    },').replace(/^\+    \}$/gm,'+    },')
  }
  const before=old.trimEnd().split(/\r?\n/), after=text.trimEnd().split('\n')
  let start=0, end=0
  while(start<before.length && start<after.length && before[start]===after[start]) start++
  while(end<before.length-start && end<after.length-start && before[before.length-1-end]===after[after.length-1-end]) end++
  const context=before.slice(Math.max(0,start-2),start).map(l=>' '+l).join('\n')
  return `*** Update File: ${file}\n@@\n`+(context?context+'\n':'')+before.slice(start,before.length-end).map(l=>'-'+l).join('\n')+'\n'+after.slice(start,after.length-end).map(l=>'+'+l).join('\n')+'\n'
}
const ledger={source:'assets/data/stations/station_names_en_by_code.json',policy:'Exact Japanese station + known operator; accept only one distinct English name. Never match station name alone.',total:rows.length,matched:rows.filter(r=>r.english).length,rows}
process.stdout.write('*** Begin Patch\n'+addFile('lib/src/features/pass_comparison/data/pass_station_english.g.dart',dart)+addFile('docs/release/pass-english-2026-11-11/station-coverage.json',JSON.stringify(ledger,null,2)+'\n')+'*** End Patch\n')
