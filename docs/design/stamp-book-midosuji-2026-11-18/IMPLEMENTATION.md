# 홈 역 스탬프 수첩 — 미도스지선

- 탐색 경로: 홈 → 역 스탬프 → 전체 노선 탐색 → 간사이 → 오사카 메트로 → 미도스지선. JR 오사카 순환선은 이번 변경에 포함하지 않았다.
- [오사카 메트로 공식 노선도](https://subway.osakametro.co.jp/guide/page/osakametro_routemap_d/routemap_2025.pdf) 기준 에사카(M11)부터 나카모즈(M30)까지 20역. 에사카 북쪽 직통 운행은 별개 회사 구간이므로 추가하지 않았다. [IC 이용 안내](https://subway.osakametro.co.jp/guide/page/pitapa_icoca_goriyou.php).
- [역별 원장](stations.json)은 보관 카탈로그의 기존 노선·역 ID, 운영사가 일치하는 기록 코드, 실제 역 좌표를 대조한 결과다. 운영사가 다른 에사카 코드나 미확정 환승 코드는 미도스지선 수집 근거로 삼지 않는다. 기존에 보존된 미도스지선 역 ID는 별도 마이그레이션 없이 복원된다. UI는 공식 역명을 사용하고 검색에는 코드 원장의 한자 표기도 포함한다.
- 화면 레이아웃, 네 칸 원형 도장, 역 목록·지도 전환과 공통 조작은 기존 수첩을 유지했다. 좌표 기반 도식은 실제 선로 지도가 아닌 열린 경로이며 역 목록과 같은 미도스지선 계열 빨간색을 쓴다.
- 역별 그림 20개는 이미지 생성으로 제작한 비공식 창작 모티프다. 앱은 기존 원형 틀과 일본어 역명 위젯을 조합한다. 전체 투명 WebP는 약 0.72MB다. [생성 프롬프트](generation.json) · [변환 스크립트](export-assets.cjs) · [자산 검사](asset-check.json) · [20개 모티프 미리보기](generated-motifs-contact.png).
- 덴노지(M23) 그림은 전망대에서 [JR 오사카 순환선용 시텐노지 오층탑 원본](../stamp-book-osaka-loop-2026-11-19/png/10-osaka-loop-tennoji.png)으로 교체했다. 자산만 공유하며 운영사별 역 ID·IC 코드·수집 여부는 합치지 않는다.
- 최초 Flutter 렌더(덴노지 그림 교체 전): [간사이에서 탐색](browse-false.png) · [4열 도장](seals-false.png) · [한국어 노선도](diagram-false.png) · [영어 다크/200% 노선도](diagram-true.png). 수집한 에사카 1곳은 검증용 가상 데이터다.

## 재현

1. `node tool/audit_stamp_book_midosuji.mjs --check`: 공식 20역의 코드·좌표·순서·생성물 대조.
2. `node tool/build_stamp_book_collection_index.cjs --check`: 출시 범위 86개 고유 역 ID와 94개 정확 코드 확인.
3. `flutter test --no-pub test/features/station_stamps/midosuji_book_test.dart`: 역별 코드·저장·자산 디코딩 및 한국어/영어 위젯 검사.

## 결과 (2026-11-19)

- 기존 수첩과 미도스지선 묶음 20개, 전체 Flutter 1,134개 통과. 정적 분석은 기존 15개(경고 8·정보 7), 신규 0개다.
- 한국어 375dp 라이트 및 영어 320dp 다크/200% 텍스트 렌더를 확인했다. 기존 야마노테·주오소부 도장 66개와 미도스지 도장 20개가 각각 원장 해시와 일치한다.
- Android 실물 카드 스캔, 앱 빌드·배포는 실행하지 않았다.
