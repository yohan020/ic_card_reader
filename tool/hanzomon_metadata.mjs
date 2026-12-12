// Public provenance only. Never include timetable rows, keys or tokenized URLs.
export function publicMetadata(model) {
  if (model.route !== 'TokyoMetro.Hanzomon' || !/^\d{4}-\d\d-\d\dT.*Z$/.test(model.fetchedAt)
      || !Number.isFinite(Date.parse(model.fetchedAt)) || !/^[a-f0-9]{64}$/.test(model.sourceSha256)
      || !/^\d+$/.test(model.version)) throw new Error('Invalid provenance');
  const date = value => {
    if (!/^\d{8}$/.test(String(value))) throw new Error('Invalid feed date');
    const s = String(value); return `${s.slice(0,4)}-${s.slice(4,6)}-${s.slice(6)}`;
  };
  return { fetchedAt: model.fetchedAt,
    retrievedJst: new Date(Date.parse(model.fetchedAt) + 9*3600e3).toISOString().slice(0,19).replace('T',' ') + ' JST',
    version: model.version, sourceSha256: model.sourceSha256,
    validFrom: date(model.from), validThrough: date(model.to) };
}
export function renderMetadataDart(m) {
  return '// GENERATED provenance only. Run tool/protect_hanzomon_timetable.mjs.\n' +
    `const hanzomonRetrievedAtJst = '${m.retrievedJst}';\n` +
    `const hanzomonFeedVersion = '${m.version}';\n` +
    `const hanzomonValidFrom = '${m.validFrom}';\n` +
    `const hanzomonValidThrough = '${m.validThrough}';\n` +
    `const hanzomonSourceSha256 =\n    '${m.sourceSha256}';\n`;
}
export function renderNotice(template, m) {
  const replacements = [
    [/^Retrieved: .+$/m, `Retrieved: ${m.fetchedAt} (${m.retrievedJst})`],
    [/^Feed version: .+$/m, `Feed version: ${m.version}; coverage: ${m.validFrom} through ${m.validThrough}.`],
    [/^Source GTFS SHA-256: .+$/m, `Source GTFS SHA-256: ${m.sourceSha256}`],
  ];
  let result = template.replace(/\r\n/g, '\n');
  for (const [pattern, value] of replacements) {
    if (!pattern.test(result)) throw new Error('Missing NOTICE metadata field');
    result = result.replace(pattern, value);
  }
  return result;
}
