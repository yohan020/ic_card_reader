// Developer-only generator. No raw/decrypted dataset is written to public assets.
import { createCipheriv, createDecipheriv, randomBytes } from 'node:crypto';
import { gzipSync, gunzipSync } from 'node:zlib';
import { existsSync, readFileSync, writeFileSync } from 'node:fs';
import { execFileSync } from 'node:child_process';
import { pathToFileURL } from 'node:url';
import { publicMetadata, renderMetadataDart, renderNotice } from './hanzomon_metadata.mjs';

export const header = Buffer.from('ODPTHT01');
export function protect(json, key) {
  const nonce = randomBytes(12);
  const cipher = createCipheriv('aes-256-gcm', key, nonce);
  cipher.setAAD(header);
  const ciphertext = Buffer.concat([cipher.update(gzipSync(json)), cipher.final()]);
  return Buffer.concat([header, nonce, ciphertext, cipher.getAuthTag()]);
}
export function unprotect(bytes, key) {
  if (!bytes.subarray(0, 8).equals(header)) throw new Error('Unsupported container');
  const cipher = createDecipheriv('aes-256-gcm', key, bytes.subarray(8, 20));
  cipher.setAAD(header);
  cipher.setAuthTag(bytes.subarray(-16));
  return gunzipSync(Buffer.concat([cipher.update(bytes.subarray(20, -16)), cipher.final()]));
}
if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  // This generated native key is local-only, and is NOT an ODPT access token.
  const keyPath = 'tool/.cache/alighting_timer/hanzomon-protection.key';
  const key = existsSync(keyPath) ? readFileSync(keyPath) : randomBytes(32);
  if (key.length !== 32) throw new Error('Invalid local protection key');
  const model = execFileSync('python', ['-X', 'utf8', 'tool/build_hanzomon_model.py'], { maxBuffer: 8 * 1024 * 1024 });
  const parsed = JSON.parse(model);
  const metadata = publicMetadata(parsed);
  const dartPath = 'lib/src/features/alighting_timer/data/hanzomon_metadata.g.dart';
  const noticePath = 'assets/licenses/tokyo-metro-hanzomon-timetable-NOTICE.txt';
  const dart = renderMetadataDart(metadata);
  const notice = renderNotice(readFileSync(noticePath, 'utf8'), metadata);
  if (process.argv.includes('--check')) {
    const decoded = unprotect(readFileSync('assets/data/alighting_timer/hanzomon.odpt'), key);
    if (JSON.stringify(JSON.parse(decoded)) !== JSON.stringify(parsed)
        || readFileSync(dartPath, 'utf8').replace(/\r\n/g,'\n') !== dart
        || readFileSync(noticePath, 'utf8').replace(/\r\n/g,'\n') !== notice) {
      throw new Error('Timetable/provenance/NOTICE out of sync; regenerate together');
    }
    console.log('Protected timetable, GTFS retrieval and app notices are in sync');
    process.exit(0);
  }
  if (!existsSync(keyPath)) writeFileSync(keyPath, key, { mode: 0o600 });
  const encrypted = protect(model, key);
  if (!unprotect(encrypted, key).equals(model)) throw new Error('Round-trip mismatch');
  const a = randomBytes(32), b = Buffer.from(key.map((n, i) => n ^ a[i]));
  const signed = (bytes) => [...bytes].map(n => n > 127 ? n - 256 : n).join(',');
  writeFileSync('android/app/src/main/kotlin/app/iccardreader/ic_card_reader/TimetableKey.kt',
    '// GENERATED LOCALLY. Do not commit. See tool/protect_hanzomon_timetable.mjs.\n' +
    'package app.iccardreader.ic_card_reader\ninternal object TimetableKey {\n' +
    ` fun bytes(): ByteArray { val a = byteArrayOf(${signed(a)}); val b = byteArrayOf(${signed(b)});\n` +
    ' return ByteArray(32) { (a[it].toInt() xor b[it].toInt()).toByte() } }\n}\n');
  writeFileSync('assets/data/alighting_timer/hanzomon.odpt', encrypted);
  writeFileSync(dartPath, dart);
  writeFileSync(noticePath, notice);
  console.log(JSON.stringify({ route: parsed.route, stations: parsed.stations.length,
    trips: parsed.trips.length, version: parsed.version, bytes: encrypted.length, sourceSha256: parsed.sourceSha256 }));
}
