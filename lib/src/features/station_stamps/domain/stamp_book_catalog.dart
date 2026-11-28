import 'station_stamp_session.dart';

part 'stamp_book_chuo_sobu.g.dart';
part 'stamp_book_fukuoka_airport.g.dart';
part 'stamp_book_fukuoka_nanakuma.g.dart';
part 'stamp_book_keisei_airport.dart';
part 'stamp_book_meitetsu_airport.dart';
part 'stamp_book_meitetsu_nagoya_main.g.dart';
part 'stamp_book_midosuji.g.dart';
part 'stamp_book_nagoya_higashiyama.g.dart';
part 'stamp_book_nankai_airport.dart';
part 'stamp_book_jr_kansai_airport.dart';
part 'stamp_book_jr_hokkaido_airport.dart';
part 'stamp_book_narita_express.dart';
part 'stamp_book_osaka_loop.g.dart';

String stampBookOperatorJapanese(StampLine line) => switch (line.operator) {
  '東日本旅客鉄道' => 'JR東日本',
  '西日本旅客鉄道' => 'JR西日本',
  '北海道旅客鉄道' => 'JR北海道',
  '大阪市高速電気軌道' => 'Osaka Metro',
  '福岡市交通局' || '福岡市' => '福岡市地下鉄',
  '名古屋市交通局' || '名古屋市' => '名古屋市営地下鉄',
  _ => line.operator,
};

String stampBookRegionJapanese(String? region) => switch (region) {
  'hokkaido' => '北海道',
  'tohoku' => '東北',
  'kanto' => '関東',
  'chubu' => '中部',
  'kansai' => '関西',
  'chugoku' => '中国',
  'shikoku' => '四国',
  'kyushu' => '九州',
  'okinawa' => '沖縄',
  _ => '地域未分類',
};

/// Curated book scope, separate from the offline nationwide research archive.
/// These are existing eligible passenger line IDs, not new station identities.
// A small projection of the verified catalog: do not construct all national
// passenger lines merely to draw the home ticket or the illustrated book.
const chuoSobuBookLine = StampLine(
  id: 'service:jr-east:chuo-sobu-local',
  japanese: '中央・総武線各駅停車',
  korean: '주오·소부선 각역정차',
  english: 'Chuo-Sobu Line (Local)',
  operator: '東日本旅客鉄道',
  operatorKorean: 'JR동일본',
  operatorEnglish: 'JR East',
  regions: ['kanto'],
  stations: chuoSobuBookStations,
  source: 'https://timetables.jreast.co.jp/2611/timetable-v/659u1.html',
);
const midosujiBookLine = StampLine(
  id: 'N02-7693ee9aa33e',
  japanese: '御堂筋線',
  korean: '미도스지선',
  english: 'Midosuji Line',
  operator: '大阪市高速電気軌道',
  operatorKorean: '오사카 메트로',
  operatorEnglish: 'Osaka Metro',
  regions: ['kansai'],
  stations: midosujiBookStations,
  source: 'https://subway.osakametro.co.jp/station_guide/index.php',
);
const osakaLoopBookLine = StampLine(
  id: 'N02-239d98587238',
  japanese: '大阪環状線',
  korean: '오사카 순환선',
  english: 'Osaka Loop Line',
  operator: '西日本旅客鉄道',
  operatorKorean: 'JR 서일본',
  operatorEnglish: 'JR West',
  regions: ['kansai'],
  stations: osakaLoopBookStations,
  source: 'https://www.westjr.co.jp/global/en/timetable/pdf/ubn_en.pdf',
);
const fukuokaAirportBookLine = StampLine(
  id: 'N02-26b7e86bee05',
  japanese: '空港線',
  korean: '공항선',
  english: 'Airport Line',
  operator: '福岡市交通局',
  operatorKorean: '후쿠오카시 지하철',
  operatorEnglish: 'Fukuoka City Subway',
  regions: ['kyushu'],
  stations: fukuokaAirportBookStations,
  source: 'https://subway.city.fukuoka.lg.jp/schedule/',
);
const fukuokaNanakumaBookLine = StampLine(
  id: 'N02-5a6263f34a45',
  japanese: '七隈線',
  korean: '나나쿠마선',
  english: 'Nanakuma Line',
  operator: '福岡市交通局',
  operatorKorean: '후쿠오카시 지하철',
  operatorEnglish: 'Fukuoka City Subway',
  regions: ['kyushu'],
  stations: fukuokaNanakumaBookStations,
  source: 'https://subway.city.fukuoka.lg.jp/schedule/',
);
const nagoyaHigashiyamaBookLine = StampLine(
  id: 'N02-a7ae64bea01e',
  japanese: '東山線',
  korean: '히가시야마선',
  english: 'Higashiyama Line',
  operator: '名古屋市交通局',
  operatorKorean: '나고야시 지하철',
  operatorEnglish: 'Nagoya Municipal Subway',
  regions: ['chubu'],
  stations: nagoyaHigashiyamaBookStations,
  source:
      'https://www.kotsu.city.nagoya.jp/rp/Jassets/pdf/subway/rosenzu/subwaymap.pdf',
);
const meitetsuNagoyaMainBookLine = StampLine(
  id: 'N02-b4a8abf8ee4a',
  japanese: '名古屋本線',
  korean: '나고야 본선',
  english: 'Nagoya Main Line',
  operator: '名古屋鉄道',
  operatorKorean: '메이테쓰',
  operatorEnglish: 'Meitetsu',
  regions: ['chubu'],
  stations: meitetsuNagoyaMainBookStations,
  source: 'https://www.meitetsu.co.jp/train/station_info/line01/',
);
final stampBookLines = List<StampLine>.unmodifiable([
  yamanoteStampLine,
  chuoSobuBookLine,
  naritaExpressBookLine,
  keiseiAirportBookLine,
  midosujiBookLine,
  osakaLoopBookLine,
  jrKansaiAirportBookLine,
  jrHokkaidoAirportBookLine,
  nankaiAirportBookLine,
  fukuokaAirportBookLine,
  fukuokaNanakumaBookLine,
  nagoyaHigashiyamaBookLine,
  meitetsuNagoyaMainBookLine,
  meitetsuAirportBookLine,
]);

String stampBookOperatorKorean(StampLine line) =>
    line.operator == yamanoteStampLine.operator
    ? 'JR 동일본'
    : line.operatorKorean;

final stampBookStations = List<StampStation>.unmodifiable(
  {
    for (final line in stampBookLines)
      for (final station in line.stations) station.id: station,
  }.values,
);
final stampBookStationIds = Set<String>.unmodifiable(
  stampBookStations.map((station) => station.id),
);

/// Infer a region only when the book's line metadata narrows it to one.
/// A shared station still has one entry; an unresolved one goes in Other.
final stampBookRegionByStationId = Map<String, String>.unmodifiable(() {
  final possible = <String, Set<String>>{};
  for (final line in stampBookLines.where((line) => line.regions.isNotEmpty)) {
    final regions = line.regions.toSet();
    for (final station in line.stations) {
      possible.update(
        station.id,
        (known) => known.intersection(regions),
        ifAbsent: () => regions,
      );
    }
  }
  return {
    for (final entry in possible.entries)
      if (entry.value.length == 1) entry.key: entry.value.single,
  };
}());

int stampBookCollectedCount(StationStampSession session) =>
    stampBookStationIds.where(session.collected.contains).length;
int stampBookCompletedCount(StationStampSession session) =>
    stampBookLines.where(session.completeFor).length;

String stampBookLineKorean(StampLine line) =>
    line.id == chuoSobuBookLine.id ? '주오·소부선' : line.korean;
String stampBookLineEnglish(StampLine line) =>
    line.id == chuoSobuBookLine.id ? 'Chuo-Sobu Line' : line.english;

final chuoSobuBookArtByStation = {
  for (final art in chuoSobuBookArt) art.id: art,
};
final stampBookArtByStation = {
  ...chuoSobuBookArtByStation,
  for (final art in midosujiBookArt) art.id: art,
  for (final art in osakaLoopBookArt) art.id: art,
  for (final art in fukuokaAirportBookArt) art.id: art,
  for (final art in fukuokaNanakumaBookArt) art.id: art,
  for (final art in nagoyaHigashiyamaBookArt) art.id: art,
  for (final art in meitetsuNagoyaMainBookArt) art.id: art,
  for (final art in naritaExpressBookArt) art.id: art,
  for (final art in keiseiAirportBookArt) art.id: art,
  for (final art in meitetsuAirportBookArt) art.id: art,
  for (final art in nankaiAirportBookArt) art.id: art,
  for (final art in jrKansaiAirportBookArt) art.id: art,
  for (final art in jrHokkaidoAirportBookArt) art.id: art,
};

/// Display-only cleanup; station identity and the source catalog are unchanged.
String stampBookStationKorean(StampStation station) =>
    station.korean.replaceFirst(RegExp(r'\s+역\s*\([^)]*\)$'), '');
