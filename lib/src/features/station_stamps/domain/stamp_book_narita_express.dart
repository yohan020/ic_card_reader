part of 'stamp_book_catalog.dart';

const naritaExpressBookLine = StampLine(
  id: 'service:jr-east:narita-express',
  japanese: '成田エクスプレス',
  korean: '나리타 익스프레스 (N’EX)',
  english: 'Narita Express (N’EX)',
  operator: '東日本旅客鉄道',
  operatorKorean: 'JR동일본',
  operatorEnglish: 'JR East',
  regions: ['kanto'],
  stations: naritaExpressBookStations,
  source: 'https://www.jreast.co.jp/en/multi/nex/',
);

const naritaExpressBookStations = <StampStation>[
  StampStation(
    'stamp:d96e021579f6ec75',
    '成田空港',
    '나리타공항 1터미널',
    'Narita Airport Terminal 1',
  ),
  StampStation(
    'stamp:ea49b1e132eedb62',
    '空港第2ビル',
    '나리타공항 2·3터미널',
    'Narita Airport Terminal 2·3',
  ),
  StampStation('jr-east:tokyo', '東京', '도쿄', 'Tokyo'),
  StampStation('jr-east:shinagawa', '品川', '시나가와', 'Shinagawa'),
  StampStation('jr-east:shibuya', '渋谷', '시부야', 'Shibuya'),
  StampStation('jr-east:shinjuku', '新宿', '신주쿠', 'Shinjuku'),
  StampStation('stamp:24389ae7accaa6bb', '武蔵小杉', '무사시코스기', 'Musashi-Kosugi'),
  StampStation('stamp:bbcf52f92bcab595', '横浜', '요코하마', 'Yokohama'),
  StampStation('stamp:511061624e56fb3a', '戸塚', '도쓰카', 'Totsuka'),
  StampStation('stamp:73c6528648ab31e0', '大船', '오후나', 'Ofuna'),
];

/// Station indices, including the common stop at the root of each branch.
/// This is a stop diagram, not the physical junction or track geometry.
const naritaExpressBookSegments = [
  [0, 1, 2, 3],
  [3, 4, 5],
  [3, 6, 7, 8, 9],
];

const naritaExpressBookCoordinates = <(double, double)>[
  (35.765786, 140.386347),
  (35.772967, 140.387639),
  (35.681236, 139.767125),
  (35.628135, 139.738535),
  (35.657954, 139.701742),
  (35.690833333, 139.700277777),
  (35.574722222, 139.663333333),
  (35.4654075, 139.6222525),
  (35.400098571, 139.534412857),
  (35.353333333, 139.531111111),
];

const naritaExpressBookArt =
    <({String id, String asset, String ko, String en})>[
      (
        id: 'stamp:d96e021579f6ec75',
        asset: 'narita-airport-terminal-1',
        ko: '활주로 전망대',
        en: 'Runway observation deck',
      ),
      (
        id: 'stamp:ea49b1e132eedb62',
        asset: 'narita-airport-terminal-2-3',
        ko: '2·3터미널 연결통로',
        en: 'Terminal 2–3 pedestrian corridor',
      ),
      (
        id: 'stamp:24389ae7accaa6bb',
        asset: 'narita-express-musashi-kosugi',
        ko: '역 남쪽의 고층 건물',
        en: 'South exit skyline',
      ),
      (
        id: 'stamp:bbcf52f92bcab595',
        asset: 'narita-express-yokohama',
        ko: '포트사이드 공원 수변 산책로',
        en: 'Portside Park promenade',
      ),
      (
        id: 'stamp:511061624e56fb3a',
        asset: 'narita-express-totsuka',
        ko: '가시오강 벚꽃길',
        en: 'Kashio River cherry blossoms',
      ),
      (
        id: 'stamp:73c6528648ab31e0',
        asset: 'narita-express-ofuna',
        ko: '오후나 관음사 산문',
        en: 'Ofuna Kannon temple gate',
      ),
    ];
