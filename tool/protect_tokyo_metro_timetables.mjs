// Reuses the approved Hanzomon protection; no new encryption/key scheme.
import { readFileSync, writeFileSync, mkdirSync } from 'node:fs';
import { execFileSync } from 'node:child_process';
import { pathToFileURL } from 'node:url';
import { protect, unprotect } from './protect_hanzomon_timetable.mjs';
import { publicMetadata } from './hanzomon_metadata.mjs';

export function generate() {
  const key=readFileSync('tool/.cache/alighting_timer/hanzomon-protection.key');
  if(key.length!==32) throw new Error('Missing approved local protection key');
  const raw=execFileSync('python',['-X','utf8','tool/build_tokyo_metro_models.py'],{maxBuffer:12e6});
  const models=JSON.parse(raw);
  const m=publicMetadata({...models[0],route:'TokyoMetro.Hanzomon'});
  const counts=models.map(t=>({route:t.route,stations:t.stations.length,trips:t.trips.length}));
  const meta='// GENERATED public provenance only; no timetable data or keys.\n'+
    `const metroRetrievedAtJst = '${m.retrievedJst}';\nconst metroFeedVersion = '${m.version}';\n`+
    `const metroValidFrom = '${m.validFrom}';\nconst metroValidThrough = '${m.validThrough}';\n`+
    `const metroSourceSha256 =\n    '${m.sourceSha256}';\n`;
  const notice=`Tokyo Metro eight additional alighting-alert timetables\n`+
    `Provider: Tokyo Metro Co., Ltd. / Public Transportation Open Data Center (ODPT)\n`+
    `https://ckan.odpt.org/dataset/train-tokyometro\nhttps://developer.odpt.org/terms/data_basic_license.html\n`+
    `Retrieved: ${m.fetchedAt} (${m.retrievedJst})\nFeed version: ${m.version}; coverage: ${m.validFrom} through ${m.validThrough}.\n`+
    `Source GTFS SHA-256: ${m.sourceSha256}\n`+
    counts.map(c=>`${c.route}: ${c.stations} line stations, ${c.trips} trains`).join('\n')+'\n\n'+
    'Converted to app-specific journey models; AES-256-GCM protected, in-memory app use only.\n'+
    'No source download/export or external API. Extraction, reuse, redistribution of source,\n'+
    'copies or reconstructable derivatives, and reverse engineering/bypassing protections\n'+
    'for those purposes are prohibited, without restricting non-waivable or separate licenses.\n'+
    'Not an official railway app. Accuracy/completeness and exact arrival seconds are not\n'+
    'guaranteed. No live delays/cancellations. Metro segments only; rapid pass points excluded.\n'+
    'Unverified 2026-12-29 through 2027-01-04 is unavailable. Updates via app releases.\n'+
    'Contact the app developer, not the operator/ODPT: iccardreader10@gmail.com\n'+
    'See Settings > Timetable data terms.\n';
  const paths={asset:'assets/data/alighting_timer/tokyo_metro.odpt',
    meta:'lib/src/features/alighting_timer/data/tokyo_metro_metadata.g.dart',
    notice:'assets/licenses/tokyo-metro-timetables-NOTICE.txt'};
  const splitPath=t=>`assets/data/alighting_timer/metro/${t.route.split('.').pop().toLowerCase()}.odpt`;
  if(process.argv.includes('--check')) {
    execFileSync('python',['-X','utf8','tool/build_metro_alert_labels.py','--check'],{maxBuffer:1e6});
    execFileSync('python',['-X','utf8','tool/build_alighting_station_catalog.py','--check'],{maxBuffer:1e6});
    for (const t of models) {
      if (JSON.stringify(JSON.parse(unprotect(readFileSync(splitPath(t)),key)))!==JSON.stringify(t)) {
        throw new Error('Per-line timetable out of sync');
      }
    }
    if(JSON.stringify(JSON.parse(unprotect(readFileSync(paths.asset),key)))!==JSON.stringify(models)
        || readFileSync(paths.meta,'utf8').replace(/\r\n/g,'\n')!==meta
        || readFileSync(paths.notice,'utf8').replace(/\r\n/g,'\n')!==notice) throw new Error('Metro data/provenance out of sync');
    console.log('Eight Metro timetables and notices are in sync'); return;
  }
  execFileSync('python',['-X','utf8','tool/build_metro_alert_labels.py'],{maxBuffer:1e6});
  execFileSync('python',['-X','utf8','tool/build_alighting_station_catalog.py'],{maxBuffer:1e6});
  mkdirSync('assets/data/alighting_timer/metro',{recursive:true});
  for(const t of models) writeFileSync(splitPath(t),protect(Buffer.from(JSON.stringify(t)),key));
  const bytes=protect(raw,key);
  if(!unprotect(bytes,key).equals(raw))throw new Error('Protected round trip mismatch');
  writeFileSync(paths.asset,bytes);writeFileSync(paths.meta,meta);writeFileSync(paths.notice,notice);
  console.log(JSON.stringify({bytes:bytes.length,counts}));
}
if(process.argv[1] && import.meta.url===pathToFileURL(process.argv[1]).href) generate();
