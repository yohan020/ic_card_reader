# 역명 연결선 최소화·대표 노선색

## 최신 후속 — 경로 윤곽선 제거 (2026-11-17)

- 사용자 요청으로 두 노선의 ink 4.2dp 외곽 획만 제거했다. 현재는 야마노테 연두/주오·소부 노랑 3dp 단일 경로다. 아래 이중 획 설명은 이전 구현 이력이다.
- 역점 테두리·수집 체크·선택 원·역명·실제 좌표·조작·저장은 유지했다. 밝은 바탕의 황색 대비를 위해 색을 임의로 어둡게 바꾸거나 대체 윤곽선을 추가하지 않았다.
- 각 테마/노선의 미수집 painter가 경로를 정확히 한 번만 그리는 회귀 검사와 실제 경로색 픽셀 검사를 통과했다. 관련 실제 글꼴 테스트 68개 통과(35초): `tmp/stamp-path-no-outline-related.log`.
- Flutter 위젯 렌더 [주오·소부 라이트](diagram-no-outline-ko-light.png)·[다크](diagram-no-outline-en-dark.png)·[야마노테](yamanote-no-outline-ko-light.png)를 직접 확인했다. 실제 Android 기기 검증/빌드/배포는 실행하지 않았다.
- 전체 1140개 통과(success:true,오류0,141.176초): `tmp/stamp-path-no-outline-full.jsonl`.
- 정적 분석 기존15개(error0/warning8/info7),이번 수정 파일 신규0(59초): `tmp/stamp-path-no-outline-analyze.log`. Dart3파일 포맷 변경0,테스트/분석 잔여 프로세스 없음.

2026-11-17 사용자: 주오·소부선에서 역점과 역명 사이의 작대기를 최대한 없애고,두 노선의 경로를 대표색으로 변경.

## 범위와 표현

- 기존 수첩의 종이색/글꼴/도장/역점 상태/선택 표시·전체 보기·제스처·실제 좌표/순서·수집/저장은 유지한다. 변경은 경로색과 이름 배치뿐이다.
- 주오·소부선 이름은 역점에서9dp 떨어진 위/아래 교차 배치를 우선한다. 다른 이름/역점과 겹칠 때만14/22/34/50dp 후보를 순서대로 시도한다. 점의 x좌표를 포함하도록 이름을 놓고 긴 보조 연결선은 그리지 않는다.39개 실제 좌표는 움직이지 않는다.
- 야마노테선의 기존 이름 배치는 유지하고 경로색만 변경한다. 두 노선의 수집 체크·선택 원/색·미수집 빈 원은 그대로다.
- 대표색은 야마노테 연두 `#80C241`,주오·소부 노랑 `#FFD400`. 이는 [JR 동일본 공식 도쿄 근교 노선도](https://www.jreast.co.jp/map/pdf/map_tokyo.pdf)에서 확인한 색 계열을 앱용으로 지정한 값이며 공식 RGB/브랜드 원본이라고 주장하지 않는다. 공식 지도/로고 원본을 앱에 넣거나 선로를 복제하지 않는다.
- 밝은 종이에 노랑이 희미해지지 않도록 경로에 ink4.2dp/대표색3dp의 얇은 이중 획을 적용한다. 라이트/다크에서 ink와paper 대비를 검증하며 역명은 기존 ink색으로 유지한다.

## 디자인 작업 원칙

Impeccable의 좁은 refinement/Operate 방식을 적용했다. context는 정규 PRODUCT/DESIGN 문서 부재를 보고했으나 기존 Dart 토큰/실제 Flutter PNG를 시각 근거로 삼았고,새 디자인 세계/취향 기록/훅/자동 업데이트는 만들지 않았다. native Android 지침의 빌드 설치는 프로젝트의 에이전트 빌드 금지 규칙 때문에 실행하지 않았으며 검증은 Flutter 위젯 렌더임을 구분한다. 변경 web UI가 없어 웹용 기계 검출 대신 Flutter 검증을 사용한다.

## 검증 기록

- 신규3개는 다섯 역명 모드×100/200%의39개 이름/역점 비겹침·캔버스 안쪽·점에서50dp 이내,두 테마의 경로색 실제 픽셀/외곽선 대비를 확인한다.
- 초기 픽셀 검사는 Flutter fake-async 안에서 래스터 완료를 기다려 중단했다. 해당 실행에서 시작한 tester만 식별해 종료했고 `tester.runAsync`로 픽셀 검증을 보완했다. 앱 렌더/동작 오류가 아니라 자동검증 대기 문제다.
- 관련 실제 글꼴68개 통과(15초). `tmp/stamp-diagram-style-related-pass.log`.
- 전체1140개 통과(success:true,오류0,169.383초). `tmp/stamp-diagram-style-full.jsonl`. 기본 검증 글꼴에서도 이름 배치/색 픽셀 검증이 통과했다.
- 최종 분석 기존15개(error0/warning8/info7),이번 수정 파일 신규0. `tmp/stamp-diagram-style-analyze.log`(90.5초). Dart3파일 포맷 검사 변경0. 테스트·분석·포맷에서 시작한 잔여 프로세스 없음.
- Flutter 위젯 렌더를 직접 확인하고 [주오·소부 라이트](diagram-near-labels-ko-light.png)·[주오·소부 다크/병기](diagram-near-labels-en-dark.png)·[야마노테 연두 경로](yamanote-green-ko-light.png)로 보존했다. 실제 Android NFC/제스처 검증을 새로 실행한 것은 아니다. 빌드/버전/Git/배포 변경 없음.
