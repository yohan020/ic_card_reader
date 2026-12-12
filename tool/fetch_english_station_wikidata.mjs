// Offline app assets only. Fetch English labels for previously reviewed QIDs.
import { readFile, writeFile } from 'node:fs/promises'
const cache = new URL('./.cache/', import.meta.url)
const pending = JSON.parse(await readFile(new URL('english-station-pending-qids.json', cache), 'utf8'))
const path = new URL('english-station-wikidata.json', cache)
const cached = await readFile(path, 'utf8').then(JSON.parse, e => {
  if (e.code !== 'ENOENT') throw e
  return {}
})
const missing = pending.filter(id=>!(id in cached))
for (let i=0; i<missing.length; i+=50) {
  const ids=missing.slice(i,i+50)
  if (ids.some(id=>!/^Q[1-9]\d*$/u.test(id))) throw new Error('Invalid QID')
  const query=new URLSearchParams({action:'wbgetentities',ids:ids.join('|'),props:'labels',languages:'en|ja',format:'json',maxlag:'5'})
  let body
  for (let attempt=0; attempt<5; attempt++) {
    const response=await fetch('https://www.wikidata.org/w/api.php?'+query,{
      headers:{'User-Agent':'ICCardReaderStationNameResearch/1.0 (https://github.com/yohan020/ic_card_reader)'},
      signal:AbortSignal.timeout(30000),
    })
    if (!response.ok && response.status!==429 && response.status!==503) throw new Error('Wikidata HTTP '+response.status)
    body=await response.json().catch(()=>null)
    if (body?.entities) break
    if (body?.error?.code!=='maxlag' && response.status!==429 && response.status!==503) break
    const seconds=Math.max(Number(response.headers.get('Retry-After'))||0,12+attempt*5)
    if (seconds>60) throw new Error('Wikidata requested retry after '+seconds+'s')
    console.log('Wikidata requested backoff:',seconds,'seconds')
    await new Promise(r=>setTimeout(r,seconds*1000))
  }
  if (!body?.entities) throw new Error(JSON.stringify(body?.error))
  for (const id of ids) cached[id]={
    en:body.entities[id]?.labels?.en?.value??null,
    ja:body.entities[id]?.labels?.ja?.value??null,
  }
  await writeFile(path,JSON.stringify(cached)+'\n','utf8')
  console.log('Wikidata QIDs checked:',Object.keys(cached).length,'/',pending.length)
  if (i+50<missing.length) await new Promise(r=>setTimeout(r,1100))
}
