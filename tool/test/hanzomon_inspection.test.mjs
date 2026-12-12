import test from 'node:test';
import assert from 'node:assert/strict';
import { readToken, summarize } from '../inspect_hanzomon_timetable.mjs';

test('dotenv reader accepts only literal token settings without evaluation', () => {
  assert.equal(readToken('\uFEFF# comment\nODPT_ACCESS_TOKEN="synthetic-token" # label'), 'synthetic-token');
  assert.equal(readToken("export ODPT_ACCESS_TOKEN='synthetic-token'"), 'synthetic-token');
  assert.equal(readToken('ODPT_ACCESS_TOKEN=synthetic-token # label'), 'synthetic-token');
  for (const text of ['', 'OTHER_KEY=value', 'ODPT_ACCESS_TOKEN=',
    'ODPT_ACCESS_TOKEN=one\nODPT_ACCESS_TOKEN=two', 'ODPT_ACCESS_TOKEN="unclosed']) {
    assert.throws(() => readToken(text));
  }
});

const railways = [{ 'odpt:stationOrder': [
  { 'odpt:index': 1, 'odpt:station': 'a' }, { 'odpt:index': 2, 'odpt:station': 'b' },
  { 'odpt:index': 3, 'odpt:station': 'c' },
] }];
const stations = ['Z01', 'Z02', 'Z03'].map(code => ({ 'odpt:stationCode': code }));
test('inspection distinguishes missing intermediate arrivals from valid departure data', () => {
  const report = summarize(railways, stations, [{ 'odpt:calendar': 'weekday', 'odpt:railDirection': 'forward',
    'odpt:trainTimetableObject': [
      { 'odpt:departureStation': 'a', 'odpt:departureTime': '09:00' },
      { 'odpt:departureStation': 'b', 'odpt:departureTime': '09:02' },
      { 'odpt:arrivalStation': 'c', 'odpt:arrivalTime': '09:04' },
    ] }]);
  assert.equal(report.trainCount, 1);
  assert.deepEqual(report.problemCounts, { 'missing-arrival': 1 });
});
test('inspection detects missing stops and refuses empty results', () => {
  assert.throws(() => summarize([], stations, []));
  const report = summarize(railways, stations, [{ 'odpt:trainTimetableObject': [
    { 'odpt:departureStation': 'a', 'odpt:departureTime': '09:00' },
    { 'odpt:arrivalStation': 'c', 'odpt:arrivalTime': '09:04' },
  ] }]);
  assert.equal(report.problemCounts['stop-order'], 1);
});
