import test from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { execFileSync } from 'node:child_process';
import { unprotect } from '../protect_hanzomon_timetable.mjs';

test('eight routes: complete protected model matches official source conversion; no plain/token bundle',()=>{
  const key=readFileSync('tool/.cache/alighting_timer/hanzomon-protection.key');
  const expected=JSON.parse(execFileSync('python',['-X','utf8','tool/build_tokyo_metro_models.py'],{maxBuffer:12e6}));
  const buffers=expected.map(t=>readFileSync(`assets/data/alighting_timer/metro/${t.route.split('.').pop().toLowerCase()}.odpt`));
  const actual=buffers.map(bytes=>JSON.parse(unprotect(bytes,key)));
  assert.deepEqual(actual,expected);assert.equal(actual.length,8);
  assert.equal(actual.reduce((n,t)=>n+t.trips.length,0),8712);
  assert.equal(actual.reduce((n,t)=>n+t.stations.length,0),171);
  assert.equal(actual.reduce((n,t)=>n+t.trips.reduce((s,r)=>s+r[6].length,0),0),158448);
  assert.ok(buffers.reduce((n,b)=>n+b.length,0)<500000);
  for(const bytes of buffers) {
    assert.equal(bytes.includes(Buffer.from('TokyoMetro.')),false);
    assert.equal(bytes.includes(Buffer.from('ODPT_ACCESS_TOKEN')),false);
  }
  assert.match(readFileSync('pubspec.yaml','utf8'),/assets\/data\/alighting_timer\/metro\//);
  assert.doesNotMatch(readFileSync('pubspec.yaml','utf8'),/tokyo_metro\.odpt/);
  assert.doesNotMatch(readFileSync('pubspec.yaml','utf8'),/tokyo_metro\.json|tool\/\.cache/);
  execFileSync('node',['tool/protect_tokyo_metro_timetables.mjs','--check']);
});

test('all forbidden rapid pass points are explicitly unboardable in official GTFS',()=>{
  // Independent source audit: compare every retained stop and flag with GTFS.
  const result=execFileSync('python',['-X','utf8','-c',[
    'import sys; sys.path.insert(0,"tool")',
    'from build_tokyo_metro_models import build',
    'import csv,io,zipfile,json',
    'models,audit=build(); z=zipfile.ZipFile("tool/.cache/alighting_timer/hanzomon/TokyoMetro-Train-GTFS.zip")',
    'table=lambda n:list(csv.DictReader(io.TextIOWrapper(z.open(n+".txt"),encoding="utf-8-sig")))',
    'stops={r["stop_id"]:r["stop_code"] for r in table("stops")}; groups={t[0]:(m,t) for m in models for t in m["trips"]}',
    'counts={k:0 for k in groups}; excluded=0',
    'for r in table("stop_times"):',
    ' if r["trip_id"] not in groups: continue',
    ' m,t=groups[r["trip_id"]]',
    ' if r["timepoint"]=="0":',
    '  assert r["pickup_type"]==r["drop_off_type"]=="1"; excluded+=1; continue',
    ' i=counts[r["trip_id"]]; counts[r["trip_id"]]+=1',
    ' assert m["stations"][t[6][i]][0]=="TM-"+stops[r["stop_id"]]',
    ' minute=lambda s:int(s.split(":")[0])*60+int(s.split(":")[1])',
    ' assert t[5][3*i:3*i+2]==[minute(r["arrival_time"]),minute(r["departure_time"])]',
    ' assert t[5][3*i+2]==(int(r["pickup_type"]!="1")|int(r["drop_off_type"]!="1")*2)',
    'assert excluded==4195',
    'assert all(counts[k]==len(t[6]) for k,(m,t) in groups.items())',
    'print("All source stop times/flags audited")',
  ].join('\n')],{maxBuffer:1e6});
  assert.match(result.toString(),/All source stop times\/flags audited/);
});
