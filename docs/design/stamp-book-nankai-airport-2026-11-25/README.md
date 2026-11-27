# 난카이 공항철도 역 스탬프 — 조사 원장

2026-11-25 · 노선 범위·역 순서·IC 코드·좌표 대조 및 1차 12역 도장 제작·앱 적용 완료.

## 앱 반영

- 역 스탬프 → 전체 노선 탐색 → 간사이 → 난카이 전철 → 난카이 공항철도. 라피트·공항급행 정차역 합집합 12곳이며 열차별 정차역이 다름을 한·영으로 표시한다.
- `노선도` 탭은 세로 역 목록으로 먼저 열리고, 전환 아이콘을 누르면 파란색 전체 그림 노선도를 표시한다. [그림 노선도](app-diagram-ko.png) · [도장 보기](app-stamps-ko.png).
- 정확한 난카이 코드 12개만 연결했다. 타사 동명역·사업자 불명 환승 코드는 난카이 도장을 지급하지 않는다. 수첩 전체는 12노선·고유 271역이며, Android 실물 IC카드 확인은 남아 있다.

## 확인한 운행 범위

- [간사이공항 공식 철도 안내](https://www.kansai-airport.or.jp/en/access/from-airport/train)와 [JR 서일본 안내](https://www.westjr.co.jp/global/en/travel/shopping/access/train.html): JR 서일본은 **하루카·간쿠쾌속**, 난카이는 **라피트·공항급행**을 운행한다. 이번 JR 범위는 운영사·열차 확인까지다.
- 난카이의 공식 공항선 자체는 **이즈미사노(NK30) → 린쿠타운(NK31) → 간사이공항(NK32)**. 난바에서 출발하는 직통 열차는 난카이 본선의 난바–이즈미사노 구간을 거쳐 공항선으로 들어간다. [본선 역 안내](https://www.nankai.co.jp/traffic/railway.html) · [공항선 역 안내](https://www.nankai.co.jp/traffic/railway.html?line=airport_line) · [라피트 안내](https://www.nankai.co.jp/traffic/express/rapit.html).
- **1차 제안:** 수첩 하나에 라피트·공항급행 정차역 합집합 **12역**을 담고, 모든 열차가 이 역에 다 서는 것처럼 표시하지 않는다. 완행 정차역까지 확장하면 30역이다. 역 번호가 NK01–NK32라도 [이마미야에비스](https://www.nankai.co.jp/traffic/station/imamiyaebisu.html)와 [하기노차야](https://www.nankai.co.jp/traffic/station/haginochaya.html)는 이 구간에서 고야선 계통만 정차하므로 30역에서도 제외한다.

## 완성된 1차 도장 — 공항 방향 순서

| 번호 | 역 | 그림 소재 |
| --- | --- | --- |
| NK01 | 난바 | [라피트의 둥근 선두부와 타원 창](https://www.nankai.co.jp/traffic/express/rapit.html). 난카이 출발역과 직접 연결되는 소재. 로고·문자 미사용. |
| NK03 | 신이마미야 | [신세카이의 쓰텐카쿠](https://www.tsutenkaku.co.jp/access/). JR 신이마미야의 기존 쿠시카쓰 도장과 분리. |
| NK05 | 덴가차야 | [덴가차야 터](https://www.city.osaka.lg.jp/nishinari/page/0000687753.html)를 상징하는 찻잔과 찻집 지붕. 사라진 건물의 실측 복원으로 표현하지 않는다. |
| NK11 | 사카이 | [옛 사카이 등대](https://www.sakai-tcb.or.jp/spot/detail/51)의 목조 육각 등대. |
| NK16 | 하고로모 | [하고로모의 전설과 해안 송림](https://discover.osaka-info.jp/jp/articles/kobayashi-museum-takaishi)을 조합한 소나무와 한 폭의 날개옷. |
| NK20 | 이즈미오쓰 | [시립 오리아무칸](https://www.city.izumiotsu.lg.jp/kyouikuiinkai/kyouikusisetu/9396.html)이 기록하는 모포 산업의 목제 직기와 천. |
| NK22 | 하루키 | [하루키 단지리](https://www.nankai.co.jp/community/station/haruki.html)의 축제 수레. |
| NK24 | 기시와다 | [기시와다성](https://www.city.kishiwada.lg.jp/site/kishiwada-side/130030.html) 천수와 돌담. 하루키의 수레와 중복하지 않는다. |
| NK26 | 가이즈카 | [지나이초](https://www.city.kaizuka.lg.jp/kanko/onedaytrip/jinaicho.html)의 옛 거리와 격자 창. |
| NK30 | 이즈미사노 | [이즈미사노 후루사토 마치야칸](https://www.city.izumisano.lg.jp/shisetsu/rekisi/matiyakan.html)의 상가 마치야 정면. 가이즈카는 거리, 이즈미사노는 한 건물의 외형을 강조한다. |
| NK31 | 린쿠타운 | [린쿠 공원 마블비치](https://rinku.osaka-park.or.jp/18387)의 흰 조약돌과 물결. |
| NK32 | 간사이공항 | [공항 연결교와 인공섬](https://www.kansai-airport.or.jp/access/from-airport/car-and-car-park). 전망대나 터미널의 위치 안내 그림이 아니다. |

## 코드 및 재사용 원칙

[역 원장](stations.json)에 NK01–NK32를 범위별로 표시했다. 1차 후보 12역은 기존 난카이 정확 코드 12개에서 운영사·일본어 역명·보관본 ID·좌표를 대조했다. 기시노사토다마데의 복수 코드는 향후 완행 범위에만 해당한다. [난카이 IC 승차 안내](https://www.nankai.co.jp/traffic/guide.html)와 실제 IC 기록에서 역을 식별하는 작업은 별개다.

현재 앱 수첩과 동일한 운영사·역 ID는 0개라 새 그림 12종을 만들었다. 난카이 난바·신이마미야는 기존 지하철·JR 도장과 별개다. JR과 난카이가 모두 서는 린쿠타운·간사이공항도 코드상 별개 ID로 유지하며, 타사 코드나 사업자 불명 환승 코드로 난카이 도장을 받게 하지 않는다. 앱 연결 후에는 실물 IC로 이를 별도 검증한다.

## 제작 파일과 검수

- [12역 모아보기](contact-sheet.png) · [내장 ImageGen 프롬프트](generation.json) · [규격 및 해시](asset-check.json).
- `png/`에 내장 ImageGen으로 생성한 투명 PNG 12종, `webp/`에 512×344 투명 WebP 12종을 보존했다. 두 형식 모두 디코딩·알파 채널·해시 중복 없음을 확인했고, 원형 테두리와 역명을 얹은 4열 모아보기에서 소재와 글자 배치를 육안으로 확인했다. 테두리·이름은 미리보기에만 포함한다.
- 제작 단계에서는 앱 코드·수집 인덱스를 변경하지 않았다. 앱 연결과 검증은 별도로 진행했다.

### 간사이공항(NK32) 관제탑 추가

기존 연결교·인공섬의 실루엣을 살리고 섬 오른쪽에 관제탑을 추가했다. [간사이공항의 공항 시설 이야기](https://www.kansai-airport.or.jp/kix_tips)를 참고한 창작 도장이다. [수정 도장 미리보기](kansai-airport-stamp-v3.png) · [적용 파일·해시·수정 프롬프트](airport-art-revision.json). **앱의 NK32에는 `webp/nankai-airport-kansai-airport-v3.webp`를 사용하고, 나머지 11종은 최초 검수본을 사용한다.** 원본과 기존 12역 모아보기는 그대로 보존했다.
