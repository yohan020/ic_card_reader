// Approved JR West station IDs, art, and service order from the JR airport ledger.
part of 'stamp_book_catalog.dart';

const jrKansaiAirportBookLine = StampLine(
  id: 'service:jr-west:kansai-airport-access',
  japanese: 'JR関西空港アクセス',
  korean: 'JR 간사이공항철도',
  english: 'JR Kansai Airport Access',
  operator: '西日本旅客鉄道',
  operatorKorean: 'JR 서일본',
  operatorEnglish: 'JR West',
  regions: ['kansai'],
  stations: jrKansaiAirportBookStations,
  source:
      'https://www.westjr.co.jp/travel-information/en/train-usage-guide/howto/pdf/haruka_timetable.pdf',
);

const jrKansaiAirportBookStations = <StampStation>[
  StampStation("stamp:a2547bcba3d46bc3", "関西空港", "간사이공항", "Kansai-airport"),
  StampStation("stamp:2b5b01d9e798eca8", "りんくうタウン", "린쿠타운", "Rinku-town"),
  StampStation("stamp:1058ad16d5f8d7b0", "日根野", "히네노", "Hineno"),
  StampStation("stamp:46cf91e34df03849", "熊取", "구마토리", "Kumatori"),
  StampStation(
    "stamp:183f4de6082c4d0e",
    "東岸和田",
    "히가시키시와다",
    "Higashi-Kishiwada",
  ),
  StampStation("stamp:cba56215af2c7e5b", "和泉府中", "이즈미후추", "Izumi-Fuchu"),
  StampStation("stamp:36ed7dfb5a3ff4fe", "鳳", "오토리", "Otori"),
  StampStation("stamp:5cadd96e3ccf8726", "三国ケ丘", "미쿠니가오카", "Mikunigaoka"),
  StampStation("stamp:2e69bdb4f1cb2c05", "堺市", "사카이시", "Sakaishi"),
  StampStation("stamp:cb5a3a1f6c796f54", "天王寺", "덴노지", "Tennoji"),
  StampStation("stamp:20827e8cbb8445e4", "新今宮", "신이마미야", "Shin-Imamiya"),
  StampStation("stamp:4b3a30e92aac19f9", "大正", "다이쇼", "Taisho"),
  StampStation("stamp:a2e649bb0ca9741e", "弁天町", "벤텐초", "Bentencho"),
  StampStation("stamp:f48db3ded58d5f15", "西九条", "니시쿠조", "Nishikujo"),
  StampStation("stamp:090fbb95cbe21754", "福島", "후쿠시마", "Fukushima"),
  StampStation("stamp:620406d19eb4d020", "大阪", "오사카", "Osaka"),
  StampStation("stamp:0d803db6d4208286", "天満", "덴마", "Temma"),
  StampStation("stamp:2769b02cb5c88a1d", "桜ノ宮", "사쿠라노미야", "Sakuranomiya"),
  StampStation("stamp:2ca187a05edd5f11", "京橋", "교바시", "Kyobashi"),
  StampStation("stamp:3ea9fdd1dfd1b181", "新大阪", "신오사카", "Shin-Osaka"),
  StampStation("stamp:a81b61476f45f75e", "京都", "교토", "Kyoto"),
];

const jrKansaiAirportBookCoordinates = <(double, double)>[
  (34.435889, 135.243472),
  (34.41045556, 135.29989167),
  (34.3907, 135.3311),
  (34.4059, 135.3413),
  (34.4491, 135.3853),
  (34.4882, 135.4239),
  (34.5321, 135.459),
  (34.565263888, 135.492791666),
  (34.577188, 135.49833),
  (34.64675, 135.51562),
  (34.6502, 135.501),
  (34.665515, 135.479995),
  (34.669083333, 135.462666666),
  (34.682663888, 135.466788888),
  (34.6971, 135.487),
  (34.7025, 135.496111111),
  (34.704933333, 135.512136111),
  (34.70491944, 135.52032222),
  (34.69657, 135.53404),
  (34.733611111, 135.5),
  (34.985663333, 135.75858),
];

// The airport approach is one shared corridor with different stop patterns.
// After Tennoji, the rapid stops around the loop rather than running to Kyoto.
const jrKansaiAirportBookSegments = <List<int>>[
  [0, 1, 2, 3, 4, 5, 6, 7, 8, 9],
  [9, 10, 11, 12, 13, 14, 15, 16, 17, 18],
  [9, 15, 19, 20],
];
const jrKansaiAirportHarukaLimitedIndices = <int>[2, 5];
const jrKansaiAirportKyotoGroupStart = 19;

const jrKansaiAirportBookArt =
    <({String id, String asset, String ko, String en})>[
      (
        id: "stamp:a2547bcba3d46bc3",
        asset: "jr-kansai-airport-kansai-airport",
        ko: "스카이뷰에서 보는 활주로와 여객기",
        en: "Runway and airliner from Sky View",
      ),
      (
        id: "stamp:2b5b01d9e798eca8",
        asset: "jr-kansai-airport-rinku-town",
        ko: "해안가 85m 대관람차",
        en: "Rinku Town observation wheel",
      ),
      (
        id: "stamp:1058ad16d5f8d7b0",
        asset: "jr-kansai-airport-hineno",
        ko: "히네 신사의 베개 축제 깃대",
        en: "Hine Shrine pillow-festival banner",
      ),
      (
        id: "stamp:46cf91e34df03849",
        asset: "jr-kansai-airport-kumatori",
        ko: "옛 면직물 공장 렌가칸",
        en: "Rengakan former brick cotton mill",
      ),
      (
        id: "stamp:183f4de6082c4d0e",
        asset: "jr-kansai-airport-higashi-kishiwada",
        ko: "하부 신사 참배길의 돌계단과 도리이",
        en: "Habu Shrine approach steps and torii",
      ),
      (
        id: "stamp:cba56215af2c7e5b",
        asset: "jr-kansai-airport-izumi-fuchu",
        ko: "이즈미이노우에 신사의 샘을 상징하는 돌우물",
        en: "Stone well inspired by Izumi Inoue Shrine",
      ),
      (
        id: "stamp:36ed7dfb5a3ff4fe",
        asset: "jr-kansai-airport-otori",
        ko: "오토리타이샤 전승의 흰 새",
        en: "White bird of the Otori Taisha legend",
      ),
      (
        id: "stamp:5cadd96e3ccf8726",
        asset: "jr-kansai-airport-mikunigaoka",
        ko: "모즈 고분군의 열쇠구멍형 고분",
        en: "Keyhole-shaped Mozu burial mound",
      ),
      (
        id: "stamp:2e69bdb4f1cb2c05",
        asset: "jr-kansai-airport-sakaishi",
        ko: "호치가이 신사의 구로가네모치 노거수",
        en: "Old roundleaf holly at Hochigai Shrine",
      ),
      (
        id: "stamp:3ea9fdd1dfd1b181",
        asset: "jr-kansai-airport-shin-osaka",
        ko: "신오사카 신칸센 승강장과 열차",
        en: "Shinkansen at a Shin-Osaka platform",
      ),
      (
        id: "stamp:a81b61476f45f75e",
        asset: "jr-kansai-airport-kyoto",
        ko: "교토역 빌딩 대계단과 철골 아트리움",
        en: "Kyoto Station Grand Staircase and atrium",
      ),
    ];
