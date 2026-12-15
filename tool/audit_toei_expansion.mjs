import fs from 'node:fs';
import assert from 'node:assert/strict';
// Offline audit: public ODPT JSON and independently converted official GTFS.
for (const line of ['Asakusa', 'Oedo']) {
  const root = 'tool/.cache/alighting_timer/toei/';
  const trains = line === 'Asakusa'
    ? ['Weekday', 'SaturdayHoliday'].flatMap(day => JSON.parse(fs.readFileSync(`${root}${line}-${day}.json`)))
    : JSON.parse(fs.readFileSync(`${root}${line}-trains.json`));
  const stations = JSON.parse(fs.readFileSync(`${root}${line}-stations.json`));
  const asset = JSON.parse(fs.readFileSync(`assets/data/alighting_timer/toei_${line.toLowerCase()}.json`));
  const codes = new Map(stations.map(s => [s['owl:sameAs'], s['odpt:stationCode']]));
  function signature(service, stops) {
    let previous = -1;
    const time = value => {
      let minutes = typeof value === 'number' ? value % 1440 : value.split(':').reduce((h, m) => 60 * +h + +m);
      while (minutes < previous) minutes += 1440;
      previous = minutes;
      return minutes;
    };
    return service + '|' + stops.map((s, i) => {
      const parts = [];
      if (i !== 0) parts.push(`a${time(s.arrival)}`);
      if (i !== stops.length - 1) parts.push(`d${time(s.departure)}`);
      return `${s.code}:${parts.join(',')}`;
    }).join('|');
  }
  const expected = new Map();
  for (const train of trains) {
    const calendar = train['odpt:calendar'];
    assert.ok(['odpt.Calendar:Weekday', 'odpt.Calendar:SaturdayHoliday'].includes(calendar));
    const stops = train['odpt:trainTimetableObject'].map(s => ({
      code: codes.get(s['odpt:departureStation'] ?? s['odpt:arrivalStation']),
      arrival: s['odpt:arrivalTime'], departure: s['odpt:departureTime'],
    }));
    assert.ok(stops.every(s => s.code));
    const sig = signature(calendar.endsWith(':Weekday') ? '0' : '1', stops);
    expected.set(sig, (expected.get(sig) ?? 0) + 1);
  }
  for (const trip of asset.trips) {
    const stops = trip[6].flatMap((index, n) => trip[5][3 * n + 2] === 0 ? [] : [{
      code: asset.stations[index][0], arrival: trip[5][3 * n], departure: trip[5][3 * n + 1],
    }]);
    const sig = signature(trip[1], stops);
    assert.ok(expected.get(sig) > 0, `No JSON match for ${line} ${trip[0]}`);
    expected.set(sig, expected.get(sig) - 1);
  }
  assert.equal(asset.trips.length, trains.length);
  assert.ok([...expected.values()].every(n => n === 0));
  console.log(`${line}: ${asset.stations.length} stations, ${trains.length}/${asset.trips.length} trips matched (service, stop order, arrival/departure; midnight normalized).`);
}
