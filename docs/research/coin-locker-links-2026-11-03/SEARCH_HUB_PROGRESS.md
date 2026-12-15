# 코인락커 검색용 역 일대 구성

> 2026-11-04 후속처리 완료: `search-hub-final-registry.json`이 현재 소속표다. 전체1,971원천→1,849보수적 경계, 근접329쌍/범위밖동명47쌍/공유기사52개 대조. 근거 미확보는 미확정 분리 유지. 아래1,925임시거점은 이전 스냅샷으로 보존하며 [최신 인수](APP_EXPANSION_PROGRESS.md)를 따른다.

- 작성일: 2026-11-03
- 상태: **소속표 작성·기존경계 승계·공식18묶음 추가 완료 / 전체 경계 확정은 진행 중**
- 앱 목록·코드·UI·버전·빌드·배포 변경 없음. 최종 일대 수 확정 아님.

## 자료 구조

- [검색거점 목록](search-hub-registry.json): 1,971원천그룹을 중복 없이 1,925개 **임시** 검색거점으로 구성. 108거점은 기존 근거 또는 이번 공식환승 판정이 있으며, 1,817거점은 추가경계 검토 전 원천단독으로 보존했다. 기존 경계가 보존됐다는 사실은 주변 추가환승 후보가 전혀 없다는 뜻이 아니다.
- [원천→검색거점 인덱스](search-hub-source-index.json): 모든 원천ID의 단일 소속. 최종 앱 ID/표시명 스키마를 확정한 것은 아니다.
- [신규 공식근거 판정](search-hub-decisions.json): 아래18묶음·39원천그룹. 새로 검색에 쓰기 위한 프로젝트 묶음이며 물리적 동일역/개찰내연결/모든시설 공유를 뜻하지 않는다.
- [근접 검토후보](search-hub-candidate-queue.json): N02 선형평균점 기준 같은 도도부현400m 이내329쌍. 54쌍은 이미 같은 검색거점, 나머지275쌍은 범위검토 대기다. **거리만으로 병합하지 않는다. 400m 밖 환승을 빠짐없이 추출한 목록도 아니다.**
- [구조검증](search-hub-validation.json): 1,971원천ID 전부·중복0·소속표/근거파일·기존89판정·신규18판정·신주쿠/삿포로 경계 유지 대조 통과.

## 보존한 규칙

1. 기존89자료행의 member_partitions를 그대로 승계했다. 나리타공항은 터미널역 두 개, 아라시야마는 JR/란덴/한큐 세 개의 자식 거점으로 유지하고 검색부모만 별도 저장한다.
2. 신주쿠–신주쿠산초메는 같은 일대다. 삿포로–오도리–스스키노는 장거리 지하망을 이유로 한데 묶지 않는다.
3. 기사 링크의 원천역·운영사·인접시설 범위를 source별 member_evidence 참조로 보존한다. 같은거점의 다른역으로 직접안내/시설존재를 자동승계하지 않는다. 목록에서 URL을 중복제거하더라도 대상역 표기는 유지해야 한다.
4. aliases_ja는 구성원 원천명만 사용한다. 한국어·로마자 자동음역/운영사명 제거/동명이역 자동병합은 하지 않았다. 한국어 기존 매핑은 앱적용 전 별도 대조 대상이다.
5. 기존 full-survey-ledger.json의 hub_mapping/pending-hub-boundaries.json은 이전조사의 상태 스냅샷으로 보존했다. 이번 후속의 판정과 최신 임시소속표는 search-hub 파일들을 우선 참조하며 과거행을 일괄덮어쓰지 않았다.

## 이번 공식 판정

| 검색 묶음(일문) | 근거 | 범위 제한 |
|---|---|---|
| 上野御徒町・上野広小路・御徒町・仲御徒町 | [공식1](https://www.kotsu.metro.tokyo.jp/subway/stations/ueno-okachimachi.html?id=solid) · [공식2](https://www.tokyometro.jp/ticket/guide/transfertime/index.html) | 공식 환승 네역만 묶고 우에노·유시마는 포함하지 않음. |
| 有楽町・日比谷 | [공식1](https://www.tokyometro.jp/ticket/guide/transfertime/index.html) | 유라쿠초·히비야 공식환승만. 도쿄역·긴자는 별도. |
| 新御茶ノ水・小川町・淡路町 | [공식1](https://www.tokyometro.jp/ticket/guide/transfertime/index.html) | 공식환승 세역. JR오차노미즈 확장은 추가대조 전 보류. |
| 人形町・水天宮前 | [공식1](https://www.tokyometro.jp/ticket/guide/transfertime/index.html) | 공식 지정 환승 쌍. 근방 니혼바시는 별도. |
| 新富町・築地 | [공식1](https://www.tokyometro.jp/ticket/guide/transfertime/index.html) | 공식 지정 환승 쌍. 히가시긴자·쓰키지시장은 별도. |
| 銀座一丁目・銀座 | [공식1](https://www.tokyometro.jp/ticket/guide/transfertime/index.html) | 공식환승 긴자·긴자잇초메만. 유라쿠초·히비야와 지하망 연쇄병합 금지. |
| 虎ノ門・虎ノ門ヒルズ | [공식1](https://www.tokyometro.jp/ticket/guide/transfertime/index.html) | 공식환승 쌍. 가스미가세키·우치사이와이초 별도. |
| 春日・後楽園 | [공식1](https://www.tokyometro.jp/ticket/guide/transfertime/index.html) | 공식환승 쌍. 스이도바시까지 확장하지 않음. |
| 秋葉原・岩本町 | [공식1](https://www.tokyometro.jp/ticket/guide/transfertime/index.html) | 공식환승 아키하바라·이와모토초. 오카치마치 등 별도. |
| 永田町・赤坂見附 | [공식1](https://www.tokyometro.jp/station/nagatacho/index.html) · [공식2](https://www.tokyometro.jp/news/2021/210861.html) | 공식역안내와 개찰내 연결 공지 교차확인. |
| ドーム前千代崎・ドーム前 | [공식1](https://subway.osakametro.co.jp/station_guide/N/n12/joukouichi.php) · [공식2](https://www.hanshin.co.jp/station/dome-mae.html) | 메트로·한신 공식환승 쌍. 구장시설 자체와 역별 링크범위 구분. |
| 心斎橋・四ツ橋 | [공식1](https://metronine.osaka/metro_station/n15_shinsaibashi/) · [공식2](https://subway.osakametro.co.jp/station_guide/index.php) | 공식 명시환승 두역. 니시오하시는 포함하지 않음. |
| 南森町・大阪天満宮 | [공식1](https://subway.osakametro.co.jp/station_guide/K/k13/index.php) · [공식2](https://eki.jr-odekake.net/premises/0612302_df5f00a8-ec4a-4536-bfeb-c2464b1b6c10.pdf) | 메트로환승안내와 JR구내도 연결 표기. JR PDF는 검색텍스트 확인, 시각실측 아님. |
| 西中島南方・南方 | [공식1](https://subway.osakametro.co.jp/station_guide/m/m14/index.php) | 공식역의 한큐환승+원천남방역 대조. 신오사카까지 확장 안함. |
| 丹波橋・近鉄丹波橋 | [공식1](https://www.keihan.co.jp/traffic/station/140/info.html) · [공식2](https://www.ffpri.go.jp/fsm/access/index.html) | 운영사환승안내·공공기관 연결통로설명 교차확인. |
| 溝の口・武蔵溝ノ口 | [공식1](https://www.tokyu.co.jp/area/mizonokuchi/station/) · [공식2](https://www.tokyu.co.jp/railway/station_map/pdf/dt10-mizonokuchi_3.pdf) | 도큐환승안내와 공식구내도 JR무사시미조노쿠치 표기 대조. PDF 검색텍스트 확인. |
| 成田・京成成田 | [공식1](https://new-www.keisei.co.jp/keisei/tetudou/accessj/keisei-narita.php) | 공식 JR나리타선 환승안내와 원천역 대조. 나리타공항과 별도. |
| 京成幕張本郷・幕張本郷 | [공식1](https://www.keisei.co.jp/keisei/tetudou/accessj/keisei-makuharihongo.php) | 공식 JR소부선 환승안내와 원천역 대조. 마쿠하리·가이힌마쿠하리는 별도. |

## 남은 일

- 근접275쌍의 공식환승/연결범위 대조. 근접한 연속 노면전차 정류장·케이블카역은 같은 일대로 자동합산하지 않는다.
- 400m 밖이거나 같은 이름이 아닌 환승·별칭 후보를 공식운영사 노선/환승안내와 교차확인한다. 현재 소속표를 최종 전수경계 완료로 표현하지 않는다.
- 링크가 있는 임시거점1,038개에서 원천별 안내 범위와 URL 중복을 정리하고 한국어 매핑·표시명·검색별칭을 검증한 뒤 앱 목록 확대. 1,038은 시설있음/등록확정 수가 아니다.
- 조회제한/내용충돌21조합은 이전 전수조사의 보류자료로 보존한다.

## 검증 범위

연구JSON을 다시 읽어 소속/참조/파티션 구조를 검증했다. 앱 코드/설정을 바꾸지 않아 Flutter검사·빌드는 실행하지 않았다. 공식 웹페이지 본문/검색텍스트 대조이며 모든역의 실제 환승동선·지도/사진 렌더나 현장검증은 아니다.

