// Historical 44-place seed builder. Use expand_coin_locker_catalog.mjs for the
// current app catalog; this script must not silently shrink it back to the seed.
if (!process.argv.includes('--historical-seed')) {
  throw new Error('Use node tool/expand_coin_locker_catalog.mjs (--check for validation). Historical seed requires --historical-seed.');
}
// Curated link metadata only. Never downloads/reproduces source articles.
import fs from 'node:fs';
import assert from 'node:assert/strict';
const base = new URL('../', import.meta.url);
const research = JSON.parse(fs.readFileSync(new URL('docs/research/coin-locker-links-2026-11-03/inventory.json', base), 'utf8'));
const review = JSON.parse(fs.readFileSync(new URL('docs/research/coin-locker-links-2026-11-03/phase3-review.json', base), 'utf8'));
const reviewed = new Map(review.links.map(l => [l.url, l]));
const aliases = {
  osaka_umeda: ['오사카', '우메다', '大阪', '梅田', '大阪梅田'],
  namba: ['난바', '남바', '難波', 'なんば', '大阪難波', 'JR難波'],
  tenjin: ['텐진', '니시테츠후쿠오카', '天神', '天神南', '西鉄福岡'],
  arashiyama: ['아라시야마', '사가아라시야마', '嵐山', '嵯峨嵐山'],
  sapporo: ['삿포로', '札幌', 'さっぽろ'],
  nagoya: ['나고야', '메이테쓰나고야', '긴테쓰나고야', '名古屋', '名鉄名古屋', '近鉄名古屋'],
  narita_airport: ['나리타공항', '成田空港', '空港第2ビル'],
};
function label(s, l) {
  if (s.id === 'arashiyama') {
    if (l.url.includes('saga-')) return 'JR 사가아라시야마';
    if (l.url.includes('randen-')) return '란덴 아라시야마';
    if (l.url.includes('hankyu')) return '한큐 아라시야마';
    return '아라시야마 일대';
  }
  if (l.url.endsWith('/asakusa-toei-subway-station.php')) return '도에이 아사쿠사 · 이전 안내';
  if (l.url.endsWith('/nagoya-dome/')) return '오조네 · 돔 주변 관련 안내';
  return l.scope_reviewed.split(';')[0].replace('전 구역 망라 보장 아님', '일부 구역 안내');
}
const catalog = {
  schema: 1,
  reviewedOn: '2026-11-03',
  description: '지역·역·공항 및 외부 안내 URL. 시설 수·요금·빈자리 데이터가 아님.',
  places: research.stations.filter(s => s.sites.some(x => x.links.length)).map(s => ({
    id: s.id, region: s.prefecture, nameKo: s.name_ko, nameJa: s.name_ja, kind: s.node_kind,
    aliases: aliases[s.id] || [],
    sources: s.sites.filter(site => site.links.length).map(site => ({
      id: site.site_id,
      links: site.links.map(l => {
        const r = reviewed.get(l.url);
        assert.ok(r && l.phase3_verified, l.url);
        return {label: label(s, l), url: l.url, ...(r.warnings.length ? {
          caution: r.warnings[0].code === 'related_article_section_only'
            ? '역 전용 기사가 아닌 주변 기사예요. 이전 조사 정보가 포함되어 있어요.'
            : r.warnings[0].code === 'old_overlapping_article'
              ? '오래된 별도 안내예요. 다른 안내와 범위가 겹칠 수 있어요.'
              : '이전 조사 정보가 포함되어 있어요. 현재 배치·요금은 다를 수 있어요.',
        } : {})};
      }),
    })),
  })),
};
assert.equal(catalog.places.length, 44);
assert.equal(catalog.places.flatMap(p => p.sources.flatMap(s => s.links)).length, 104);
assert.equal(new Set(catalog.places.map(p => p.region)).size, 10);
const output = new URL('assets/data/coin_locker/catalog.json', base);
fs.mkdirSync(new URL('.', output), {recursive: true});
fs.writeFileSync(output, JSON.stringify(catalog, null, 2) + '\n');
console.log('44 places / 10 regions / 104 reviewed URLs generated. No article/image copying.');
