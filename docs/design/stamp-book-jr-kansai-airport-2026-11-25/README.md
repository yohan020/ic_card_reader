# JR 간사이공항철도 — 역 스탬프 작업 원장

2026-11-25 · JR 서일본 · 간사이공항–교토. **정차역 21곳, 기존 도장 10종 공유, 신규 11종.** 앱 적용 완료.

## 앱 반영

**역 스탬프 → 전체 노선 탐색 → 간사이 → JR 서일본 → JR 간사이공항철도.** 수첩 전체는 13노선·고유 282역이다. 신규 11종만 앱에 추가하고 기존 순환선의 도장과 수집 상태를 공유한다. 기존 앱이 해석하던 정확 코드 300개를 유지하면서 12개를 추가했다.

`노선도` 탭은 기존처럼 세로 역 목록으로 시작한다. [그림 노선도](app-diagram-ko.png)는 실제 역 좌표를 연결해 **공통 구간·하루카의 교토 방면·간쿠쾌속의 순환선 방면**을 범례와 색으로 구분한다. 전체 보기에서 역점은 모두 남기고, 오사카 시내에서 겹치는 역명은 확대할 때 더 표시한다. 역명 보조선과 구간 보기는 추가하지 않았다. 실물 카드 및 Android 실기기 확인은 남아 있다.

## 수첩에 담을 역

- **하루카(7역):** 간사이공항 → 히네노(일부 편) → 이즈미후추(일부 편) → 덴노지 → 오사카(지하 승강장) → 신오사카 → 교토. 교토를 넘어가는 편은 이번 범위에서 제외한다. [JR 서일본 공식 시간표](https://www.westjr.co.jp/travel-information/en/train-usage-guide/howto/pdf/haruka_timetable.pdf) · [여행객용 안내](https://www.westjr.co.jp/travel-information/en/tickets-passes/oneway/haruka/).
- **간쿠쾌속(19역):** 간사이공항 → 린쿠타운 → 히네노 → 구마토리 → 히가시키시와다 → 이즈미후추 → 오토리 → 미쿠니가오카 → 사카이시 → 덴노지 → 신이마미야 → 다이쇼 → 벤텐초 → 니시쿠조 → 후쿠시마 → 오사카 → 덴마 → 사쿠라노미야 → 교바시. 히네노까지는 정식 간사이공항선, 이후 덴노지까지 한와선, 이후는 오사카 순환선이다. 교바시에서 각역정차로 직통하는 구간과 히네노에서 갈라지는 와카야마 방면 기슈지쾌속은 이 수첩에서 제외한다. [JR 서일본 정차역 도표](https://www.jr-odekake.net/station/pdf/teisya_02.pdf) · [열차별 종별·정차 예시](https://timetable.jr-odekake.net/train-timetable/33941?date=20261124).
- 두 열차의 공통 정차역은 간사이공항·히네노·이즈미후추·덴노지·오사카 5곳. 합집합은 21역이다. 덴노지와 오사카 사이는 두 열차의 정차 패턴이 다르다. 하루카가 간쿠쾌속의 순환선 중간역에 정차하거나 간쿠쾌속이 교토까지 가는 것처럼 안내하지 않는다. 두 경로 배열을 원장에 별도로 둔다. 경로는 차후 실제 역 좌표를 잇는 도식이며 실제 선로곡선을 뜻하지 않는다.

## 역 코드·기존 도장 재사용

[역 원장](stations.json)의 21역은 저장된 JR 서일본 역 ID·좌표와 운영사를 대조했다. 현재 로컬 데이터에서 정확 코드 24개를 확인했다. 신오사카·교토의 JR 도카이 신칸센 코드, 난카이·지하철 코드, 오사카/신오사카를 구분하지 못하는 결합 코드는 넣지 않는다. 린쿠타운과 간사이공항은 난카이판과 별도 ID·도장을 쓴다. 특히 공용역에서 카드에 어느 코드가 기록되는지는 실물 확인 전 단정하지 않는다. [JR 서일본 ICOCA 범위](https://www.jr-odekake.net/icoca/area/map/all.html).

덴노지·신이마미야·다이쇼·벤텐초·니시쿠조·후쿠시마·오사카·덴마·사쿠라노미야·교바시는 기존 [JR 오사카 순환선](../stamp-book-osaka-loop-2026-11-19/stations.json)의 ID·도장을 그대로 공유한다. 신오사카 도장의 신칸센은 역을 상징하는 그림일 뿐 JR 도카이 승차 기록으로 수집할 수 있다는 뜻이 아니다.

## 신규 도장 소재와 근거

| 역 | 소재와 역의 연결 |
| --- | --- |
| 간사이공항 | [공항 스카이뷰](https://www.kansai-airport.or.jp/service/information/view-deck)의 활주로와 비행기. 난카이판 연결교·섬·관제탑과 구분된다. |
| 린쿠타운 | [이즈미사노시 소개](https://www.city.izumisano.lg.jp/izumisano/ikitai/rinkutown.html)의 역세권 랜드마크 85m 대관람차. 난카이판 자갈 해변과 구분된다. |
| 히네노 | [히네 신사의 베개 축제](https://hine-jinja.jp/privacy3.html)에 쓰이는 베개 깃대. [JR 히네노 경유 접근](https://hine-jinja.jp/access.html). |
| 구마토리 | [옛 면직물 공장 렌가칸](https://www.town.kumatori.lg.jp/soshiki/shogaigakushu/gyomu/gaiyo/profile/2788.html)의 벽돌 건물. [JR 구마토리역 앞 버스 연계](https://www.pref.osaka.lg.jp/o130170/kenshi_kikaku/sityoson-bareerfree/bf-s-192.html). |
| 히가시키시와다 | [하부 신사](https://www.city.kishiwada.lg.jp/site/kishiwada-side/habujinja.html) 참배길과 도리이. 역에서 도보 10분. 건축 실측 복제가 아닌 도식. |
| 이즈미후추 | [이즈미이노우에 신사](https://www.osaka-jinjacho.jp/funai_jinja/dai10shibu/izumi-city/10025izumiinouejinja.html)의 샘을 상징하는 창작 우물. 신사는 역 동쪽 약 500m. |
| 오토리 | [오토리타이샤](https://www.city.sakai.lg.jp/kanko/sakai/alacarte/jinja.html) 전승의 흰 새. 사카이시 안내에 JR 오토리역 명시. |
| 미쿠니가오카 | [역에서 이어지는 모즈 고분군 산책 코스](https://www.sakai-tcb.or.jp/model-course/kofun-nintoku.html)의 열쇠구멍형 전방후원분. 섬이나 실제 지도가 아닌 모티프. |
| 사카이시 | [호치가이 신사](https://www.sakai-tcb.or.jp/spot/detail/206)의 구로가네모치 노거수. JR 사카이시역 도보 15분. |
| 신오사카 | [도카이도·산요 신칸센 환승 승강장](https://eki.jr-odekake.net/premises?id=0610155)의 열차 선두와 캐노피. 로고나 차량 번호는 사용하지 않는다. |
| 교토 | [교토역 빌딩](https://www.kyoto-station-building.co.jp/service/square/)의 대계단과 철골 아트리움. 역 건물 자체의 상징을 골랐다. |

## 제작 파일

[역 원장](stations.json) · [모티프와 출처](motifs.json) · [내장 ImageGen 프롬프트](generation.json) · [4열 모아보기](contact-sheet.png) · [해시와 규격](asset-check.json). 모든 그림은 창작 도장이고 철도 운영사의 공식 도장이 아니다. 제작 단계에서는 기존 도장·앱 코드·수집 인덱스를 변경하지 않았다.

내장 이미지 생성은 **원형 테두리·일본어 글자 없는 중앙 그림**만 만든다. `png/`에 원본을 보존하고 `webp/`에 투명 여백을 다듬은 512×344 파일을 둔다. 모아보기의 이중 원과 글자는 검수용 합성으로, 앱에 연결할 때는 기존 수첩이 그린다. 역 원장은 `node prepare.cjs`로, 자산 검수는 `node prepare.cjs <sharp 모듈 경로>`로 재현할 수 있다(이 폴더에서 실행).
