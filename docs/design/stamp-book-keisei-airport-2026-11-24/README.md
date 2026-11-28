# 게이세이 공항철도 — 스카이라이너·스카이액세스 도장 원장

2026-11-24 · 간토 → 게이세이 전철 → **스카이라이너·스카이액세스**, 고유 12역. 수첩 ID는 `service:keisei:narita-airport-access`.

- **스카이라이너:** 게이세이우에노 → 닛포리 → 아오토(일부 편) → 신카마가야(일부 편) → 공항 2·3터미널 → 공항 1터미널. [게이세이 시간표](https://www.keisei.co.jp/keisei/tetudou/skyliner/jp/traffic/skyliner_timetable.php) · [11월 21일 개정 안내](https://new-www.keisei.co.jp/news/detail.php?CN=8045)
- **액세스 특급:** 오시아게 → 아오토 → 게이세이타카사고 → 히가시마쓰도 → 신카마가야 → 지바뉴타운추오 → 인바니혼이다이 → 나리타유카와 → 공항 2·3터미널 → 공항 1터미널. 게이세이가 함께 안내하는 게이세이우에노·닛포리 방면은 이미 같은 수첩의 두 역이다. [게이세이 안내](https://www.keisei.co.jp/keisei/tetudou/skyliner/us/traffic/express.php) · [정차역 도식](https://www.keisei.co.jp/keisei/tetudou/railmap/railmap_250401.pdf) · [우에노·닛포리 액세스 안내](https://www.keisei.co.jp/keisei/tetudou/skyliner/jp/traffic/express_fares.php)
- 도에이 아사쿠사선, 게이큐·하네다 직통, 게이세이 본선의 후나바시 경유 공항 경로는 제외한다. 게이세이 본선 위에 있더라도 해당 공항 열차가 실제 정차하는 도심 대상은 유지한다. 호쿠소선과 공유하는 구간은 [호쿠소 공식 역 안내](https://www.hokuso-railway.co.jp/railway/station/)에서 공항 경로의 정차역만 취한다. 호쿠소선 자체나 다른 역까지 넓히지 않는다.

## 수집 코드 범위

앱의 허가받은 카드 코드·보관본·CC0 좌표를 대조한 **13개 코드만** 수집에 연결했다. 정차역 판정과 카드 코드 판정은 별개다. 히가시마쓰도·신카마가야·지바뉴타운추오는 호쿠소 쪽 공항 경로 역의 코드를 사용하되 JR 히가시마쓰도·도부 또는 게이세이 마쓰도선 쪽 신카마가야의 코드는 쓰지 않는다. 인바니혼이다이와 게이세이타카사고의 호쿠소 별도 원장 ID, 오시아게의 도에이·메트로 별도 ID, 가나마치선 경유 다카사고 코드와 공항역의 본선 경유 두 코드는 자동 병합하지 않는다. 열차 탑승 자체를 인증하지 않으며 카드 실기기 검증은 아직 하지 않았다.

공항의 두 게이세이 역은 JR N’EX와 다른 도장이다. 터미널이 같아도 운영사별 개찰 기록을 공유하지 않는다.

## 도장 모티프

| 역 | 실제 참고 소재 |
| --- | --- |
| KS01 게이세이우에노 | [시노바즈 연못의 연꽃](https://www.keisei.co.jp/keisei/tetudou/ticket/shitamachi/course/family.html) |
| KS02 닛포리 | [야나카긴자 석양 계단](https://www.keisei.co.jp/keisei/tetudou/ticket/shitamachi/course/imatomukashi.html) |
| KS45 오시아게 | [게이세이바시와 스카이트리](https://www.keisei.co.jp/keisei/tetudou/accessj/oshiage.php) |
| KS09 아오토 | [고호잔 구마노 신사의 도리이](https://new-www.keisei.co.jp/keisei/tetudou/accessj/aoto.php) |
| KS10 게이세이타카사고 | [공항 방면과 본선의 분기](https://new-www.keisei.co.jp/keisei/tetudou/accessj/keisei-takasago.php) |
| HS05 히가시마쓰도 | [유이노하나 공원의 꽃 화단](https://www.city.matsudo.chiba.jp/miryoku/kankoumiryokubunka/rekisi-bunka/kankou/matsudo_pamphlet.files/R7_map_e1.pdf) |
| HS08 신카마가야 | [시제기념공원의 증기기관차](https://www.city.kamagaya.chiba.jp/sisetsu/park/shiseikinen.html) |
| HS12 지바뉴타운추오 | [호쿠소 하나노오카 공원의 유리 문화관](https://www.pref.chiba.lg.jp/kouen/toshikouen/guidemap/hokusou/index.html) |
| HS14 인바니혼이다이 | [숲속 역사를 본뜬 지붕과 나무](https://www.hokuso-railway.co.jp/digitalbook/50th/pageindices/index100.html) |
| KS43 나리타유카와 | [역사의 구름 스테인드글라스](https://www.keisei.co.jp/keisei/tetudou/accessj/narita-yukawa.php) |
| KS41 나리타공항 2·3터미널 | [2터미널 전망대의 주기장과 탑승교](https://www.narita-airport.jp/en/fun/view/) |
| KS42 나리타공항 1터미널 | [1터미널 북쪽·남쪽 윙](https://www.narita-airport.jp/en/service/information/guidance/) |

[전체 역·코드·좌표 원장](stations.json) · [내장 생성 프롬프트와 원본](generation.json). 위 소재를 단순화한 창작 선화로, 공식 로고·도장·작품 도안을 복제하지 않았다. 원형 테두리와 일본어 역명은 기존 앱 위젯에서 적용하며 미리보기에는 가독성 확인용으로만 합성했다. [개정 시각표의 우에노 방면 액세스 특급](https://keisei.ekitan.com/search/timetable/station/682-7/d1?dw=0)도 대조했다.

## 결과물과 검증

- [12역 도장 모아보기](contact-sheet-v2.png) · [규격·원본과 WebP SHA-256](asset-check.json). 내장 생성의 투명 PNG 12종과 512×344 투명 WebP 12종을 이 디렉터리의 `png/`와 `webp/`에 보존했다. 앱에는 기존 WebP와 동일한 파일을 넣었다. 일본어가 긴 지바뉴타운추오는 모아보기와 앱 도장 안에서 두 줄 처리했다.
- `node check-stations.cjs`로 두 운행 경로의 합집합 12역, 13개 후보 코드, 보관본 ID, 사업자·역명, 원래의 CC0 좌표가 일치하는지 확인했다. `export-assets.cjs`는 원본·산출물의 디코딩·알파·해시 중복 여부와 재생성을 확인한다.
- 기존 수첩에 12역을 한 번씩 등록한다. 세로 목록에서 우에노·오시아게·공항 공통 경로를 구분하고, 아오토·신카마가야에는 스카이라이너 일부 편 정차를 표시한다. 북쪽 위·역 좌표 기반 전체 도식은 아오토에서 두 방향이 만나는 경로를 그리고, [게이세이 도식](https://www.keisei.co.jp/keisei/tetudou/railmap/railmap_250401.pdf)의 스카이액세스 주황 계열을 참고했다. 승인받지 않은 도에이 직통·본선의 공항 방향과 구간 보기는 추가하지 않았다.
- 전체 Flutter 1,233개 통과, 최종 글자 배치 보정 후 전용 검증 4개 통과. 앱 WebP 12종이 검수본 SHA-256과 일치하며 수집 인덱스 전체 235역·262코드를 재현했다. 정적 분석 기존 15건·신규 0건.

## 공항 방면 역명 보조선

- 2026-11-25 수정: 오시아게·아오토·게이세이타카사고와 히가시마쓰도부터 나리타공항 1터미널까지 총 10역에 세로 보조선을 표시한다. 게이세이우에노와 닛포리에는 추가하지 않는다. 이름을 노선 위·아래로 나누고 보조선, 이름, 역점의 공간을 함께 확보한다. 아오토의 이름은 위로, 오시아게·게이세이타카사고의 이름은 아래로 두고 두 공항 터미널 이름도 반대쪽으로 분리한다. 주황색 경로·역점 좌표·세로 역 목록·다른 노선은 유지한다.
- [375dp 한국어 앱 렌더](app-diagram-leaders-v3-ko.png). 영어 다크모드 가로 200%와 함께 보조선 10개가 이름 영역이나 서로를 가로지르지 않는지 확인했다.
