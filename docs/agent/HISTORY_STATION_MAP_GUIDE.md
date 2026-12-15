# 이용내역 상세 역 위치 지도

## 구조와 데이터

- **후속 확장 최신 상태:** 단일 위치8,479개 +복합역/구간22개(구성원72개) =8,501코드 지원이다. 원래 미지정82개 중 박물관3/분기점1과 다중 위치22개를 추가했고 도시구역13/전선·승차권43개만 비장소 코드로 남긴다. 명철学校前 폐역1개는 사용자 요청으로 추가 조사에서 제외한다. 아래8,475/83은 이 확장 전 기준이다. [다중 위치 가이드·현재 잔여 목록](../research/STATION_LOCATION_GROUPS_2026-10-27.md).
- 추가 추적 자료는 `tool/station_coordinate_additional_locations.json`이며 `build_additional_station_locations.mjs`로 명시된 구성원 코드를 검토/재생성한 뒤 기존 generator를 실행한다. asset schema1에 선택적groups목록을 추가했으며 기존 단일 좌표 레코드는 그대로다.
- 복합역은 `StationCoordinateRepository.findLocations`로 후보 전체를 얻는다. 기존find는 그룹에null을 반환하므로 단일 확정역으로 오인하지 않는다. 구성원은 전체 코드/이름/사업자/노선/QID/좌표까지 현재단일 자료와 같아야 하며 point/group충돌·중복·없는 구성원·잘못된kind는 거부한다.
- 그룹 지도는 후보 이름/사업자와 승차 쪽azure·하차 쪽rose를 사용한다. 같은 좌표는 역할/이름을 합치고 전체 후보 경계로 맞추며, 평균점 핀/첫 후보 자동 선택/경로선은 쓰지 않는다. ‘복합역·구간의 후보 위치’라는 짧은 구분과 기존220dp·12sp·라이트/다크 디자인을 유지한다. 구역/권종에 임의 대표역을 붙이지 않는다. 시설 좌표 추가는 카드 거래를 박물관 이용으로 새 분류한다는 뜻이 아니다.

- 철도 내역의 상세 정보와 오류 제보 버튼 사이에 `HistoryStationMap`을 둔다. 버스·충전·결제에는 표시하지 않는다.
- 철도 상세 진입 후 첫 프레임에서 네트워크를 확인하고, 검증된 인터넷·역 위치·키 설정이 유효하면 GoogleMap을 자동 생성한다. 로딩은 지도와 같은220dp 영역에 표시한다. 닫기/최초 보기 버튼은 없으며 `지도 새로고침`은 오프라인 안내 상태에서만 제공한다. 정상 지도·로딩·온라인의 위치/키/asset 오류에는 버튼을 표시하지 않는다. 새로고침은 네트워크를 다시 확인하고 platform view를 새 키로 교체한다. 좌표는 포함 asset에서 로컬 조회하며 별도 Geocoding/Places/Routes 호출은 없다.
- 기존 하늘색 AppSurface, 제목 w700, 12sp 핀 안내, 220dp 지도·둥근 모서리를 사용한다. 중복 승차/하차 역명 요약과 참고 장문·연결 전 안내는 사용자 요청으로 제거했다. 승차 azure/하차 rose 일반 마커이며 실제 이동 경로를 연결하지 않는다. 동일 좌표는 승차·하차 핀 하나로 합친다.
- `StationCoordinateRepository`의 공유 Future와 compute 파싱을 사용한다. 완전 역 코드와 현재 역명·사업자·노선이 일치해야 한다. 후보 충돌/좌표 없음/변경된 코드/중복 키는 추정하지 않는다.
- `node tool/generate_station_coordinates.mjs`로 Wikidata P625(CC0) 좌표를 재생성한다. 공개 QID만 전송하며 캐시는 `tool/.cache`에 둔다. 기존 한글 매핑 기반 자료에 독립적인 코드별 보완444개·기존 QID 보정164개를 합쳐 **8,558코드 중8,475개**를 연결했다. 구역/특수/복합82코드는 단일 점을 지정하지 않으며, 명철広見線 학교앞 폐역1개는 정확한 QID에 P625가 없어 잘못된 타지역 좌표를 제거했다. 좌표는 역 대표점이며 개찰구·출입구의 위치를 보장하지 않는다.
- 신규 연결은 `tool/station_coordinate_supplement.json`, 기존 연결 교체는 `station_coordinate_corrections.json`, 복수 좌표·과거 운영사는 `station_coordinate_reviews.json`, 제외/보류는 `station_coordinate_exclusions.json`·`station_coordinate_withheld.json`으로 관리한다. 원본 일본어 CSV 및 한글명 매핑은 수정하지 않는다. 보정 전QID·전체 코드·원본 사업자/노선/이름이 다르면 생성기를 중단한다.
- 새 후보는 한국어 라벨 유무와 무관하게 일본어 이름/별칭·일본P17·노선P81·운영사P137을 대조한다. 이름만으로 자동 연결하지 않는다. 공개P625가 여러 점이면50m 이내는 실제 점 하나만 사용하고, 더 떨어진 점은 P518 부분 한정자/공식 역 안내를 코드별 검토한 후 선택한다. 인접 역 좌표 복사/중간값/평균은 사용하지 않는다.
- 재생성 후 `node --test tool/test/station_coordinates.test.mjs`와 지도 Flutter 테스트를 실행한다. 전체8,558코드가 좌표 또는 명시적 보류 중 하나이고 중복/고아/오래된 원본 정보가 없는지 검증한다. 정적 보완 파일만 있으면 선택적 조사 캐시 없이 asset을 다시 만들 수 있다(기본 QID 좌표 최초 조회는 인터넷 필요). 연구 갱신 절차·전체 보류 명단·동명 역 보정과 남은 한글명 문제는 [보완 결과](../research/STATION_COORDINATE_COMPLETION_2026-10-27.md)를 따른다. 새 asset 확인 시 공유Future에 옛 자료가 남지 않도록 앱을 완전히 재시작한다.

## Android 키 설정 / 검증

1. Maps SDK for Android만 활성화하고 결제 계정을 연결한다. Google Cloud 키에 Android 앱 제한과 Maps SDK for Android API 제한을 적용한다.
2. 패키지 `app.iccardreader.ic_card_reader`와 실제 설치본 서명 SHA-1을 등록한다. debug와 Play 앱 서명 인증서는 서로 다르며 업로드 키와도 구분한다.
3. 무시된 `android/local.properties`에 `MAPS_API_KEY=키값`을 둔다. 키값을 코드·문서·로그에 복사하지 않는다. Gradle manifest placeholder로 연결하며 Dart에는 설정 여부 boolean만 전달한다.
4. 현재 Dart 3.12.2와 호환되는 `google_maps_flutter: 2.18.1`을 사용한다. 2.18.2 이상은 현재 SDK와 호환되지 않았다. SDK/종속성 갱신 때 다시 검토한다.
5. 사용자가 앱을 완전히 재빌드/설치한다. hot reload만으로 manifest·새 plugin·native channel은 적용되지 않는다. 에이전트는 빌드하지 않는다.
6. 두 역이 확정된 철도 내역 → 상세 진입 시 자동 지도 → 배경 지도/핀 두 개/양쪽 위치 포함을 실제 확인한다. 복합역·구간은 후보 핀 전체와 짧은 후보 표시가 있어야 한다. 별도 승차/하차 역명 요약·참고 장문 설명은 없고 핀 색 안내와CC0 출처는 유지한다. 로컬 키 형태나 onMapCreated만으로 서버 인증 성공이라고 판단하지 않는다.
7. 빈 화면/Authorization failure면 네트워크, SDK 활성화, billing, 키 API 제한, 설치본 서명 SHA-1, 패키지를 확인한다. 키 자체나 민감 내역이 포함된 로그는 공유하지 않는다. 지도 닫기 후 재시도할 수 있다.
8. 오프라인·키 없음·좌표 없음·같은 역·먼 역쌍·큰 글씨·라이트/다크·뒤로가기와 여러 카드 상세에서도 확인한다. 오프라인에서 지도 미생성 → 연결 후 새로고침 → 표시 중 연결 상실 시 지도 숨김 → 복구만으로는 재표시하지 않고 새로고침으로 복구하는 흐름을 확인한다. 기본 카드 읽기와 내역은 네트워크 없이 계속 사용할 수 있어야 한다.

## 네트워크 확인 / 새로고침

- 오프라인 안내의 `지도 새로고침`은 가로 중앙의 `OutlinedButton.icon`이다. 기존 테마 강조색의1.3dp 경계·반경12dp·최소144×40dp·가로16/세로8dp 패딩·문구13sp/w600·아이콘16dp를 사용한다. 시각 크기를 줄이되 `MaterialTapTargetSize.padded`로48dp 이상 터치 영역은 유지한다. 전역 버튼 테마의 무한 가로폭을 그대로 상속하지 않고 내용 맞춤 폭을 유지하며, 버튼 아래 출처까지 간격은12dp(버튼 없는 상태는4dp)다. 라이트/다크·320dp/글씨1.7에서 중앙/경계/터치 높이/출처 간격을 회귀 검증하며 표시 조건이나 재시도 동작은 디자인과 분리한다.

- `StationMapNetwork`는 기존 `app.iccardreader/maps` 채널의 `isNetworkAvailable`로 Android 기본 네트워크의 INTERNET+VALIDATED 능력을 확인한다. 3초 내 확인되지 않거나 채널/권한/플랫폼 오류면 지도는 생성하지 않는다. 별도 HTTP/DNS/ping 확인 서버는 사용하지 않는다.
- `ACCESS_NETWORK_STATE` 일반 권한을 추가했다. Android `MapNetworkMonitor`는 화면에서 온라인 상태를 확인한 뒤 공유 `app.iccardreader/maps_network` EventChannel로 기본 네트워크 변화를 알린다. 여러 상세 화면도 단일 네이티브 구독을 공유하고 마지막 구독/엔진 종료 시 NetworkCallback을 해제한다. API24 이상은 default callback, API23은 기존 네트워크 callback+기본 네트워크 확인, 미지원 버전은 보수적으로 미표시한다.
- `onCapabilitiesChanged`의 전달된 능력값을 사용하고 callback 안에서 동기 능력 재조회로 상태를 추정하지 않는다(API23 대체 경로는 메인 handler에서 조회). 새 기본 네트워크는 검증 능력 도착 전까지 지도 표시를 중단한다. 연결 상실은 진행 중인 지도 열기도 무효화하고, 연결 복구 알림만으로는 다시 열지 않는다.
- 새로고침은 시작/최종 생성 전 네트워크를 확인한다. 로딩 중과 정상 지도에는 버튼이 없으며, 이전 좌표/설정 응답은 요청 번호로 폐기한다. 오프라인 안내는 연결 복구 이벤트만으로 지우지 않고 사용자가 새로고침할 수 있게 유지하며 재시도 성공 시 버튼과 함께 사라진다. 온라인의 위치/키/asset 오류는 오류 안내만 표시하고, 원인 해결 후 상세 화면에 다시 진입해 확인한다.
- OS 검증은 Google Maps 서버·DNS·키 인증·타일 로딩 성공을 보장하지 않는다. 캡티브 포털/기기 정책/검증 지연 등에서 보수적으로 미표시될 수 있다. 네이티브 Kotlin/Manifest를 바꿨으므로 hot reload가 아닌 사용자 재빌드/설치가 필수다. 에이전트는 네이티브 빌드/설치를 실행하지 않는다.
- 근거: [Android 네트워크 상태 읽기](https://developer.android.com/develop/connectivity/network-ops/reading-network-state), [NetworkCallback API](https://developer.android.com/reference/android/net/ConnectivityManager.NetworkCallback). OS 상태 메타데이터만 기기에서 사용하며 SSID·IP·사용자 위치·카드 정보를 수집/전송하지 않는다.

## 비용·개인정보·출시 전

- 2026-10-27 확인 기준 기본 native Maps SDK(Map ID 없음)의 요금은 무료/무제한이다. Map ID/Advanced Markers/Static Maps/온라인 역 검색/경로 API는 넣지 않는다. 향후 Google 요금·약관 변경은 별도 확인한다.
- Google SDK는 IP·기기/OS/SDK 기술 정보·SDK 전용 가명 식별값·진단/사용 정보를 처리할 수 있다. 역 주변 지도 영역도 Google에 알려질 수 있다. 위치 권한은 없으며 카드 IDm·잔액·날짜·원시 이력은 넘기지 않는다. 상세 화면의 연결 전 안내는 제거했고, 앱/Markdown/공개HTML 방침은 온라인에서 자동 표시·오프라인 차단/새로고침 기준으로 갱신했다. 지도 표시 중단/새로고침은 이미 보낸 요청을 취소하거나 삭제하지 않는다. 공개HTML은 배포 전 원본이므로 실제 게시가 필요하다.
- 앱 개인정보 방침과 `docs/PRIVACY_POLICY.md`, 공개 원본 `docs/index.html`을 함께 갱신했다. 실제 공개 게시·Play 데이터 보안 항목의 SDK 공개 의무 검토는 사용자 출시 작업으로 남긴다. 이번 작업에서 외부 방침 배포/Cloud 설정/빌드/키 인증을 수행한 것은 아니다.
- 지도 Google 로고·저작권 표시는 덮거나 잘라내지 않는다. 좌표 CC0와 Yoiko 별도 허가 조건은 구분한다.

## 공식 근거

- https://developers.google.com/maps/billing-and-pricing/sku-details#maps-sdk
- https://developers.google.com/maps/documentation/android-sdk/usage-and-billing
- https://developers.google.com/maps/flutter-package/config
- https://developers.google.com/maps/documentation/android-sdk/play-data-disclosure
- https://www.wikidata.org/wiki/Wikidata:Licensing
