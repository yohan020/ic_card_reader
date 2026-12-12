import test from 'node:test'
import assert from 'node:assert/strict'
import fs from 'node:fs'

const dir='docs/release/pass-english-2026-11-11/'
test('Reviewed pass catalogs have unique keys and preserve interpolation contracts',()=>{
  const entries=['flow-copy.json','source-copy.json','metadata-copy.json'].flatMap(f=>JSON.parse(fs.readFileSync(dir+f,'utf8')))
  assert.equal(new Set(entries.map(e=>e.key)).size,entries.length)
  const placeholders=s=>[...s.matchAll(/\{arg\d+\}/g)].map(m=>m[0]).sort()
  const ko=JSON.parse(fs.readFileSync('lib/l10n/app_ko.arb','utf8'))
  const en=JSON.parse(fs.readFileSync('lib/l10n/app_en.arb','utf8'))
  for(const entry of entries) {
    assert.ok(entry.english && !/[가-힣]/.test(entry.english),entry.key)
    assert.deepEqual(placeholders(entry.source),placeholders(entry.english),entry.key)
    assert.equal(ko[entry.key],entry.source)
    assert.equal(en[entry.key],entry.english)
  }
})
test('All 716 newly connected pass names retain operator-checked provenance',()=>{
  const ledger=JSON.parse(fs.readFileSync(dir+'station-coverage.json','utf8'))
  const source=JSON.parse(fs.readFileSync(ledger.source,'utf8'))
  const dart=fs.readFileSync('lib/src/features/pass_comparison/data/pass_station_english.g.dart','utf8')
  const generated=new Map([...dart.matchAll(/"([^"\n]+)": "([^"\n]+)"/g)].map(m=>[m[1],m[2]]))
  assert.equal(ledger.total,716)
  assert.equal(ledger.matched,716)
  assert.equal(generated.size,716)
  for(const row of ledger.rows) {
    assert.ok(row.english)
    assert.equal(generated.get(row.scope+':'+row.id),row.english)
    assert.ok(row.sourceCodes.length)
    for(const code of row.sourceCodes) {
      assert.equal(source[code][1],row.operator,`${row.id}: operator`)
      assert.equal(source[code][3],row.english,`${row.id}: English name`)
    }
  }
})
