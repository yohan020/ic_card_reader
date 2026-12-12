# 기존 코인락커 자료 대조 — 종료 인수

- 완료일: 2026-11-03
- **기존 연구자료89행 전체의 역 식별·기사 대상·검색 일대 경계 대조 완료. 미대조0행.** 원천1,936그룹 전체의 링크조사 완료를 뜻하지 않는다.
- [대조표JSON](existing-evidence-crosswalk.json) / [기존원천대장](full-survey-ledger.json) / [승인관광지 접근역 확장대장](approved-access-extension.json)
- 초기45행과후속44행은 자료행 수다. 나하공항이 두 자료에 등장하므로89개 고유여행거점이라고 합산하지 않는다.

## 결과

| 구분 | 결과 |
|---|---:|
| 기존 단일원천그룹 자료행 식별 | 60 |
| 기존 복합역 자료행의 범위 결정 | 15 |
| 기존60행정구역 밖 자료행의 전국원천 연결 | 14 |
| 미대조 자료행 | 0 |
| 자료행과 연결한 기존대장 고유원천ID | 100 |
| 자료행과 연결한 확장 고유원천ID | 16 |
| 기존 고유기사URL 보존 | 153 |
| 그중 운영사문구 충돌로 격리 | 1 |
| 승인28관광지의 철도접근 원천그룹 | 36(기존1재사용+추가35) |

기존100ID 중 실제 기사대상 연결이 있는 ID는90개다. 나머지는 링크없는 다자이후 또는 복합일대 구성원이지만 해당 구역의 직접기사가 아직 없는 역이다. **100개 조사완료/링크확보역으로 표시하지 않는다.** 기사대상 연결90개도 사이트3개 전수완료나 현재시설/전운영사 보장이 아니다.

## 대조 방법과 검증 한계

1. 기존89자료행의 지역·역명·운영사·노선을 MLIT N02 파생원천과 대조했다. 이름 단독으로 동명 타지역역에 연결하지 않았다.
2. 복합15행에 걸린31고유URL과 밖14행에 걸린17고유URL의 텍스트본문을 재확인했다. 운영사·지자체의 공식 역/환승/접근 자료도 확인했다. 나머지60단일그룹 자료행은 기존검증이력과 원천대조를 사용했으며 모든153URL을 이번에 새로 열었다고 하지 않는다.
3. 각 링크에 article_target_group_ids·target_scope_note·association을 부여했다. 같은일대 구성원이라고 기사대상을 자동 확대하지 않았고, 공항/버스터미널은 철도역내부와 구별했다.
4. 일대 경계는 아래 근거와 사용자 기준에 따른 **검색용 프로젝트 결정**이다. 모든시설 공유·개찰내 연결·상시통행·현재 락커 설치를 보증하지 않는다.
5. 원천은2025자료이며 전국현행시설/개폐업 전수 갱신이나 브라우저의 실제 지도/사진 렌더·Android검사를 한 작업이 아니다. 기사의 조사일/수집일은 구별한다.

## 복합15행 — 기사별 범위 결정 완료

| 자료행 | 관리 방향 | 구성원ID | 경계/제외 | 근거 |
|---|---|---|---|---|
| inventory:tokyo | one_station_complex | 003766+003785 | JR 도쿄 본역·게이요 지하부를 같은 역 일대로 관리. 유라쿠초·히비야는 포함하지 않음. | [근거1](https://www.jreast.co.jp/estation/stations/1039.html) |
| inventory:shinjuku | one_station_area | 003700+003689+003669 | 사용자 지정 신주쿠–신주쿠산초메와 공식 환승 신주쿠니시구치 포함. 기존 두 기사는 JR신주쿠 중심으로만 연결. | [근거1](https://www.kanko-shinjuku.jp/pamph/-/terminal.html) [근거2](https://www.tokyometro.jp/ticket/guide/transfertime/index.html) |
| inventory:ikebukuro | one_station_complex | 003390+003379 | 원천에서 떨어져 나뉜 후쿠토신선 그룹도 이케부쿠로 일대로 관리. 기사별 JR/메트로 범위는 분리. | [근거1](https://www.tokyometro.jp/station/ikebukuro/yardmap/index_print.html) |
| inventory:osaka_umeda | one_major_station_area | 007068+007065+007048+007071+007074+007080+007085 | 오사카시 우메다 교통권7역을 한 검색 일대로 관리. 후쿠시마·나카쓰·미나미모리마치로 지하망을 연장하지 않음. 확보기사는 JR오사카/한큐만. | [근거1](https://www.city.osaka.lg.jp/toshikeikaku/page/0000648070.html) |
| inventory:namba | one_major_station_area | 007305+007308+007321+007356 | 공식 환승 난바4원천그룹을 일대로 관리. 닛폰바시·에비스초까지 합치지 않음. 기사별 운영사 구역 유지. | [근거1](https://subway.osakametro.co.jp/station_guide/m/m20/map.php) |
| inventory:tennoji | one_station_area | 007439+007451 | 덴노지·오사카아베노바시 환승거점. 확보 두 기사의 JR/메트로/긴테쓰 범위를 각각 지정. 이번 기존자료의 구성원은2그룹. | [근거1](https://www.kintetsu.co.jp/soukatsu/kounai/abenobashi.html) |
| inventory:tenjin | one_major_station_area | 009026+009036+009038 | 덴진지하상가로 연결된 덴진·니시테쓰후쿠오카·덴진미나미를 덴진 일대로 묶음. 기사는 덴진미나미를 직접 안내하지 않으므로 해당역의 안내확보로 승계하지 않음. | [근거1](https://subway.city.fukuoka.lg.jp/eki/stations/tenjinminami_sisetu.php) |
| inventory:narita_airport | airport_parent_separate_terminal_stations | 003203 / 003173 | 공항 검색부모 아래 T1성타공항역/T2·3공항제2빌딩역 분리. 제3터미널을 별도 철도역으로 만들지 않음. 기사는 터미널시설 안내. | [근거1](https://www.narita-airport.jp/ja/access/train/) |
| inventory:arashiyama | tourist_area_parent_separate_stations | 005914 / 005931 / 005967 | JR사가아라시야마·란덴·한큐아라시야마를 관광권 부모 아래 별도역으로 확정. 떨어진 역을 하나로 합치지 않음. | [근거1](https://coin-locker.net/arashiyama/) [근거2](https://coinlocker-shiori.com/saga-arashiyama-station/) |
| inventory:sapporo | one_station_area | 000227+000228 | JR삿포로·지하철삿포로를 삿포로역 일대로 묶되 오도리/스스키노는 별도. 현재 링크는 JR쪽만. | [근거1](https://www.city.sapporo.jp/st/documents/sapporoshinzyuuhachituika.pdf) [근거2](https://www.jrhokkaido.co.jp/construction/) |
| inventory:nagoya | one_major_station_area | 005451+005457+005463 | 나고야·메이테쓰나고야·긴테쓰나고야 일대. 고쿠사이센터는 별도. 미이츠케타 나고야 기사는 메이테쓰/긴테쓰를 제외하고 별도기사로 연결. | [근거1](https://www.meitetsu.co.jp/train/station_info/line01/station/1201.html) |
| expansion:shijo_karasuma | one_station_area | 006001+005992 | 지하철시조·한큐가라스마를 동일 일대. 기온시조·교토카와라마치까지 합치지 않음. 두기사 각각 해당역만 직접 연결. | [근거1](https://www2.city.kyoto.lg.jp/kotsu/tikadia/hyperdia/menu0219.htm) |
| expansion:yamashina | one_station_area | 006043+006046 | JR/지하철야마시나·게이한야마시나. 기사 공용 지상설치와 지하철설치를 구별. 게이한개찰내 설치로 오인하지 않음. | [근거1](https://www.keihan.co.jp/traffic/station/interchange/otsu.html) [근거2](https://coin-locker.net/yamashina/) |
| expansion:sanjo | one_station_area | 005971+005970 | 게이한산조·지하철산조케이한 일대. 기사③만 산조케이한 구역; 가와라마치·교토시야쿠쇼마에까지 합치지 않음. | [근거1](https://www.keihan.co.jp/traffic/station/170/info.html) [근거2](https://coin-locker.net/sanjo/) |
| expansion:funabashi | one_station_area | 003589+003609 | JR/도부후나바시·게이세이후나바시를 환승일대로 관리. 히가시카이진·미나미후나바시 등은 별도. | [근거1](https://www.keisei.co.jp/keisei/tetudou/accessj/keisei-funabashi.php) |

대표ID는 한일대 검색의 기준ID일 뿐 다른원천행 삭제/원천ID변경이 아니다. 나리타공항·아라시야마는 각각 부모권역 아래 별도역 파티션으로 **분리 확정**했으므로 단일대표ID를 비워둔다. 이는 미대조가 아니다. 신주쿠산초메를 포함하는 것은 사용자 결정이며, 확보한 JR신주쿠기사로 그 역의 직접기사를 확보한 것으로 처리하지 않는다.

기사별 세부대상은 JSON의 각 links[]에 기록했다. 주요 교정은 다음과 같다.

- 이케부쿠로: 메트로 기사는 후쿠토신선과 마루노우치/유라쿠초 구역, 가이드기사는 JR쪽.
- 우메다: 확보 기사들은 JR오사카·한큐오사카우메다쪽이며 한신/메트로/기타신치 전체안내로 승계하지 않음.
- 덴진: 덴진미나미는 일대구성원이나 현재3기사가 직접대상으로 다루지 않음.
- 나고야: 미이츠케타/시오리는 나고야본역 중심, 가이드만 메이테쓰·긴테쓰 구역을 함께 다룸.
- 아라시야마: 같은 관광권의 세 역을 분리하고 각 기사를 해당역에만 연결. 넓은권역기사는 세 구역을 다룬다는 범위를 보존.
- 나리타: 터미널기사와 철도역내 안내를 구별. 제3터미널을 세번째 철도역으로 만들지 않음.
- 시조·가라스마는 기사2개를 각역에 분리, 야마시나·산조·후나바시는 한기사의 구역별 대상을 명시.

## 승인28관광지 접근역 통합 완료

전국N02 캐시의 이름·운영사·노선과 기존승인 공식접근 근거를 대조했다. 행정구역은 기존접근문서의 지역을 사용했으며 이번에 모든 경계폴리곤을 다시 계산하지 않았다. 모든접근URL/현행교통편을 재조회한 작업은 아니다. 원천메타데이터 출처: [국토교통성 N02철도2025](https://nlftp.mlit.go.jp/ksj/gml/datalist/KsjTmplt-N02-2025.html), CC BY4.0, 가공. 접근원문/지도/사진을 재배포하지 않는다.

| 번호 | 관광지 | 접근역 원천ID | 통합결과 |
|---|---|---|---|
| 1 | 산리오 퓨로랜드 | 004116, 004118, 004121 | rail_access_identity_matched |
| 2 | 요미우리랜드·HANA BIYORI | 004070 | rail_access_identity_matched |
| 3 | 진다이지 | 003966 | rail_access_identity_matched |
| 4 | 미타케산 | 003087 | rail_access_identity_matched |
| 5 | 컵누들 뮤지엄 오사카 이케다 | 006535 | rail_access_identity_matched |
| 6 | 기시와다성·단지리 관광권 | 007925, 007930 | rail_access_identity_matched |
| 7 | 이네 후나야 | 004343 | rail_access_identity_matched |
| 8 | 미야마 가야부키노사토 | 005489, 005695 | rail_access_identity_matched |
| 9 | 와즈카 차밭 | 006822 | rail_access_identity_matched |
| 10 | 사루시마·미카사 관광권 | 005163 | rail_access_identity_matched |
| 11 | 미사키항·조가시마 | 005419 | rail_access_identity_matched |
| 12 | 고란케이 | 005733, 005623 | rail_access_identity_matched |
| 13 | 라구나텐보스·라구나시아 | 006528, 006566 | rail_access_identity_matched |
| 14 | 이토시마 해안·게야 | 009145 | rail_access_identity_matched |
| 15 | 난조인 와불 | 008986 | rail_identity_matched_listing_held_no_storage |
| 16 | 미야지다케 신사 | 008847 | rail_access_identity_matched |
| 17 | 도야호·도야코온천 | 000384 | rail_access_identity_matched |
| 18 | 니세코 안누푸리 | 000352 | rail_access_identity_matched |
| 19 | 도마무 리조트 | 000249 | rail_access_identity_matched |
| 20 | 시레토코·우토로 | 000053 | rail_access_identity_matched |
| 21 | 구시로습원 | 000315, 000200 | rail_access_identity_matched |
| 22 | 노코기리야마·니혼지 | 005471, 005558 | rail_access_identity_matched |
| 23 | 조시·이누보사키 | 003397, 003564 | rail_access_identity_matched |
| 24 | 하모니랜드 | 009332, 009303 | rail_access_identity_matched |
| 25 | 우사신궁 | 009217 | rail_access_identity_matched |
| 26 | 오카성터·다케타 | 009631 | rail_access_identity_matched |
| 27 | 세이화우타키 | 인근 철도역 없음 | no_nearby_rail_station |
| 28 | 고우리섬 | 인근 철도역 없음 | no_nearby_rail_station |

추가35원천그룹 중 기존기사 이력과 연결된 것은16그룹이다. 나머지19그룹은 미확보18접근역과 난조인1보류다. 다마센터는3원천그룹/한검색일대이며 기사3개를 게이오·오다큐·모노레일로 각각 나누었다. 36은 철도접근 원천그룹 수이고28관광지나 최종역일대 수와 다르다.

- 이네 접근 아마노하시다테는 기존1,936대장 재사용.
- JR가모(교토)006822, JR호타(지바)005558, 한큐이케다(오사카)006535, JR히요시(교토)005489로 동명이역 구분.
- 난조인008986은 공식보관없음 예외로 일반락커 등록보류.
- 세이화우타키·고우리섬은 인근철도역을 생성하지 않음. 나하버스터미널은 광역출발거점으로만 연관.

## 남기는 내용상 주의 — 역대조 미완료와 구별

- 도요타시 미이츠케타1URL은 제목/장소설명과 운영사문구가 충돌한다. 도요타시005733(메이테쓰)로 역을 식별하되 링크는 격리하고 신토요타로 옮기지 않았다. usable_for_followup_validation=false이며 자동앱반영 제외. 시오리 별도기사는 유지한다.
- 조후 위치수 문구가 내부불일치하므로 개수를 전재하지 않는다. 역 식별은 완료.
- 과거조사일·일부범위 재조사·내부시설/공항터미널 구분을 그대로 유지한다. 시설최신성/정식링크검증은 후속조사 검사이며 현재 역대조작업을 다시 대기로 남기지 않는다.

## 지역별 이력 연결 현황

| 지역 | 기존원천그룹 | 자료행 연관ID | 기사대상 연관ID |
|---|---:|---:|---:|
| 도쿄 | 519 | 17 | 15 |
| 오사카 | 299 | 17 | 12 |
| 교토 | 151 | 18 | 18 |
| 가나가와 | 255 | 4 | 4 |
| 아이치 | 238 | 10 | 10 |
| 후쿠오카 | 141 | 8 | 6 |
| 홋카이도 | 162 | 7 | 6 |
| 지바 | 112 | 9 | 9 |
| 오이타 | 40 | 4 | 4 |
| 오키나와 | 19 | 6 | 6 |

## 후속작업

**이번 기존자료 대조는 종료**했다. 다음은 이미 식별/통합된 역을 대상으로 미확보18접근역과 도쿄부터의 모든원천역의 세사이트 링크 전수조사다. 원천대장의 site_review를 이번 대조로 완료 처리하지 않았다. 앱44거점104URL·코드/설정/버전/빌드/배포 불변.

## 검증

89행 모두 대조종료·원천/확장ID존재·지역·역참조·기사대상ID포함관계·153고유URL/154연결보존·격리1URL·기존1,936행불변·35확장그룹중복없음·28관광지/36접근그룹·JR/게이한우지/아사쿠사TX 오연결방지·3사이트상태미승계·TODO일치 검사. 연구문서/데이터만 변경해 Flutter검사 미실행.

