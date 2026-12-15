// Approved protection reused; no plaintext timetable, key or token in public assets.
import {readFileSync,writeFileSync} from 'node:fs';
import {execFileSync} from 'node:child_process';
import {protect,unprotect} from './protect_hanzomon_timetable.mjs';

const raw=execFileSync('python',['-X','utf8','tool/build_rinkai_model.py'],{maxBuffer:2e6});
const model=JSON.parse(raw), key=readFileSync('tool/.cache/alighting_timer/hanzomon-protection.key');
if(key.length!==32 || model.route!=='TWR.Rinkai')throw new Error('Invalid protection input');
const date=n=>`${String(n).slice(0,4)}-${String(n).slice(4,6)}-${String(n).slice(6)}`;
const retrieved=new Date(Date.parse(model.fetchedAt)+9*3600e3).toISOString().slice(0,19).replace('T',' ')+' JST';
const metadata='// GENERATED public provenance only; no timetable, keys or tokens.\n'+
  `const rinkaiRetrievedAtJst = '${retrieved}';\nconst rinkaiFeedVersion = '${model.version}';\n`+
  `const rinkaiValidFrom = '${date(model.from)}';\nconst rinkaiValidThrough = '${date(model.to)}';\n`+
  `const rinkaiSourceSha256 =\n    '${model.sourceSha256}';\n`;
const notice=`TWR Rinkai Line alighting-alert timetable\n`+
  `Provider: Tokyo Waterfront Area Rapid Transit, Inc. / Public Transportation Open Data Center (ODPT)\n`+
  `https://ckan.odpt.org/dataset/train-twr\nhttps://developer.odpt.org/terms/data_basic_license.html\n`+
  `Retrieved: ${model.fetchedAt} (${retrieved})\nFeed version: ${model.version}; coverage: ${date(model.from)} through ${date(model.to)}.\n`+
  `Source GTFS SHA-256: ${model.sourceSha256}\n${model.stations.length} stations; ${model.trips.length} trains; Shin-kiba to Osaki only.\n`+
  `Converted to app-specific journey models and displayed results; AES-256-GCM protected, in-memory app use only.\n`+
  `No source download/export or external API. Extraction, reuse, redistribution of source, copies or reconstructable derivatives,\n`+
  `and reverse engineering/bypassing protections for those purposes are prohibited, without restricting non-waivable or separate licenses.\n`+
  `Not an official railway app. Providers do not guarantee accuracy/completeness. Published minutes do not guarantee actual arrival seconds.\n`+
  `No live delays/cancellations. JR through-service segments excluded. Unverified 2026-12-29 through 2027-01-04 unavailable.\n`+
  `Timetable changes are delivered through app updates. Contact the app developer, not the operator/ODPT: iccardreader10@gmail.com\n`+
  `See Settings > Timetable data terms.\n`;
const paths={asset:'assets/data/alighting_timer/rinkai.odpt',metadata:'lib/src/features/alighting_timer/data/rinkai_metadata.g.dart',notice:'assets/licenses/twr-rinkai-timetable-NOTICE.txt'};
if(process.argv.includes('--check')) {
  if(JSON.stringify(JSON.parse(unprotect(readFileSync(paths.asset),key)))!==JSON.stringify(model) ||
     readFileSync(paths.metadata,'utf8').replace(/\r\n/g,'\n')!==metadata ||
     readFileSync(paths.notice,'utf8').replace(/\r\n/g,'\n')!==notice)throw new Error('Rinkai data/provenance out of sync');
  execFileSync('python',['-X','utf8','tool/build_alighting_station_catalog.py','--check']);
  console.log('Rinkai protected asset, provenance, NOTICE and catalog in sync');
} else {
  const protectedBytes=protect(raw,key);
  if(!unprotect(protectedBytes,key).equals(raw))throw new Error('Round trip mismatch');
  writeFileSync(paths.asset,protectedBytes);writeFileSync(paths.metadata,metadata);writeFileSync(paths.notice,notice);
  execFileSync('python',['-X','utf8','tool/build_alighting_station_catalog.py']);
  console.log(JSON.stringify({stations:model.stations.length,trains:model.trips.length,bytes:protectedBytes.length,retrieved}));
}
