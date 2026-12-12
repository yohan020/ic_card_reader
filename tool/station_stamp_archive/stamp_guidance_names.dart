part of 'catalog.dart';

/// Presentation/search only. The researched catalog IDs and station sets stay
/// unchanged. Partial names and wider through-services are never full aliases.
class StampGuidanceName {
  const StampGuidanceName(
    this.japanese,
    this.korean,
    this.english,
    this.relation,
  );
  final String japanese, korean, english, relation;
  bool get isAlias =>
      relation == 'same_route' || relation == 'operator_service_brand';
  String label(bool englishMode) => englishMode ? english : korean;
}

extension StampGuidanceDisplay on StampLine {
  List<StampGuidanceName> get guidanceNames =>
      stampGuidanceNames[id] ?? const [];

  String guidanceTitle({required bool englishMode}) {
    final original = englishMode ? english : korean;
    if (sourceLineIds.isNotEmpty) return original;
    // Saikyo is the passenger service; this record is only its Akabane section.
    if (id == 'N02-e1e8685eb855') {
      return englishMode
          ? 'Saikyo Line (Akabane Line section)'
          : '사이쿄선 (아카바네선 구간)';
    }
    // Preserve the formal title and add only the first equivalent nickname.
    // Already-contained labels are not repeated (e.g. Gakuen-Toshi).
    for (final name in guidanceNames.where((n) => n.isAlias)) {
      if (japanese.contains(name.japanese)) continue;
      final alias = name.label(englishMode);
      if (original.toLowerCase().contains(alias.toLowerCase())) continue;
      return '$original ($alias)';
    }
    return original;
  }

  Iterable<String> get guidanceSearchTerms sync* {
    if (sourceLineIds.isNotEmpty) {
      for (final sourceId in sourceLineIds) {
        final source = rawStampLines.firstWhere((line) => line.id == sourceId);
        yield source.japanese;
        yield source.korean;
        yield source.english;
      }
    }
    for (final name in guidanceNames) {
      if (sourceLineIds.isNotEmpty && !name.isAlias) continue;
      yield name.japanese;
      yield name.korean;
      yield name.english;
    }
    yield guidanceTitle(englishMode: false);
    yield guidanceTitle(englishMode: true);
  }

  String guidanceContext({required bool englishMode}) {
    if (sourceLineIds.isNotEmpty) return '';
    final groups = <String, List<String>>{};
    for (final name in guidanceNames.where((n) => !n.isAlias)) {
      final type = name.relation == 'partial_route'
          ? (englishMode ? 'Part of this line' : '일부 구간 안내명')
          : (englishMode ? 'Related service' : '관련 운행계통');
      (groups[type] ??= []).add(name.label(englishMode));
    }
    if (groups.isEmpty) return '';
    return [
      for (final entry in groups.entries)
        '${entry.key}: ${entry.value.join(' · ')}',
      englishMode
          ? 'These names do not change the collection area. Only the target stations below count.'
          : '안내명과 관계없이 아래 대상 역 목록을 기준으로 수집해요.',
    ].join('\n');
  }
}

/// Confirmed relationships from guidance-names.json. Unresolved candidates are
/// deliberately omitted. Related services do not create or merge stamp lines.
const stampGuidanceNames = <String, List<StampGuidanceName>>{
  // Fresh full-audit additions: see guidance-name-full-audit/APPLICATION.md.
  'N02-4444e388b71e': [
    StampGuidanceName('南海線', '난카이선', 'Nankai Line', 'same_route'),
  ],
  'N02-c1b710b7c905': [
    StampGuidanceName('多摩モノレール', '다마 모노레일', 'Tama Monorail', 'same_route'),
  ],
  'N02-450b79021638': [
    StampGuidanceName(
      '高浜・横河原線',
      '다카하마·요코가와라선',
      'Takahama/Yokogawara Line',
      'multi_route_service',
    ),
  ],
  'N02-c49fda2d22bf': [
    StampGuidanceName(
      '高浜・横河原線',
      '다카하마·요코가와라선',
      'Takahama/Yokogawara Line',
      'multi_route_service',
    ),
  ],
  'N02-854ec43f83c9': [
    StampGuidanceName(
      '横浜線・根岸線',
      '요코하마·네기시선',
      'Yokohama/Negishi Line',
      'multi_route_service',
    ),
  ],
  'yamanote': [
    // 東日本旅客鉄道 / 山手線
    StampGuidanceName('埼京線', '사이쿄선', 'Saikyo Line', 'multi_route_service'),
  ],
  'N02-6981707b9268': [
    // 北九州高速鉄道 / 小倉線
    StampGuidanceName(
      '北九州モノレール',
      '기타큐슈 모노레일',
      'Kitakyushu Monorail',
      'same_route',
    ),
  ],
  'N02-15fab3d76441': [
    // 静岡鉄道 / 静岡清水線
    StampGuidanceName(
      '静鉄電車',
      '시즈테쓰 전철',
      'Shizutetsu Railway',
      'operator_service_brand',
    ),
  ],
  'N02-495ba786f77b': [
    // 東京臨海高速鉄道 / りんかい線
    StampGuidanceName('りんかい線', '린카이선', 'Rinkai Line', 'same_route'),
  ],
  'N02-d18121d6dd5b': [
    // 埼玉新都市交通 / 伊奈線
    StampGuidanceName('ニューシャトル', '뉴셔틀', 'New Shuttle', 'same_route'),
  ],
  'N02-ba9ad16204b4': [
    // 富士山麓電気鉄道 / 河口湖線
    StampGuidanceName(
      '富士急行線',
      '후지큐코선',
      'Fujikyu Railway Line',
      'multi_route_service',
    ),
  ],
  'N02-b86fe76144b2': [
    // 富士山麓電気鉄道 / 大月線
    StampGuidanceName(
      '富士急行線',
      '후지큐코선',
      'Fujikyu Railway Line',
      'multi_route_service',
    ),
  ],
  'N02-09959199c58f': [
    // 仙台空港鉄道 / 仙台空港線
    StampGuidanceName(
      '仙台空港アクセス線',
      '센다이 공항 액세스선',
      'Sendai Airport Access Line',
      'broader_service',
    ),
  ],
  'N02-9ad45af52fcf': [
    // 神戸新交通 / ポートアイランド線
    StampGuidanceName('ポートライナー', '포트라이너', 'Port Liner', 'same_route'),
  ],
  'N02-44ed6d801cdb': [
    // 神戸新交通 / 六甲アイランド線
    StampGuidanceName('六甲ライナー', '롯코라이너', 'Rokko Liner', 'same_route'),
  ],
  'N02-0df772d52413': [
    // 江ノ島電鉄 / 江ノ島電鉄線
    StampGuidanceName('江ノ電', '에노덴', 'Enoden', 'operator_service_brand'),
  ],
  'N02-5d7cc8df09ea': [
    // 小田急箱根 / 鉄道線
    StampGuidanceName(
      '箱根登山電車',
      '하코네 등산전차',
      'Hakone Tozan Railway',
      'same_route',
    ),
  ],
  'N02-fdb41aa36a88': [
    // 京王電鉄 / 京王線
    StampGuidanceName('京王新線', '게이오 신선', 'Keio New Line', 'partial_route'),
  ],
  'N02-62d30fb8a5fa': [
    // 京成電鉄 / 成田空港線
    StampGuidanceName(
      '成田スカイアクセス線',
      '나리타 스카이액세스선',
      'Narita Sky Access Line',
      'same_route',
    ),
    StampGuidanceName(
      '成田スカイアクセス',
      '나리타 스카이액세스',
      'Narita Sky Access',
      'same_route',
    ),
  ],
  'N02-e69a45336735': [
    // 埼玉高速鉄道 / 埼玉高速鉄道線
    StampGuidanceName(
      '埼玉スタジアム線',
      '사이타마 스타디움선',
      'Saitama Stadium Line',
      'same_route',
    ),
    StampGuidanceName('SR線', 'SR선', 'SR Line', 'same_route'),
  ],
  'N02-0f638b03bed8': [
    // 首都圏新都市鉄道 / つくばエクスプレス
    StampGuidanceName('TX', 'TX', 'TX', 'same_route'),
  ],
  'N02-4304ae389c09': [
    // 湘南モノレール / 江の島線
    StampGuidanceName('湘南モノレール', '쇼난 모노레일', 'Shonan Monorail', 'same_route'),
  ],
  'N02-43d92583b4a4': [
    // 西武鉄道 / 山口線
    StampGuidanceName('レオライナー', '레오라이너', 'Leo Liner', 'same_route'),
  ],
  'N02-02bee905eeb5': [
    // 東京地下鉄 / 丸ノ内線分岐線
    StampGuidanceName('丸ノ内線', '마루노우치선', 'Marunouchi Line', 'broader_service'),
  ],
  'N02-c283c681a534': [
    // 東武鉄道 / 伊勢崎線
    StampGuidanceName(
      '東武スカイツリーライン',
      '도부 스카이트리라인',
      'Tobu Skytree Line',
      'partial_route',
    ),
  ],
  'N02-780615662ca6': [
    // 東武鉄道 / 東上本線
    StampGuidanceName('東上線', '도조선', 'Tojo Line', 'same_route'),
  ],
  'N02-8ccbc308e721': [
    // 東武鉄道 / 野田線
    StampGuidanceName(
      '東武アーバンパークライン',
      '도부 어반파크라인',
      'Tobu Urban Park Line',
      'same_route',
    ),
  ],
  'N02-201aa79c64d5': [
    // ゆりかもめ / 東京臨海新交通臨海線
    StampGuidanceName('ゆりかもめ', '유리카모메', 'Yurikamome', 'same_route'),
  ],
  'N02-592938f92a21': [
    // 横浜高速鉄道 / みなとみらい21線
    StampGuidanceName('みなとみらい線', '미나토미라이선', 'Minatomirai Line', 'same_route'),
  ],
  'N02-ff0abe0c422d': [
    // 横浜市交通局 / ブルーライン（1号線）
    StampGuidanceName('ブルーライン', '블루라인', 'Blue Line', 'multi_route_service'),
  ],
  'N02-83ad98b16f29': [
    // 横浜市交通局 / ブルーライン（3号線）
    StampGuidanceName('ブルーライン', '블루라인', 'Blue Line', 'multi_route_service'),
  ],
  'N02-a09e8ed31d92': [
    // 横浜市交通局 / グリーンライン（4号線）
    StampGuidanceName('グリーンライン', '그린라인', 'Green Line', 'same_route'),
  ],
  'N02-f01fcb19d806': [
    // 横浜シーサイドライン / 金沢シーサイドライン
    StampGuidanceName('シーサイドライン', '시사이드라인', 'Seaside Line', 'same_route'),
  ],
  'N02-2f4cf4765d02': [
    // 愛知高速交通 / 東部丘陵線
    StampGuidanceName('リニモ', '리니모', 'Linimo', 'same_route'),
  ],
  'N02-94c663d91b6f': [
    // 名古屋市交通局 / 名城線
    StampGuidanceName('名城線', '메이조선', 'Meijo Line', 'multi_route_service'),
  ],
  'N02-6c8ebd30c50b': [
    // 名古屋市交通局 / 名城線
    StampGuidanceName('名城線', '메이조선', 'Meijo Line', 'multi_route_service'),
  ],
  'N02-acebba8b577e': [
    // 名古屋臨海高速鉄道 / あおなみ線
    StampGuidanceName('あおなみ線', '아오나미선', 'Aonami Line', 'same_route'),
  ],
  'N02-f08098631a8c': [
    // 大阪市高速電気軌道 / 南港ポートタウン線
    StampGuidanceName('ニュートラム', '뉴트램', 'New Tram', 'same_route'),
  ],
  'N02-d06a3d68155f': [
    // 神戸市交通局 / 山手線
    StampGuidanceName(
      '西神・山手線',
      '세이신·야마테선',
      'Seishin-Yamate Line',
      'multi_route_service',
    ),
  ],
  'N02-7cd6639d2330': [
    // 神戸市交通局 / 西神延伸線
    StampGuidanceName(
      '西神・山手線',
      '세이신·야마테선',
      'Seishin-Yamate Line',
      'multi_route_service',
    ),
  ],
  'N02-a70e9b3dfbe0': [
    // 神戸市交通局 / 西神線
    StampGuidanceName(
      '西神・山手線',
      '세이신·야마테선',
      'Seishin-Yamate Line',
      'multi_route_service',
    ),
  ],
  'N02-7fa80aafb2ab': [
    // 大阪モノレール / 彩都線
    StampGuidanceName('彩都線', '사이토선', 'Saito Line', 'same_route'),
  ],
  'N02-e84478f85f22': [
    // 大阪モノレール / 大阪モノレール線
    StampGuidanceName('本線', '본선', 'Main Line', 'same_route'),
  ],
  'N02-89706a3df03d': [
    // 四国旅客鉄道 / 本四備讃線
    StampGuidanceName(
      '瀬戸大橋線',
      '세토대교선',
      'Seto-Ohashi Line',
      'multi_route_service',
    ),
  ],
  'N02-96f788c4d11b': [
    // 四国旅客鉄道 / 予讃線
    StampGuidanceName(
      '瀬戸大橋線',
      '세토대교선',
      'Seto-Ohashi Line',
      'multi_route_service',
    ),
    StampGuidanceName(
      '愛ある伊予灘線',
      '아이아루 이요나다선',
      'Ai-Aru Iyonada Line',
      'partial_route',
    ),
  ],
  'N02-69f23f29e2da': [
    // 広島高速交通 / 広島新交通1号線
    StampGuidanceName('アストラムライン', '아스트램라인', 'Astram Line', 'same_route'),
  ],
  'N02-c0a7146570ed': [
    // 沖縄都市モノレール / 沖縄都市モノレール線
    StampGuidanceName('ゆいレール', '유이레일', 'Yui Rail', 'same_route'),
  ],
  'N02-52ee696912e7': [
    // 愛知環状鉄道 / 愛知環状鉄道線
    StampGuidanceName('愛環線', '아이칸선', 'Aikan Line', 'same_route'),
  ],
  'N02-818c86e1f2fd': [
    // 九州旅客鉄道 / 久大本線
    StampGuidanceName('ゆふ高原線', '유후고원선', 'Yufu Kogen Line', 'same_route'),
  ],
  'N02-786d5a03be32': [
    // 九州旅客鉄道 / 鹿児島本線
    StampGuidanceName(
      '福北ゆたか線',
      '후쿠호쿠유타카선',
      'Fukuhoku Yutaka Line',
      'multi_route_service',
    ),
  ],
  'N02-fedf31646855': [
    // 九州旅客鉄道 / 篠栗線
    StampGuidanceName(
      '福北ゆたか線',
      '후쿠호쿠유타카선',
      'Fukuhoku Yutaka Line',
      'multi_route_service',
    ),
  ],
  'N02-3ea953001eff': [
    // 九州旅客鉄道 / 筑豊本線
    StampGuidanceName(
      '福北ゆたか線',
      '후쿠호쿠유타카선',
      'Fukuhoku Yutaka Line',
      'multi_route_service',
    ),
    StampGuidanceName('原田線', '하루다선', 'Haruda Line', 'partial_route'),
    StampGuidanceName('若松線', '와카마쓰선', 'Wakamatsu Line', 'partial_route'),
  ],
  'N02-1ce87fd3b5fb': [
    // 九州旅客鉄道 / 豊肥本線
    StampGuidanceName('阿蘇高原線', '아소고원선', 'Aso Kogen Line', 'same_route'),
  ],
  'N02-fa746c6661ed': [
    // 北海道旅客鉄道 / 根室本線
    StampGuidanceName('花咲線', '하나사키선', 'Hanasaki Line', 'partial_route'),
  ],
  'N02-425eb8eaa9cd': [
    // 北海道旅客鉄道 / 学園都市線（札沼線）
    StampGuidanceName('学園都市線', '가쿠엔토시선', 'Gakuen-Toshi Line', 'same_route'),
  ],
  'N02-8afef98ff588': [
    // 西日本旅客鉄道 / 宇野線
    StampGuidanceName('宇野みなと線', '우노미나토선', 'Uno Minato Line', 'same_route'),
    StampGuidanceName(
      '瀬戸大橋線',
      '세토대교선',
      'Seto-Ohashi Line',
      'multi_route_service',
    ),
  ],
  'N02-c301b4fe0414': [
    // 西日本旅客鉄道 / 関西線
    StampGuidanceName('大和路線', '야마토지선', 'Yamatoji Line', 'partial_route'),
  ],
  'N02-9b946b3fd395': [
    // 西日本旅客鉄道 / 紀勢線
    StampGuidanceName('きのくに線', '기노쿠니선', 'Kinokuni Line', 'partial_route'),
  ],
  'N02-ad3e8feef1dc': [
    // 西日本旅客鉄道 / 吉備線
    StampGuidanceName('桃太郎線', '모모타로선', 'Momotaro Line', 'same_route'),
  ],
  'N02-71d9d8d9e70d': [
    // 西日本旅客鉄道 / 桜井線
    StampGuidanceName(
      '万葉まほろば線',
      '만요마호로바선',
      'Manyo Mahoroba Line',
      'same_route',
    ),
  ],
  'N02-a4b9174e60bc': [
    // 西日本旅客鉄道 / 桜島線
    StampGuidanceName('JRゆめ咲線', 'JR 유메사키선', 'JR Yumesaki Line', 'same_route'),
  ],
  'N02-83e489d45eb0': [
    // 西日本旅客鉄道 / 山陰線
    StampGuidanceName('嵯峨野線', '사가노선', 'Sagano Line', 'partial_route'),
  ],
  'N02-61e0ae353c4e': [
    // 西日本旅客鉄道 / 山陽線
    StampGuidanceName('JR神戸線', 'JR 고베선', 'JR Kobe Line', 'multi_route_service'),
  ],
  'N02-7d3c2bfb0bf9': [
    // 西日本旅客鉄道 / 東海道線
    StampGuidanceName('琵琶湖線', '비와코선', 'Biwako Line', 'multi_route_service'),
    StampGuidanceName('JR京都線', 'JR 교토선', 'JR Kyoto Line', 'partial_route'),
    StampGuidanceName('JR神戸線', 'JR 고베선', 'JR Kobe Line', 'multi_route_service'),
    StampGuidanceName(
      'JR宝塚線',
      'JR 다카라즈카선',
      'JR Takarazuka Line',
      'multi_route_service',
    ),
  ],
  'N02-3b256bc63f58': [
    // 西日本旅客鉄道 / 福知山線
    StampGuidanceName(
      'JR宝塚線',
      'JR 다카라즈카선',
      'JR Takarazuka Line',
      'multi_route_service',
    ),
  ],
  'N02-628137d54653': [
    // 西日本旅客鉄道 / 片町線
    StampGuidanceName('学研都市線', '갓켄토시선', 'Gakkentoshi Line', 'same_route'),
  ],
  'N02-61455f235800': [
    // 西日本旅客鉄道 / 北陸線
    StampGuidanceName('琵琶湖線', '비와코선', 'Biwako Line', 'multi_route_service'),
  ],
  'N02-b22872cc676a': [
    // 西日本旅客鉄道 / 本四備讃線
    StampGuidanceName(
      '瀬戸大橋線',
      '세토대교선',
      'Seto-Ohashi Line',
      'multi_route_service',
    ),
  ],
  'N02-f69d224e2a6e': [
    // 東日本旅客鉄道 / 奥羽線
    StampGuidanceName('山形線', '야마가타선', 'Yamagata Line', 'partial_route'),
  ],
  'N02-5bda6f855f93': [
    // 東日本旅客鉄道 / 横須賀線
    StampGuidanceName(
      '湘南新宿ライン',
      '쇼난 신주쿠라인',
      'Shonan-Shinjuku Line',
      'multi_route_service',
    ),
  ],
  'N02-dfcfe9a63565': [
    // 東日本旅客鉄道 / 釜石線
    StampGuidanceName(
      '銀河ドリームライン釜石線',
      '은하드림라인 가마이시선',
      'Ginga Dream Line Kamaishi Line',
      'same_route',
    ),
  ],
  'N02-cee198a8db8d': [
    // 東日本旅客鉄道 / 高崎線
    StampGuidanceName(
      '上野東京ライン',
      '우에노 도쿄라인',
      'Ueno-Tokyo Line',
      'multi_route_service',
    ),
    StampGuidanceName(
      '湘南新宿ライン',
      '쇼난 신주쿠라인',
      'Shonan-Shinjuku Line',
      'multi_route_service',
    ),
  ],
  'N02-d025842777bc': [
    // 東日本旅客鉄道 / 根岸線
    StampGuidanceName(
      '横浜線・根岸線',
      '요코하마·네기시선',
      'Yokohama/Negishi Line',
      'multi_route_service',
    ),
    StampGuidanceName(
      '京浜東北・根岸線',
      '게이힌도호쿠·네기시선',
      'Keihin-Tohoku/Negishi Line',
      'multi_route_service',
    ),
  ],
  'N02-0edaef46f04c': [
    // 東日本旅客鉄道 / 小海線
    StampGuidanceName(
      '八ヶ岳高原線',
      '야쓰가타케 고원선',
      'Yatsugatake Kogen Line',
      'same_route',
    ),
  ],
  'N02-145aa818ab23': [
    // 東日本旅客鉄道 / 常磐線
    StampGuidanceName(
      '常磐線各駅停車',
      '조반선 각역정차',
      'Joban Line (Local)',
      'partial_route',
    ),
    StampGuidanceName(
      '上野東京ライン',
      '우에노 도쿄라인',
      'Ueno-Tokyo Line',
      'multi_route_service',
    ),
  ],
  'N02-d70970194364': [
    // 東日本旅客鉄道 / 水郡線
    StampGuidanceName(
      '奥久慈清流ライン',
      '오쿠쿠지 세이류라인',
      'Okukuji Seiryu Line',
      'same_route',
    ),
  ],
  'N02-e1e8685eb855': [
    // 東日本旅客鉄道 / 赤羽線
    StampGuidanceName('埼京線', '사이쿄선', 'Saikyo Line', 'multi_route_service'),
  ],
  'N02-baa46f24ddca': [
    // 東日本旅客鉄道 / 仙石線
    StampGuidanceName(
      '仙石東北ライン',
      '센세키토호쿠라인',
      'Senseki-Tohoku Line',
      'multi_route_service',
    ),
  ],
  'N02-e358f4ee5e56': [
    // 東日本旅客鉄道 / 川越線
    StampGuidanceName(
      '川越線・八高線',
      '가와고에·하치코선',
      'Kawagoe/Hachiko Line',
      'multi_route_service',
    ),
    StampGuidanceName(
      '埼京線・川越線',
      '사이쿄·가와고에선',
      'Saikyo/Kawagoe Line',
      'broader_service',
    ),
  ],
  'N02-e71b51d6f956': [
    // 東日本旅客鉄道 / 総武線
    StampGuidanceName(
      '中央・総武線各駅停車',
      '주오·소부선 각역정차',
      'Chuo-Sobu Line (Local)',
      'multi_route_service',
    ),
    StampGuidanceName(
      '総武線快速',
      '소부선 쾌속',
      'Sobu Line (Rapid)',
      'multi_route_service',
    ),
  ],
  'N02-9153fdd5c40c': [
    // 東日本旅客鉄道 / 男鹿線
    StampGuidanceName(
      '男鹿なまはげライン',
      '오가 나마하게라인',
      'Oga Namahage Line',
      'same_route',
    ),
  ],
  'N02-ec44e8d9995a': [
    // 東日本旅客鉄道 / 中央線
    StampGuidanceName(
      '中央・総武線各駅停車',
      '주오·소부선 각역정차',
      'Chuo-Sobu Line (Local)',
      'multi_route_service',
    ),
    StampGuidanceName('中央線快速', '주오선 쾌속', 'Chuo Line (Rapid)', 'partial_route'),
  ],
  'N02-0bf1e28791c8': [
    // 東日本旅客鉄道 / 東海道線
    StampGuidanceName(
      '京浜東北線',
      '게이힌도호쿠선',
      'Keihin-Tohoku Line',
      'multi_route_service',
    ),
    StampGuidanceName(
      '上野東京ライン',
      '우에노 도쿄라인',
      'Ueno-Tokyo Line',
      'multi_route_service',
    ),
    StampGuidanceName(
      '湘南新宿ライン',
      '쇼난 신주쿠라인',
      'Shonan-Shinjuku Line',
      'multi_route_service',
    ),
  ],
  'N02-d3feb465e77f': [
    // 東日本旅客鉄道 / 東北線
    StampGuidanceName('宇都宮線', '우쓰노미야선', 'Utsunomiya Line', 'partial_route'),
    StampGuidanceName('埼京線', '사이쿄선', 'Saikyo Line', 'multi_route_service'),
    StampGuidanceName(
      '京浜東北線',
      '게이힌도호쿠선',
      'Keihin-Tohoku Line',
      'multi_route_service',
    ),
    StampGuidanceName(
      '上野東京ライン',
      '우에노 도쿄라인',
      'Ueno-Tokyo Line',
      'multi_route_service',
    ),
    StampGuidanceName(
      '湘南新宿ライン',
      '쇼난 신주쿠라인',
      'Shonan-Shinjuku Line',
      'multi_route_service',
    ),
    StampGuidanceName(
      '仙台空港アクセス線',
      '센다이 공항 액세스선',
      'Sendai Airport Access Line',
      'multi_route_service',
    ),
    StampGuidanceName(
      '仙石東北ライン',
      '센세키토호쿠라인',
      'Senseki-Tohoku Line',
      'multi_route_service',
    ),
  ],
  'N02-188c7bf123d9': [
    // 東日本旅客鉄道 / 八高線
    StampGuidanceName(
      '川越線・八高線',
      '가와고에·하치코선',
      'Kawagoe/Hachiko Line',
      'multi_route_service',
    ),
  ],
  'N02-1990a4173351': [
    // 東日本旅客鉄道 / 磐越西線
    StampGuidanceName(
      '森と水とロマンの鉄道',
      '숲과 물과 로망의 철도',
      'Mori to Mizu to Roman no Tetsudo',
      'partial_route',
    ),
  ],
  'N02-df3f99a5cb32': [
    // 東日本旅客鉄道 / 磐越東線
    StampGuidanceName(
      'ゆうゆうあぶくまライン',
      '유유 아부쿠마라인',
      'Yu Yu Abukuma Line',
      'same_route',
    ),
  ],
  'N02-2a89be35a2d1': [
    // 東日本旅客鉄道 / 陸羽東線
    StampGuidanceName(
      '奥の細道湯けむりライン',
      '오쿠노호소미치 유케무리라인',
      'Oku no Hosomichi Yukemuri Line',
      'same_route',
    ),
  ],
};
