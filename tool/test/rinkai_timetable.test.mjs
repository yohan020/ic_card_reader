import test from 'node:test';
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import {execFileSync} from 'node:child_process';
import {unprotect} from '../protect_hanzomon_timetable.mjs';

test('all 564 trains and 4414 stops independently agree with official TWR GTFS',()=>{
  const model=unprotect(readFileSync('assets/data/alighting_timer/rinkai.odpt'),readFileSync('tool/.cache/alighting_timer/hanzomon-protection.key'));
  execFileSync('python',['-X','utf8','-c',[
    'import sys,json,csv,io,zipfile,hashlib',
    'from pathlib import Path',
    'm=json.load(sys.stdin)',
    'p=Path("tool/.cache/alighting_timer/rinkai")',
    'raw=(p/"TWR-Train-GTFS.zip").read_bytes()',
    'v=json.loads((p/"gtfs-retrieval.json").read_text())',
    'assert hashlib.sha256(raw).hexdigest()==m["sourceSha256"]==v["sourceSha256"]',
    'assert m["fetchedAt"]==v["fetchedAt"]',
    'z=zipfile.ZipFile(io.BytesIO(raw))',
    'def table(n): return list(csv.DictReader(io.TextIOWrapper(z.open(n+".txt"),encoding="utf-8-sig")))',
    'feed,=table("feed_info")',
    'assert m["version"]==feed["feed_version"] and m["from"]==int(feed["feed_start_date"]) and m["to"]==int(feed["feed_end_date"])',
    'stops=sorted(table("stops"),key=lambda s:int(s["stop_code"][1:]))',
    'assert m["stations"]==[["R-%02d"%(i+1),s["stop_name"]] for i,s in enumerate(stops)]',
    'idx={s["stop_id"]:i for i,s in enumerate(stops)}',
    'trips={t["trip_id"]:t for t in table("trips")}',
    'groups={id:[] for id in trips}',
    'for s in table("stop_times"): groups[s["trip_id"]].append(s)',
    'assert len(m["trips"])==len(trips)==564 and sum(len(t[6]) for t in m["trips"])==4414',
    'def minute(s):',
    ' h,n,sec=map(int,s.split(":")); assert sec==0; return h*60+n',
    'for r in m["trips"]:',
    ' t=trips[r[0]]; rows=sorted(groups[r[0]],key=lambda x:int(x["stop_sequence"]))',
    ' assert r[1:4]==[t["service_id"],int(t["direction_id"]),t["trip_headsign"]]',
    ' assert r[6]==[idx[s["stop_id"]] for s in rows]',
    ' expected=[]',
    ' for s in rows:',
    '  assert s["timepoint"]=="1"',
    '  expected.extend([minute(s["arrival_time"]),minute(s["departure_time"]),(0 if s["pickup_type"]=="1" else 1)|(0 if s["drop_off_type"]=="1" else 2)])',
    ' assert r[5]==expected',
    'assert m["route"]=="TWR.Rinkai" and len(stops)==8',
    'assert m["exceptions"]==[[int(s["date"]),s["service_id"],int(s["exception_type"])] for s in table("calendar_dates")]',
  ].join('\n')],{input:model,maxBuffer:1e6});
  execFileSync('node',['tool/protect_rinkai_timetable.mjs','--check']);
});

test('only protected asset is bundled; native entry fixed; localized terms and credit registered',()=>{
  const manifest=readFileSync('pubspec.yaml','utf8');
  assert.match(manifest,/alighting_timer\/rinkai\.odpt/);
  assert.doesNotMatch(manifest,/alighting_timer\/rinkai\.json|tool\/\.cache/);
  const bytes=readFileSync('assets/data/alighting_timer/rinkai.odpt');
  assert.equal(bytes.includes(Buffer.from('TWR.Rinkai')),false);
  assert.equal(bytes.includes(Buffer.from('ODPT_ACCESS_TOKEN')),false);
  assert.ok(bytes.length<25000);
  assert.match(readFileSync('android/app/src/main/kotlin/app/iccardreader/ic_card_reader/ProtectedTimetable.kt','utf8'),/"rinkai" -> "assets\/data\/alighting_timer\/rinkai\.odpt"/);
  assert.match(readFileSync('lib/src/app.dart','utf8'),/twr-rinkai-timetable-NOTICE/);
  const terms=readFileSync('lib/src/features/settings/presentation/timetable_terms_page.dart','utf8');
  for(const text of ['린카이선','Rinkai Line','りんかい線','rinkaiRetrievedAtJst','rinkaiValidThrough'])assert.ok(terms.includes(text));
});

test('Rinkai authenticated asset refuses tampering, wrong key and truncation',()=>{
  const b=readFileSync('assets/data/alighting_timer/rinkai.odpt'),key=readFileSync('tool/.cache/alighting_timer/hanzomon-protection.key');
  for(const offset of [0,8,20,b.length-1]){const corrupt=Buffer.from(b);corrupt[offset]^=1;assert.throws(()=>unprotect(corrupt,key));}
  assert.throws(()=>unprotect(b,Buffer.alloc(32)));
  assert.throws(()=>unprotect(b.subarray(0,25),key));
});
