// Save the actual normal web retry outcome; never bypass access verification.
import fs from 'node:fs';
import assert from 'node:assert/strict';
const base = new URL('../docs/research/coin-locker-links-2026-11-03/', import.meta.url);
const read = p => JSON.parse(fs.readFileSync(new URL(p, base), 'utf8'));
const slots = [];
for (const b of read('survey-progress.json').batches) for (const r of read(b.file).records) {
  for (const s of r.sites) if (s.status === 'needs_review') {
    const url = s.candidate_url || s.candidateUrl || s.note.match(/https:\/\/[^\s—]+/)?.[0];
    slots.push({source_group_id: r.source_group_id, names: r.names, site_id: s.site_id, url, original_reason: s.note,
      retry: r.source_group_id === '005733' ? 'body_readable_operator_conflict_persists' : r.source_group_id === '003785' ? 'body_readable_keiyo_specific_scope_unconfirmed' : ['003565','005691','008786','009186','000307'].includes(r.source_group_id) ? 'timeout_or_cache_miss' : 'access_verification_page',
      disposition: 'excluded_unverified_scope', checked_on: '2026-11-03', persisted_on: '2026-11-04',
      note: '일반 웹 열기로 재조회. 접근 확인/오류를 우회하지 않음. 본문을 읽었어도 운영사·해당 구역 범위가 확정되지 않으면 제외. 다른 검증된 원천의 같은URL까지 일괄 제외하지 않음.'});
  }
}
assert.equal(slots.length, 21);
// Some original records keep the actual candidate URL outside the note.
const known = {
  '007707':'https://coinlocker.click/ishizugawa-nankai-station.php',
  '008696':'https://coinlocker.click/kawaraguchimihagino-kitakyusyumonorail-station.php',
  '008786':'https://coinlocker.click/tokurikiarashiyamaguchi-kitakyusyumonorail-station.php',
};
for (const s of slots) { s.url ||= known[s.source_group_id]; assert.ok(s.url, s.source_group_id); }
fs.writeFileSync(new URL('held-link-final-review.json', base), JSON.stringify({schema:1, normal_web_retry_count:21, newly_accepted_slots:0, records:slots}, null, 2)+'\n');
console.log('21/21 normal retries recorded; 0 newly accepted; all unsafe/unconfirmed assignments excluded.');
