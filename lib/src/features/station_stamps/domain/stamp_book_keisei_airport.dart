part of 'stamp_book_catalog.dart';

const keiseiAirportBookLine = StampLine(
  id: 'service:keisei:narita-airport-access',
  japanese: 'スカイライナー・成田スカイアクセス',
  korean: '스카이라이너·스카이액세스',
  english: 'Skyliner & Sky Access',
  operator: '京成電鉄',
  operatorKorean: '게이세이 전철',
  operatorEnglish: 'Keisei Electric Railway',
  regions: ['kanto'],
  stations: keiseiAirportBookStations,
  source:
      'https://www.keisei.co.jp/keisei/tetudou/skyliner/jp/traffic/index.php',
);

const keiseiAirportBookStations = <StampStation>[
  StampStation("stamp:9df8e4d3178dee8e", "京成上野", "게이세이우에노", "Keisei-Ueno"),
  StampStation("stamp:838208005bdc908b", "日暮里", "닛포리", "Nippori"),
  StampStation("stamp:1628fabdea7aa586", "押上", "오시아게", "Oshiage"),
  StampStation("stamp:e3dc4b5e66a122fe", "青砥", "아오토", "Aoto"),
  StampStation("stamp:ce0edb25ad5112bf", "京成高砂", "게이세이타카사고", "Keisei-Takasago"),
  StampStation("stamp:63162cd07c679644", "東松戸", "히가시마쓰도", "Higashi-Matsudo"),
  StampStation("stamp:d7549087d1d15628", "新鎌ヶ谷", "신카마가야", "Shin-Kamagaya"),
  StampStation(
    "stamp:43a21e953eab509a",
    "千葉ニュータウン中央",
    "지바뉴타운추오",
    "Chiba Newtown Chuo",
  ),
  StampStation(
    "stamp:1d70cf2e8880bb29",
    "印旛日本医大",
    "인바니혼이다이",
    "Imba-Nihon-idai",
  ),
  StampStation("stamp:ff015999577b8cc0", "成田湯川", "나리타유카와", "Narita Yukawa"),
  StampStation(
    "stamp:b687677a7418a7ad",
    "空港第2ビル",
    "나리타공항 2·3터미널",
    "Airport Terminal 2·3",
  ),
  StampStation(
    "stamp:61cccb95c82e64fe",
    "成田空港",
    "나리타공항 1터미널",
    "Narita Airport Terminal 1",
  ),
];

/// Ueno and Oshiage converge at Aoto. Draw the shared airport route once.
const keiseiAirportBookSegments = [
  [0, 1, 3],
  [2, 3],
  [3, 4, 5, 6, 7, 8, 9, 10, 11],
];

const keiseiAirportSkylinerLimitedIndices = {3, 6};

const keiseiAirportBookCoordinates = <(double, double)>[
  (35.711222222, 139.773555555),
  (35.727588888, 139.770780555),
  (35.71075, 139.812888888),
  (35.7457, 139.8561),
  (35.750972222, 139.867583333),
  (35.770616, 139.94381111),
  (35.77944444, 139.99833333),
  (35.8003, 140.1163),
  (35.787583333, 140.2032),
  (35.79944444, 140.29111111),
  (35.772967, 140.387639),
  (35.765786, 140.386347),
];

const keiseiAirportBookArt =
    <({String id, String asset, String ko, String en})>[
      (
        id: "stamp:9df8e4d3178dee8e",
        asset: "keisei-airport-keisei-ueno",
        ko: "시노바즈 연못의 연꽃",
        en: "Shinobazu Pond lotus",
      ),
      (
        id: "stamp:838208005bdc908b",
        asset: "keisei-airport-nippori",
        ko: "야나카긴자 석양 계단",
        en: "Yuyake Dandan steps",
      ),
      (
        id: "stamp:1628fabdea7aa586",
        asset: "keisei-airport-oshiage",
        ko: "게이세이바시와 스카이트리",
        en: "Keisei Bridge and Tokyo Skytree",
      ),
      (
        id: "stamp:e3dc4b5e66a122fe",
        asset: "keisei-airport-aoto",
        ko: "고호잔 구마노 신사의 도리이",
        en: "Gohōzan Kumano Shrine torii",
      ),
      (
        id: "stamp:ce0edb25ad5112bf",
        asset: "keisei-airport-takasago",
        ko: "공항 방면과 본선의 분기",
        en: "Takasago rail junction",
      ),
      (
        id: "stamp:63162cd07c679644",
        asset: "keisei-airport-higashi-matsudo",
        ko: "유이노하나 공원의 꽃 화단",
        en: "Yuinohana Park flower bed",
      ),
      (
        id: "stamp:d7549087d1d15628",
        asset: "keisei-airport-shin-kamagaya",
        ko: "시제기념공원의 증기기관차",
        en: "City Commemorative Park steam locomotive",
      ),
      (
        id: "stamp:43a21e953eab509a",
        asset: "keisei-airport-chiba-newtown-chuo",
        ko: "호쿠소 하나노오카 공원의 유리 문화관",
        en: "Hokuso Hananooka Park glass center",
      ),
      (
        id: "stamp:1d70cf2e8880bb29",
        asset: "keisei-airport-imba-nihon-idai",
        ko: "숲속 역사를 본뜬 지붕과 나무",
        en: "Forest-inspired station building",
      ),
      (
        id: "stamp:ff015999577b8cc0",
        asset: "keisei-airport-narita-yukawa",
        ko: "역사의 구름 스테인드글라스",
        en: "Clouds in the station’s stained glass",
      ),
      (
        id: "stamp:b687677a7418a7ad",
        asset: "keisei-airport-airport-terminal-2-3",
        ko: "2터미널 전망대의 주기장과 탑승교",
        en: "Terminal 2 apron and jetway",
      ),
      (
        id: "stamp:61cccb95c82e64fe",
        asset: "keisei-airport-narita-airport",
        ko: "1터미널 북쪽·남쪽 윙",
        en: "Terminal 1’s north and south wings",
      ),
    ];
