part of 'catalog.dart';

/// Curated passenger boundaries, not a name-based union of entire legal lines.
/// Selecting a name only reuses an already eligible station ID from these
/// source lines. It never creates a station or makes an excluded stop eligible.
class _PassengerLineSpec {
  const _PassengerLineSpec(
    this.id,
    this.japanese,
    this.korean,
    this.english,
    this.sources, {
    this.names,
    this.except = const [],
    this.keep = const [],
    this.companySection = false,
  });
  final String id, japanese, korean, english;
  final List<String> sources;
  final String? names;
  final List<String> except;
  final bool companySection;

  /// Junctions that also belong to the remaining conventional legal service.
  final List<String> keep;
}

// Sources and editorial boundaries: docs/research/station-stamps-2026-11-15/
// guidance-name-full-audit/PASSENGER_LINES.md. Space-separated Japanese names
// are selectors within the listed legal source IDs, never identity keys.
const _passengerLineSpecs = <_PassengerLineSpec>[
  _PassengerLineSpec(
    'service:iyotetsu:takahama-yokogawara',
    '高浜・横河原線',
    '다카하마·요코가와라선',
    'Takahama/Yokogawara Line',
    ['N02-c49fda2d22bf', 'N02-450b79021638'],
  ),
  _PassengerLineSpec(
    'service:jr-east:yokohama-negishi',
    '横浜線・根岸線',
    '요코하마·네기시선',
    'Yokohama/Negishi Line',
    ['N02-854ec43f83c9', 'N02-d025842777bc', 'N02-0bf1e28791c8'],
    names:
        '八王子 片倉 八王子みなみ野 相原 橋本 相模原 矢部 淵野辺 古淵 町田 成瀬 長津田 十日市場 中山 鴨居 小机 新横浜 菊名 大口 東神奈川 横浜 桜木町 関内 石川町 山手 根岸 磯子 新杉田 洋光台 港南台 本郷台 大船',
  ),
  _PassengerLineSpec(
    'service:sendai-airport:access',
    '仙台空港アクセス線',
    '센다이 공항 액세스선',
    'Sendai Airport Access Line',
    ['N02-09959199c58f'],
    names: '仙台 長町 太子堂 南仙台 名取 杜せきのした 美田園 仙台空港',
    companySection: true,
  ),
  _PassengerLineSpec(
    'service:jr-east:sendai-airport-access',
    '仙台空港アクセス線',
    '센다이 공항 액세스선',
    'Sendai Airport Access Line',
    ['N02-d3feb465e77f'],
    names: '仙台 長町 太子堂 南仙台 名取 杜せきのした 美田園 仙台空港',
    keep: ['仙台', '長町', '太子堂', '南仙台', '名取'],
    companySection: true,
  ),
  _PassengerLineSpec('service:yokohama:blue', 'ブルーライン', '블루라인', 'Blue Line', [
    'N02-ff0abe0c422d',
    'N02-83ad98b16f29',
  ]),
  _PassengerLineSpec('service:nagoya:meijo', '名城線', '메이조선', 'Meijo Line', [
    'N02-94c663d91b6f',
    'N02-6c8ebd30c50b',
  ]),
  _PassengerLineSpec(
    'service:kobe:seishin-yamate',
    '西神・山手線',
    '세이신·야마테선',
    'Seishin-Yamate Line',
    ['N02-d06a3d68155f', 'N02-7cd6639d2330', 'N02-a70e9b3dfbe0'],
  ),
  _PassengerLineSpec(
    'service:metro:marunouchi',
    '丸ノ内線',
    '마루노우치선',
    'Marunouchi Line',
    ['N02-3a36fa456135', 'N02-02bee905eeb5'],
  ),
  _PassengerLineSpec(
    'service:fujikyu',
    '富士急行線',
    '후지큐코선',
    'Fujikyu Railway Line',
    ['N02-b86fe76144b2', 'N02-ba9ad16204b4'],
  ),
  _PassengerLineSpec(
    'service:jr-east:saikyo',
    '埼京線',
    '사이쿄선',
    'Saikyo Line',
    ['yamanote', 'N02-e1e8685eb855', 'N02-d3feb465e77f'],
    names:
        '大崎 恵比寿 渋谷 新宿 池袋 板橋 十条 赤羽 北赤羽 浮間舟渡 戸田公園 戸田 北戸田 武蔵浦和 中浦和 南与野 与野本町 北与野 大宮',
    keep: [],
  ),
  _PassengerLineSpec(
    'service:jr-east:keihin-negishi',
    '京浜東北・根岸線',
    '게이힌도호쿠·네기시선',
    'Keihin-Tohoku/Negishi Line',
    ['N02-d3feb465e77f', 'N02-0bf1e28791c8', 'N02-d025842777bc'],
    names:
        '大宮 さいたま新都心 与野 北浦和 浦和 南浦和 蕨 西川口 川口 赤羽 東十条 王子 上中里 田端 西日暮里 日暮里 鶯谷 上野 御徒町 秋葉原 神田 東京 有楽町 新橋 浜松町 田町 高輪ゲートウェイ 品川 大井町 大森 蒲田 川崎 鶴見 新子安 東神奈川 横浜 桜木町 関内 石川町 山手 根岸 磯子 新杉田 洋光台 港南台 本郷台 大船',
    keep: [],
  ),
  _PassengerLineSpec(
    'service:jr-east:utsunomiya',
    '宇都宮線',
    '우쓰노미야선',
    'Utsunomiya Line',
    ['N02-d3feb465e77f'],
    names:
        '東京 上野 尾久 赤羽 浦和 さいたま新都心 大宮 土呂 東大宮 蓮田 白岡 新白岡 久喜 東鷲宮 栗橋 古河 野木 間々田 小山 小金井 自治医大 石橋 雀宮 宇都宮 岡本 宝積寺 氏家 蒲須坂 片岡 矢板 野崎 西那須野 那須塩原 黒磯',
    keep: ['黒磯'],
  ),
  _PassengerLineSpec(
    'service:jr-east:chuo-sobu-local',
    '中央・総武線各駅停車',
    '주오·소부선 각역정차',
    'Chuo-Sobu Line (Local)',
    ['N02-ec44e8d9995a', 'N02-e71b51d6f956', 'yamanote', 'N02-d3feb465e77f'],
    names:
        '三鷹 吉祥寺 西荻窪 荻窪 阿佐ケ谷 高円寺 中野 東中野 大久保 新宿 代々木 千駄ケ谷 信濃町 四ツ谷 市ケ谷 飯田橋 水道橋 御茶ノ水 秋葉原 浅草橋 両国 錦糸町 亀戸 平井 新小岩 小岩 市川 本八幡 下総中山 西船橋 船橋 東船橋 津田沼 幕張本郷 幕張 新検見川 稲毛 西千葉 千葉',
    keep: ['千葉'],
  ),
  _PassengerLineSpec(
    'service:jr-east:chuo-rapid',
    '中央線快速',
    '주오선 쾌속',
    'Chuo Line (Rapid)',
    ['N02-ec44e8d9995a', 'N02-d3feb465e77f'],
    names:
        '東京 神田 御茶ノ水 四ツ谷 新宿 中野 高円寺 阿佐ケ谷 荻窪 西荻窪 吉祥寺 三鷹 武蔵境 東小金井 武蔵小金井 国分寺 西国分寺 国立 立川 日野 豊田 八王子 西八王子 高尾 相模湖 藤野 上野原 四方津 梁川 鳥沢 猿橋 大月',
    keep: ['大月'],
  ),
  _PassengerLineSpec(
    'service:jr-east:sobu-rapid',
    '総武線快速',
    '소부선 쾌속',
    'Sobu Line (Rapid)',
    ['N02-e71b51d6f956', 'N02-d3feb465e77f'],
    names: '東京 新日本橋 馬喰町 錦糸町 新小岩 市川 船橋 津田沼 稲毛 千葉',
    keep: ['千葉'],
  ),
  _PassengerLineSpec(
    'service:jr-east:tokaido',
    '東海道線',
    '도카이도선',
    'Tokaido Line',
    ['N02-0bf1e28791c8', 'N02-d3feb465e77f'],
    names:
        '東京 新橋 品川 川崎 横浜 戸塚 大船 藤沢 辻堂 茅ケ崎 平塚 大磯 二宮 国府津 鴨宮 小田原 早川 根府川 真鶴 湯河原 熱海',
  ),
  _PassengerLineSpec(
    'service:jr-east:yokosuka',
    '横須賀線',
    '요코스카선',
    'Yokosuka Line',
    ['N02-5bda6f855f93', 'N02-0bf1e28791c8', 'N02-d3feb465e77f'],
    names:
        '東京 新橋 品川 西大井 武蔵小杉 新川崎 横浜 保土ケ谷 東戸塚 戸塚 大船 北鎌倉 鎌倉 逗子 東逗子 田浦 横須賀 衣笠 久里浜',
  ),
  _PassengerLineSpec(
    'service:jr-east:kawagoe-hachiko',
    '川越線・八高線',
    '가와고에·하치코선',
    'Kawagoe/Hachiko Line',
    ['N02-e358f4ee5e56', 'N02-188c7bf123d9'],
    names: '川越 西川越 的場 笠幡 武蔵高萩 高麗川 東飯能 金子 箱根ケ崎 東福生 拝島 小宮 北八王子 八王子',
    keep: ['川越', '高麗川'],
  ),
  _PassengerLineSpec(
    'service:jr-east:yamagata',
    '山形線',
    '야마가타선',
    'Yamagata Line',
    ['N02-f69d224e2a6e'],
    names:
        '福島 笹木野 庭坂 板谷 峠 大沢 関根 米沢 置賜 高畠 赤湯 中川 羽前中山 かみのやま温泉 茂吉記念館前 蔵王 山形 北山形 羽前千歳 南出羽 漆山 高擶 天童南 天童 乱川 神町 さくらんぼ東根 東根 村山 袖崎 大石田 北大石田 芦沢 舟形 新庄',
    keep: ['新庄'],
  ),
  _PassengerLineSpec(
    'service:jr-east:joban-local',
    '常磐線各駅停車',
    '조반선 각역정차',
    'Joban Line (Local)',
    ['N02-145aa818ab23'],
    names: '綾瀬 亀有 金町 松戸 北松戸 馬橋 新松戸 北小金 南柏 柏 北柏 我孫子 天王台 取手',
    keep: ['松戸', '柏', '我孫子', '天王台', '取手'],
  ),
  _PassengerLineSpec(
    'service:tobu:skytree',
    '東武スカイツリーライン',
    '도부 스카이트리라인',
    'Tobu Skytree Line',
    ['N02-c283c681a534'],
    names:
        '浅草 とうきょうスカイツリー 押上 曳舟 東向島 鐘ケ淵 堀切 牛田 北千住 小菅 五反野 梅島 西新井 竹ノ塚 谷塚 草加 獨協大学前 新田 蒲生 新越谷 越谷 北越谷 大袋 せんげん台 武里 一ノ割 春日部 北春日部 姫宮 東武動物公園',
    keep: ['東武動物公園'],
  ),
  _PassengerLineSpec(
    'service:keio:new',
    '京王新線',
    '게이오 신선',
    'Keio New Line',
    ['N02-fdb41aa36a88'],
    names: '新宿 初台 幡ケ谷 笹塚',
    keep: ['新宿', '笹塚'],
  ),
  _PassengerLineSpec(
    'service:jr-west:biwako',
    '琵琶湖線',
    '비와코선',
    'Biwako Line',
    ['N02-7d3c2bfb0bf9', 'N02-61455f235800'],
    names:
        '京都 山科 大津 膳所 石山 瀬田 南草津 草津 栗東 守山 野洲 篠原 近江八幡 安土 能登川 稲枝 河瀬 南彦根 彦根 米原 坂田 田村 長浜',
    keep: ['長浜'],
  ),
  _PassengerLineSpec(
    'service:jr-west:kyoto',
    'JR京都線',
    'JR 교토선',
    'JR Kyoto Line',
    ['N02-7d3c2bfb0bf9'],
    names: '京都 西大路 桂川 向日町 長岡京 山崎 島本 高槻 摂津富田 JR総持寺 茨木 千里丘 岸辺 吹田 東淀川 新大阪 大阪',
  ),
  _PassengerLineSpec(
    'service:jr-west:kobe',
    'JR神戸線',
    'JR 고베선',
    'JR Kobe Line',
    ['N02-7d3c2bfb0bf9', 'N02-61e0ae353c4e'],
    names:
        '大阪 塚本 尼崎 立花 甲子園口 西宮 さくら夙川 芦屋 甲南山手 摂津本山 住吉 六甲道 摩耶 灘 三ノ宮 元町 神戸 兵庫 新長田 鷹取 須磨海浜公園 須磨 塩屋 垂水 舞子 朝霧 明石 西明石 大久保 魚住 土山 東加古川 加古川 宝殿 曽根 ひめじ別所 御着 東姫路 姫路',
    keep: ['姫路'],
  ),
  _PassengerLineSpec(
    'service:jr-west:takarazuka',
    'JR宝塚線',
    'JR 다카라즈카선',
    'JR Takarazuka Line',
    ['N02-7d3c2bfb0bf9', 'N02-3b256bc63f58'],
    names:
        '大阪 塚本 尼崎 塚口 猪名寺 伊丹 北伊丹 川西池田 中山寺 宝塚 生瀬 西宮名塩 武田尾 道場 三田 新三田 広野 相野 藍本 草野 古市 南矢代 篠山口',
    keep: ['篠山口'],
  ),
  _PassengerLineSpec(
    'service:jr-west:sagano',
    '嵯峨野線',
    '사가노선',
    'Sagano Line',
    ['N02-83e489d45eb0', 'N02-7d3c2bfb0bf9'],
    names: '京都 梅小路京都西 丹波口 二条 円町 花園 太秦 嵯峨嵐山 保津峡 馬堀 亀岡 並河 千代川 八木 吉富 園部',
    keep: ['園部'],
  ),
  _PassengerLineSpec(
    'service:jr-west:yamatoji',
    '大和路線',
    '야마토지선',
    'Yamatoji Line',
    ['N02-c301b4fe0414'],
    names:
        '加茂 木津 平城山 奈良 郡山 大和小泉 法隆寺 王寺 三郷 河内堅上 高井田 柏原 志紀 八尾 久宝寺 加美 平野 東部市場前 天王寺 新今宮 今宮 JR難波',
    keep: ['加茂'],
  ),
  _PassengerLineSpec(
    'service:jr-west:kinokuni',
    'きのくに線',
    '기노쿠니선',
    'Kinokuni Line',
    ['N02-9b946b3fd395'],
    except: ['紀和', '和歌山市'],
    keep: ['和歌山'],
  ),
  _PassengerLineSpec(
    'service:jr-west:wadamisaki',
    '和田岬線',
    '와다미사키선',
    'Wadamisaki Line',
    ['N02-61e0ae353c4e'],
    names: '兵庫 和田岬',
  ),
  _PassengerLineSpec(
    'service:jr-west:seto',
    '瀬戸大橋線',
    '세토대교선',
    'Seto-Ohashi Line',
    ['N02-8afef98ff588', 'N02-b22872cc676a'],
    names: '岡山 大元 備前西市 妹尾 備中箕島 早島 久々原 茶屋町 植松 木見 上の町 児島',
    keep: ['茶屋町'],
  ),
  _PassengerLineSpec(
    'service:jr-shikoku:seto',
    '瀬戸大橋線',
    '세토대교선',
    'Seto-Ohashi Line',
    ['N02-89706a3df03d', 'N02-96f788c4d11b'],
    names: '児島 宇多津 坂出 八十場 鴨川 讃岐府中 国分 端岡 鬼無 香西 高松',
    companySection: true,
    keep: ['宇多津'],
  ),
  _PassengerLineSpec(
    'service:jr-kyushu:fukuhoku-yutaka',
    '福北ゆたか線',
    '후쿠호쿠유타카선',
    'Fukuhoku Yutaka Line',
    ['N02-786d5a03be32', 'N02-3ea953001eff', 'N02-fedf31646855'],
    names:
        '黒崎 陣原 折尾 東水巻 中間 筑前垣生 鞍手 筑前植木 新入 直方 勝野 小竹 鯰田 浦田 新飯塚 飯塚 天道 桂川 筑前大分 九郎原 城戸南蔵院前 筑前山手 篠栗 門松 長者原 原町 柚須 吉塚 博多',
    keep: ['黒崎', '陣原', '折尾', '吉塚', '博多'],
  ),
  _PassengerLineSpec(
    'service:jr-kyushu:wakamatsu',
    '若松線',
    '와카마쓰선',
    'Wakamatsu Line',
    ['N02-3ea953001eff'],
    names: '若松 藤ノ木 奥洞海 二島 本城 折尾',
  ),
  _PassengerLineSpec(
    'service:jr-kyushu:haruda',
    '原田線',
    '하루다선',
    'Haruda Line',
    ['N02-3ea953001eff'],
    names: '桂川 上穂波 筑前内野 筑前山家 原田',
  ),
  _PassengerLineSpec(
    'service:jr-hokkaido:hanasaki',
    '花咲線',
    '하나사키선',
    'Hanasaki Line',
    ['N02-fa746c6661ed'],
    names: '釧路 東釧路 武佐 別保 上尾幌 尾幌 門静 厚岸 茶内 浜中 姉別 厚床 別当賀 落石 昆布盛 西和田 東根室 根室',
    keep: ['釧路'],
  ),
  _PassengerLineSpec(
    'service:jr-shikoku:aiaru',
    '愛ある伊予灘線',
    '아이아루 이요나다선',
    'Ai-Aru Iyonada Line',
    ['N02-96f788c4d11b'],
    names: '向井原 高野川 伊予上灘 下灘 串 喜多灘 伊予長浜 伊予出石 伊予白滝 八多喜 春賀 五郎 伊予大洲',
    keep: ['向井原', '伊予大洲'],
  ),
  _PassengerLineSpec(
    'service:jr-east:banetsu-west-romantic',
    '森と水とロマンの鉄道',
    '숲과 물과 로망의 철도',
    'Mori to Mizu to Roman no Tetsudo',
    ['N02-1990a4173351'],
    names:
        '新津 東新津 新関 北五泉 五泉 猿和田 馬下 咲花 東下条 五十島 三川 津川 鹿瀬 日出谷 豊実 徳沢 上野尻 野沢 尾登 荻野 山都 喜多方 会津豊川 姥堂 塩川 笈川 堂島 会津若松',
    keep: ['会津若松'],
  ),
];

String _passengerNameKey(String name) => name.replaceAll('ヶ', 'ケ');

// Passenger scope, not the geographic union of whole legal source lines.
const passengerStampLineRegions = <String, List<String>>{
  'service:iyotetsu:takahama-yokogawara': ['shikoku'],
  'service:jr-east:yokohama-negishi': ['kanto'],
  'service:sendai-airport:access': ['tohoku'],
  'service:jr-east:sendai-airport-access': ['tohoku'],
  'service:yokohama:blue': ['kanto'],
  'service:nagoya:meijo': ['chubu'],
  'service:kobe:seishin-yamate': ['kansai'],
  'service:metro:marunouchi': ['kanto'],
  'service:fujikyu': ['chubu'],
  'service:jr-east:saikyo': ['kanto'],
  'service:jr-east:keihin-negishi': ['kanto'],
  'service:jr-east:utsunomiya': ['kanto'],
  'service:jr-east:chuo-sobu-local': ['kanto'],
  'service:jr-east:chuo-rapid': ['kanto'],
  'service:jr-east:sobu-rapid': ['kanto'],
  'service:jr-east:tokaido': ['kanto'],
  'service:jr-east:yokosuka': ['kanto'],
  'service:jr-east:kawagoe-hachiko': ['kanto'],
  'service:jr-east:yamagata': ['tohoku'],
  'service:jr-east:joban-local': ['kanto'],
  'service:tobu:skytree': ['kanto'],
  'service:keio:new': ['kanto'],
  'service:jr-west:biwako': ['kansai'],
  'service:jr-west:kyoto': ['kansai'],
  'service:jr-west:kobe': ['kansai'],
  'service:jr-west:takarazuka': ['kansai'],
  'service:jr-west:sagano': ['kansai'],
  'service:jr-west:yamatoji': ['kansai'],
  'service:jr-west:kinokuni': ['kansai'],
  'service:jr-west:wadamisaki': ['kansai'],
  'service:jr-west:seto': ['chugoku'],
  'service:jr-shikoku:seto': ['shikoku'],
  'service:jr-kyushu:fukuhoku-yutaka': ['kyushu'],
  'service:jr-kyushu:wakamatsu': ['kyushu'],
  'service:jr-kyushu:haruda': ['kyushu'],
  'service:jr-east:banetsu-west-romantic': ['tohoku', 'chubu'],
  'service:jr-hokkaido:hanasaki': ['hokkaido'],
  'service:jr-shikoku:aiaru': ['shikoku'],
};

StampLine _passengerCopy(
  StampLine base, {
  String? id,
  String? japanese,
  String? korean,
  String? english,
  List<StampStation>? stations,
  List<StampStation>? excluded,
  List<String>? sources,
  List<String>? regions,
  bool? partial,
}) => StampLine(
  id: id ?? base.id,
  japanese: japanese ?? base.japanese,
  korean: korean ?? base.korean,
  english: english ?? base.english,
  operator: base.operator,
  operatorKorean: base.operatorKorean,
  operatorEnglish: base.operatorEnglish,
  regions: regions ?? base.regions,
  stations: List.unmodifiable(stations ?? base.stations),
  excludedStations: List.unmodifiable(excluded ?? base.excludedStations),
  sourceLineIds: List.unmodifiable(sources ?? [base.id]),
  source: base.source,
  partial: partial ?? base.partial,
  orderVerified: false,
);

List<StampLine> _buildPassengerStampLines(List<StampLine> raw) {
  final byId = {for (final line in raw) line.id: line};
  final assigned = <String, Set<String>>{};
  final keep = <String, Set<String>>{};
  final services = <StampLine>[];
  for (final spec in _passengerLineSpecs) {
    final bases = spec.sources.map((id) => byId[id]!).toList();
    if (bases.map((l) => l.operator).toSet().length != 1) {
      throw StateError('A stamp service must not merge operators: ${spec.id}');
    }
    final names = spec.names?.split(' ').map(_passengerNameKey).toSet();
    final except = spec.except.map(_passengerNameKey).toSet();
    bool selects(StampStation s) =>
        !except.contains(_passengerNameKey(s.japanese)) &&
        (names == null || names.contains(_passengerNameKey(s.japanese)));
    final stations = {
      for (final l in bases)
        for (final s in l.stations.where(selects)) s.id: s,
    };
    // A known alias outside the IC-capable target set must not create an empty
    // or fake completed collection line (e.g. Hanasaki, coastal Yosan section).
    if (stations.isEmpty) continue;
    final excluded = {
      for (final l in bases)
        for (final s in l.excludedStations.where(selects))
          if (!stations.containsKey(s.id)) s.id: s,
    };
    for (final base in bases) {
      (assigned[base.id] ??= {}).addAll(stations.keys);
      (keep[base.id] ??= {}).addAll(spec.keep.map(_passengerNameKey));
    }
    // Final display order is supplied by the reviewed station-order catalog.
    final selected = stations.values.toList();
    services.add(
      _passengerCopy(
        bases.first,
        id: spec.id,
        japanese: spec.japanese,
        korean: spec.korean,
        english: spec.english,
        stations: selected,
        excluded: excluded.values.toList(),
        sources: spec.sources,
        regions: passengerStampLineRegions[spec.id]!,
        partial:
            spec.companySection ||
            excluded.isNotEmpty ||
            (names != null &&
                names
                    .difference(
                      selected
                          .map((s) => _passengerNameKey(s.japanese))
                          .toSet(),
                    )
                    .isNotEmpty) ||
            (names == null && bases.any((l) => l.partial)),
      ),
    );
  }
  final result = <StampLine>[];
  for (final base in raw) {
    // The curated Yamanote service is already a passenger line, not the legal
    // freight/through-service portions used by Saikyo. Preserve all 30 stops.
    if (base.id == 'yamanote') {
      result.add(base);
      continue;
    }
    final used = assigned[base.id];
    final remaining = used == null
        ? base.stations
        : base.stations
              .where(
                (s) =>
                    !used.contains(s.id) ||
                    (keep[base.id]?.contains(_passengerNameKey(s.japanese)) ??
                        false),
              )
              .toList();
    if (remaining.isEmpty) continue;
    if (used != null &&
        remaining.every(
          (s) => services.any(
            (l) =>
                l.operator == base.operator &&
                l.stations.any((t) => t.id == s.id),
          ),
        )) {
      continue;
    }
    var line = used == null ? base : _passengerCopy(base, stations: remaining);
    // Whole-route nicknames become the actual title, not "formal (nickname)".
    // A partial nickname may never rename a leftover conventional segment.
    if (used == null) {
      final aliases =
          (stampGuidanceNames[base.id] ?? const <StampGuidanceName>[]).where(
            (n) => n.isAlias,
          );
      if (aliases.isNotEmpty) {
        final name = aliases.first;
        // A recognized abbreviation need not displace an already established
        // passenger name (Tsukuba Express -> TX would be less informative).
        final abbreviation = RegExp(r'^[A-Z0-9]+$').hasMatch(name.japanese);
        line = _passengerCopy(
          base,
          japanese: abbreviation ? base.japanese : name.japanese,
          korean: abbreviation ? base.korean : name.korean,
          english: abbreviation ? base.english : name.english,
        );
      }
    }
    result.add(line);
  }
  result.addAll(services);
  // Some technical junction remnants (e.g. Fukushima on the legal Tokaido
  // freight branch) are already a complete target of another passenger line.
  // Do not leave a one-stop pseudo-line behind just to preserve a legal ID.
  final references = <String, int>{};
  String key(StampLine line, StampStation station) =>
      '${line.operator}|${station.id}';
  for (final line in result) {
    for (final station in line.stations) {
      references.update(key(line, station), (n) => n + 1, ifAbsent: () => 1);
    }
  }
  final retained = <StampLine>[];
  for (final line in result) {
    final redundant =
        line.id != 'yamanote' &&
        assigned.containsKey(line.id) &&
        line.stations.every((s) => references[key(line, s)]! > 1);
    if (redundant) {
      for (final station in line.stations) {
        references.update(key(line, station), (n) => n - 1);
      }
    } else {
      retained.add(line);
    }
  }
  return retained;
}
