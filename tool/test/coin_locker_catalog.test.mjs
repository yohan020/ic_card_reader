import fs from 'node:fs';
import test from 'node:test';
import assert from 'node:assert/strict';
const dir='docs/research/coin-locker-links-2026-11-03/';
const read=p=>JSON.parse(fs.readFileSync(p,'utf8'));
const catalog=read('assets/data/coin_locker/catalog.json');
const registry=read(dir+'search-hub-final-registry.json');
const index=read(dir+'search-hub-final-source-index.json').source_to_hub;
const assignments=read(dir+'app-link-provenance.json').assignments;
const manifest=read(dir+'survey-progress.json');
const rows=manifest.batches.flatMap(b=>read(dir+b.file).records);
const ids=registry.hubs.flatMap(h=>h.source_group_ids);

test('every source has exactly one boundary and prior partition rules hold',()=>{
  assert.equal(rows.length,1971);assert.equal(ids.length,1971);assert.equal(new Set(ids).size,1971);
  assert.deepEqual(new Set(ids),new Set(rows.map(r=>r.source_group_id)));
  for(const h of registry.hubs)for(const id of h.source_group_ids)assert.equal(index[id],h.hub_id);
  for(const row of read(dir+'existing-evidence-crosswalk.json').records){
    const parts=row.reconciliation.member_partitions;
    for(const part of parts)assert.equal(new Set(part.map(id=>index[id])).size,1,row.source_candidate_id);
    assert.equal(new Set(parts.map(p=>index[p[0]])).size,parts.length,row.source_candidate_id);
  }
  assert.notEqual(index['000227'],index['000233']);assert.notEqual(index['000233'],index['000251']);
  const audit=read(dir+'boundary-review/final-pair-audit.json');
  assert.equal(audit.near_pairs.length,329);assert.equal(new Set(audit.near_pairs.map(p=>p.a+'-'+p.b)).size,329);
  assert.equal(audit.outside_name_candidates.length,47);
  assert.ok(audit.near_pairs.every(p=>!['requires_scope_review',null].includes(p.decision)));
});

test('all and only accepted source URL assignments are represented',()=>{
  const expected=rows.flatMap(r=>r.sites.filter(s=>s.status==='article_found').flatMap(s=>s.links.map(l=>({key:r.source_group_id+'|'+s.site_id+'|'+l.url,scope:l.scope_note||null}))));
  assert.deepEqual(new Set(assignments.map(a=>a.source_group_id+'|'+a.site+'|'+a.url)),new Set(expected.map(a=>a.key)));
  const appLinks=new Map(catalog.places.flatMap(p=>p.sources.flatMap(s=>s.links.map(l=>[p.id+'|'+s.id+'|'+l.url,l]))));
  const sourceById=new Map(rows.map(r=>[r.source_group_id,r]));
  for(const a of assignments){
    const link=appLinks.get(a.place_id+'|'+a.site+'|'+a.url);assert.ok(link,a.url);
    const slot=sourceById.get(a.source_group_id).sites.find(s=>s.site_id===a.site);
    assert.equal(slot.status,'article_found');
    if(a.scope_note)assert.ok(link.caution?.includes(a.scope_note),'Lost special scope: '+a.source_group_id+' '+a.url);
  }
  const represented=new Set(assignments.map(a=>a.place_id+'|'+a.site+'|'+a.url));
  assert.deepEqual(new Set(appLinks.keys()),represented);
  assert.equal(read(dir+'held-link-final-review.json').records.length,21);
  for(const h of read(dir+'held-link-final-review.json').records)assert.ok(!assignments.some(a=>a.source_group_id===h.source_group_id&&a.site===h.site_id));
});

test('URL allowlist, per-place deduplication, seed coverage and unknown-name policy',()=>{
  const hosts={miitsuketa:'coin-locker.net',shiori:'coinlocker-shiori.com',guide:'coinlocker.click'};
  const all=new Set();
  for(const p of catalog.places){const local=new Set();assert.ok(p.sources.length);assert.ok(p.nameKo&&p.nameJa);
    for(const s of p.sources)for(const l of s.links){const u=new URL(l.url);assert.equal(u.protocol,'https:');assert.equal(u.host,hosts[s.id]);assert.ok(!u.search&&!u.hash&&!u.username&&!u.password);assert.ok(!local.has(l.url));local.add(l.url);all.add(l.url);}}
  assert.equal(catalog.places.length,1000);assert.equal(all.size,1934);
  for(const p of read(dir+'catalog-seed-44.json').places)for(const s of p.sources)for(const l of s.links)assert.ok(all.has(l.url));
  assert.ok(!all.has('https://coin-locker.net/toyotashi/'));
  const names=read(dir+'app-name-mapping-audit.json').rows;
  assert.equal(names.length,1971);assert.equal(names.filter(n=>n.ko).length,1678);
  assert.ok(names.filter(n=>n.status==='japanese_fallback').every(n=>n.ko===null&&n.reason));
});
