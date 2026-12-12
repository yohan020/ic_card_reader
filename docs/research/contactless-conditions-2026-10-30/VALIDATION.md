# 2단계 검증 기록

2026-10-31. 앱 기능/설정 변경 없이 연구용JavaScript·JSON·Markdown만 작성했다. 수정한 Dart가 없어 포맷 대상은 없다.

## 실제 실행

| 명령 | 결과 |
|---|---|
| `node docs/research/contactless-conditions-2026-10-30/build-conditions.mjs` | 종료0,42조합/8사·882역ID/919소속/294지정소속/24개찰구ID 생성 |
| `node --test --test-reporter=tap docs/research/contactless-conditions-2026-10-30/conditions.test.mjs docs/research/contactless-app-data-2026-10-30/catalog.test.mjs docs/research/contactless-national-2026-10-29/ledger.test.mjs` | 준비본18+1단계58+원본21=97개 통과·종료0,최종0.70초 |
| `flutter analyze --no-pub` | 최초143.4초/후속9.1초/최종9.0초, 모두error0/warning8/info7·종료1. 전체 통과로 표시하지 않음 |
| `flutter test --no-pub --reporter expanded` | 전체533개 통과·종료0,33초 |

Node: `C:/Users/yohan/.cache/codex-runtimes/codex-primary-runtime/dependencies/node/bin/node.exe`.
Flutter: `C:/Users/yohan/Desktop/project/flutter/bin/flutter.bat`.

초회 준비본 생성은 원본`unconfirmed`18개 중 폐선 보관1개까지 현행17개에 합산하여 중단됐다. 기존 원본/1단계가 쓰는`lifecycle!=='closed'`조건을 적용하고 폐선1개는 별도 보관 필드로 남겼다. 원본 판정·집계를 바꾸지 않았다. 초회 테스트 명령에는 존재하지 않는원본`catalog.test.mjs`경로를 넣었으므로 최종에는 실제`ledger.test.mjs`를 명시해21개도 실행했다. 앱 동작 오류가 아닌 새 준비본의 집계/검증 명령 문제였다.

## 검증 범위

- 원본파일SHA256 `8d06438a33dbb44c2cf214d7014da9d3cc009dce055887a84a2dadc0e7380a12` 고정,변경 시 생성 거절.
- 원본596ID/42partial 정확한 집합/1단계 운영사ID·기존 decisionID·현행 확인불가17개·추정235개 보존. 원본에 이미 닫힌 대상역 명단은 새 결과와 단순 개수 아닌 명단 전체 대조.
- 운영사+N02그룹 기반 역ID·원본 소속 역코드 연결,동명이역/공유역 구분,24개찰구/168예외 안정ID와 출처 연결.
- 메이테쓰16EMV/13QR 혼합 방지,입구/출구 전용 방향,도부 범위 밖/신토치기·구리하시 제외,세이부 최신 제외역·하코네 중간역 제외.
- JR92역 사실을 법정선 전체로 전파하지 않음,신칸센환승문 제외,신테쓰 창구/직원 부재·타사 신카이치 단말 구별,난카이 흰점7역·시즈테쓰 예정 전역 미적용.
- 1접속점/2접속점 모두 임의 내부·직통 여행을 검증 완료로 바꾸지 않음. 양방향 역 안내가 일방향 개찰구 예외를 덮지 않도록 별도 우선순위/ID 유지.
- 모바일 일반 지원과 지갑/발급사별 브랜드 미확정 분리. 날짜null은 미시행이 아니며 JR92역 버전일은 모든 역 최초 시행일이 아님.
- 미확정 조사 경로 또는 출처 이용조건 검토가 빠지면 완료 게이트 거짓. 데이터 검토 완료와 앱 권한/배포 가능은 별개.
- 반복 생성 동일성 및 현재 저장 JSON2개와 입력/생성기 일치.
- 최종 별도 재생성 전후 JSON2개와 연결표Markdown의SHA256도 같았다. 원문PDF는Git무시 경로임을 확인했고,기존 추적 문서 변경의`git diff --check`공백 오류 없음도 확인했다.

## 분석 진단 및 한계

경고8개는 기존 카드 아이콘 테스트의 불필요 cast,info7개는 기존enokama/hakone pass 스타일 진단이다. 이번 범위에서 수정하지 않았다. 새 앱 기능·실제 승하차·지갑별 카드 발급사 호환·모든 역 실제 단말·Android 실화면을 테스트한 것은 아니다.

공식 PDF는 신테쓰1쪽,시즈테쓰1~2쪽,하코네 공동 발표2~3쪽,JR규슈1~2쪽을 렌더·시각 확인했다. 난카이 지도/브랜드·JR규슈92역 지도 원본도 직접 대조했다. 원문 이미지는 비공개 보관이며 공개 준비본/앱asset에 포함하지 않는다. 메이테쓰 본문 표는 HTML 추출로 재확인해QR표와 혼합하지 않았다.

analyze/test 명령은 실제 완료 응답을 받았고 후속 프로세스 목록에서 해당Dart/cmd/pwsh 잔여 없음 확인. 기존MCP cmd41056/34808/35776 및Chrome연결 cmd53672와 사용자PowerShell은 보존했다. 별도서버·감시/빌드·배포 명령은 실행하지 않았다.
