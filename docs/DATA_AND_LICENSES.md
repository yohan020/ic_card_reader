# Data and licenses

- **린카이선 하차 알림:** [TWR 공식 ODPT GTFS](https://ckan.odpt.org/dataset/train-twr)(기본 라이선스) 중 신키바~오사키8역·564편·4,414정차행을 앱 검색 모델로 가공하고 기존 AES-GCM 보호/네이티브 고정 명령으로 내장했다. JR 직통 구간·이미지/로고·평문/토큰 번들은 제외한다. 한영일 약관의 데이터 추출·재이용·재배포 금지 범위와 출처/실제 취득일/면책·문의/갱신 안내를 확장했고 독립 라이선스 권리는 보존한다. 취득2026-12-10 15:55:03 JST·피드20260921·2027-03-12까지, 미확인 연말연시 차단. [기록](research/ALIGHTING_TIMER_TIMETABLE_RESEARCH.md#2026-12-10-린카이선-하차-알림-반영), [고지](../assets/licenses/twr-rinkai-timetable-NOTICE.txt).

- **도쿄메트로 하차 알림9개 노선:** 기존 한조몬선에 긴자/마루노우치(지선)/히비야/도자이/지요다(기타아야세)/유라쿠초/난보쿠/후쿠토신8개 노선을 추가했다. 같은 공식 ODPT 기본 라이선스 GTFS와 사용자 제공 조건부 회신/네 기준을 적용하고 타사 직통 구간은 제외한다. 추가8개 노선8,712편/158,448정차행을 기존과 같은 인증 암호화 자산으로만 배포한다. 원본/ODPT토큰은 앱 번들에서 제외하고 로컬 키/생성 키 코드는 공개 Git에서 제외한다(실행에 필요한 키는 네이티브 코드에 존재). 출처·실제 취득일·피드/해시·가공/면책·문의·데이터 보호/갱신 조건은 앱 설정·도움말·라이선스 목록에 연결했다. [공식 원본·구현·전수 대조 기록](research/TOKYO_METRO_ALIGHTING_EXPANSION_2026-12-10.md), [추가8개 노선 고지](../assets/licenses/tokyo-metro-timetables-NOTICE.txt).

- **도쿄메트로 한조몬선 하차 알림:** 사용자가 제공한 ODPT 문의·조건부 회신을 근거로 기본 라이선스 GTFS의 메트로 구간14역·994편을 앱 전용 검색 모델로 가공했다. AES-256-GCM 보호 자산만 번들하고 원본·토큰·평문·키 소스는 공개 Git에서 제외한다. 앱 설정/하차 도움말에 한영일 이용약관(추출·재이용·재배포·이를 위한 역공학 금지), 출처·취득일·면책·개발자 연락처를 제공하고 라이선스 목록에도 등록했다. 별도 공개 라이선스 권리는 제한하지 않는다. 보호 충분성·다른 사업자 일괄 승인이 확정된 것은 아니며 기존 갱신 의무는 유지한다. [문의 전문·범위·갱신 운영](research/ODPT_EMBEDDED_TIMETABLE_CORRESPONDENCE_2026-12-09.md), [앱 고지](../assets/licenses/tokyo-metro-hanzomon-timetable-NOTICE.txt).

- **나고야 히가시야마선 하차 알림(발차 기준):** [나고야시 역별 포켓 발차표2025-03-29개정](https://data.bodik.jp/dataset/231002_7107070000_subway-timetable/resource/46beb3f0-6707-46ee-9d9d-2b3bb2567965)(CC BY4.0)만으로 조건부 열차 연결을 가공했다. 도착표가 아니며 도착역 발차 기준90초 또는120초 전(기본120초)을 제공한다. 공식 첫차/막차 웹자료·상용 API의 도착값은 앱에 넣지 않았다. [출처·가공·제한 고지](../assets/licenses/nagoya-higashiyama-timetable-NOTICE.txt)를 앱 라이선스 목록에 등록했다. [구현 기록](research/ALIGHTING_TIMER_TIMETABLE_RESEARCH.md#2026-12-09-히가시야마90초-선택-추가).

- **후쿠오카시 지하철 하차 알림:** 교통국의 공식 공항·하코자키/나나쿠마 Excel(CC BY 4.0·시 오픈데이터 규약)을3노선 시간표로 가공했다. 공식令和8年度 사업개요의 수치형 표준 정차시간으로 중간역 도착을 추정하며 실제 열차별 도착 데이터로 표방하지 않는다. PDF·로고·이미지는 배포하지 않는다. 출처/가공/추정/라이선스는 [앱 고지](../assets/licenses/fukuoka-timetable-NOTICE.txt), 원본 해시·범위는 [구현 기록](research/ALIGHTING_TIMER_TIMETABLE_RESEARCH.md#2026-12-08-후쿠오카3노선-구현)에 보관했다. 상용 API·민간 GTFS는 앱에서 사용하지 않는다.

- **도에이 지하철 시간표:** 도쿄도 교통국·공공교통 오픈데이터 협의회의 [정규 GTFS](https://ckan.odpt.org/dataset/train-toei)(CC BY 4.0)를 미타선27역·신주쿠선21역·아사쿠사선20역·오에도선38역의 정차·발착·운행일 데이터로 가공했다. 직통 타사 구간, 운임표, GTFS-Pathways는 번들에 넣지 않는다. [출처·가공 고지](../assets/licenses/toei-mita-timetable-NOTICE.txt)를 앱 라이선스 목록에 등록했다.

## 전국 역 스탬프 조사 보관 (2026-11-18)

구형 도구 화면을 종료하면서 전국 카탈로그·노선 순서·명칭·운영사 데이터는 [개발용 보관소](../tool/station_stamp_archive/README.md)로 옮겼다. 보관본을 앱에 넣지 않으며, 홈 수첩 지원 노선에 필요한 기존 역 코드만 별도 인덱스로 생성한다. 아래 출처·고지와 Yoiko 유래 코드의 독립 재배포 제한은 그대로 적용된다.

## 홈 수첩 미도스지선 (2026-11-19)

JR 오사카 순환선도 기존 철도 ID, 앱 내 이용 허가가 있는 역 코드, 위키데이터 P625 좌표를 같은 방식으로 재사용한다. [출처와 적용 범위](design/stamp-book-osaka-loop-2026-11-19/IMPLEMENTATION.md). JR 서일본 공식 노선도와 로고를 앱 자산으로 복제하지 않았다.

오사카 메트로 공식 자료는 역명·순서·IC 이용 범위 확인에만 사용하고 원문 지도나 로고를 앱에 넣지 않았다. 기존 N02 노선 ID, 앱 내 사용 허가가 있는 Yoiko 유래 코드, 기존 Wikidata P625 CC0 좌표를 재사용했다. 도장 그림 20개는 공식 역 도장과 무관한 앱 창작물이다. [구현과 출처](design/stamp-book-midosuji-2026-11-18/IMPLEMENTATION.md).

## 새 수첩 주오·소부선 확장 (2026-11-17)

기존 JR 동일본 미타카–치바39역 ID/순서·CC0 좌표를 재사용하고,공유3역은 야마노테선 도장과 기록을 함께 사용한다. 나머지36개 중심 그림은 내장 이미지 생성 도구로 제작한 단색 투명 WebP이며 공식 도장/로고를 복제하지 않았다. 기존30개 그림의 해시는 불변이다. [프롬프트·자산 해시·표현 한계·좌표 출처](design/stamp-book-chuo-sobu-2026-11-17/IMPLEMENTATION.md)를 보존한다. 기존 역 코드·한국어/영어 이름 허가와 재배포 조건은 변경하지 않는다.

## 홈 야마노테선 스탬프 수첩 (2026-11-17)

후속2차에서 홈 파일럿의 중심 그림30개를 내장 이미지 생성 도구로 새로 제작한 단색 투명 WebP로 교체했다. 공식 도장·로고·외부 이미지 원본을 사용하지 않고 원형 테두리와 일본어 역명은 앱에서 조합한다. [현재 원장·자산 해시·한계](design/station-stamps-simple-2026-11-17/IMPLEMENTATION.md)를 보존한다. 아래 자체 코드 선화 설명은 초기 구현 이력이며 현재는 이미지 오류 시 폴백으로만 유지한다. 역명/코드/좌표의 기존 허가 조건은 동일하다.

새 홈 파일럿의30역 도장은 자체 제작 선화이며 공식 역 도장/철도 로고 원본을 사용하지 않는다. 일부는 지역 특징, 일부는 이름·도시 풍경을 연상한 창작 모티프다. [역별 모티프·참고·제한](design/station-stamps-native-2026-11-17/IMPLEMENTATION.md)을 보존한다. 좌표는 기존 Wikidata P625 CC0 기반 `station_coordinates_by_code.json`의30개 지점을 재사용한 정적 투영용 목록이며 원본 asset과 자동 대조한다. 기존 역 코드·한국어/영어 역명 허가와 출처는 변경하지 않는다. 실제 선로 지도나 공식 노선도를 복제한 것이 아니다.

## 역 스탬프 회사 목록 정렬 (2026-11-16)

기존 컨택리스 회사 정렬에서 검토한 국토교통성 FY2023 사업자 연간 수송인원 합계(천 명)를79개 스탬프 회사에 연결했다. 원본 통계/별칭 검토/출처 고지는 재사용하며 버스·계열사·노선 통계를 새로 더하지 않는다. 도쿄권 우선은 기존 간토 지역 소속32회사라는 편집 조건으로, 인기 점수나 수송인원 자체를 수정하는 것이 아니다. [회사별 값·원본 행·ID·해시](research/station-stamps-2026-11-16-order/operators.json)와 [정렬 계약·한계](research/station-stamps-2026-11-16-order/OPERATORS.md)를 보존한다. 코드/역명/순서 데이터의 기존 이용 조건은 변경하지 않는다.

## 역 스탬프 역 순서 (2026-11-16)

현재 등록된382개 여객 수집 단위의 역 순서는 N02-25 철도/역 형상(CC BY4.0), 기존 공식 여객 경계 명세, 일본어 위키백과 기여자 역 목록62문서의 사실 대조로 가공했다. 단순 좌표 근접순/문자순/역 코드 숫자순을 쓰지 않는다. 표의 분기/스위치백/역사적 단축 나열을 명시 보정하고 실제 연결412구간으로 구성했다. 앱의 `stamp-station-order-NOTICE.txt`를 오픈소스 고지에 등록했다. 출처·응답 해시·문서 기여자/역사 링크는 [순서 원장](research/station-stamps-2026-11-16-order/order.json)에 보존하며, 해당 순서 가공 데이터/생성 맵은 적용되는 범위에서 CC BY-SA4.0으로 제공한다. 별도 IC 코드표 허가 조건과 앱 전체 라이선스는 변경하지 않는다. 원문 지도/사진/로고/문장 복제, HeartRails 정적 데이터 내장, Ekidata 등록 제한 우회는 하지 않았다. [방법·한계·재현](research/station-stamps-2026-11-16-order/RESULT.md).

## 역 스탬프 노선 기호 (2026-11-15)

사용자가 공식 파일 복제 대신 실제 노선기호 + 앱 자체 공통 배지를 선택했다. 공식 안내의 접두 문자 사실206노선을 연결하고163노선은 일반 철도 아이콘으로 유지한다. 원본 로고·글꼴·배색은 신규 앱 자산으로 복제하지 않는다. 이전 JY painter도 현재 화면에서는 자체 공통 배지로 대체했다. 사실 출처를 각 레코드에 기록하며, 자체 표현도 모든 상표/용도 조건의 법적 검토 완료를 의미하지 않는다. [전량 출처·제한·재현](research/station-stamps-2026-11-15/ROUTE_SYMBOLS.md). 아래 초기 확대의 일반 아이콘 설명은 이전 배치 기준이다.

## 역 스탬프 회사별 노선 정렬 (2026-11-15)

국토교통성 [철도통계연보 FY2023](https://www.mlit.go.jp/tetudo/tetudo_tk1_000074.html)의 공개 노선별 승객 수와 JR6사 노선별 수송밀도, 센다이시 FY2023 결산/후쿠오카시 FY2025 운수 실적의 수치 사실을 가공했다. 회사 합계로 노선 수치를 대체하지 않고 회사 안에서만 비교한다. 합산 계통은 같은 우선도, 미확인 항목은 이름순이다. 앱에 원본 Excel/PDF/공식 로고를 복제하지 않으며 가공 출처·원본 해시·행/열은 [정렬 검토표](research/station-stamps-2026-11-15/line-order/catalog.json)에 기록한다. 정부 통계와 각 운영사 자료의 출처 표시는 기존 허가 역 코드 데이터의 별도 재배포 금지 조건을 변경하지 않는다.

## 역 스탬프 다중 노선 (2026-11-15)

기존 N02 2025/CC BY4.0 역-노선 소속, Yoiko 허가된 앱 내부 코드 식별, 기존 한영 역명 자료를 재사용하고 공식 운영사 IC 범위 사실을 대조했다. EMV 지원 판정을 IC 지원으로 전용하지 않았다. 앱에는 필요한 명칭/통합 ID/코드 검증/대상·제외 정보만 연결한다. 공식 지도·PDF·로고 원문을 신규 앱 자산으로 복제하지 않았으며 추가 노선은 일반 철도 아이콘을 사용한다. 원천 코드표 별도 재배포 금지와 기존 출처 고지를 유지한다. [공식 근거와 재현 자료](research/station-stamps-2026-11-15/RESULT.md).

추가 코드9개에는 기존 Wikidata CC0 역 좌표7개를 명시적 운영 이관 동일역 대응으로 재사용하고, 신규2역의 공식 소속/명칭과 Wikidata P625를 대조했다. 근거는 `tool/lib/stamp_coordinate_additions.mjs`, 앱 전체 좌표8,488개+복합그룹22개·보류57개. 새로운 지도/사진/공식 구내도 복제는 없다. 코드/좌표의 출처와 각각의 사용 조건은 서로 대체되지 않는다.

## 공식 역 구내도 링크 (2026-11-13, 앱 연결)

-4단계 승인에 따라 검증 준비본의881항목/1,090링크를 앱asset/pubspec에 등록했다. 기존 코인락커형 화면·역명5모드·한영운영사/문구·외부브라우저 선택 열기를 구현했다. `station-maps-NOTICE.txt`를 LicenseRegistry에 연결했다. 지도 원문/이미지 복제는 없고 명칭·URL·독립 번역/범위만 포함한다. [앱 구현·검증](release/STATION_MAPS_2026-11-13.md). 아래는3단계 준비 이력이다.

- [3단계 준비본](research/station-maps-2026-11-13/phase3/prepared-catalog.json)은 기존 코인락커 placeId에 공식 운영사/역명·URL·지도 범위·확인일·문서 언어 근거만 연결한다. 881검색항목/1,090링크이며 지도 이미지·PDF본문·로고·사진은 포함하지 않는다. 기존 MLIT 파생 이름과 내부 역 식별 자료의 조건은 변경하지 않으며 Yoiko 코드표를 재배포하지 않는다.
- 단순 외부 링크 준비이지 콘텐츠 재사용/복제 허가 취득이 아니다. 원격 HTML/바이너리 샘플은 검증 용도로만 읽고 공개 준비본에는 포함하지 않았다. 174후보 보류/2오연결 제외,언어 미확인453을 유지한다. UI·pubspec 등록·실기기 외부열기는4단계이며 아직 미구현이다. [검증·한계](research/station-maps-2026-11-13/phase3/RESULT.md).

## 코인락커 외부 안내 링크 (2026-11-04 확대)

- 독립 편집한10지역1,000검색항목·1,934고유기사URL(링크버튼1,950개)과 운영사/구역 이름·독립 범위주의만 assets/data/coin_locker/catalog.json에 포함한다. 사진·지도·본문·요금표·락커개수·실시간공실은 복제/집계하지 않는다. 미이츠케타·시오리·가이드 고정순서이며 공식제휴/추천순위가 아니다. 사이트명·구역명을 표시하고 사용자가 선택했을 때 외부브라우저로 연다. 카드/검색어/GPS를 URL에 첨부하지 않는다.
- [3단계 출처·정책·주의](research/coin-locker-links-2026-11-03/PHASE3_REVIEW.md), [출처고지](../assets/licenses/coin-locker-links-NOTICE.txt), 현행 생성기 `tool/expand_coin_locker_catalog.mjs`. 미이츠케타는 전페이지링크허용을 확인했고 시오리/가이드는 단순링크 사전허가 요구를 발견하지 않았으나 콘텐츠재사용 허가로 해석하지 않는다. 외부사이트 정책/현황은 변경될 수 있으며 앱의 공개자료확인일은 현장조사일이 아니다.
- 검색용 원천경계는 MLIT N02 2025 CC BY4.0 파생명칭/소속을 사용한다. 기존 한국어 매핑은 Wikidata CC0 및 수동확인 역명을 재사용하고, 허가받은 Yoiko 코드는 운영사·노선·일문명 식별에 내부 사용한다. 원천코드표를 별도 코인락커 데이터로 재배포하지 않는다. 원천별 출처/범위·한일매핑·제외조합은 [앱 확대기록](research/coin-locker-links-2026-11-03/APP_EXPANSION_PROGRESS.md)에서 추적한다.

## 컨택리스 표시용 파생 데이터 (2026-10-31, 개발 구현)

- `tool/build_contactless_data.mjs`가 연구 원본과 별도로 필요한 명칭/ID·지역·판정·독립 조건요약·역/개찰구 사실·출처표시만 `assets/data/contactless/catalog.bin`에 연결한다. 원본/로그/정책 전체/공식 이미지·지도·로고를 앱에 복제하지 않는다. N02 2025 CC BY4.0 및 Wikidata CC0의 출처·가공표시는 화면과 `assets/licenses/contactless-data-NOTICE.txt`/LicenseRegistry에 포함한다.
- 이 필드 분리는 운영사 일반 재사용·앱 심층링크 허가 취득이 아니다. 연구본 appReady:false,출처별 허가 미확정,표시본releaseReviewPending:true를 유지하고 공개배포 검토는5단계에 남긴다. 외부URL 동작 없음. [필드별 포함/제외 검토](design/contactless-2026-10-31/IMPLEMENTATION.md). 아래 앱 미등록은 연구 JSON 원본/당시 준비단계 설명이다.

## 컨택리스 앱용 이름 준비본 (2026-10-30, 앱 미등록)

- [1단계 준비 자료](research/contactless-app-data-2026-10-30/README.md)는 기존N02 2025/CC BY4.0 연구의596개 조합/176사ID·원명과 자체 명칭 편집·EMV 조사 참조를 연결한다. N02 출처·집계/속성 보정·편집 사실과 원본 연구SHA-256을 생성JSON에 보존한다. 앱asset/pubspec 등록은 하지 않았다.
- 운영사/자치단체·운수국/회원 제공 소개 사이트는 일본어 이름/개칭·폐선/휴지·구간 날짜의 사실 확인과 링크에 사용했다.379개 출처 메타데이터만 공개 준비본에 연결했고 전문/노선도 이미지/로고는 복제하지 않았다. 한국어176사/596노선은 자체 편집 초안이지 공식 번역이 아니다. 날짜 없는 회원 소개는 명칭/지역 근거에 한정하며58개 후속 현행성은 별도 필드로 구별한다. 검색색인만 읽은 코미나토는 원문 미확보로 명시한다. QR패스/교통IC 도안을EMV근거로 전용하지 않으며 실제 인쇄/기준일과 확인일을 분리한다. PDF스킬로 JR/사철·시전/법정표·요로/욧카이치/사카모토 외에도 아오모리2026연감의FY2024표·미즈마 현재링크2020시간표·히타치나카2026미래계획지도 관련면을 렌더/시각 대조했다. 시간값/원문/이미지는 공개하지 않고 출처의 가공금지 안내를 보존했다. 읽지 못한 달력·동적placeholder·숨김HTML주석·민간기사 미확인 날짜는 확정으로 채택하지 않았다.1단계 검토 완료 후에도9개 미확정과 출처별 시점 한계를 보존하며,운영사 콘텐츠 이용조건·앱 배포 가능성은2단계에서 별도 확인한다. Yoiko 역코드CSV·카드 기록은 이 생성기에 사용하지 않는다.
- 추가 명칭/QID·운영사 관계의 구조화 데이터는[Wikidata CC0](https://www.wikidata.org/wiki/Wikidata:Licensing)다.1897개 명칭 후보/392개 운영사 메타데이터 행 중 자동 채택은0이며 수동 정체성/읽기 대조297개만 준비본에 반영했다. 법정 목록/현행성/EMV 증명으로 전용하지 않는다. PDF 렌더·원본 후보는`.private-backups` 작업 사본으로만 보관하며 공개 준비물은 최소 명칭·ID·편집 메모/출처 링크다.1단계 준비본을 앱asset으로 등록한 것은 아니다.

## 이용내역 상세 역 좌표 지도 (2026-10-27)

- 후속 자료 `station_coordinate_additional_locations.json`에 시설 4개의 Wikidata P625(CC0)와 복합역/구간 22개의 명시적 구성원 72개를 추가했다. 현재 asset은 단일 8,479개/그룹 22개다. 시설의 일본 P17·공식 주소/정체성과 구간 역 목록을 공식 철도사·교토시 안내로 대조했다. 좌표/식별자·출처 URL만 사용하고 본문/이미지/외부 사업자의 데이터셋은 복제하지 않았다. 구성원 좌표는 기존에 검증된 동일 코드 point를 재사용하며 Yoiko 허가 조건은 그대로다. [출처·현황](research/STATION_LOCATION_GROUPS_2026-10-27.md). 아래 8,475개는 후속 확장 전 기록이다.

- `station_coordinates_by_code.json`은 코드별 Wikidata QID에 P625 좌표를 연결한 8,475개 코드의 공개 위치 자료다. 기존8,032개에 신규444개·기존 QID 보정164개·오연결 제거1개를 반영했다. 구조화 데이터는 [Wikidata CC0](https://www.wikidata.org/wiki/Wikidata:Licensing)이며 이용 조건은 `assets/licenses/wikidata-station-coordinates-CC0.txt`에 포함했다. Yoiko의 별도 사용 허가 조건을 변경하지 않는다.
- 추가 조사는 공개 일본어 이름/별칭·일본P17·노선P81·운영사P137 및 P625 부분 한정자를 사용했다. 일본어 Wikipedia는 pageprops QID 식별자 탐색에만 사용하고 본문/이미지/좌표는 복제하지 않았다. 공식 철도사 페이지는 주소·역 정체성의 사실 확인에만 사용했다. 정적 보완·보정·검토JSON에 QID와 근거 URL을 보존하며 원본 역 CSV/한글명은 그대로다. [전체 결과와83개 보류](research/STATION_COORDINATE_COMPLETION_2026-10-27.md).
- 생성 시 일본어 역명과 유일 좌표를 대조하고 앱에서 완전 코드·역명·사업자·노선이 현재 자료와 일치할 때만 사용한다. 미확정/복수 후보·좌표 없는 역은 지도에서 제외한다. 출입구·과거 위치·이전/폐역 여부까지 보장하는 자료는 아니며 실제 이동 경로도 아니다.
- 지도 배경은 `google_maps_flutter` 2.18.1과 Google Maps SDK for Android로 표시한다. 지도 안 Google 로고·저작권 표시는 유지한다. 배경 지도는 CC0 자료가 아니며 Google 이용약관을 따른다. Map ID·고급 마커·Geocoding·Places·Routes를 사용하지 않는다.
- 설정·재생성·실기기 검증과 비용/개인정보 제한은 [역 지도 가이드](agent/HISTORY_STATION_MAP_GUIDE.md)를 따른다.

## Kitaca/manaca 판별 특징 (2026-10-26)

- [미보유 카드 조사](parsing/UNOWNED_IC_CARD_BRAND_RESEARCH.md)에 고정 커밋·라이선스·실물 검증 한계를 기록했다. 서비스 식별자 몇 개의 공개 사실을 대조해 기존 앱 판별기를 독립 확장했으며 외부 구현·전체 데이터셋·원본 테스트는 복제하지 않았다. 새 라이브러리나 외부 데이터 asset을 앱에 편입하지 않았다.
- Kitaca `208B+20CB`, manaca `9888+98CC`는 공식 독점 할당 또는 전 세대 검증을 보증하지 않는다. PiTaPa/SUGOCA는 적용하지 않았다. 두 브랜드 전용 디자인 자산도 추가하지 않았다.

## 스이카 계열 소형 아이콘 (2026-10-25)

- 사용자가 제공한 실물 카드 디자인을 대조한 뒤 승인한 단순화 시안(회색 바탕·초록 사선·겹친 검정/초록 원)을 `SuicaCardIcon`의 `CustomPainter`로 구현했다. 원본 카드 이미지·글자·펭귄·공식 로고 파일은 앱에 포함하지 않는다.
- 특정 실물 카드의 종류를 재현하는 자산이 아니라 제한된 판별 결과의 계열 표시용이다. 공식 발행사 제공 자산이나 공식 앱으로 표기하지 않는다. 다른 카드용 디자인은 이번에 추가하지 않았다.

## ICa 기록 형식 참고

- 참고 프로젝트: [webarata3/ica_reader](https://github.com/webarata3/ica_reader), 커밋 `df8993b07d04bcec63abfbe1b15668629bb256b0`.
- 시스템 `80EF`·이력 서비스 `898F`, 날짜·금액·잔액 배치를 참고해 Android 읽기와 보수적 파서를 독립 구현했다. 원본 앱의 로컬 DB·위젯·화면은 편입하지 않았다.
- 원본 LICENSE 표기는 MIT, 저작권자는 `Copyright (c) 2022 webarata3（ARATA Shinichi）`다. 원문 허가/면책 고지를 `assets/licenses/ica-reader-MIT.txt`에 포함하고 앱 라이선스 화면에도 등록했다.
- 공개 구현 근거이지 발행사의 공식 형식 보증이나 모든 세대 실기기 검증을 뜻하지 않는다. 구현/제한은 [ICa 문서](parsing/ICA_READ_COMPATIBILITY_ANALYSIS.md)를 따른다.
- 버스/충전 구분은 공개 형식 조사 [北陸鉄道 ICa](http://jennychan.web.fc2.com/format/ica.html)의 898F byte 10 의미와 승차·차내 충전 예제를 추가 대조했다(2026-10-25). 원문 표·예제 블록·코드를 복제/배포하지 않고 코드값의 의미만 독립 구현했다. 알려진 코드와 금액 부호가 일치할 때만 분류하며, 회사명·정류장·할인 정보는 추가하지 않았다.

## 현재 앱에 포함된 역 데이터

앱은 `Yoiko 自動改札機の研究`의 역 코드 데이터 8,546행을 사용한다. 기존8,537행에 2026-11-15 공개 원문을 대조한 IR8/오미1행을 추가했다. 충돌4코드의 기존 해석은 임의 교체하지 않고 신규 스탬프 획득에서 격리했다. [추가 대조/한계](research/station-stamps-2026-11-15/SECOND_AUDIT.md).

- 원본 페이지: `https://ja.ysrl.org/atc/station-code.html`
- 앱 asset: `assets/data/stations/yoiko_station_codes.csv`
- SHA-256: `c98fa37571057b84b86d71c6cf803913d616fb7b346d9e7a761125eb0d6ddb9c`
- 앱 내 조건 고지: `assets/licenses/yoiko-station-data-TERMS.txt`
- 원본 export: `yoiko_station_export/station_codes.csv` (수정하지 않으며 Git 추적 제외)

CSV에는 지역·노선·역 코드와 사업자명·노선명·역명이 들어 있다. 완전 키 8,546개는 모두 고유하다. 지역이 확실하지 않을 때는 임의로 역을 확정하지 않고 후보 또는 원시 코드를 유지한다. 추가분은 원천 사용 허가를 그대로 따르며 별도 CC BY 자료로 재라이선스하지 않는다.

## 사용 허가 조건

프로젝트 소유자가 2026-08-09에 전달한 허가 조건은 다음과 같다.

- データの正確性を保証しない
- データの変更や訂正を通知しない、義務がない
- データ公開は予告なく中止する場合がある
- データ単体での再配布は有償、無償を問わず許可しない
  (アプリケーションとの同時配布は問題ありません)
- データ使用による責任を一切負わない(損害は一切補償しない)

따라서 데이터 파일만 별도로 재배포하지 않는다. 앱과 동시에 배포하는 asset으로만 포함하며, 설정의 라이선스 화면에도 위 조건을 표시한다.

## 프로젝트 보완 역 데이터

프로젝트가 실제 익명 fixture와 공개된 교통사업자 역 순서·공식 안내를 대조해 만든 보완 매핑은 Yoiko 원본과 별도 파일로 관리한다. 이후 다른 사업자·지역의 보완 데이터도 같은 파일 형식과 출처 표기 원칙을 따른다.

- 보완 asset: `assets/data/stations/verified_station_overrides.csv`
- 라이선스 고지: `assets/licenses/project-supplemental-station-overrides-CC-BY-4.0.txt`
- 라이선스: [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/)
- 권장 출처 표기: `IC Card Reader / yohan020 supplemental station overrides (CC BY 4.0)`

각 행의 `evidence`, `source_note`, `source_url`은 근거 수준과 확인 경로를 나타낸다. `verified_fixture`는 공개하지 않는 익명 실물 카드 fixture로 확인한 값이며, `inferred_sequence`는 공식 역 순서와 카드 코드의 제한된 패턴을 함께 사용한 추론값이다. 추론값을 공식 코드표나 실물 카드로 직접 검증한 값처럼 표시하지 않는다.

CC BY 4.0은 프로젝트가 만든 매핑, 수동 한글 표기, 근거 분류, 출처 주석과 편집 구성에만 적용된다. 역명·공개 사실·코드값에 독점 권리를 주장하지 않으며, Yoiko 원본 데이터·Wikidata·각 교통사업자 자료 등 제3자 자료의 조건을 변경하거나 재라이선스하지 않는다. 익명 fixture 원문은 이 asset과 저장소에 포함하지 않는다.

## 영문 역명 보조 데이터

- 앱 전용 영문 역명은 Japan Station Master v2.1.2(CC BY 4.0)의 ODPT·Wikidata 명칭, 기존 MLIT 역 식별 자료, 공식 운영사/지역 자료와 동일 QID로 확인한 위키백과 문서 제목을 대조해 만든다. 원본 CSV·문서·지도는 앱에 배포하지 않으며 기계 로마자 표기를 근거 없이 사용하지 않는다.
- [연결 범위·재현·출처](release/ENGLISH_STATION_NAMES_2026-11-09.md), [코드별 추적표](release/english-station-name-coverage.json). 필수 원천 고지와 가공 내용은 `assets/licenses/english-station-names-NOTICE.txt` 및 앱 오픈소스 라이선스에 표시한다. 기존 Yoiko 별도 사용 허가는 바꾸지 않는다.

## 한국어 역명 보조 데이터

일본어 역명에 대한 한국어 표기는 Wikidata의 구조화 데이터에서 생성한다. 생성 결과는 일본어 역명 문자열이 아니라 Yoiko의 `지역·노선·역 코드` 완전 키에 연결한다.

- 생성 asset: `assets/data/stations/station_names_ko_by_code.csv`
- 수동 보완 asset: `assets/data/stations/manual_station_names_ko_by_code.csv`
- 생성 도구: `tool/generate_wikidata_station_korean_labels.mjs`
- 앱 실행 중 외부 API 호출: 없음
- 출처·고지: `assets/licenses/wikidata-station-names-CC0.txt`

Wikidata의 구조화 데이터는 CC0 Public Domain Dedication으로 제공된다. 생성기는 Yoiko 각 코드의 일본어 역명과 Wikidata의 일본어 역명 후보를 대조한 뒤, 연결 노선(`P81`)의 일본어 라벨도 함께 비교한다. 동명 역은 노선까지 일치하는 하나의 Wikidata 항목일 때만 생성 asset에 넣는다. 예를 들어 도쿄 日本橋와 오사카 日本橋는 각각 별도 코드에 `니혼바시역`과 `닛폰바시역`으로 기록된다. 노선 근거가 없거나 후보가 여럿이면 추측하지 않고 제외한다. 2026-08-17 전체 재생성 결과는 8,042개 코드이다. 앱은 표시할 때 Wikidata 생성 한글명 끝의 `역`만 일괄 제거하며, 수동 보완 표기는 입력값을 그대로 유지한다.

데이터를 갱신할 때는 다음 명령을 실행한다. 조회 캐시는 `tool/.cache/`에만 남고 Git에 포함하지 않는다.

```powershell
node tool/generate_wikidata_station_korean_labels.mjs --refresh
```

### 직접 검증한 한글 표기 추가

Wikidata 생성 파일은 다음 생성 작업에서 다시 만들어지므로 직접 수정하지 않는다. 직접 조사·검증한 표기는 `assets/data/stations/manual_station_names_ko_by_code.csv`에 다음 형식으로 한 줄씩 추가한다. localhost 문의 관리 화면의 한글 표기 요청 상세에서는 검토·확인 후 이 파일에 코드별 행을 추가하거나 같은 코드를 교체할 수 있다. 같은 일본어 역명이 생성 데이터에 있어도 수동 표기가 우선한다.

```csv
region_code,line_code,station_code,station_name_ja,station_name_ko,source_note
0,227,52,日本橋,니혼바시,직접 발음 조사 2026-08-16
```

`source_note`에는 확인 방법 또는 출처를 짧게 남긴다. 이 파일은 비어 있는 헤더만으로도 유효하며, 새 줄을 추가한 뒤 `flutter analyze`와 `flutter test`를 실행해 확인한다.

## 기존 참고 자료

`ic_card_export/`는 수정하지 않는 참고 자료이며 Git 추적에서 제외한다. 기존 Suica Viewer CSV와 MIT 고지는 앱 asset에서 제거했지만 분석 참고 자료는 원본 폴더에 그대로 둔다. Kotlin·PostgreSQL·기존 Dart 코드는 개념과 검증 규칙만 참고하고 앱 구조에 맞게 재작성한다.

## 프로젝트 코드 라이선스

별도 조건이 명시된 데이터 asset과 제3자 자료를 제외한 프로젝트 소스 코드는 루트의 [`LICENSE`](../LICENSE)에 따라 MIT License로 제공한다. 코드 라이선스는 Yoiko 데이터의 동시 배포 조건이나 외부 데이터의 원래 라이선스를 대체하지 않는다.

## 교통패스 비교용 도쿠나이 역 목록

## 삿포로 지하철 1일권·도니치카 킵 파생 운임 데이터

`삿포로 지하철 1일권`과 `도니치카 킵`은 46개 물리 역의 인접 영업거리로 최단 영업거리를 계산하고, 2026년 성인 거리 구간 운임을 적용한다. 삿포로·오도리 환승역은 각 한 역으로 통합한다.

- 상품 조건: 지하철 전용 1일 승차권 성인 ¥830, `ドニチカキップ` 성인 ¥520. 앱은 성인 일반 운임만 비교한다.
- 사용 범위: 삿포로시 지하철 전 구간. `ドニチカキップ`은 토·일·공휴일 및 12월 29일~1월 3일에만 이용할 수 있으며, 앱은 이용일을 판정하지 않고 사용자가 조건을 확인한 뒤 직접 선택하게 한다.
- 상품 공식 안내: `https://www.city.sapporo.jp/st/josyaken/card.html`
- 운임 기준·오픈데이터: `https://www.city.sapporo.jp/st/josyaken/ryokin/ryoukin.html`, `https://ckan.pf-sapporo.jp/dataset/st_ryoukin`
- 라이선스·앱 내 고지: `assets/licenses/sapporo-subway-1day-DATA-NOTICE.md`

운임 구간 규칙은 札幌市交通局事業管理部営業課의 CC BY 4.0 공개 데이터와 공식 안내를 대조했다. 역 순서·인접 영업거리 기반 파생 데이터는 Wikipedia contributors의 CC BY-SA 4.0을 따른다. 다른 회사 환승, 할인 및 소아요금은 자동 계산하지 않는다.

## 나가사키 전기궤도 1일·24시간권 파생 운임 데이터

`나가사키 전기궤도 패스`는 사용자 제공 검증 패키지의 38개 정류장과 1,406개 방향별 성인 IC·터치 결제 운임을 앱용 CSV로 포함한다. `昭和町通`의 단방향 정차를 반영하므로 운임표는 무방향 역쌍이 아니라 출발→도착 순서를 보존한다.

- 상품 조건: 一日乗車券 성인 ¥600, 24時間乗車券 성인 ¥700
- 사용 범위: 長崎電気軌道 노면전차 전 노선. 버스는 포함하지 않는다.
- 운임 기준: IC·터치 2구간 이내 ¥110, 그 외 ¥150. 지정 정류장에서 동일 카드로 30분 안에 환승하면 적용되는 조건부 할인값을 포함한다.
- 앱 asset: `assets/data/pass_comparison/nagasaki_electric_tramway_stations_2026.csv`, `assets/data/pass_comparison/nagasaki_electric_tramway_fares_2026.csv`
- 공식 검증: `https://www.naga-den.com/relays/download/9/1789/155//?file=/files/libs/6996//202603271529469650.pdf`, `https://www.naga-den.com/relays/download/382/1540/41//?file=/files/libs/6413//202510010100435309.pdf`
- 라이선스·앱 내 고지: `assets/licenses/nagasaki-electric-tramway-DATA-NOTICE.md` (Wikipedia contributors의 CC BY-SA 4.0 출처·변경 고지 유지)

공식 PDF·운임표·노선도·로고는 검증용으로만 사용하며 앱에 포함하지 않는다. 실제 환승 시간·탑승 경로 및 기간 한정 할인은 자동 판정하지 않는다.

## 교토 지하철 1일권 파생 운임 데이터

`교토 지하철 1일권`은 기존 `교토 지하철·버스 1일권`과 같은 교토시영 지하철 역·역간거리·성인 운임대 asset을 공유한다. 별도 복제 asset을 만들지 않아 앱 진입 후 같은 캐시 결과를 재사용한다.

- 상품 조건: 성인 ¥800, 어린이 ¥400. 앱은 성인 일반 운임만 비교한다.
- 사용 범위: 교토시영 지하철 전 구간, 이용일 당일 영업 종료까지. 24시간권이 아니다.
- 상품 공식 안내: `https://www.city.kyoto.lg.jp/kotsu/page/0000028376.html`
- 운임 원천: 교토시 오픈데이터 `京都市営地下鉄 駅間距離・運賃` (`https://data.city.kyoto.lg.jp/dataset/00024/`)
- 라이선스·앱 내 고지: `assets/licenses/kyoto-subway-1day-DATA-NOTICE.md`, CC BY 4.0

다른 회사 환승, 할인, 별도 요금 및 소아요금은 비교하지 않는다.

## 오카야마·구라시키 tabiwa 구루링 패스 파생 운임 데이터

앱은 사용자 제공 검증 패키지에서 정리한 JR 서일본 적용 구간의 역·운임 데이터와 시내 교통 대표 운임을 앱용 CSV로 포함한다.

- JR 역·운임 asset: `assets/data/pass_comparison/okayama_kurashiki_gururin_stations_2026.csv`, `assets/data/pass_comparison/okayama_kurashiki_gururin_fares_2026.csv`
- 운임 기준: 오카야마 전기궤도 전선 성인 정액 ¥160은 정확 운임으로, 시모덴 버스는 노선별 대표 운임으로 분리한다.
- 공식 조건 확인: JR 서일본 tabiwa의 `岡山・倉敷 tabiwaぐるりんパス` 상품 안내 및 tabiwa 상품 페이지
- 데이터 라이선스: CC BY-SA 4.0. 원본 패키지의 `LICENSE_DATA.md`, `THIRD_PARTY_NOTICES.md`, `SOURCE_MANIFEST.csv`의 저작자 표시·변경 고지를 유지한다.
- 앱 내 고지: `assets/licenses/okayama-kurashiki-gururin-fares-DATA-NOTICE.md`

JR 운임은 패스 대상 35개 역의 방향별 성인 운임만 비교한다. 시모덴 버스는 실제 정류장·노선·운행일·할인에 따라 운임이 달라질 수 있으므로 대표값을 추정으로 표시한다. 관광시설, 렌터사이클, 특별 좌석, 할인 및 대상 밖 환승은 손익 계산에서 제외한다. 공식 원문 운임표·이미지·로고는 asset에 포함하지 않는다.

## 홋카이도 레일패스 파생 운임 데이터

앱은 아래의 사용자 제공 검증 패키지에서 생성한 앱용 asset을 포함한다. 원본 CSV는 검증·갱신용으로 보관하고, 95,790개 기본 운임은 역 번호 기반 binary 인덱스(`hokkaido_rail_pass_minimum_fares_2026.bin`)로 변환해 배포한다.

- 역 master: `assets/data/pass_comparison/hokkaido_rail_pass_stations_2026.csv`
- 성인 기본 운임: `assets/data/pass_comparison/hokkaido_rail_pass_minimum_fares_2026.csv`
- 보수적으로 검증된 특급 역쌍: `assets/data/pass_comparison/hokkaido_rail_pass_limited_express_safe_pairs_2026.csv`
- 원본 검증 패키지: `hokkaido_rail_pass_fare_db_2026/`
- 데이터 라이선스: CC BY-SA 4.0. 원본의 `LICENSE_DATA.md`, `THIRD_PARTY_NOTICES.md`, `SOURCE_MANIFEST.csv`와 변경 고지를 유지한다.

일반 운임은 JR홋카이도 재래선의 성인 기본 운임만 사용한다. 특급은 `limited_express_safe_pairs`에 있는 정규 열차·방향별 공통 정차역쌍에서만 선택할 수 있으며, 보통차 지정석 포함 운임을 적용한다. 특급 정차역의 공식 시간표·안내는 검증용으로만 사용하고, 원문 표·PDF·이미지는 앱에 포함하지 않는다. JR홋카이도 버스는 정확 운임이 아니라 1회 ¥300 예상값만 합산한다. 그린차, 관광·계절·SL 열차, 홋카이도 신칸센과 타사 구간은 계산 대상에서 제외한다.

정차역·다이어가 변경되면 특급 선택지와 운임표를 최신 공식 자료로 다시 검증해야 한다. 이 데이터는 실시간 운행 여부를 판정하지 않는다.

## 교통패스 비교용 도쿠나이 역 목록

도쿠나이 패스 Web 프로토타입의 역 자동완성은 JR 동일본의 도쿠나이 패스 공식 이용 가능 지역 안내를 바탕으로 만든 74개 역의 검색용 목록이다.

- asset: `assets/data/pass_comparison/tokunai_jr_data.json`
- 공식 안내: `https://www.jreast.co.jp/ko/multi/pass/tokunai_pass.html?lang=en`
- 용도: 패스 적용 JR 역 자동완성만 제공
- 포함하지 않는 정보: 역간 거리, 경로, 일반 운임, 운임 특례

이 목록은 운임표가 아니므로 일반 운임이나 손익을 산출하는 근거로 사용하지 않는다. 정확한 영업킬로·특례를 검증한 별도 운임 데이터가 확보되기 전에는 도쿠나이 패스의 자동 손익 계산을 활성화하지 않는다.

## 오사카 주유패스 자동 운임 파생 데이터

Web 검증 프로토타입과 Android 앱은 `assets/data/pass_comparison/osaka_amazing_pass_fares_2026.json`을 사용한다. 이 asset은 사용자 제공 검증 패키지의 인접 영업거리·공개 운임 규칙·특례를 앱용 구조로 변환한 것으로, 일반판 주유패스 대상 철도 183역과 동일 사업자 역쌍 성인 일반 운임 6,394건, 인접 철도 간선 196개, 검토한 사업자 간 환승 연결 27개, 오사카 시티버스 성인 일반 노선 정액 운임 ¥210을 포함한다. 관광시설 가치, 노선 검색 결과 원문, 시각표, 로고와 이미지는 포함하지 않는다.

사업자 간 경로는 정적 철도 그래프에서 영업거리와 환승 부담을 가중치로 사용해 추천한다. 시간표 기반 최속 경로가 아니며, 선택 경로를 사업자별 승차 구간으로 나눈 뒤 기존 운임표를 합산한다. 앱은 이 한계를 표시하고 사용자가 실제 이용 경로와 최신 공식 조건을 확인하도록 안내한다.

- 생성 도구: `tool/import_osaka_amazing_pass_fares.dart`
- 출처·제한 고지: `assets/licenses/osaka-amazing-pass-fares-DATA-NOTICE.md`
- 게이한 생산 데이터: `keihan.co.jp`를 사용하지 않고 Japanese Wikipedia의 인접 영업거리 사실과 일본 국토교통성 공개 운임 자료를 기준으로 독립 계산
- Wikipedia 관련 고지: Wikipedia contributors, CC BY-SA 4.0 및 Wikimedia 이용조건

생성기는 역·운임 행 개수, 누락 역, 중복 역쌍, 양수 운임, 2026년 패스 가격, 오사카 시티버스 운임과 게이한 출처 도메인을 검사하며 하나라도 어긋나면 asset을 교체하지 않는다. 파생 운임의 정확성을 보장하지 않으므로 프로토타입은 참고용으로 표시하고 실제 구매 전 최신 공식 안내 확인을 요구한다. 이 고지는 제3자 자료를 프로젝트 MIT License로 재라이선스하지 않는다.

## 데이터 해석 원칙

## 유이레일 패스 파생 운임 데이터

`assets/data/pass_comparison/yui_rail_stations_2026.csv`와 `yui_rail_fares_2026.csv`는 유이레일 19개 역·342개 방향별 성인 일반 운임을 포함한다. 역 순서와 영업거리는 Japanese Wikipedia의 `沖縄都市モノレール線`을 정규화한 CC BY-SA 4.0 파생 데이터이며, 유이레일 공식 운임 규칙·역별 운임 페이지 171개 고유 역쌍과 대조했다. 공식 전체 운임표·PDF·로고는 포함하지 않는다.

- 상품 조건: 24시간 ¥1,000 / 48시간 ¥1,800
- 출처·제한 고지: `assets/licenses/yui-rail-pass-DATA-NOTICE.md`
- 공식 확인: `https://www.yui-rail.co.jp/ticketinfo-ticket/ticketinfo/1day-pass/`
- 라이선스: [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/)

OKICA 등 결제수단별 할인, 다른 회사 환승과 소아요금은 자동 계산하지 않는다.

- 데이터 정확성은 보장되지 않으므로 역명 조회 결과를 카드 원문보다 우선하는 권위 정보로 취급하지 않는다.
- 지역 코드는 데이터에 `00`~`03`이 있고 기존 서비스의 경험적 힌트 `50 -> 01`, `F0 -> 03`을 제한적으로 사용한다. 공식 의미가 확인되지 않았으므로 확정 규칙으로 간주하지 않는다.
- 사업자 코드, 유효 기간, 공식 데이터 버전은 제공되지 않는다.
- 데이터가 변경되더라도 자동 크롤링하거나 런타임에서 원본 사이트에 접속하지 않는다. 갱신은 허가 조건을 확인한 뒤 명시적으로 수행한다.
- 한국어 역명은 보조 표기일 뿐이며, 원본 일본어 역명·역 코드·노선명은 변경하지 않는다.

## 개인정보 원칙

- 카드 IDm 원문: 영구 저장, 로그, 화면 표시, 분석 도구, 서버 전송 금지.
- 원시 이력: 한 레코드씩 로컬 저장 가능. 신고 시 사용자가 선택하고 미리보기·동의한 한 건만 전송 가능.
- 이름, 이메일, 기기 고유 ID, 현재 위치, 전체 이동 경로: 수집·전송 금지.
- 익명 fixture: IDm과 개인 메타데이터 없이 16바이트 블록과 기대되는 프로토콜 수준 결과만 포함한다.
