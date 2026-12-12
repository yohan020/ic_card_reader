# 코인락커 확대 링크 조사 — 1차

- 확인일: 2026-11-03
- 범위: 기존 10개 도도부현·60개 행정구역과 승인된 외부 관광지 28곳의 접근 거점. **전체 역 전수 링크 조사 완료가 아니다.**
- 결과: 역·거점 후보 **44개**, 고유 기사 URL **49개**, 후보–URL 연결 **50건**. 우지의 JR/게이한 후보가 동일 기사를 각각 참조하므로 연결 건수와 고유 URL 수가 다르다.
- 기존 앱 후보와 대조: **신규 거점 후보43개 + 기존 나하공항의 추가 기사1개**. 앱은 기존44거점·104URL 그대로다. 연구 후보44개를 현재 앱 지원역 수로 표시하지 않는다.
- [구조화 자료](expansion-round1.json): 사이트별 슬롯·URL·기사 조사일·범위 주의·미확보 후보·예외를 기록했다.

## 확인 방법과 한계

공개 사이트맵/목차와 사이트 제한 검색에서 발견한 URL을 열고 제목·본문의 대상 역을 대조했다. URL을 역 이름으로 추측해 생성하지 않았다. 본문 텍스트 확인이며 데스크톱 브라우저 렌더·사진/지도·Android 이동/복귀·HTTP 상태/리디렉션 체인 검증은 아직 하지 않았다. 기사/지도/사진/요금표를 복제하지 않고 최소 링크 메타데이터만 관리한다.

세 사이트를 모두 조사 완료한 역 목록이 아니다. 표의 —와 JSON의 not_yet_resolved는 해당 조합의 안내 링크를 아직 확정하지 못했다는 뜻이다. 기사/락커 부재를 의미하지 않는다. 기사 조사일은 조회일과 다르며 오래된 시설 정보가 현재도 유효하다고 보증하지 않는다. 조사일 미추출은 빈 배열로 표시했다.

일대 그룹은 작업용 후보이며 N02 그룹ID·공식 연결구조의 최종 매핑은 남아 있다. 장거리 지하망은 주요 거점별 분리하고 관광지가 같다는 이유만으로 떨어진 역을 합치지 않는다.

## 역별 링크

열 순서: 미이츠케타 / 시오리 / 가이드. 각 기사 범위는 JSON의 note와 아래 주의사항을 함께 확인한다.

| 지역 | 후보 | 일본어 식별명 | 확보 링크 | 구분 |
|---|---|---|---|---|
| 교토 | 데마치야나기 | 出町柳 | [miitsuketa](https://coin-locker.net/demachiyanagi/) / — / — | 신규 후보 |
| 교토 | 니조 | 二条 | [miitsuketa](https://coin-locker.net/nijo/) / — / — | 신규 후보 |
| 교토 | 시조·가라스마 | 四条・烏丸 | [miitsuketa1](https://coin-locker.net/shijo/) · [miitsuketa2](https://coin-locker.net/karasuma/) / — / — | 신규 후보 |
| 교토 | 야마시나 | 山科・京阪山科 | [miitsuketa](https://coin-locker.net/yamashina/) / — / — | 신규 후보 |
| 교토 | 산조·산조케이한 | 三条・三条京阪 | [miitsuketa](https://coin-locker.net/sanjo/) / — / — | 신규 후보 |
| 아이치 | 도요하시 | 豊橋 | [miitsuketa](https://coin-locker.net/toyohasi/) / [shiori](https://coinlocker-shiori.com/toyohashi-station/) / — | 신규 후보 |
| 오사카 | 반파쿠키넨코엔 | 万博記念公園 | [miitsuketa](https://coin-locker.net/bampaku-kinen-koen/) / — / — | 신규 후보 |
| 아이치 | 이누야마 | 犬山 | [miitsuketa](https://coin-locker.net/inuyama/) / — / — | 신규 후보 |
| 아이치 | 히가시오카자키 | 東岡崎 | [miitsuketa](https://coin-locker.net/higashiokazaki/) / — / — | 신규 후보 |
| 오사카 | 히라카타시 | 枚方市 | [miitsuketa](https://coin-locker.net/hirakatashi/) / — / — | 신규 후보 |
| 아이치 | 도요타시 | 豊田市 | [miitsuketa](https://coin-locker.net/toyotashi/) / [shiori](https://coinlocker-shiori.com/toyotashi-station/) / — | 신규 후보 |
| 도쿄 | 기치조지 | 吉祥寺 | [miitsuketa](https://coin-locker.net/kichijoji/) / — / — | 신규 후보 |
| 도쿄 | 미타카 | 三鷹 | [miitsuketa](https://coin-locker.net/mitaka/) / — / — | 신규 후보 |
| 도쿄 | 다카오 | 高尾 | [miitsuketa](https://coin-locker.net/takao/) / — / — | 신규 후보 |
| 지바 | 후나바시 일대 | 船橋・京成船橋 | [miitsuketa](https://coin-locker.net/funabashi/) / — / — | 신규 후보 |
| 지바 | 신우라야스 | 新浦安 | [miitsuketa](https://coin-locker.net/shin-urayasu/) / — / — | 신규 후보 |
| 도쿄 | 다카오산구치 | 高尾山口 | [miitsuketa](https://coin-locker.net/takaosanguchi/) / — / — | 신규 후보 |
| 도쿄 | 다마센터 일대 | 京王多摩センター・小田急多摩センター・多摩センター | — / [shiori1](https://coinlocker-shiori.com/monorail-tama-center-station/) · [shiori2](https://coinlocker-shiori.com/tama-center-station/) / [guide](https://coinlocker.click/tamacenter-keio-station.php) | 신규 후보 |
| 오사카 | 이케다 | 池田 | — / — / [guide](https://coinlocker.click/ikeda-hankyu-station.php) | 신규 후보 |
| 도쿄 | 게이오요미우리랜드 | 京王よみうりランド | — / [shiori](https://coinlocker-shiori.com/keio-yomiuri-land-station/) / — | 신규 후보 |
| 교토 | 아마노하시다테 | 天橋立 | — / [shiori](https://coinlocker-shiori.com/amanohashidate-station/) / — | 신규 후보 |
| 가나가와 | 요코스카추오 | 横須賀中央 | — / [shiori](https://coinlocker-shiori.com/yokosuka-chuo-station/) / — | 신규 후보 |
| 홋카이도 | 도야 | 洞爺 | — / [shiori](https://coinlocker-shiori.com/toya-station/) / — | 신규 후보 |
| 아이치 | 가마고리 | 蒲郡 | — / [shiori](https://coinlocker-shiori.com/gamagori-station/) / — | 신규 후보 |
| 도쿄 | 조후 | 調布 | — / [shiori](https://coinlocker-shiori.com/chofu-station/) / — | 신규 후보 |
| 홋카이도 | 니세코 | ニセコ | — / [shiori](https://coinlocker-shiori.com/niseko-station/) / — | 신규 후보 |
| 가나가와 | 미사키구치 | 三崎口 | — / [shiori](https://coinlocker-shiori.com/misakiguchi-station/) / — | 신규 후보 |
| 후쿠오카 | 후쿠마 | 福間 | — / [shiori](https://coinlocker-shiori.com/fukuma-station/) / — | 신규 후보 |
| 오키나와 | 슈리 | 首里 | — / [shiori](https://coinlocker-shiori.com/shuri-station/) / — | 신규 후보 |
| 오이타 | 우사 | 宇佐 | — / [shiori](https://coinlocker-shiori.com/usa-station/) / — | 신규 후보 |
| 오키나와 | 나하공항 | 那覇空港 | — / [shiori](https://coinlocker-shiori.com/naha-airport-station/) / — | 기존 거점 추가 |
| 오키나와 | 아사히바시·나하 버스터미널 | 旭橋・那覇バスターミナル | — / [shiori1](https://coinlocker-shiori.com/asahibashi-station/) · [shiori2](https://coinlocker-shiori.com/naha-bus-terminal/) / — | 신규 후보 |
| 오이타 | 히타 | 日田 | — / [shiori](https://coinlocker-shiori.com/hita-station/) / — | 신규 후보 |
| 오키나와 | 오모로마치 | おもろまち | — / [shiori](https://coinlocker-shiori.com/omoromachi-station/) / — | 신규 후보 |
| 후쿠오카 | 후쿠오카공항 | 福岡空港 | — / [shiori](https://coinlocker-shiori.com/fukuoka-airport/) / — | 신규 후보 |
| 지바 | 미나미후나바시 | 南船橋 | — / [shiori](https://coinlocker-shiori.com/minami-funabashi-station/) / — | 신규 후보 |
| 후쿠오카 | 모지 | 門司 | — / [shiori](https://coinlocker-shiori.com/moji-station/) / — | 신규 후보 |
| 아이치 | 주부국제공항 | 中部国際空港 | — / [shiori](https://coinlocker-shiori.com/centrair/) / — | 신규 후보 |
| 홋카이도 | 아사히카와 | 旭川 | — / [shiori](https://coinlocker-shiori.com/asahikawa-station/) / — | 신규 후보 |
| 홋카이도 | 기타히로시마 | 北広島 | — / [shiori](https://coinlocker-shiori.com/kitahiroshima-station/) / — | 신규 후보 |
| 홋카이도 | 구시로 | 釧路 | — / [shiori](https://coinlocker-shiori.com/kushiro-station/) / — | 신규 후보 |
| 오사카 | 기시와다 | 岸和田 | — / — / [guide](https://coinlocker.click/kishiwada-nankai-station.php) | 신규 후보 |
| 교토 | 우지 JR | 宇治（JR） | [miitsuketa](https://coin-locker.net/uji/) / — / — | 신규 후보 |
| 교토 | 우지 게이한 | 宇治（京阪） | [miitsuketa](https://coin-locker.net/uji/) / — / — | 신규 후보 |

## 오연결·최신성 주의

- 다마센터: 게이오·오다큐·모노레일의 기사 범위를 분리해 보존한다. [공식 접근 안내](https://www.puroland.jp/access/)와 기사 보행데크 설명을 함께 참고했다.
- 우지: JR와 게이한을 별도 후보로 유지한다. 한 기사에 두 역이 같이 소개되어도 같은 역이 아니다.
- 도요타시: 미이츠케타 본문 운영사 문구가 시오리 및 [메이테쓰 공식 역명 비교표](https://www.meitetsu.co.jp/pages/__icsFiles/afieldfile/2025/06/06/4_tetudou_mihonn_20250401_1.pdf)와 충돌한다. 도요타시는 메이테쓰, 신토요타는 아이치환상철도로 구분하며 해당 미이츠케타 링크는 운영사 충돌 보류로 표시한다.
- 조후: 기사 소제목과 본문의 위치 수가 다르므로 개수를 앱 데이터로 옮기지 않는다.
- 도야: 같은 기사에 있는 도야코온천 버스 영업소를 철도역으로 등록하지 않는다.
- 니세코: 2021년 조사 자료이며 현황 확인 전이다. 주부국제공항의 2025년 재조사도 일부 위치만 대상으로 전체 최신화가 아니다.
- 나하공항 추가 기사는 유이레일 역, 기존 링크는 터미널이다. 후쿠오카공항 추가 기사는 국내선 중심이다.
- 모지와 모지코, 다카오와 다카오산구치, 게이오요미우리랜드와 오다큐요미우리랜드마에는 각각 별도로 취급한다.

## 외부 관광 접근역 중 기사 미확보

다음18개 접근역 후보는 이번 라운드에서 기사 URL을 확보하지 못했다. 검색량/재확인 수준이 역마다 다르며 3개 사이트 전수 부재 판정이 아니다.

- 도쿄: 미타케 — 御嶽
- 오사카: 다코지조 — 蛸地蔵
- 교토: 히요시 — 日吉
- 교토: 소노베 — 園部
- 교토: 가모 JR — 加茂（JR・木津川市）
- 아이치: 조스이 — 浄水
- 아이치: 미카와오쓰카 — 三河大塚
- 후쿠오카: 지쿠젠마에바루 — 筑前前原
- 홋카이도: 도마무 — トマム
- 홋카이도: 시레토코샤리 — 知床斜里
- 홋카이도: 구시로시쓰겐 — 釧路湿原
- 지바: 하마카나야 — 浜金谷
- 지바: 호타 — 保田
- 지바: 조시 — 銚子
- 지바: 이누보 — 犬吠
- 오이타: 요코쿠 — 暘谷
- 오이타: 기쓰키 — 杵築
- 오이타: 분고타케타 — 豊後竹田

가모 검색에 나온 미에현 긴테쓰 가모는 교토 기즈가와시 JR가모와 다르므로 제외했다. 난조인 역·사찰 주변 보관 없음이라는 이전 공식 조사 예외와 오키나와 관광지2곳의 인근 철도역 없음 예외는 [접근역 조사](OUTSIDE_AREA_ATTRACTION_STATIONS.md)를 유지한다. 기존 나하 버스터미널은 세이화우타키 인근역이 아니라 광역 버스 출발 거점이다.

## 남은 순서

1. 미확보 접근역과 링크가 한 사이트에만 있는 후보의 다른 사이트 목차를 추가 대조한다.
2. 기존60행정구역 원천 목록과 후보를 대조하고 다른 이름 환승/연결역의 일대 그룹ID를 확정한다. 1,936개 원천그룹 전체를 조사 완료하거나 최종 일대 수로 간주하지 않는다.
3. 확보 링크의 운영사·구역 메타데이터, 리디렉션·브라우저 표시·정책을 정식 검증한다. 충돌 자료는 보류 또는 범위를 축소한다.
4. 검증된 후보만 별도 앱 데이터 확대 단계로 넘긴다. 이 자료 작성으로 앱 등록/빌드/배포를 하지 않는다.

## 검증 기록

연구 JSON 구조·44개 고유 후보ID·각 후보3사이트 슬롯·49개 고유 URL·50연결·허용 호스트·초기104URL과의 중복0·기존후보ID 중복 나하공항1개를 대조했다. 코드/앱 설정 변경이 없어 Flutter 검사는 새로 실행하지 않았다.

