# 메이테쓰 나고야 본선 수첩 적용

- [공식 역 목록](https://www.meitetsu.co.jp/train/station_info/line01/)과 작업 원장을 대조해 도요하시–메이테쓰기후(NH01–NH60) 순서로 60역을 연결했다. [공식 노선도](https://www.meitetsu.co.jp/train/station_info/rosenzu.pdf)의 붉은 계열을 수첩에서 `#CB414A`로 표현했다.
- [역·코드·좌표 원장](stations.json): 기존 오프라인 아카이브 역 ID 60개, 개별 좌표 60개, 본선 IC 코드 60개와 같은 회사의 같은 역임을 좌표 ID로 교차 확인한 접속 노선 코드 10개. 완성된 투명 WebP 60종을 해시가 일치하는 그대로 번들에 넣었다.
- [메이테쓰 manaca 범위](https://www.meitetsu.co.jp/manaca/transportation/area/index.html)에 속한다. [도요하시 환승 안내](https://www.meitetsu.co.jp/manaca/transportation/wicket/index.html)와 앱 코드 원장을 구분해 기록했다. 도요하시는 확인된 메이테쓰 코드만 해당 도장에 연결했고, JR 도요하시 코드나 JR·지하철 나고야 코드를 메이테쓰 도장으로 연결하지 않는다. 실제 카드에서 JR 코드로만 남는 도요하시 이용은 메이테쓰 이용으로 추정하지 않는다.
- **홈 → 역 스탬프 → 전체 노선 → 주부 → 메이테쓰 → 나고야 본선**. 노선도 탭은 세로 역 목록으로 시작한다. 그림 보기는 실제 좌표의 60역 전체에서 시작하고, 역을 선택하면 주변 5역을 확인할 수 있다. 이전/다음 구간과 전체 보기 복귀 버튼은 기존 수첩 UI를 재사용한다. 그림의 역명 보조선은 넣지 않았다.

검증 재현: `node tool/audit_stamp_book_meitetsu_nagoya_main.mjs --check`, `node tool/build_stamp_book_collection_index.cjs --check`, `flutter test test/features/station_stamps/meitetsu_nagoya_main_book_test.dart`. Android 실물 카드 이용 기록은 별도 확인이 필요하다.

결과: 역·좌표·자산 및 보관본·앱 인덱스 생성 재현을 통과했다. 관련 Flutter 5개와 전체 1208개를 통과했다. 375dp 한국어 라이트, 320dp·812dp 영어 다크 200%에서 구간과 전체 간 왕복을 검증했다. 분석은 기존 15건·신규 0건. 실제 기기 가독성 확인·빌드·배포는 하지 않았다.

전체 보기 후속: 좁은 화면의 역점 밀도를 줄이기 위해 메이테쓰 나고야 본선의 전체 그림에서만 도요하시·히가시오카자키·메이테쓰나고야·메이테쓰기후의 역점과 역명을 표시한다. 경로는 60역 좌표를 계속 연결한다. 안내 문구와 화면 읽기 정보도 4역 표시와 일치하도록 맞췄다. 역 선택창·세로 목록은 60역, 선택한 구간은 5역을 유지한다.

후속 검증: 관련 5개, 전체 재실행 1208개 통과. 노선도 회귀 테스트에서 전체 보기의 경로 1개와 보조선 0개를 계속 확인한다. Android 실기기 가독성은 미확인.
