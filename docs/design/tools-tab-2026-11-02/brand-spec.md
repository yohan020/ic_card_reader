# 기존 앱 시각 맥락

출처 `lib/src/core/design/app_theme.dart`, 홈의 `_PassComparisonEntryCard`와 컨택리스 `Card+ListTile`, 이전 Flutter 라이트 렌더를 직접 확인했다.

Canvas #F6F9FC / ink #16232D / accent #0877AB / soft #E1F4FD / muted #657681 / border #DCE6EC / 하단바 흰색. 기존 card radius18, icon52(홈 패스), title17, padding17 등을 출발점으로 한다. 후보는 새 도구 페이지이므로 공통 바탕/탭색을 보존하면서 카드/타일/목록 구조만 탐색한다.

카드 브랜드·운영사 로고·공식 지도는 이 화면에 등장하지 않는다. 아이콘은 기존 기능 의미(ticket/contactless)의 선형 인터페이스 기호이며 신규 교통카드 브랜드 아이콘이 아니다. 외부 사진/브랜드 자산 취득이 필요하지 않다. 새 앱 로고를 만들거나 기존 브랜드 아이콘을 교체하지 않는다.
