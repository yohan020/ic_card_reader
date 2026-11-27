// Approved Rapi:t / Airport Express stations and artwork from the Nankai ledger.
part of 'stamp_book_catalog.dart';

const nankaiAirportBookLine = StampLine(
  id: 'service:nankai:kansai-airport-access',
  japanese: '南海空港アクセス',
  korean: '난카이 공항철도',
  english: 'Nankai Airport Access',
  operator: '南海電気鉄道',
  operatorKorean: '난카이 전철',
  operatorEnglish: 'Nankai Railway',
  regions: ['kansai'],
  stations: nankaiAirportBookStations,
  source: 'https://www.nankai.co.jp/traffic/railway.html?line=airport_line',
);

const nankaiAirportBookStations = <StampStation>[
  StampStation("stamp:b22a1305bc932673", "難波", "난바", "Namba"),
  StampStation("stamp:9947ec28f022331f", "新今宮", "신이마미야", "Shin-Imamiya"),
  StampStation("stamp:3df581c7600c7535", "天下茶屋", "덴가차야", "Tengachaya"),
  StampStation("stamp:29f864a1fa8ff3eb", "堺", "사카이", "Sakai"),
  StampStation("stamp:9009d85740980fb9", "羽衣", "하고로모", "Hagoromo"),
  StampStation("stamp:cf5d049132713135", "泉大津", "이즈미오쓰", "Izumiotsu"),
  StampStation("stamp:dc55c503bedcebf9", "春木", "하루키", "Haruki"),
  StampStation("stamp:368d74209119dac0", "岸和田", "기시와다", "Kishiwada"),
  StampStation("stamp:54019e40f115b24d", "貝塚", "가이즈카", "Kaizuka"),
  StampStation("stamp:add35aa525d1a707", "泉佐野", "이즈미사노", "Izumisano"),
  StampStation("stamp:bf8288905afc3d66", "りんくうタウン", "린쿠타운", "Rinku Town"),
  StampStation("stamp:3786c1db75674ff9", "関西空港", "간사이공항", "Kansai Airport"),
];

const nankaiAirportBookCoordinates = <(double, double)>[
  (34.663411111, 135.501911111),
  (34.6502, 135.501),
  (34.637125, 135.49666),
  (34.58169167, 135.46895833),
  (34.534473, 135.441813),
  (34.503192, 135.406878),
  (34.477165, 135.391664),
  (34.4602644, 135.3780842),
  (34.445499, 135.357678),
  (34.41126944, 135.3171),
  (34.41045556, 135.29989167),
  (34.435889, 135.243472),
];

const nankaiAirportBookArt =
    <({String id, String asset, String ko, String en})>[
      (
        id: "stamp:b22a1305bc932673",
        asset: "nankai-airport-namba",
        ko: "라피트의 둥근 선두부와 타원 창",
        en: "Rapi:t rounded train nose and oval windows",
      ),
      (
        id: "stamp:9947ec28f022331f",
        asset: "nankai-airport-shin-imamiya",
        ko: "신세카이의 쓰텐카쿠",
        en: "Tsutenkaku Tower in Shinsekai",
      ),
      (
        id: "stamp:3df581c7600c7535",
        asset: "nankai-airport-tengachaya",
        ko: "덴가차야 터의 찻집과 찻잔",
        en: "Historic Tengachaya teahouse motif",
      ),
      (
        id: "stamp:29f864a1fa8ff3eb",
        asset: "nankai-airport-sakai",
        ko: "옛 사카이 목조 등대",
        en: "Old Sakai Lighthouse",
      ),
      (
        id: "stamp:9009d85740980fb9",
        asset: "nankai-airport-hagoromo",
        ko: "하고로모 전설의 날개옷과 소나무",
        en: "Legendary feather robe and pine",
      ),
      (
        id: "stamp:cf5d049132713135",
        asset: "nankai-airport-izumiotsu",
        ko: "모포를 짜는 목제 직기",
        en: "Wooden blanket loom",
      ),
      (
        id: "stamp:dc55c503bedcebf9",
        asset: "nankai-airport-haruki",
        ko: "하루키 단지리 축제 수레",
        en: "Haruki danjiri festival float",
      ),
      (
        id: "stamp:368d74209119dac0",
        asset: "nankai-airport-kishiwada",
        ko: "기시와다성 천수와 돌담",
        en: "Kishiwada Castle and stonework",
      ),
      (
        id: "stamp:54019e40f115b24d",
        asset: "nankai-airport-kaizuka",
        ko: "지나이초 골목의 격자 창",
        en: "Jinaicho lane and lattice windows",
      ),
      (
        id: "stamp:add35aa525d1a707",
        asset: "nankai-airport-izumisano",
        ko: "후루사토 마치야칸 정면",
        en: "Izumisano Furusato Machiyakan facade",
      ),
      (
        id: "stamp:bf8288905afc3d66",
        asset: "nankai-airport-rinku-town",
        ko: "마블비치 조약돌과 물결",
        en: "Marble Beach pebbles and waves",
      ),
      (
        id: "stamp:3786c1db75674ff9",
        asset: "nankai-airport-kansai-airport-v3",
        ko: "공항 연결교와 인공섬 관제탑",
        en: "Airport bridge and island control tower",
      ),
    ];
