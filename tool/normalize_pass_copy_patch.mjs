import fs from 'node:fs'
const ko=JSON.parse(fs.readFileSync('lib/l10n/app_ko.arb','utf8'))
const en=JSON.parse(fs.readFileSync('lib/l10n/app_en.arb','utf8'))
const canonical=new Map()
for(const key of Object.keys(ko).filter(k=>k.startsWith('pass') && !ko[k].includes('{'))) {
  if(!canonical.has(ko[key])) canonical.set(ko[key],en[key])
}
let patch='*** Begin Patch\n'
for(const name of ['flow-copy.json','source-copy.json','metadata-copy.json']) {
  const file='docs/release/pass-english-2026-11-11/'+name
  const entries=JSON.parse(fs.readFileSync(file,'utf8'))
  const changed=entries.filter(e=>canonical.has(e.source)&&canonical.get(e.source)!==e.english)
  if(!changed.length)continue
  patch+=`*** Update File: ${file}\n`
  for(const e of changed)patch+=`@@\n     "source": ${JSON.stringify(e.source)},\n-    "english": ${JSON.stringify(e.english)}\n+    "english": ${JSON.stringify(canonical.get(e.source))}\n`
}
process.stdout.write(patch+'*** End Patch\n')
