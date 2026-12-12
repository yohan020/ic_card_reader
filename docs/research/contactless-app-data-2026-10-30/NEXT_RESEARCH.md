# 1단계 전체 goal — 후속 조사 인계

2026-10-30. **미완료/active.** 사용자에게 추가 허가를 요구할 단계가 아니며 안전한 공개 자료 조사를 계속한다. 미조사를 확인불가로 일괄 종료하지 않는다. 기존17개EMV 미확정은 이번 이름/현행성 goal의 재판정 대상이 아니다.

## 최신 정확한 범위 — 후속4차

- 항목/지역496개(105사)/미조사100개,명칭 정체성570개/미검토26개,한국어초안596개,현행성 독립대조 전158개.185출처. 기존17EMV유보와596원본ID·판정 불변. `stage1Complete:false`/goal active.
- 이번`major-private-review-batch.mjs`74개·`eastern-private-review-batch.mjs`26개·`hokuriku-shinetsu-review-batch.mjs`9개를 생성기에 등록했다. 아래3차에서 미채택이라던 메이테쓰/난카이/긴테쓰/한큐/게이한/한신/도큐/게이세이/게이큐/소테쓰 자료는 이제 읽고 채택했다. 원문PDF이미지는 private cache만 유지한다.
- 새 단일역 사건: 하피라인2026-03-14시키부 개업. 총7사건/5법정조합. 법정 새노선 대장1건과 구별하며 원본역 개수/EMV를 덮어쓰지 않았다.
- 다음100개는`catalog.draft.json`에서`identityReview:null`로 정확히 추출 가능하다. 신테쓰5/고베신교통2/이요테쓰9/나가사키5/산리쿠3/헤이세이지쿠호4/오미3,그 밖의 지방1~2노선/신교통/케이블을 항목별 조사한다. 단순히 목록에 있는 것을 확인불가로 마감하지 않는다.
- 기존58개 날짜 없는 회원 소개 등 현행성pending도 별도재대조한다. 이미 조사된7질문(하코다테4/산기1/박물관1/해협선1)은 그대로다. 최신자료의 부분 운휴·예정 개폐선·계통 별칭과 사건 구조화 감사가 남는다.
- Node57개(준비본36+원본21)는 종료0. 앱/Dart/asset/배포/외부문의 변경 없음. Flutter 실제결과는`VALIDATION.md`의후속4차를참고한다.

## 이전 정확한 범위 — 후속3차 (현재 집계로 사용하지 않음)

-176사/596원본ID/기존EMV판정 보존. 한국어 편집초안596/미번역0,명칭 정체성470/잔여126,항목·지역387(87사)/잔여209,현행성 독립대조 전267. 출처147.1단계는 여전히미완료다.
- 추가한`municipal-tram-review-batch.mjs`19개,`jr-west-review-batch.mjs`51개,`jr-east-review-batch.mjs`69개는 생성기에 등록했다. 고베3법정구간 해결로 기존 분리주의는0이나 전체 서비스 대응 완료가 아니다.
- 미확정 질문7개: 하코다테4법정 경계/산기近鉄連絡線 경계/세이칸박물관 정확한2026운행일/해협선 일반여객. `REVIEW_QUEUE.json`의`researched_mapping_question`과`passenger_service`를 확인한다. 미조사 항목은 별도pending이며 확정불가로 바꾸지 않는다.
- JR동69개는2024년도 통계6쪽/2026-10-23지도2장/10월30일3지역 운휴 목록,JR서51개는2026영업선2펼침/현재장기운휴를 실제 읽었다. 법정명과 여객계통, 소유만의 구간·화물지선·철도/BRT를 구분했다. 최근 운휴 메모의 사건 구조화와 각 문서의 유보/예정 사항을 후속 감사한다.
- 최신Node53(준비본32+원본21)/Flutter533통과. analyze error0/warning8/info7·종료1. 테스트/분석/Python잔여없음 확인. 새Dart/앱/설정/빌드/배포/외부문의 없음.

### 이전3차의 조사 경로 — 일부는 후속4차 채택 완료

- 메이테쓰20개: `https://www.meitetsu.co.jp/train/station_info/`의 전체 노선명 목록은 본문을 읽었고20개가 존재한다. 전체 링크PDF `https://www.meitetsu.co.jp/train/station_info/rosenzu.pdf`는 제목/인쇄일2024-03-16인 오래된 지도이므로 현재 페이지 링크와 혼동하지 않는다. 아직 렌더/구간 대조/검토배치 채택 전이다. 나고야본선 HTML `https://www.meitetsu.co.jp/train/station_info/line01/index.html`도 정상 공개. 다른 노선은 이 본문에 있는 링크로 들어간다.
- 난카이9개:2026유가증권보고서 `https://www.nankai.co.jp/lib/company/ir/library/securities/pdf/109th.pdf` 검색색인의 인쇄32/153쪽에9법정선/구간표가 있다. 아직 본문/실제PDF 읽기 전이므로 채택하지 않았다. 제출회사는株式会社NANKAI이며2026지주회사/운영회사 분리를 현행여객사 개칭으로 잘못 옮기지 않도록 현재공식회사개요와 대조한다.2025-04-01센보쿠 합병 공지 `https://www.nankai.co.jp/lib/company/news/pdf/241101_1.pdf`도 검색만했으며 실제본문 확인 후 예전 이름 별칭에 사용한다.
- 긴테쓰23개:추정경로`/railway/rosen/`접근 실패는 존재 부정이 아니다. 공식홈에서 현행 노선/회사 통계표 링크를 정상 탐색한다. 한큐10/게이한8/한신4/신테쓰5/고베신교통2·도큐9/게이세이8/게이큐5/소테쓰3등과 지방/제3섹터 잔량도 아직 남는다. 기존원본EMV출처는 발견 경로로 재사용 가능하지만 읽지 않은 자료를 현재성 확인으로 승격하지 않는다.
- 하코다테 `https://www.city.hakodate.hokkaido.jp/tram/index.html`의事業概要→2024교통사업PDF51쪽은 텍스트 일부와검색을 읽었으나 법정4선 경계표는 못찾았다. 원문표/지도는 비공개캐시`pdf/hakodate-2024.pdf`.2/5현재운행은 확인했지만 법정경계 독립확인은 계속 필요하다.
- 삿포로 시전2026년1월 발행 사업개요2편11쪽 `https://www.city.sapporo.jp/st/study/jigyo-gaiyo/documents/r07part2.pdf` 실제 읽은 인쇄22쪽은 순환1계통8.905km/24정류장 표이며 법정4경계표가 아니다. 기존2026계약 작업범위와 법정경계 정밀값을 혼동하지 않는다. 파일은비공개`pdf/sapporo-part2-2026.pdf`.
- 고베협회현행프로필/노선이미지와MLIT2013개통표는 채택했다. 협회 검색색인 속2023/24/25PDF들의 정상본문은404였으며 공식kotsu호스트403은 우회하지 않았다. 협회 이미지`kobe-situation_l.jpg`는2023집계(법정5경계표 아님),`kobe-route_l.jpg`는현재계통도로 실제열람했다.

## 아래는 후속1차 당시 기록 — 해결된 항목을 다시 시작하지 않음

- 기초176사/596ID 그대로,원래17개EMV확인불가와235개 추정도 불변.
- 한국어 초안548/일본어 대체48. 명칭 정체성 대조337/잔여259. 공식 항목 대조92개/9사. 지역92/잔여504. 알려진 사건만 확인한3개가 별도여서 현행성 독립 대조 전은501개다.
- 고정596개 밖 히로덴 순환선1건은`NETWORK_DELTAS.json`으로 분리했다. 법정1.2km와 L호 순환 계통을 구별하고EMV는2단계 미검토다. 다른2026변경이 없다는 뜻이 아니다.
- 일반 여객 서비스 미확정1개(해협선),기존 복합 계통/시설 주의9개도 계속 조사한다. 끝내 근거를 못 찾은 경우 항목별 시도/왜 부족한지/미확정 값을 기록한 후에만 조사 완료 여부를 판단한다.

## 이미 접근/검색했지만 아직 검토 입력으로 채택하지 않은 다음 경로

다음은 결론이 아니라 읽기/대조 출발점이다. 검색색인과 본문·자료 기준일·접근 실패를 구분한다.403/보안 점검을 우회하지 않는다.

| 대상 | 공식 경로와 현재 관찰 | 후속 |
|---|---|---|
| 나고야7법정 조합 | https://www.kotsu.city.nagoya.jp/rp/subway/ 의6영업 노선/역 목록,메이조/메이코 구분 | 법정2·4호 메이조 구간을 각각 보존한 명칭·계통/지역 검토 추가. 기존NAGOYA-NAMES 출처 재사용 가능 |
| 요코하마3조합 | https://www.city.yokohama.lg.jp/faq/kukyoku/kotsu/kosoku-eigyo/20211022131526354.html 공식FAQ는1호선 간나이~쇼난다이,3호선 간나이~아자미노,4호선 나카야마~히요시를 구별.1/3=블루·4=그린 | 각법정ID 보존·애칭 구간 대응을 기록한 뒤 기존9개 분리 주의2건을 해결. generic번호 표시 테스트는 검토에 맞춰 수정해야 함 |
| 후쿠오카3조합 | https://subway.city.fukuoka.lg.jp/subway/about/ 정상 본문. 다른/eki/URL는403이므로 그 경로를 우회하지 않음 | 개통/연장표와3노선 명칭·규슈 지역을 대조. 패스 UI의 노선 라벨 금지 규칙과 이번 연구 메타데이터는 별개 |
| 센다이2조합 | https://www.kotsu.city.sendai.jp/subway/station/ 정상,난보쿠/도자이 명시 |2법정ID·도호쿠 지역/현재역 목록 대조 |
| 삿포로 지하철3조합 | https://www.city.sapporo.jp/st/time/ 정상 본문2026-08-01 갱신. 난보쿠/도자이 역 목록을 실제 판독함.개요 https://www.city.sapporo.jp/st/subway/gaiyo/gaiyo.html 은검색색인 | 남은 도호 목록과 전체3법정ID/지역을 대조 후 검토 입력. 이름만으로 홋카이도JR계통과 혼동하지 않음 |
| 교토2조합 | 올바른노선도 https://www.city.kyoto.lg.jp/kotsu/page/0000008995.html / 현행차량 https://www.city.kyoto.lg.jp/kotsu/page/0000296675.html / 실제45줄 영문·일문 역목록을 판독한 https://www2.city.kyoto.lg.jp/kotsu/webguide/ja/tika/pop_station_map.html | 잘못된7848URL의 접근 실패를 노선 미존재로 취급하지 않음. 가라스마/도자이2노선의 영문읽기/각역 목록 확인분을 입력하고 직통/자사 범위 구별 |
| 고베5조합 | https://kotsu.city.kobe.lg.jp/subway/ 와중문지도403. 공식검색색인은 https://kotsu.city.kobe.lg.jp/company/overview/open-data/subway-opendata/ 및 중국어지도에세이신/야마테/호쿠신/가이간 계통을 명시 | 보안 우회 없이 정상 공개 시 자료/시정부 문서로 개별법정3구간 및 호쿠신 경계 검토. 검색색인만으로 완료 선언하지 않음 |
| 하코다테4법정 조합 | https://www.city.hakodate.hokkaido.jp/docs/2014012100960/ 공식안내2026-01-15 갱신.2/5계통은법정4선과다름 | 본선/오모리/유노카와/호라이·야치가시라의 법정 구간과2/5운행 계통 매핑,한글 읽기 검토 |
| 도사덴4조합 | https://www.tosaden.co.jp/train/ / https://www.tosaden.co.jp/multilingual/electric/index.html /2026-04자료 https://www.tosaden.co.jp/download/?fid=11988&id=572&t=LD | PDF레이아웃을 읽지 않았으므로 추출 지도텍스트만으로 접속 판정 금지. 이노/고멘/에키마에/산바시 구분 |
| 구마모토시5조합 | 정상공식 https://www.kotsu-kumamoto.jp/ .2023시정부계획 https://www.city.kumamoto.jp/kiji0032432/5_2432_382491_up_W6NHXIB0.pdf 는 오래된법정구간 보조후보 | A/B계통과 간선/겐군/가미쿠마모토/스이젠지/다사키5법정선 대응.2023자료만으로2026현재전구간 인증하지 않음 |
| 가고시마4조합 | 정상공식 https://www.kotsu-city-kagoshima.jp/ .교통국 사이트의 오래된지도와2026운행공지 혼재.MLIT https://wwwtb.mlit.go.jp/kyushu/content/000367841.pdf 법정4선지도 검색됨 | 제1기/제2기/다니야마/도소와1/2계통 분리,실제PDF시각 대조 전 미채택 |

## 자료와 검증

- `localization-reviews.json`은 수동 검토의 권위 입력이다. 후속154개 편집 결정은`name-approvals-2.mjs`에QID별로 남겼다. 공개1897개 후보/392개 운영사 메타데이터행 자체를 자동 채택하지 않는다. `.private-backups/contactless-stage1-2026-10-30/`의CC0 후보 캐시와 공개 질의 수집기는 필요할 때만 참고한다.
- 새 공식 항목 검토는 현재`operator-reviews.json` 또는JR/도시 batch와 같은 형태로 원래운영사/법정명에 정확히 연결한다. 출처id중복/미존재·불일치·오타는생성기가거절한다. 출처기준일/현재확인일과 각 항목의 메모를 분리한다.
- 최신검증: 준비본24+원본연구21=45개/Flutter533개 통과. 분석기존warning8/info7·error0/종료1. 앱/Dart/설정 변경 없음. 후속 코드 수정 뒤 관련검증/analyze,안전하면전체test를다시실행하고기존사용자cmd/MCP를종료하지않는다.
- 생성후 `catalog.draft.json`, `validation.json`, `REVIEW_QUEUE.json`, `NETWORK_DELTAS.json`, `NAMES.md`5개가 입력과동일해야한다. 현재`stage1Complete:false`를 미조사 잔량이 남은 상태에서 바꾸지 않는다.
