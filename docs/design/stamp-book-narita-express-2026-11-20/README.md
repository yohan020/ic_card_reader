# 나리타 익스프레스(N’EX) — 스탬프 원장

## 2026-11-24 앱 적용: 신주쿠·오후나 방면 모두

간토 → JR 동일본 → **나리타 익스프레스 (N’EX)**. 최종 ID는 `service:jr-east:narita-express`. 도심 4역은 기존 도장을 공유하고, 공항 2역 및 오후나 방면 4역은 기존 조사 보관본의 운영사 구분 역 ID와 정확 코드만 연결했다. 지도 좌표는 JR 코드별 CC0 좌표와 기존 야마노테 좌표를 재사용한다.

| 묶음 | 순서 | 카드 코드 매핑 |
| --- | --- | --- |
| 공통 | 나리타공항 1터미널 → 2·3터미널 → 도쿄 → 시나가와 | 공항 두 역은 보관본의 JR 나리타선, 도쿄·시나가와는 기존 JR 수첩 공유 |
| 신주쿠 방면 | 시나가와 → 시부야 → 신주쿠 | 기존 JR 수첩 공유 |
| 오후나 방면 | 시나가와 → 무사시코스기 → 요코하마 → 도쓰카 → 오후나 | 무사시코스기는 보관본의 JR 난부선과 별도 JR 코드(요코스카선 승강장, 원본 도카이도선 분류), 나머지 세 역은 JR 도카이도선 역 코드 |

[JR 동일본 공식 운행 방면](https://www.jreast.co.jp/en/multi/nex/) · [JR 역 번호 자료](https://www.jreast.co.jp/press/2016/20160402.pdf). 일부 편만 서는 역과 다른 사업자는 이번 분모에 넣지 않는다. 좌표 기준으로 공통 구간 뒤 두 갈래를 그리는 도식이며 선로 합류 지점 자체를 뜻하지 않는다. 경로색 `#C54F51`은 [E259 공식 차량 자료](https://www.jreast.co.jp/press/2022/20230324_ho05.pdf)의 빨간 띠에서 착안한 앱 도식용 색이다. 구간 보기나 운행 편별 판정은 추가하지 않았다.

| 오후나 방면 도장 | 실제 참고 소재 |
| --- | --- |
| 무사시코스기 / 武蔵小杉 / Musashi-Kosugi | [가와사키시의 역 남쪽 경관계획](https://www.city.kawasaki.jp/980/cmsfiles/contents/0000165/165018/20250210-2%281%29.pdf)에 나온 역 앞 고층 건물군 |
| 요코하마 / 横浜 / Yokohama | [요코하마시 안내](https://www.city.yokohama.lg.jp/kurashi/machizukuri-kankyo/midori-koen/koen/koen/daihyoteki/potosaidokoen.html)의 역 동쪽 포트사이드 공원 수변 산책로 |
| 도쓰카 / 戸塚 / Totsuka | [도쓰카구 안내](https://www.city.yokohama.lg.jp/totsuka/shokai/miryoku/kashiosaku/kashio-new.html)의 역 인근 가시오강 벚꽃길 |
| 오후나 / 大船 / Ofuna | [오후나 관음사 안내](https://oofuna-kannon.or.jp/en-access/)의 JR 서쪽 출구에서 이어지는 경사로와 산문. 관음상 또는 공식 사찰 도장 원화는 재현하지 않았다. |

내장 이미지 생성으로 만든 오후나 방면 중앙 그림 4종: [프롬프트](generation-ofuna.json) · [미리보기](contact-sheet-ofuna.png) · [디코딩·알파·SHA-256](asset-check-ofuna.json). 기존 공항 그림 2종과 추가 4종의 배포 사본은 `assets/images/stamp_book_simple/`에 연결했다.

Flutter 전체 1,220개와 실제 글꼴로 실행한 전용 검증 3개 통과. 영어 다크 320dp·글자 200%의 분기형 그림, 타사 코드 배제, 기존 JR ID 공유, 6개 배포 도장 디코딩, 수집·복원을 확인했다. 수집 인덱스 223 ID·249 exact-code 매핑을 재현했다. 정적 분석은 기존 15건·신규 0건. 실제 Android 카드 기록은 아직 검증하지 않았다.

## 2026-11-20 최초 6역 초안 (이력)

2026-11-20 확인. **1차는 대표 6역**만 대상으로 잡는다. 수첩은 JR 동일본·간토 그룹에 둘 예정이며, 목록 이름은 나리타 익스프레스 (N’EX) / 成田エクスプレス (N’EX) / Narita Express (N’EX), 후보 ID는 `service:jr-east:narita-express-shinjuku`다. 앱 반영 전 원장이다.

| 순서 | 한국어 / 일본어 / 영어 | 수첩 역 ID 또는 도장 |
| --- | --- | --- |
| 1 | 신주쿠 / 新宿 / Shinjuku | `jr-east:shinjuku` 재사용 |
| 2 | 시부야 / 渋谷 / Shibuya | `jr-east:shibuya` 재사용 |
| 3 | 시나가와 / 品川 / Shinagawa | `jr-east:shinagawa` 재사용 |
| 4 | 도쿄 / 東京 / Tokyo | `jr-east:tokyo` 재사용 |
| 5 | 나리타공항 2·3터미널 / 空港第2ビル / Narita Airport Terminal 2·3 | 후보 `jr-east:narita-airport-terminal-2-3` · JR JO36 |
| 6 | 나리타공항 1터미널 / 成田空港 / Narita Airport Terminal 1 | 후보 `jr-east:narita-airport-terminal-1` · JR JO37 |

- 대표 정차역은 [JR 동일본 공식 N’EX 운행 구간](https://www.jreast.co.jp/en/multi/nex/)에서 확인했다. 치바·요쓰카이도·사쿠라·나리타는 일부 편 정차이며 1차 분모에서 제외한다. 무사시코스기·요코하마·도쓰카·오후나 방면도 이번 범위가 아니다. 도쿄–공항은 소부 본선과 나리타선(공항 지선 포함)을 이용한다. [JR 공식 노선 구분](https://www.jreast.co.jp/press/2020/yokohama/20201112_y02.pdf)
- JR 공항 두 역의 번호는 [JR 공식 역 번호 발표](https://www.jreast.co.jp/chiba/news/pdf/pre1801_number.pdf)로 확인했다. 앱의 허가된 역 코드 자료와 좌표 자료에서 역명·운영사·나리타선이 서로 일치하는 2건을 확인했다. 역 번호나 공유 위치는 IC 코드가 아니다. 게이세이의 같은 이름의 역은 운영사와 카드 코드가 달라 포함하지 않는다. 도심 4역은 기존 수첩의 ID·좌표·도장과 확정된 코드 매핑을 재사용한다.
- [JR 공식 발권 안내](https://www.jreast.co.jp/en/multi/nex/tickets/index.html)는 Suica 기본 운임과 특급권을 별도로 안내한다. 앱은 일반열차와 N’EX를 구분하지 않고 카드에 확정된 JR 승하차역만 수집한다. 종이 승차권으로 이용하여 IC 기록이 없거나, 열차가 통과만 했다면 자동 수집되지 않는다. 신규 공항역 IC 카드 실물 기록은 아직 검증하지 않았다.

## 신규 도장

| 역 | 소재와 근거 |
| --- | --- |
| JO36 · 2·3터미널 | **2·3터미널 연결통로 / Terminal 2–3 pedestrian corridor.** 공항 운영사가 [철도역 개찰구부터 제3터미널까지의 도보 경로](https://www.narita-airport.jp/en/access/train/railway-route-3/)에 안내하는 연결통로와 유도선을 단순화했다. 실제 시설에 착안한 창작 도안이며 외관의 정밀 재현은 아니다. |
| JO37 · 1터미널 | **활주로 전망대 / Runway observation deck.** [공항 공식 안내](https://www.narita-airport.jp/en/fun/view/)의 제1터미널 5층 전망대에서 활주로를 따라 보이는 비행기 이륙 장면을 표현했다. |

내장 이미지 생성으로 중앙 모티프만 만들었다. [프롬프트·원본명](generation.json) · [미리보기](contact-sheet.png) · [파일 규격·SHA-256](asset-check.json). 투명 PNG 원본 2종과 512×344 투명 WebP 2종의 디코딩·알파·해시 중복 여부를 확인했고, 종이색 배경의 원형 도장 미리보기에서 모티프 구분과 글자 겹침 여부를 눈으로 확인했다. 원형 테두리·일본어 글자는 앱 공통 도장 위젯이 그릴 예정이며, 현재 미리보기는 앱 렌더가 아니다.

초안의 후보 ID와 6역 범위는 위 최종 결정으로 대체했다.
