# 컨택리스 화면 후보 3개

**최종 승인: A-v4 회사별 목록.** 2026-10-31 사용자 “그럼 이 디자인으로 결정하자”. [확정 범위](direction-approved.md)를 시각 기준으로 사용한다. 후속 별도 요청으로 앱 구현·자동검증도 완료했다. [구현·검증·5단계 잔여 사항](IMPLEMENTATION.md). 아래 선택 대기/앱 미착수 문구는 후보 제작 당시 이력이다.

## A-v4 회사별 목록

[회사별 목록·상세](design-demos/dir-1-v4.png) / [회사 접기·검색 예시](design-demos/dir-1-v4-search.png) / [HTML](design-demos/dir-1-v4.html). `revise-companies.cjs`로 생성/렌더/검증한다. 기존 A-v3를 보존하고 회사별 접기/펼치기와 회사명·노선명 검색을 추가한 예상 시안이다. 회사 제목에는 지원 상태를 붙이지 않는다. 검색 중 해당 회사는 자동으로 펼치고, 검색을 지우면 이전 접힘 상태를 복원한다. 검색 결과의 노선 수는 필터에 해당하는 예시 개수이며 운영사 전체 노선 수가 아니다.

조사 준비본에서 도쿄메트로3개/JR동일본 야마노테선1개/시즈오카철도1개/IR이시카와1개 총6개를 골랐다. 야마노테선의 명시적 미지원과 IR의 미지원 추정은 구분한다. 주오선은 영업계통/법정 노선 매핑의 별도 검증 없이 이름을 만들어 넣지 않았다. 현재 실시간 지원 정보 또는 전국 수록본이 아니다. 상세 체험은 이전과 같이 시즈오카시미즈선만 제공한다. 보조 PNG의 우측 검색 화면은 검증한 검색 결과를 복제한 촬영용 상태이며 별도 탐색 화면이 아니다.

Chrome:4회사/6노선, 회사상태 없음, 명시/추정 구분, 접기·펼치기·검색 자동펼침/복원·지역·상세15역/요약·근거·뒤로/pageerror0/가로 넘침 없음 통과. PNG2장 직접 검토. Flutter533통과·종료0(34초),analyze기존error0/warning8/info7·종료1(9.4초). 기존 Python Playwright lint 미설치에 대한 Node+Chrome 대체 검증 유지. 앱 소스/Dart/데이터/asset/버전 변경 없음.

## A-v3 판단 근거 접기/펼치기

[전체 시안](design-demos/dir-1-v3.png) / [하단 접힘·펼침](design-demos/dir-1-v3-evidence.png) / [직접 조작 HTML](design-demos/dir-1-v3.html). `revise-evidence.cjs`로 A-v2를 보존한 파생 시안 생성·검증. 목록은 노선명·운영사·상태만, 추정은 `미지원(추정)`으로 보존. 상세에서는 역별 여부와 승차 주의사항을 바로 표시하고 근거/출처/확인일은 하단 inline disclosure로 묶는다. 같은 선택 방향의 반복 수정이며 새 3안 또는 앱 기능 구현이 아니다.

Chrome 렌더2장 직접 검토, 기본 접힘/동일 위치 펼침/다시 접힘·15역·검색·지역·뒤로/가로 넘침 없음/pageerror0 확인. 비교 보드의 스크롤 맞춤용 여백은 촬영에만 적용한다. 전체 Flutter533 통과·종료0(34초), 분석error0/warning8/info7 기존 유지·종료1(10.3초). Python lint 미설치에 대한 이전 대체 검증 방식을 유지하며 스킬 lint 통과로 단정하지 않는다. 앱/Dart/버전/데이터 변경 없음.

## A-v2 수정 시안

사용자는 A를 기본으로 상세 지원 역 수만 C의 UI를 선택했다. [A-v2 이미지](design-demos/dir-1-v2.png) / [HTML](design-demos/dir-1-v2.html). 기존 A/B/C와 생성기를 보존하고 `revise-a.cjs`로 파생 시안을 생성·렌더한다. 상세의 큰 `5개 역` 문장 대신 `이용 가능한 역 | 5 / 15` 가로 요약 카드를 사용한다. 다른 목록/역 리스트/색/입력/동작은 그대로다. 아래 최초 후보 선택 대기는 이전 이력이며 수정 시안 승인·앱 구현은 별도다.

Chrome 검증: 초기 상세와 목록에서 진입한 상세 모두 새 요약 카드를 표시하며 기존 fact UI 없음. 역15개/검색/지역/뒤로/조건 펼침/pageerror0/가로 넘침 없음, PNG 직접 열어 확인 완료. 앱 코드는 변경하지 않았다.

A-v2 후속 회귀 검증: flutter test --no-pub 533개 통과·종료0(33초). flutter analyze --no-pub error0/warning8/info7·종료1(9.2초), 기존 지적 유지. Dart 수정/포맷 대상 없음.

선택 대기. 앱에는 적용하지 않았다. huashu-design의 3방향 비교에 따라 색을 바꾸는 대신 검색 카드/지역 탐색/간결 목록의 정보 구조를 비교했다. 상세는 전체 15역을 스크롤해 확인할 수 있다. 초기 6개 탐색의 예비안 D/E/F는 축약형이다.

- [A 검색 중심](design-demos/dir-1.png) / [조작 가능한 HTML](design-demos/dir-1.html)
- [B 지역 탐색](design-demos/dir-2.png) / [조작 가능한 HTML](design-demos/dir-2.html)
- [C 간결 목록](design-demos/dir-3.png) / [조작 가능한 HTML](design-demos/dir-3.html)
- [초기 6개 탐색·예비 3안 포함](design-demos/thumbs.png)

실제 앱의 기존 버튼/내비게이션/데이터와 분리된 inline HTML/CSS/JS 목업이다. 입력된 노선명을 검색하고 지역을 선택할 수 있다. 목록의 시즈오카시미즈선만 상세 프로토타입을 제공한다. 조건·출처는 상세 하단에서 펼칠 수 있다. 목록 4개는 전국 데이터 전체가 아니라 시안용 예시다.

## 재현

프로젝트 제공 Node로 `build-demos.cjs`를 실행하고 `render-check.cjs`를 실행한다. 렌더 스크립트는 제공 Node Playwright와 기존 Chrome을 사용하며 별도 서버·CDN·설치를 필요로 하지 않는다. Chrome은 finally로 종료한다.

## 검증

- Node 생성 정상, HTML 4개/PNG 4개.
- Chrome 3안: pageerror 0, 검색 1개 매칭, 지역 필터 2개 매칭, 상세 15개 역, 조건 펼침 및 뒤로 이동, 가로 넘침 없음. 초기 보드도 렌더 및 가로 넘침 검증.
- PNG 3개 직접 열어 글자·정렬·스크롤 영역을 확인했다. 하단 잘려 보이는 목록/역은 스크롤 가능한 영역이지 원문 누락이 아니다.
- huashu design_lint check/compare는 Python Playwright 미설치로 skip. Node Playwright 실제 렌더·클릭 검증으로 대체했으며 스킬 린트 통과로 표현하지 않는다.
- Flutter 정적 분석·전체 테스트 결과는 아래 후속 검증 기록 참조. 실기기 검증 또는 새 기능 구현 완료를 뜻하지 않는다.

후속 검증: 전체 Flutter 533개 통과(종료0,33초). flutter analyze는 error0/warning8/info7로 기존 항목 유지(종료1,121.5초). 이번 작업은 Dart 파일을 변경하지 않았으므로 Dart 포맷 대상은 없다. 렌더 Chrome 및 분석/테스트 명령 종료, 잔여 에이전트 프로세스 없음 확인. 기존 사용자/MCP 프로세스는 유지했다.

영구 취향 기록·글로벌 외관 ledger는 승인 없이 추가하지 않았다.
