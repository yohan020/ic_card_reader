# 도구 목록 배경 통일

2026-11-15 사용자 정정: 코인락커·역 구내도·역 스탬프의 지역/목록 배경을 모두 기존 컨택리스 노선 기준으로 통일한다.

| 영역 | 라이트 | 다크 |
|---|---|---|
| 왼쪽 지역 | `#FFFFFF` | `#182229` |
| 오른쪽 목록 | `#F1F6FA` | `#10171C` |

`AppColors.toolRegionBackground`와 `toolListBackground`로 재사용한다. 구내도는 기존 CoinLockerPage 공통 화면을 통해 반영된다. 스탬프는 기존 스크롤 구조를 유지하고 IntrinsicHeight로 지역 배경이 목록 행 높이까지 칠해지도록 했다. 헤더·선택색·카드·내비게이션·검색·수집 로직은 변경하지 않았다. 전역 테마나 상세 화면 배경도 변경하지 않았다.

주도 스킬 impeccable은 기존 디자인의 배경 일관성 정돈에만 적용했다.

## 검증

- 네 도구 × 라이트/다크 배경 회귀 테스트 8개 추가.
- 관련 테스트 128개 통과 (`.dart_tool/tool-background-related.jsonl`).
- 전체 Flutter 테스트 965개 통과 (`.dart_tool/tool-background-full.jsonl`).
- 실제 글꼴 스탬프 렌더 포함 35개 통과, 라이트/다크 PNG 직접 확인 (`.dart_tool/tool-background-stamp-render.jsonl`). 위젯 렌더이며 Android 실기기 검증은 아니다.
- flutter analyze: 기존 15건(error 0 / warning 8 / info 7), 수정 파일 신규 지적 0. 기존 지적으로 종료 코드 1.
- 수정 Dart 포맷 적용. 빌드·설치·버전 변경·커밋·푸시·배포 없음.
