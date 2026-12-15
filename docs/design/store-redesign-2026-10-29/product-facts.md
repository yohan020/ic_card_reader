# 확인된 자료와 참고 범위

확인일2026-10-29. 실제 Google Play의 스크린샷 링크를 열고 공개 이미지12장을 로컬 참고판으로 구성해 직접 보았다. 앱 설치수·평점은 이번 선택 근거가 아니며 이 디자인의 전환 효과를 검증한 것은 아니다.

| 앱 | 실제로 본 이미지 | 가져올 원리 |
|---|---|---|
| [Suikakeibo](https://play.google.com/store/apps/details?id=net.mediavrog.ic_card_expensetracker&hl=ko) | 첫2장 | 카드/잔액이 무엇인지 즉시 보이는 제품 중심 이미지·짧은 기능 메시지 |
| [Japan Travel / NAVITIME](https://play.google.com/store/apps/details?id=com.navitime.inbound.walk&hl=ko) | 첫2장 | 단일 기능을 크게 말하고 지도 같은 증거 화면을 함께 제시 |
| [Wanderlog](https://play.google.com/store/apps/details?id=com.wanderlog.android&hl=ko) | 첫2장 | 큰 제목·강한 색면·타이포그래피와 실제 화면의 비대칭 관계 |
| [Wise](https://play.google.com/store/apps/details?id=com.transferwise.android&hl=ko) | 첫2장 | 한 가지 이점을 큰 제목으로, 색/명암의 강한 대비로 전달 |
| [트래블월렛](https://play.google.com/store/apps/details?id=com.mobiletoong.travelwallet&hl=ko) | 첫2장 | 브랜드 색과 기울어진 제품 화면, 문구와 시각 소재의 분명한 계층 |
| [토스](https://play.google.com/store/apps/details?id=viva.republica.toss&hl=ko) | 첫2장 | 밝은 배경, 짧은 문구, 여유 있는 제품 화면 중심 구성 |

- 공개 이미지의 URL/크기는 비공개 `refs/sources.json`에 보관한다. 타사 화면/문구/아이콘은 제작물에 사용하지 않는다. NAVITIME의 수상/100% 문구, Wise의 사용자 수/신뢰 문구 등은 우리 앱에 복제하지 않는다.
- 앱 자체는 프로젝트 코드·사용자가 제공한 실제 캡처를 사실 근거로 사용한다. 지원 카드 잔액/최근 이용내역·비교·필터/합계·상세/역 위치·패스 비교가 화면에 존재한다. 이 기능을 전체 거래 복원·지도 경로 안내·NFC 결제로 확대 설명하지 않는다.
- 브라우저 UI 연결은 시간 초과였으나 Google Play 공개 페이지의 스크린샷 URL에서 실제 이미지를 내려받아 확인했다. 참고 자료를 보지 않고 봤다고 표현하지 않았다.
- [Pretendard 공식 저장소](https://github.com/orioncactus/pretendard)·[OFL 라이선스](https://github.com/orioncactus/pretendard/blob/main/LICENSE)를 확인하고 v1.3.9 공식 CSS가 가리키는 WOFF2를 로컬에 보관했다. 시스템 전역 설치는 하지 않는다.
