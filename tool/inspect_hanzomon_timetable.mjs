import { readFile, mkdir, writeFile } from 'node:fs/promises';
import { createHash } from 'node:crypto';
import { pathToFileURL } from 'node:url';
import path from 'node:path';

const railway = 'odpt.Railway:TokyoMetro.Hanzomon';
const cache = 'tool/.cache/alighting_timer/hanzomon';

// Deliberately not a shell evaluator: no interpolation or executable dotenv values.
export function readToken(source) {
  const values = source.replace(/^\uFEFF/, '').split(/\r?\n/)
    .filter(line => /^\s*(?:export\s+)?ODPT_ACCESS_TOKEN\s*=/.test(line));
  if (values.length !== 1) throw new Error('Expected one ODPT_ACCESS_TOKEN setting');
  let value = values[0].replace(/^\s*(?:export\s+)?ODPT_ACCESS_TOKEN\s*=\s*/, '').trim();
  if (/^["']/.test(value)) {
    const match = value.match(/^(["'])([^\r\n]*?)\1\s*(?:#.*)?$/);
    if (!match) throw new Error('Invalid quoted ODPT setting');
    value = match[2];
  } else value = value.replace(/\s+#.*$/, '').trim();
  if (!value || /\s/.test(value)) throw new Error('Missing or invalid ODPT token');
  return value;
}

async function request(type, token, dump = false) {
  let url = new URL(`https://api.odpt.org/api/v4/${type}${dump ? '.json' : ''}`);
  url.searchParams.set('acl:consumerKey', token);
  if (!dump) url.searchParams.set(type === 'odpt:Railway' ? 'owl:sameAs' : 'odpt:railway', railway);
  for (let redirects = 0; redirects <= 5; redirects++) {
    const response = await fetch(url, { redirect: 'manual', signal: AbortSignal.timeout(120000) });
    if ([301, 302, 303, 307, 308].includes(response.status)) {
      const next = new URL(response.headers.get('location'), url);
      if (next.protocol !== 'https:' ||
          (next.origin !== 'https://api.odpt.org' && next.searchParams.has('acl:consumerKey'))) {
        throw new Error('Unsafe ODPT redirect');
      }
      await response.body?.cancel();
      url = next;
      continue;
    }
    if (!response.ok) throw new Error(`ODPT HTTP ${response.status}`);
    const rows = await response.json();
    if (!Array.isArray(rows)) throw new Error('Unexpected ODPT response');
    return rows.filter(row => row['odpt:railway'] === railway || row['owl:sameAs'] === railway);
  }
  throw new Error('Too many ODPT redirects');
}

export function summarize(railways, stations, trains) {
  if (railways.length !== 1 || !stations.length || !trains.length) throw new Error('Missing Hanzomon data');
  const order = [...railways[0]['odpt:stationOrder']].sort((a, b) => a['odpt:index'] - b['odpt:index']);
  const ids = order.map(item => item['odpt:station']);
  const index = new Map(ids.map((id, i) => [id, i]));
  const counts = {}, fields = {}, problems = [];
  for (const train of trains) {
    const group = `${train['odpt:calendar']} / ${train['odpt:railDirection']}`;
    counts[group] = (counts[group] ?? 0) + 1;
    let previous = -1, direction = 0;
    const objects = train['odpt:trainTimetableObject'] ?? [];
    for (let i = 0; i < objects.length; i++) {
      const stop = objects[i];
      for (const key of Object.keys(stop)) fields[key] = (fields[key] ?? 0) + 1;
      const id = stop['odpt:departureStation'] ?? stop['odpt:arrivalStation'];
      if (!index.has(id)) { problems.push('station-outside-line'); continue; }
      const position = index.get(id);
      if (previous !== -1) {
        const delta = position - previous;
        if (Math.abs(delta) !== 1 || (direction && Math.sign(delta) !== direction)) problems.push('stop-order');
        direction = Math.sign(delta);
      }
      previous = position;
      if (i !== 0 && !stop['odpt:arrivalTime']) problems.push('missing-arrival');
      if (i !== objects.length - 1 && !stop['odpt:departureTime']) problems.push('missing-departure');
    }
  }
  return { railway, stationCount: ids.length, trainCount: trains.length, counts, fields,
    stationCodes: stations.map(s => s['odpt:stationCode']).sort(),
    problemCounts: problems.reduce((r, p) => ({ ...r, [p]: (r[p] ?? 0) + 1 }), {}),
    sourceDates: [...new Set(trains.map(t => t['dc:date']))].sort(),
    rawKeys: Object.keys(trains[0]).sort() };
}

async function main() {
  // Only this key is consumed; never print dotenv content, request URLs or errors.
  const token = readToken(await readFile('.env', 'utf8'));
  if (process.argv.includes('--gtfs-only')) {
    const url = new URL('https://api.odpt.org/api/v4/files/TokyoMetro/data/TokyoMetro-Train-GTFS.zip');
    url.searchParams.set('acl:consumerKey', token);
    const response = await fetch(url, { signal: AbortSignal.timeout(120000) });
    if (!response.ok) throw new Error(`ODPT HTTP ${response.status}`);
    const bytes = Buffer.from(await response.arrayBuffer());
    if (bytes[0] !== 0x50 || bytes[1] !== 0x4b || bytes.includes(Buffer.from(token))) throw new Error('Invalid GTFS archive');
    await mkdir(cache, { recursive: true });
    await writeFile(`${cache}/TokyoMetro-Train-GTFS.zip`, bytes);
    const metadata = { schema: 1, fetchedAt: new Date().toISOString(),
      sourceUrl: 'https://api.odpt.org/api/v4/files/TokyoMetro/data/TokyoMetro-Train-GTFS.zip',
      sourceSha256: createHash('sha256').update(bytes).digest('hex'), bytes: bytes.length };
    await writeFile(`${cache}/gtfs-retrieval.json`, JSON.stringify(metadata, null, 2));
    console.log(JSON.stringify(metadata));
    return;
  }
  const railways = await request('odpt:Railway', token);
  const stations = await request('odpt:Station', token);
  // Full dump avoids the search API's 1,000-row truncation. Retain only this line.
  const trains = await request('odpt:TrainTimetable', token, true);
  const raw = JSON.stringify({ railways, stations, trains });
  if (raw.includes(token)) throw new Error('Credential detected in response');
  const report = { fetchedAt: new Date().toISOString(), sourceSha256: createHash('sha256').update(raw).digest('hex'),
    ...summarize(railways, stations, trains) };
  await mkdir(cache, { recursive: true });
  await writeFile(`${cache}/source.json`, raw);
  await writeFile(`${cache}/report.json`, JSON.stringify(report, null, 2));
  console.log(JSON.stringify(report, null, 2));
}

if (process.argv[1] && import.meta.url === pathToFileURL(path.resolve(process.argv[1])).href) {
  main().catch(error => {
    const safe = /^ODPT HTTP \d{3}$/.test(error.message) ? error.message : 'ODPT inspection failed';
    console.error(`${safe}. Credentials and request details withheld.`);
    process.exitCode = 1;
  });
}
