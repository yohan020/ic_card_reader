import test from 'node:test';
import assert from 'node:assert/strict';
import { randomBytes } from 'node:crypto';
import { existsSync, readFileSync } from 'node:fs';
import { execFileSync } from 'node:child_process';
import { protect, unprotect } from '../protect_hanzomon_timetable.mjs';
import { publicMetadata, renderMetadataDart, renderNotice } from '../hanzomon_metadata.mjs';

test('AES-GCM round trip, randomized nonce, tamper/wrong-key rejection', () => {
  const key = randomBytes(32), model = Buffer.from('{"synthetic":true}');
  const a = protect(model, key), b = protect(model, key);
  assert.deepEqual(unprotect(a, key), model);
  assert.notDeepEqual(a, b);
  for (const offset of [0, 8, 20, a.length - 1]) {
    const corrupt = Buffer.from(a); corrupt[offset] ^= 1;
    assert.throws(() => unprotect(corrupt, key));
  }
  assert.throws(() => unprotect(a, randomBytes(32)));
  assert.throws(() => unprotect(a.subarray(0, 25), key));
});

test('bundled Hanzomon asset is encrypted only; no source/token/plaintext fallback', () => {
  const manifest = readFileSync('pubspec.yaml', 'utf8');
  assert.match(manifest, /assets\/data\/alighting_timer\/hanzomon\.odpt/);
  assert.doesNotMatch(manifest, /hanzomon\.json|TokyoMetro-Train-GTFS|tool\/\.cache/);
  const bytes = readFileSync('assets/data/alighting_timer/hanzomon.odpt');
  assert.equal(bytes.subarray(0, 8).toString(), 'ODPTHT01');
  for (const value of ['TokyoMetro.Hanzomon', 'odpt:trainTimetableObject', '渋谷', 'ODPT_ACCESS_TOKEN']) {
    assert.equal(bytes.includes(Buffer.from(value)), false);
  }
  const native = readFileSync('android/app/src/main/kotlin/app/iccardreader/ic_card_reader/ProtectedTimetable.kt', 'utf8');
  assert.match(native, /call\.arguments != null/);
  assert.doesNotMatch(native, /KEY_PART_|writeText|writeBytes|Log\./);
  assert.match(readFileSync('.gitignore', 'utf8'), /TimetableKey\.kt/);
});

const keyFile = 'tool/.cache/alighting_timer/hanzomon-protection.key';
test('local licensed 994-trip source exactly matches protected app model', {
  skip: !existsSync(keyFile) || !existsSync('tool/.cache/alighting_timer/hanzomon/source.json'),
}, () => {
  const expected = JSON.parse(execFileSync('python', ['-X', 'utf8', 'tool/build_hanzomon_model.py'], { maxBuffer: 8e6 }));
  const actual = JSON.parse(unprotect(readFileSync('assets/data/alighting_timer/hanzomon.odpt'), readFileSync(keyFile)));
  assert.deepEqual(actual, expected);
  const metadata = publicMetadata(actual);
  assert.equal(readFileSync('lib/src/features/alighting_timer/data/hanzomon_metadata.g.dart','utf8').replace(/\r\n/g,'\n'), renderMetadataDart(metadata));
  const notice = readFileSync('assets/licenses/tokyo-metro-hanzomon-timetable-NOTICE.txt','utf8').replace(/\r\n/g,'\n');
  assert.equal(notice, renderNotice(notice, metadata));
  assert.equal(actual.trips.length, 994);
  assert.equal(actual.trips.reduce((n, t) => n + t[5].length / 3, 0), 13742);
  assert.equal(actual.stations.length, 14);
  assert.ok(actual.trips.some(t => t[5].some((n, i) => i % 3 !== 2 && n >= 1440)));
  assert.deepEqual([...new Set(actual.trips.map(t => t[1]))].sort(), ['0', '1']);
});

test('public metadata uses GTFS retrieval across JST midnight and rejects invalid provenance', () => {
  const model = { route:'TokyoMetro.Hanzomon', fetchedAt:'2026-12-09T15:13:51.573Z',
    sourceSha256:'a'.repeat(64), version:'20261008', from:20260919, to:20270312 };
  const m=publicMetadata(model);
  assert.equal(m.retrievedJst,'2026-12-10 00:13:51 JST');
  assert.match(renderMetadataDart(m), /2026-12-10 00:13:51 JST/);
  assert.throws(()=>publicMetadata({...model, fetchedAt:'missing'}));
  assert.throws(()=>publicMetadata({...model, sourceSha256:'wrong'}));
  assert.throws(()=>renderNotice('missing header',m));
  assert.doesNotMatch(renderMetadataDart(m), /trips|KEY_PART|ODPT_ACCESS_TOKEN/);
});
