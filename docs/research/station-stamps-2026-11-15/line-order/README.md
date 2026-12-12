# 역 스탬프 회사 안 노선 정렬

확인일: 2026-11-15. 전체79사369노선 중 **239노선 공식 실적 연결 /130노선 이름순 fallback**. 이는 현재 실시간 인기 순위나 모든 노선의 개별 승객 수 전수 확정을 뜻하지 않는다.

## 기준과 범위

- 사철·지하철: 국토교통성 FY2023 노선별 연간 승객 수(천 명). 운영사 합계는 노선 실적으로 사용하지 않는다.
- JR6사: 같은 국토교통성 FY2023 JR 노선별 수송밀도(1일·1km당 평균 통과 인원). 연간 총 승객 수와 다른 지표이며 **같은 회사 안의 목록 우선도**에만 사용한다. 법정 노선/통칭과 실제 운행 계통이 다를 수 있고, 부분 수집 대상의 이용객 수를 뜻하지 않는다.
- 센다이: FY2023 결산 참고자료 인쇄3쪽의 남북선/동서선 연간 승객 수. 두 노선 모두 환승분 포함이라는 동일 정의를 사용한다.
- 후쿠오카: 공식 FY2025 운수 실적. 공항·하코자키선 합계와 나나쿠마선을 비교한다. 합산된 두 노선은 같은 우선도로 두고 각각의 승객 수로 해석하지 않는다.
- 오다큐 오다와라/에노시마, 요코하마 블루라인, 나고야 메이조/메이코 등 공식 합산 통계는 같은 우선도다. 합산값을 나누거나 두 노선의 승객으로 합산하지 않는다.
- 통계 미확인 노선은 확인 실적이 있는 노선 다음에 일본어 노선명/ID의 안정적인 순서로 둔다. `catalog.json`에 모든369노선의 method/출처 또는 fallback 이유를 남긴다. 단일 노선 회사도 포함되어 있으므로130개가 모두 실제 다중 노선 정렬의 누락을 뜻하지는 않는다.
- 순위는 회사별로만 비교하며 회사 간 연도/단위가 다른 수치를 섞지 않는다. 언어 전환 때 순서가 달라지지 않는다.

## 공식 출처

1. [국토교통성 철도통계연보 FY2023](https://www.mlit.go.jp/tetudo/tetudo_tk1_000074.html), 2026-07-09 정정본.
   - [운수 성적 수량](https://www.mlit.go.jp/tetudo/content/001977752.xlsx): SHA256 `ec76ba538f81c1d85df1a4581ce3a316097f4b1be2691762a1ffa770bca1c12e`, 개별 노선142행 추출.
   - [JR 여객회사 운수 성적](https://www.mlit.go.jp/tetudo/content/001977445.xlsx): SHA256 `7a192b87165d0ec34e46c16bff189e7faf740c4f3e985cab44803fdbc637ae88`,6사180행 추출. 회사 전체 행은 배제.
2. [센다이 FY2023 결산 참고자료](https://www.kotsu.city.sendai.jp/kigyou/keiei/pdf/r06/r06_02-03_subway_sanko_shiryo.pdf), 인쇄3쪽.
3. [후쿠오카 공식 운수 실적](https://subway.city.fukuoka.lg.jp/subway/management/transport.php), FY2025 공항·하코자키404,750명/일, 나나쿠마156,396명/일.

교차 확인용으로 [JR East 공식 정의](https://www.jreast.co.jp/company/data/rosen_avr/), [JR West FY2024](https://www.westjr.co.jp/press/article/2025/08/page_28608.html), [JR Kyushu FY2024](https://www.jrkyushu.co.jp/news/__icsFiles/afieldfile/2025/08/19/20250820_Announcement_of_usage_status_by_line_in_fiscal_year_2024.pdf), [JR Shikoku FY2024](https://www.jr-shikoku.co.jp/04_company/disclose/pdf/average/2024.pdf), [JR Hokkaido 안내](https://www.jrhokkaido.co.jp/corporate/region/current.html)도 확인했다. 앱 정렬은 재현 가능한 공통 FY2023 JR 원표를 채택했으며 최신 연도를 확인했다는 이유로 임의의 구간별 최고값을 노선 전체 이용객으로 대체하지 않았다.

## 재현

원본 XLSX는 `.dart_tool`의 로컬 읽기 전용 분석 캐시이며 앱 자산이 아니다. 원본 시트는 편집하지 않는다.

```text
python tool/extract_stamp_line_ridership.py .dart_tool/mlit-ridership-2023.xlsx .dart_tool/mlit-jr-2023.xlsx
node tool/build_stamp_line_order.mjs
node tool/build_stamp_line_order.mjs --check
node --test tool/test/stamp_line_order.test.mjs
```

Python 추출은 헤더/단위/원본 해시를 확인한다. 원자료의 행·열 번호를 가공 facts에 유지하며 명시된 운영사와 정확한 정규화 명칭만 연결한다. 원본 Yoiko 역 코드 데이터는 이 보고서에 복제하지 않는다.
