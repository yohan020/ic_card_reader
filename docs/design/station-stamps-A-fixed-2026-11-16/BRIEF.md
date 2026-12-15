# A 배치 고정 전체 예상도

사용자는 “디자인 예상도는 아까 내가 맘에들어한 A배치도는 유지한채로 다시 만들어줘”라고 요청했다. 메인만 나란히 제시하는 대신 목록·스탬프·노선도를 같은 A 배치의 전체 세트로 다시 출력했다. Huashu Design의 승인 배치 반복 시안이며 색은 아직 미선택이다.

이전 실제 앱 참고에서 만든 R1코랄/차콜·R2그래파이트/앰버·R3오션/로즈를 그대로 사용한다. 원래 A처럼 선택된 전환 버튼은 채워진 배경으로 되돌리고, 목록 순서/간격/폭/높이는 변경하지 않았다. 실제 좌표30역·역 근접 라벨·특징 도장6종 예시는 유지한다.

`render.cjs`는 원래 A1과3색 후보의 주요 요소(header/stats/collect/h2/route rows/explore/stamp grid/summary/tabs/diagram/map tools/selected row)의 화면 내 x/y/width/height를 비교한다. 세 안 모두 정확히 일치했다. `layout-proof.json`에 원본/후보 좌표를 보관한다. 단독 화면9장1080×2400/9:20 확인, 브라우저 pageerror0,3전체 비교판 직접 확인. `R1-A-board.png`/`R2-A-board.png`/`R3-A-board.png`가 이번 제시본이다.

앱 변경·Flutter 검증·실기기 캡처·배포는 하지 않았다. HTML 예상도이며 원본 데이터/수집/네비게이션 구현은 그대로다. 실제 앱 참고·색 대비 검증은 [이전 조사](../station-stamps-reference-rework-2026-11-16/BRIEF.md), 도장 모티프 출처는 [6종 기록](../station-stamps-A-colors-2026-11-16/BRIEF.md)을 따른다.
