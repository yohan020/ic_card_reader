// Official TWR GTFS only. Credentials/raw data stay in ignored developer cache.
import { readFile, writeFile, mkdir } from 'node:fs/promises';
import { createHash } from 'node:crypto';
import { readToken } from './inspect_hanzomon_timetable.mjs';

const directory = 'tool/.cache/alighting_timer/rinkai';
const sourceUrl = 'https://api.odpt.org/api/v4/files/TWR/data/TWR-Train-GTFS.zip';
try {
  const token = readToken(await readFile('.env', 'utf8'));
  const url = new URL(sourceUrl);
  url.searchParams.set('acl:consumerKey', token);
  let response = await fetch(url, { redirect: 'manual', signal: AbortSignal.timeout(45000) });
  if (response.status === 302) {
    const next = new URL(response.headers.get('location'), url);
    if (next.origin !== 'https://dataodpt.blob.core.windows.net' ||
        next.pathname !== '/files-dc-public/TWR/data/TWR-Train-GTFS.zip' ||
        next.searchParams.has('acl:consumerKey')) throw new Error('Unsafe redirect');
    await response.body?.cancel();
    response = await fetch(next, {redirect: 'error', signal: AbortSignal.timeout(45000)});
  }
  if (!response.ok) throw new Error(`ODPT HTTP ${response.status}`);
  const bytes = Buffer.from(await response.arrayBuffer());
  if (bytes[0] !== 0x50 || bytes[1] !== 0x4b || bytes.includes(Buffer.from(token))) throw new Error('Invalid archive');
  const provenance = {schema: 1, fetchedAt: new Date().toISOString(), sourceUrl,
    sourceSha256: createHash('sha256').update(bytes).digest('hex'), bytes: bytes.length};
  await mkdir(directory, {recursive: true});
  await writeFile(`${directory}/TWR-Train-GTFS.zip`, bytes);
  await writeFile(`${directory}/gtfs-retrieval.json`, JSON.stringify(provenance, null, 2));
  console.log(JSON.stringify(provenance));
} catch (error) {
  console.error(/^ODPT HTTP \d{3}$/.test(error.message) ? error.message : 'TWR retrieval failed; credentials/request details withheld');
  process.exitCode = 1;
}
