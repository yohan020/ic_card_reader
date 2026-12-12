// Factual numbering prefixes only. No official artwork, typefaces or colors.
// Exact operator + catalog route matches; never infer a code from a company name.
export const symbolGroups = [
  ['東武鉄道','https://www.tobu.co.jp/pdf/corporation/book_all.pdf?2026=',{東上本線:'TJ',越生線:'TJ'}],
  ['東京都交通局','https://www.kotsu.metro.tokyo.jp/nippori_toneri/timetable/',{'日暮里・舎人ライナー':'NT'}],
  ['札幌市交通局','https://www.city.sapporo.jp/ncms/kokyokotsu/gakusyu/map.html',{南北線:'N',東西線:'T',東豊線:'H'}],
  ['横浜市交通局','https://www.city.yokohama.lg.jp/kotsu/kigyo/anzen/kobetsu_subway.files/0095_20240819.pdf',{'ブルーライン（1号線）':'B','ブルーライン（3号線）':'B','グリーンライン（4号線）':'G'}],
  ['西日本旅客鉄道','https://www.jr-odekake.net/eki/pdf/stationnumber.pdf',{
    JR東西線:'H',片町線:'H',おおさか東線:'F',湖西線:'B',草津線:'C',奈良線:'D',阪和線:'R',関西空港線:'S',大阪環状線:'O',桜島線:'P',加古川線:'I',播但線:'J',舞鶴線:'L',桜井線:'U',和歌山線:'T',
  }],
  ['西武鉄道','https://www.seiburailway.jp/railway/zensen_rosenzu.pdf',{
    池袋線:'SI',西武秩父線:'SI',西武有楽町線:'SI',豊島線:'SI',狭山線:'SI',新宿線:'SS',拝島線:'SS',国分寺線:'SK',西武園線:'SK',多摩湖線:'ST',多摩川線:'SW',山口線:'SY',
  }],
  ['東武鉄道','https://www.tobu.co.jp/pdf/guide/tobuStation.pdf?20250325=',{
    日光線:'TN',鬼怒川線:'TN',宇都宮線:'TN',亀戸線:'TS',大師線:'TS',桐生線:'TI',佐野線:'TI',小泉線:'TI',野田線:'TD',
  }],
  ['東日本旅客鉄道','https://www.jreast.co.jp/press/2016/20160402.pdf',{
    山手線:'JY',横浜線:'JH',南武線:'JN',鶴見線:'JI',根岸線:'JK',赤羽線:'JA',京葉線:'JE',武蔵野線:'JM',横須賀線:'JO',青梅線:'JC',五日市線:'JC',
  }],
  ['東海旅客鉄道','https://railway.jr-central.co.jp/route-map/_pdf/numbering.pdf',{
    東海道本線:'CA',御殿場線:'CB',身延線:'CC',飯田線:'CD',武豊線:'CE',中央本線:'CF',高山本線:'CG',太多線:'CI',関西本線:'CJ',
  }],
  ['東京地下鉄','https://www.tokyometro.jp/corporate/ir/library/factbook/pdf/factbook_2025.pdf',{
    銀座線:'G',丸ノ内線:'M',日比谷線:'H',東西線:'T',千代田線:'C',有楽町線:'Y',半蔵門線:'Z',南北線:'N',副都心線:'F',
  }],
  ['東京都交通局','https://www.kotsu.metro.tokyo.jp/subway/stations/',{浅草線:'A',三田線:'I',新宿線:'S',大江戸線:'E'}],
  ['東急電鉄','https://www.tokyu.co.jp/global/assets/rosen-english.pdf',{
    東横線:'TY',目黒線:'MG',東急新横浜線:'SH',田園都市線:'DT',大井町線:'OM',池上線:'IK',東急多摩川線:'TM',こどもの国線:'KD',
  }],
  ['横浜高速鉄道','https://www.tokyu.co.jp/global/assets/rosen-english.pdf',{みなとみらい21線:'MM'}],
  ['京王電鉄','https://www.keio.co.jp/company/corporate/summary/corporate_manual/pdf/2022/2022_p017_p018.pdf',{
    井の頭線:'IN',京王線:'KO',競馬場線:'KO',高尾線:'KO',相模原線:'KO',動物園線:'KO',
  }],
  ['小田急電鉄','https://www.odakyu.jp/program/info/data.info/8052_1284200_.pdf',{小田原線:'OH',江ノ島線:'OE',多摩線:'OT'}],
  ['小田急箱根','https://www.odakyu.jp/program/info/data.info/8052_1284200_.pdf',{鉄道線:'OH'}],
  ['京浜急行電鉄','https://www.keikyu.co.jp/ride/kakueki/',{本線:'KK',久里浜線:'KK',空港線:'KK',逗子線:'KK',大師線:'KK'}],
  ['京成電鉄','https://www.keisei.co.jp/keisei/kouhou/news/22-034.pdf',{本線:'KS',押上線:'KS',金町線:'KS',千原線:'KS',千葉線:'KS',東成田線:'KS'}],
  ['京成電鉄','https://www.keisei.co.jp/news/detail.php?CN=6808',{松戸線:'KS'}],
  ['相模鉄道','https://www.sotetsu.co.jp/train/stations/',{相鉄本線:'SO',相鉄いずみ野線:'SO',相鉄新横浜線:'SO'}],
  ['東京モノレール','https://www.tokyo-monorail.co.jp/csr/pdf/transfer.pdf',{東京モノレール羽田空港線:'MO'}],
  ['ゆりかもめ','https://www.yurikamome.co.jp/',{東京臨海新交通臨海線:'U'}],
  ['名古屋市交通局','https://prd.kotsu.city.nagoya.jp/rp/Jassets/pdf/subway/rosenzu/subwaymap.pdf',{
    東山線:'H',名城線:'M',名港線:'E',鶴舞線:'T',桜通線:'S',上飯田線:'K',
  }],
  ['名古屋鉄道','https://www.meitetsu.co.jp/location/images/route-map/map20240316.pdf',{
    名古屋本線:'NH',豊川線:'TK',西尾線:'GN',蒲郡線:'GN',豊田線:'TT',常滑線:'TA',空港線:'TA',築港線:'CH',河和線:'KC',知多新線:'KC',津島線:'TB',竹鼻線:'TH',羽島線:'TH',犬山線:'IY',広見線:'HM',各務原線:'KG',小牧線:'KM',瀬戸線:'ST',
  }],
  ['大阪市高速電気軌道','https://subway.osakametro.co.jp/station_guide/index.php',{
    御堂筋線:'M',谷町線:'T',四つ橋線:'Y',中央線:'C',千日前線:'S',堺筋線:'K',長堀鶴見緑地線:'N',今里筋線:'I',南港ポートタウン線:'P',
  }],
  ['仙台市交通局','https://www.kotsu.city.sendai.jp/images/sbway/route_map.pdf',{南北線:'N',東西線:'T'}],
  ['京都市交通局','https://www2.city.kyoto.lg.jp/kotsu/webguide/ja/tika/pop_station_map.html',{烏丸線:'K',東西線:'T'}],
  ['神戸市交通局','https://kotsu.city.kobe.lg.jp/english/en-subway-map/',{海岸線:'K',山手線:'S',西神線:'S',西神延伸線:'S',北神線:'S'}],
  ['福岡市交通局','https://subway.city.fukuoka.lg.jp/eng/route/',{空港線:'K',箱崎線:'H',七隈線:'N'}],
  ['近畿日本鉄道','https://www.kintetsu.co.jp/all_news/news_info/hpyouu.pdf',{
    難波線:'A',奈良線:'A',京都線:'B',橿原線:'B',けいはんな線:'C',大阪線:'D',名古屋線:'E',南大阪線:'F',吉野線:'F',生駒線:'G',天理線:'H',田原本線:'I',信貴線:'J',湯の山線:'K',鈴鹿線:'L',山田線:'M',鳥羽線:'M',志摩線:'M',道明寺線:'N',長野線:'O',御所線:'P',
  }],
  ['南海電気鉄道','https://www.nankai.co.jp/traffic/railway.html',{南海本線:'NK',高野線:'NK',加太線:'NK',空港線:'NK',高師浜線:'NK',多奈川線:'NK',和歌山港線:'NK'}],
  ['南海電気鉄道','https://www.nankai.co.jp/lib/company/news/pdf/241101_1.pdf',{泉北線:'NK'}],
  ['阪急電鉄','https://www.hankyu.co.jp/station/index.html',{
    伊丹線:'HK',京都線:'HK',甲陽線:'HK',今津線:'HK',神戸線:'HK',千里線:'HK',宝塚線:'HK',箕面線:'HK',嵐山線:'HK',
  }],
  ['京阪電気鉄道','https://www.keihan.co.jp/traffic/station/',{京阪本線:'KH',鴨東線:'KH',宇治線:'KH',交野線:'KH',中之島線:'KH'}],
  ['阪神電気鉄道','https://www.hanshin.co.jp/global/en/pdf/map.pdf',{本線:'HS',阪神なんば線:'HS',武庫川線:'HS'}],
];

// Explicit multi-prefix cases: a legal/catalog route is not always one service.
export const multiplePrefixes = {
  '東日本旅客鉄道|中央線':'JC / JB / CO etc.; legal route spans service areas.',
  '東日本旅客鉄道|東海道線':'JT / JK etc.; do not label the whole legal route JT.',
  '東日本旅客鉄道|総武線':'JB / JO; no single whole-route symbol.',
  '東日本旅客鉄道|常磐線':'JJ / JL etc.; no single whole-route symbol.',
  '東日本旅客鉄道|東北線':'JU / JK etc.; no single whole-route symbol.',
  '東武鉄道|伊勢崎線':'TS / TI; Skytree Line is only part of the legal route.',
  '名古屋鉄道|三河線':'MU / MY; do not choose one branch arbitrarily.',
  '名古屋鉄道|尾西線':'TB / BS; do not choose one section arbitrarily.',
};
