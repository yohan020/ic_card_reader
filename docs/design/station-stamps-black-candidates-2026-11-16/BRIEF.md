# 역 스탬프 블랙 기반 디자인 후보

후속: 사용자가 검정 중심은 극단적으로 느껴진다며 흰 바탕에서 새 후보를 요청했다. 이3안은 승인되지 않은 이전 시안으로 보관하며, 현재 비교 대상은 [화이트 후보](../station-stamps-white-candidates-2026-11-16/BRIEF.md)다. 검정은 추후 다크모드 방향으로만 검토할 수 있다.

## 요청과 범위

사용자는 역 스탬프를 주요 기능으로 키우기 위해 전체 디자인 재설계를 논의했고, 검정색 기반 후보를 요청했다. 후보 제시만 승인됐으며 앱 적용·홈 이동·내비게이션 변경은 아직 하지 않는다.

주도 스킬: Huashu Design(세 방향 비교), 보조: imagegen(정적 래스터 목업). 이번 산출물은 인터랙티브 HTML이나 Flutter 실화면이 아닌 이미지 생성 시안이다. 취향 기록/자동 훅/스킬 업데이트는 실행하지 않는다.

## 공통 입력

- 한국어 Android 앱. 검정 배경, 읽기 쉬운 대비, 작은 화면의 터치/줄바꿈을 고려한 설계.
- 각 방향은 첫 화면·야마노테선 상세 두 화면 세트로 동일 범위를 비교한다.
- 기능 사실: 역 스탬프 수집 현황, 지역·회사·노선 탐색, 노선별 진행률, 스탬프/역순서 보기. 기존 동작을 변경할 구현 승인이 아니다.
- 예시 데이터: 모은 역124/완료 노선3, 야마노테선12/30. 사용자의 실제 이용기록이 아니다. 이미지에 예시임을 표시한다.
- 경쟁/랭킹·계정·유료 보상·공식 로고/노선 기호는 제외한다. 역 스탬프 자체의 수집 재미와 읽기 쉬운 정보 계층에 집중한다.
- 두 화면의 상태는 동일 시점으로 맞춘다. 새로운 획득 날짜·현실 방문 인증·현재 위치·서버 기능을 약속하지 않는다.

## 방향

### A — 미니멀 컬렉션

검정/차콜·아이스블루. 수집 현황은 작고 명료하게, 진행 중인 노선을 첫 화면 중심에 두며 평평한 행과 충분한 간격을 사용한다. 상세는 잔잔한 블루 획득 스탬프 그리드. 형식은 개인 수집 진행도를 빠르게 읽는 데서 나온다.

### B — 스탬프북

검정·오프화이트·절제된 웜골드. 첫 화면은 획득한 자체 역 도장과 수집 중인 노선의 앨범에 집중한다. 상세는 동일 크기 도장 셀의 정돈된 인장 컬렉션. 공식 역 도장/회사 로고 복제 없이 자체 타이포그래픽 도장만 사용한다. 형식은 모으고 소장하는 행동에서 나온다.

### C — 노선 아틀라스

검정·그래파이트·민트. 첫 화면은 왼쪽 지역 목록/오른쪽 회사·노선 탐색에 집중하며 수집 수치는 소형 상단 요약으로 둔다. 상세는 실제 역순서를 읽는 단순한 세로 경로와 수집/미수집 구분. 좌표 지도나 실제 열차 위치는 제공하지 않는다. 형식은 탐색과 다음 미수집역 찾기에서 나온다.

## 선택 상태

미선택. 세 후보의 첫 화면/노선 상세를 이미지로 제시했다. 사용자 선택 전 앱 적용은 하지 않는다. 실화면 접근성·성능·다크/라이트 전환 검증은 구현 후 별도 범위다.

## 생성 결과

내장 image_gen으로 각 방향을 별도 생성하고 직접 확인했다. 결과는 브레인스토밍용이며 이미지 원본은 기본 생성 경로에 유지한다. 앱이 참조하는 asset이 아니다.

- A: `C:/Users/yohan/.codex/generated_images/019fda0a-d263-7ac3-b887-2e6891ec8670/exec-01232f81-d225-4794-8eb3-f077cf2d42cc.png`
- B: `C:/Users/yohan/.codex/generated_images/019fda0a-d263-7ac3-b887-2e6891ec8670/exec-d6abfe21-9eb3-4612-ba06-e93bead5fc67.png`
- C: `C:/Users/yohan/.codex/generated_images/019fda0a-d263-7ac3-b887-2e6891ec8670/exec-40c53d05-be49-4d67-9a5f-289385397222.png`

공통 생성 프롬프트: Korean Android station stamp collection UI, two flat portrait screen panels on a black presentation board, readable Korean, collection counts124/3 and Yamanote12/30(40%) explicitly illustrative, collection overview/route detail, stamp/order toggle, no account/ranking/reward/official railway logo. A: ice-blue flat progress-list collection; B: muted-gold own stamp album; C: mint left regional rail/operator list and vertical station-order detail. 각 방향은 위 방향 카드의 색·정보 구조로 별도 지정했다. 생성 이미지의 도장 그림·예시 역 목록은 구현용 확정 자산/정확한 전체 역순서가 아니다.

이번에는 정적 이미지 비교로 제공했으며 인터랙티브 HTML·클릭 테스트나 Android 검증은 하지 않았다. 최종 선택 후 세부 여백·실제 데이터·영어·접근성·자체 도장 자산 범위를 별도 확정한다.
