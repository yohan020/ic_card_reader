# 기존 시각 자산

- 현재 사용자 제공 화면을 눈으로 확인하고 현재 코드와 대조했다. 개인 기록이 포함되어 원본 스크린샷을 이미지 생성 참조로 보내지 않는다.
- 토큰 출처: `lib/src/core/design/app_theme.dart`.
- 강조 #0877AB, 하늘색 #249FD7, 옅은 하늘색 #E1F4FD, 배경 #F6F9FC, 본문 #16232D, 보조 #657681, 경계 #DCE6EC.
- 잔액 카드 출처: `lib/src/features/transaction_history/presentation/history_pages.dart`의 `_CurrentBalanceCard`. 기존은 금액22sp/w800·우측 배치여서 지출 합계22sp 강조와 경쟁한다.
- 사용자가 확정한 토이카 아이콘: `lib/src/features/card_reader/presentation/widgets/toica_card_icon.dart`, 시각 참고 `test/features/card_reader/goldens/toica_card_icon_light.png`를 직접 확인했다. 회색 카드·청록 물결·두 노란 추상 병아리 특징을 유지한다. 공식 로고나 상세 캐릭터로 교체하지 않는다.
- 외부 브랜드 로고 수집보다 프로젝트의 확정 아이콘을 우선한다. 이번 결과는 픽셀 정확한 앱 아이콘 교체 파일이 아니라 레이아웃 판단용 시안이다.
