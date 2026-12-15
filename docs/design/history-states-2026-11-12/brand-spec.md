# 기존 제품 시각 기준

- 원본: 사용자 제공 메인 화면/스캔 후 사진과 `app_theme.dart`, `history_pages.dart`, 승인 `icoca_card_icon.dart`/`card_brand_icon_frame.dart`.
- 사진은 참고만 하고 원시 사용자 기록은 HTML/PNG에 넣지 않았다. 역명·금액·일시는 합성 예시이며 실제 운임으로 제시하지 않는다.
- 기존ICOCA패널 Path 및 #3FBDD7/#E7E7E7/#437B89를 그대로 SVG에 옮겼다. stroke4.5/기준160단위,85.60:53.98 카드 비율. 사용자 제작 아이콘을 외부 공식 로고로 대체하지 않는다.
- UI 아이콘은 실제 설치된 Flutter MaterialIcons 폰트와 icons.dart의 코드포인트에서 읽는다. 거래 배경44dp/내부24dp 유지. 웹 기본 유니코드/임의 아이콘으로 대체하지 않는다.
- 배경#F6F9FC·하단바흰색·강조#0877AB·선형경계#DCE6EC 유지. 시스템 글꼴은 HTML의 로컬 대체이며 실제 Flutter 자형과 차이가 있다.
