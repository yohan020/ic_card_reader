// Secondary source: article titles only, never article text. Match the
// Japanese article's Wikidata item to a previously reviewed station QID.
import { readFile, writeFile } from 'node:fs/promises'
const root = new URL('../', import.meta.url)
const read = async p => JSON.parse(await readFile(new URL(p, root),'utf8'))
const path = new URL('tool/.cache/english-station-wikipedia.json', root)
const pending = new Set(await read('tool/.cache/english-station-pending-qids.json'))
const coords = await read('assets/data/stations/station_coordinates_by_code.json')
const reviewedLinks = await read('tool/.cache/station_coordinate_wikipedia_links_v1.json').catch(()=>({links:{}}))
const titles = new Set()
for (const c of coords.records.filter(c=>pending.has(c.qid))) {
  const ja = c.evidence?.wikidataLabel
  if (ja) titles.add(ja)
  for (const name of new Set([c.name,c.name.replaceAll('ケ','ヶ')])) {
    titles.add(name.endsWith('駅')?name:name+'駅')
  }
}
for (const [title,qid] of Object.entries(reviewedLinks.links)) {
  if (pending.has(qid)) titles.add(title)
}
const queryTitles = [...titles].sort()
const cached = await readFile(path,'utf8').then(JSON.parse,e=>{
  if(e.code!=='ENOENT')throw e
  return {}
})
for (let i=0;i<queryTitles.length;i+=40) {
  const query=new URLSearchParams({
    action:'query',titles:queryTitles.slice(i,i+40).join('|'),redirects:'1',
    prop:'pageprops|langlinks',ppprop:'wikibase_item',lllang:'en',lllimit:'max',
    format:'json',formatversion:'2',maxlag:'5',
  })
  const response=await fetch('https://ja.wikipedia.org/w/api.php?'+query,{
    headers:{'User-Agent':'ICCardReaderStationNameResearch/1.0 (https://github.com/yohan020/ic_card_reader)'},
    signal:AbortSignal.timeout(30000),
  })
  if (!response.ok) throw new Error('Wikipedia HTTP '+response.status)
  const data=await response.json()
  if (!data.query?.pages) throw new Error(JSON.stringify(data.error))
  for (const p of data.query.pages) {
    const qid=p.pageprops?.wikibase_item
    const en=p.langlinks?.find(l=>l.lang==='en')?.title
    if (pending.has(qid) && en) cached[qid]={en,ja:p.title}
  }
  await writeFile(path,JSON.stringify(cached)+'\n','utf8')
  console.log('Japanese Wikipedia titles checked:',Math.min(i+40,queryTitles.length),'/',queryTitles.length,'; exact QID links:',Object.keys(cached).length)
  if(i+40<queryTitles.length) await new Promise(r=>setTimeout(r,900))
}
