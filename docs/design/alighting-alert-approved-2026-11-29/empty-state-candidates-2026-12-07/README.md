# 하차 알림 빈 영역 후보

## 선택 및 앱 반영 — 2026-12-08

- 사용자 선택: “B괜찮은데 출발과 도착 중간에 지하철이 도착쪽으로 이동하는 기호? 그림? 같은 거 추가해도 좋지 않을 까 싶은데 한번 어떻게 그려질지 후보이미지 만들어줘”. 이후 “그리고 이동할 구간을 선택하지 않았을 때 구상한 디자인도 바로 적용해줘” 요청으로 구현했다.
- B안의 출발–도착 미니 경로에 오른쪽을 향한 작은 지하철과 짧은 이동 표현선을 추가했다. 움직이는 애니메이션이 아닌 정지 그림이며 실제 열차 위치를 의미하지 않는다. 기존 상단 티켓과 검색 시각 버튼은 유지했다.
- 아래 후보 제시 당시의 “아직 반영하지 않았다”는 과거 상태다. 현재 구현 사양은 [빈 상태 B안](../README.md#2026-12-08-빈-상태-b안)을 따른다.

- 사용자 요청: “방금 확인했는데 그 디자인은 너무 밋밋한데... 디자인 후보 3개 정도 뽑아줘”.
- 기존 하늘색·상단 역 티켓·시간 버튼을 참고하고 하단 빈 영역만 바꾸는 승인 방향의 후속 비교다. 세 후보를 제시한 뒤 선택을 기다리며 앱 코드는 더 변경하지 않았다.
- Huashu-Design의 세 방향 비교를 적용하고 imagegen 내장 도구로 각 방향 1장씩 생성했다. HTML/Flutter 실화면이 아닌 AI 목업이며 실제 상단 간격·크기·폰트의 완전 일치를 보장하지 않는다. 실제 적용 시 기존 상단 구현을 그대로 유지한다.
- A [아이콘형](candidate-a.png): 작은 연한 하늘색 사각 배경 안에 열차 선 아이콘, 아래 중앙 안내. 외곽 카드 없이 시각적 중심만 추가한다.
- B [미니 경로형](candidate-b.png): 출발 원과 도착 핀을 가는 선으로 잇고 아래 안내. 실제 경로나 클릭 가능한 버튼이 아닌 장식적 구간 표현이다.
- C [티켓형](candidate-c.png): 기존 티켓 모티프의 옅은 흰 패널, 작은 열차 아이콘과 안내. 세 후보 중 가장 명확한 영역감을 준다.
- 공통 문구: “이동할 구간을 선택해 주세요” / “선택한 구간의 열차가 여기에 표시돼요.”
- 공통 생성 프롬프트: flat Android full screen, portrait 390:844 reference proportion; preserve existing Korean top appbar/station ticket/time pill; pale blue #F1F6FA; restrained slate/sky palette; no fake schedules/additional buttons; exact Korean guidance. A adds 48dp outline-train motif, B adds 150dp departure-to-arrival motif, C adds a subtle 340x166dp itinerary ticket. Generated outputs were visually inspected; small rendering deviations from requested sizes/flat fills are mockup limitations, not app changes.

## 이전 문구 전용 구현 검증

사용자 중단 당시 실행 중이던 전체 검증을 회수했다. 관련 화면/캡처 15개와 전체 Flutter 1,360개 통과(캡처 전용 2개 일반 실행 제외·종료0), 정적 분석은 기존 타 영역 15건만 유지한다. 현재 앱에는 이전 문구 전용 구현이 남아 있으며 새 후보는 아직 반영하지 않았다.
