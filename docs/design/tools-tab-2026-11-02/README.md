# 도구 탭 디자인 후보3개

**최신 상태:** 사용자가 B 2열 타일을 승인하여 Flutter에 적용했다. [승인](direction-approved.md)·[구현/검증](IMPLEMENTATION.md). 아래는 후보 제작 당시의 이력이다.

2026-11-02. 사용자 선택 전이며 앱 미적용. Huashu 스킬로 기존 테마/화이트 하단바를 유지한 기능 메뉴의 구조만 비교했다.

- [3안 비교 이미지](design-demos/comparison.png)
- A: [설명형 카드](design-demos/dir-1.png) / [클릭 가능한 HTML](design-demos/dir-1.html)
- B: [2열 타일](design-demos/dir-2.png) / [클릭 가능한 HTML](design-demos/dir-2.html)
- C: [간결한 목록](design-demos/dir-3.png) / [클릭 가능한 HTML](design-demos/dir-3.html)
- [예비를 포함한6개 탐색](design-demos/thumbs.png)·[공통규격](SPEC.md)·[방향별근거](directions.md).

390×844 앱 콘텐츠 화면, OS 상태바/가상 기기틀 없음. 기능2개만 배치하여 하단 빈 공간을 가짜 미구현 메뉴로 채우지 않았다. 탭과 기능 버튼의 클릭은 미리보기 동작이며 실제 앱 내비게이션/기능 변경이 아니다.

검증: 로컬 기존 Chrome/Playwright로 후보3개의 텍스트/기능2개/하단4탭·흰배경/가로넘침 없음/각 기능 진입·뒤로/탭전환/콘솔오류0 검사 통과. 3안 및6탐색 렌더 직접 대조 완료. 외부서버/전송/패키지설치/취향아카이브 없음. renderer는finally에서 브라우저를 종료한다. 기존 사용자 Dart/Flutter 프로세스는 건드리지 않는다.

프로젝트 규칙의 회귀 확인도 전체 Flutter590통과·종료0(36초 출력), analyze error0/warning8/info7·종료1(9.6초)로 기존 지적만 유지. 앱 코드 변경이나 Android 구현 검증을 뜻하지 않는다. 공백검사 종료0·자체 생성 Chrome/Flutter 잔여없음. 시작 전부터 있던 사용자 Dart2개/기존cmd는 유지했다.

재생성은 `node docs/design/tools-tab-2026-11-02/build-demos.cjs`, 렌더/검사는 같은 경로 `render-check.cjs`. 실제 Android/Flutter 구현 검증과 구분하며 실제 앱 소스·버전·빌드·배포는 변경하지 않았다. 선택한 뒤에만 승인 방향을 기록하고 앱 적용으로 넘어간다.
