# 홈 역 스탬프 수첩 — JR 오사카 순환선

- 진입: 홈 → 역 스탬프 → 전체 노선 탐색 → 간사이 → JR 서일본 → 오사카 순환선. JR 서일본 회사 항목은 기본 접힘이다.
- [JR 서일본 노선도](https://www.westjr.co.jp/global/en/timetable/pdf/ubn_en.pdf) 및 [공식 역 순서](https://www.jr-odekake.net/railroad/ticket/guide/assets/pdf/stipulation/2024/covenant2-03.pdf) 기준 본선 19역. 유메사키선 등 직통 구간은 포함하지 않는다. [ICOCA 이용 범위](https://www.jr-odekake.net/icoca/area/map/all.html).
- [역 원장](stations.json)은 기존 역 ID, 일본어 역명과 JR 서일본 운영사가 모두 일치하는 코드 21개, 검증된 기존 위키데이터 좌표 19곳의 대조 결과다. 노선도를 그릴 때 실제 역 좌표로 고리를 닫되 실제 선로를 복제하지 않았다. 노선도와 역 목록에는 노선 대표색 계열 주황을 쓴다.
- 이미지 v2 19종(니시쿠조 수정본 포함)을 사용한다. JR 덴노지와 오사카 메트로 덴노지는 시텐노지 오층탑 그림만 공유한다. 따라서 오사카 메트로 기록을 읽어도 JR 덴노지 진행률이 오르지 않으며, 기존에 저장된 역 ID의 복원 방식은 유지한다.
- [4열 도장](seals-ko.png) · [한국어 라이트 노선도](diagram-ko.png) · [영어 다크/200% 노선도](diagram-en.png). 순환선 역명은 경로와 겹치지 않는 위치를 우선한다. 주황 경로 대비는 밝은 용지에서 4.08:1, 어두운 용지에서 3.44:1이다.

## 재현

- `node tool/audit_stamp_book_osaka_loop.mjs --check`: 19역·코드 21개·정확 좌표 19곳·미리보기 v2 그림 해시 및 생성물 대조.
- `node tool/build_stamp_book_collection_index.cjs --check`: 출시 범위 4노선·고유 역 ID 105개·정확 코드 115개.
- `flutter test --no-pub test/features/station_stamps/osaka_loop_book_test.dart`: 코드별 수집, 두 덴노지 분리, 도장 디코딩, 간사이 탐색/노선도/역 목록.

## 검증 결과

- 전체 자동 테스트 1,148개 및 실제 글꼴 위젯 테스트 5개 통과. 정적 분석은 기존 경고 8개/정보 7개 외 신규 항목 없음.
- Android 실물 IC카드 스캔, 앱 빌드와 배포는 미실행.
