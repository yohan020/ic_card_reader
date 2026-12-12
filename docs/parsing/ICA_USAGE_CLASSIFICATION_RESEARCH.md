# ICa 이용내역 분류 규칙 추가 조사

- 조사일: 2026-10-25 (Asia/Seoul)
- 대상: 북륙철도 ICa(가나자와). ICOCA·IruCa·CI-CA·MegoICa는 별도 카드이므로 제외.
- 범위: 공개 소스, 제작자 설명/FAQ/변경 이력, 공식 서비스 공지를 읽는 조사만 수행했다. 앱 설치·결제·개발자 연락·비공개 코드 추출·카드 추가 읽기·앱 코드 변경은 하지 않았다.
- 기존 구현: [ICa 호환성/파서 v2](ICA_READ_COMPATIBILITY_ANALYSIS.md).

## 결론

9개 앱/프로젝트와 공개 형식 조사 자료를 구별해 확인했다. 모두 새로운 독립 검증 자료라는 뜻은 아니다. Java 구현끼리 내용이 매우 비슷하고 여러 프로젝트가 같은 형식 문서를 참고한다.

1. 공개 리더 코드에서 직접 확인한 기본 분류는 주로 **기록된 signed 금액이 음수면 이용, 양수면 충전**이다. 별도 버스/철도 구분이나 할인 사유 판정까지 확인된 것은 아니다.
2. **byte 10 이용 종류**를 설명하는 공개 형식 문서가 현재의 제한적 버스/충전 구분에 더 직접적인 근거다. 이 문서는 발행사의 공식 명세가 아니고 예제가 2005년 기록이다.
3. 정류장을 보여주는 상용 앱은 **카드의 계통/정류장 코드 + 별도 대응 DB**를 사용한다고 설명한다. 정류장명이 카드에 문자열로 들어 있다는 뜻은 아니다.
4. 사용자가 이용한 iPhone 앱을 포함해 상용 앱들의 ICa 원시 코드별 거래 분류표·할인 판정 알고리즘은 이번 공개 조사에서 찾지 못했다. 앱이 지원한다는 설명과 규칙 공개는 다르다.
5. 2026-03-15 철도 프리페이드 이용 도입 공지가 있다. 오래된 자료에 근거해 현재의 음수 기록을 전부 버스로 분류하면 안 된다.

## 근거 수준

- **코드 확인**: 해당 공개 버전의 실행 분기를 직접 읽음. 모든 실물/세대에서 정확하다는 보증은 아님.
- **형식 조사**: 작성자의 필드 표와 예제. 비공식이며 역사적 자료임.
- **제작자 설명**: 앱 제작자의 기능/제약/DB 방식 설명. 비공개 알고리즘을 안다는 뜻은 아님.
- **지원 안내만**: ICa 지원 사실만 확인. 거래 구분 규칙의 근거로 사용하지 않음.

## 1. 앱·프로젝트별 조사 결과

| 대상 | 직접 확인한 규칙/기능 | 한계와 우리 앱 적용 판단 |
| --- | --- | --- |
| **webarata3/ica_reader** — Flutter ICa残高照会 | 표시 코드가 금액 > 0을 충전, 나머지를 승차로 나눔. 날짜·10분 단위 시각·signed 변화·잔액 파싱도 공개 | byte 10, 버스/철도, 할인 판정은 이 경로에 없음. 0원을 승차로 보내는 방식까지 그대로 채택하지 않음 |
| **webarata3/ICaReader** — 이전 Android Java | `isUse()`가 금액 < 0인지 검사. 화면은 이용액/입금액 칸을 나눔 | 상세 거래 종류 구분이 아님. 0원도 입금 쪽으로 가므로 우리 앱의 미확인 원칙과 다름 |
| **kuwalab/ICaReader** — 이전 Java 공개 프로젝트 | 위 Java 계열과 같은 핵심 구조: signed 이용액, 부호로 이용/입금 분리 | 별개 저장소이지만 코드가 매우 유사해 독립적인 카드 검증 1건으로 가산하지 않음 |
| **ayatk/FeliCaReader** | master Java와 기본 develop Kotlin 모두 ICa 처리에서 13/14 잔액을 읽음 | 해당 클래스에는 거래 분류 자체가 없음. 잔액 확인의 보조 대조만 가능 |
| **ICカード これひとつ** | 제작자 FAQ: 승하차 이력/잔액/작성일 표시. ICa 정류장은 계통 번호와 그 계통 내 일련번호로 조회 | 실제 정류장 대응 DB가 필요. 공개 FAQ/변경 이력에서 원시 거래 유형 전체 표는 확인 못함 |
| **ICリーダー - 電子マネー残高確認アプリ** — Shintaro Kawamura | App Store 제작자 설명에 ICa 지원, 내역/잔액 확인 명시 | 사용자가 실물 대조한 앱. 공개 설명에서 ICa 코드별 분류나 30엔 할인 판정 방식은 확인 못함 |
| **マルチICカードリーダー** — HALLUCIGENIA | 제작자 사이트·App Store·2020년 보도자료에서 ICa 잔액/이력 지원 확인 | 범용 전철/버스/물품 기능 설명을 ICa의 모든 거래 지원으로 확대 해석하지 않음. 코드별 규칙 미확인 |
| **電子マネーICカード残高確認** — Digital Equality | Google Play 제작자 설명에 북륙철도 ICa의 잔액/이력 지원 명시 | 지원 확인용 자료. ICa별 분류 알고리즘 공개는 찾지 못함 |
| **SFCard Peeper** — でんのすけ♪ | 저자 배포 설명에 ICa 이력 읽기/표시, 텍스트 저장·인쇄 지원 명시 | 오래된 Windows/PaSoRi 도구. 설치 파일은 내려받거나 실행하지 않았고 내부 거래 규칙은 미확인 |

### 직접 확인한 공개 소스 위치

- Flutter 커밋 `df8993b07d04bcec63abfbe1b15668629bb256b0`:
  - [날짜·시각·금액·잔액 파서](https://github.com/webarata3/ica_reader/blob/df8993b07d04bcec63abfbe1b15668629bb256b0/lib/model/ica.dart)
  - [충전/승차 제목 분기](https://github.com/webarata3/ica_reader/blob/df8993b07d04bcec63abfbe1b15668629bb256b0/lib/view/view_ica_record.dart)
  - [Google Play 제작자 설명](https://play.google.com/store/apps/details?hl=ja&id=dev.webarata3.app.ica_reader): 형식 문서를 참고한 비공식 앱이라는 안내도 있음.
- webarata3 Java 커밋 `3e668d131d26f7436c30876bfacb0bc96ea0e77b`:
  - [ICaHistory.java](https://github.com/webarata3/ICaReader/blob/3e668d131d26f7436c30876bfacb0bc96ea0e77b/app/src/main/java/net/kuwalab/android/icareader/ICaHistory.java)
- kuwalab Java 커밋 `0728e44d08bdcab8b4f9750f567ac0763a426fee`:
  - [금액/부호 판정](https://github.com/kuwalab/ICaReader/blob/0728e44d08bdcab8b4f9750f567ac0763a426fee/app/src/main/java/net/kuwalab/android/icareader/ICaHistory.java)
  - [이용액/입금액 분리](https://github.com/kuwalab/ICaReader/blob/0728e44d08bdcab8b4f9750f567ac0763a426fee/app/src/main/java/net/kuwalab/android/icareader/HistoryFragment.java)
- ayatk 기본 develop 커밋 `2ef3ec8e3ac8f95bef4db0f108f06fb0286fa006`:
  - [ICaHistory.kt](https://github.com/ayatk/FeliCaReader/blob/2ef3ec8e3ac8f95bef4db0f108f06fb0286fa006/app/src/main/kotlin/sakura/felica/felicahistory/ICaHistory.kt)
  - [master Java](https://github.com/ayatk/FeliCaReader/blob/7b3090c23b8d2fbd075abbdab3d54888912990bb/app/src/main/java/com/example/sakura/felicareader/felicahistory/ICaHistory.java)도 잔액만 처리함.

### 제작자 사이트/스토어/배포 안내

- [ICカード これひとつ ICa FAQ](https://allnfc.app/jp/faq/tran_local.html): ICa 절의 기능·포인트 제약·계통별 정류장 번호 설명.
- [제작자의 버스 계통 DB 설명](https://miraicorp.blog.fc2.com/blog-entry-537.html): ICa 전용 DB를 포함한 코드→명칭 조회 구조.
- [2026년 전반 변경 이력](https://allnfc.app/jp/history/android_hist_r08a.html): 북철가가버스 잠정 대응과 고마쓰 공항 연결 계통 등록. 구형 회사 코드표만으로 현행 회사명을 확정하지 않을 근거.
- [Shintaro Kawamura 앱](https://apps.apple.com/jp/app/id1474445461).
- [HALLUCIGENIA 앱](https://apps.apple.com/jp/app/id1478703111), [제작자 사이트](https://ic-reader.com/), [2020-03-16 ICa 지원 추가 보도자료](https://prtimes.jp/main/html/rd/p/000000008.000049329.html).
- [Digital Equality 앱](https://play.google.com/store/apps/details?hl=ja&id=digital.cardreader). 같은 상품의 iOS 소개는 별도 독립 구현으로 중복 계산하지 않음.
- [SFCard Peeper 저자 배포 설명](https://www.vector.co.jp/soft/winnt/home/se331225.html?ds=).

## 2. byte 10 이용 종류와 주변 필드

근거: [북륙철도 ICa 형식 조사](http://jennychan.web.fc2.com/format/ica.html). HTTPS 경로는 열리지 않아 HTTP 원문을 직접 확인했다. 번호는 0부터 센 바이트 오프셋이다. 이 절은 표의 사실 관계를 요약한 것이며 원문 표/블록을 복제하지 않는다.

| 필드 | 문서가 설명하는 내용 | 주의 |
| --- | --- | --- |
| byte 10 상위 4비트 | `5`: 버스 차내, `7`: 영업소 | 장소 종류이지 이것만으로 충전/승차를 결정하지 않음 |
| byte 10 하위 4비트 | `3`: 하행 이용, `D`: 상행 이용, `9`: 충전 계열 | 예제는 `53/5D` 버스, `59` 차내 충전, `79` 신규 구매임. 모든 미지 코드에 하위 nibble만 적용하지 않음 |
| byte 11 상위 4비트 | 회사 코드 | 예제 회사명은 역사적 표기이며 현행 회사 매핑 미검증 |
| byte 11 하위 4비트 + byte 12 | signed 12-bit, 10엔 단위 금액 변화 | 할인 전 운임이나 별도 할인액 필드라는 뜻이 아님 |
| byte 13/14 | 잔액 | big-endian. 현재 파서와 공개 리더의 해석이 일치 |
| byte 2/5 | 하차/승차 시각, 10분 단위 | 분 단위 정확한 시간처럼 표시하면 안 됨 |
| byte 6/7, 8/9 | 계통·방향, 승/하차 정리권 번호 | 현재 정류장명을 얻으려면 별도 검증된 대응표 필요 |
| byte 15 | 문서에 장소 관련 추정 표기가 있음 | 확정 규칙이나 할인 플래그로 쓰지 않음 |

현재 앱은 문서의 알려진 조합과 금액 부호가 맞을 때만 분류한다. `79`는 일반 충전만을 전용으로 나타내는 코드라고 단정할 수 없고, 신규 발매 때의 잔액 추가도 예제에 포함된다. 납입 현금/보증금/포인트 보너스를 금액 변화와 임의로 분리하지 않는다.

## 3. 이번에 더 분명해진 제한

### 철도 도입 이후의 기록은 별도 검증 필요

[북륙철도 2026-03-06 공지](https://www.hokutetsu.co.jp/news/news-10106/)는 **2026-03-15부터 이시카와선·아사노가와선에 ICa 서비스를 도입**한다고 안내하며 프리페이드 이용의 포인트/환승 할인도 설명한다. 반면 2025년 배포물과 2026년 1월 경로의 기존 안내에는 철도 프리페이드 불가라는 내용이 남아 있다. 운영 변경 판단에는 이후의 구체적인 공지를 우선하며, 그 공지가 신규 원시 기록 형식까지 공개한 것으로 해석하지 않는다.

따라서 `ICa + 음수 = 무조건 버스`는 현재 일반 규칙으로 사용하지 않는다. 현재 v2 허용 코드가 철도 등 새 기록에서도 재사용되지 않는지 추가 실물 대조가 필요하다.

### 정류장은 카드 정보와 대응 DB를 구분

ICカード これひとつ의 ICa FAQ는 계통별 정류장 일련번호와 신고 기반 대응을 설명한다. 내부 계통 번호는 노선 개편으로 달라질 수 있다. 다른 앱이 정류장을 보여준다는 사실만으로 우리 앱에서도 같은 DB 없이 정확히 표시할 수 있는 것은 아니다. 해당 업체 DB의 재사용 권한도 이번 조사에서 확보하지 않았다.

### 할인 사유는 여전히 미확인

이번에 읽은 공개 파서·형식 표에서 30엔 할인 사유를 확정하는 필드나 사용자 iPhone 앱의 판정 알고리즘을 찾지 못했다. 금액 부호/같은 날짜의 승차 횟수만으로 그 앱이 판단한다고 확인된 것도 아니다. 할인 금액을 재보정하지 않고 기록된 변화량을 유지한다.

## 4. 우리 앱에 대한 판단과 후속 자료

| 항목 | 현재 판단 |
| --- | --- |
| 버스/충전 기본 표기 | 현 v2의 종류 코드 + 부호 일치 방식 유지. 새 코드는 조사 없이 추가하지 않음 |
| 충전 방식(차내/영업소) | 공개 근거는 있지만 실제 사용자 코드 대조 후 별도 요청으로 검토 가능. 이번에는 구현 안 함 |
| 10분 단위 승하차 시각 | 표시 가능성은 있으나 정확도/0값/날짜 경계 검증과 ‘대략 시각’ 안내 설계가 선행되어야 함 |
| 회사명 | 구형 표와 현행 사업자 변경을 대조할 추가 샘플 필요 |
| 정류장·구간 | 실제 코드와 노선/방향/정류장 대응표가 필요하므로 바로 추가 불가 |
| 철도·정산·환불·포인트 환원 | 추가 검증 전 미확인 유지. 금액이 +라는 이유만으로 새 유형을 일반화하지 않음 |
| 할인 이유 | 사용자 요청대로 제외. 다른 앱의 구현 추정도 확정 사실로 기록하지 않음 |

가장 효율적인 다음 확인은 사용자가 의미를 확인한 충전 1건·버스 1건의 **byte 10 종류 값만** 기존 금액/화면과 대조하는 것이다. 필요할 경우 먼저 사용자에게 설명·동의를 받고 개발용 한정 진단을 추가한다. IDm·전체 이력·불필요한 위치 정보 출력이나 자동 전송으로 확대하지 않는다. 이번 조사에서는 해당 진단을 추가하지 않았다.

## 5. 검색 범위와 미확인 사항

- 일본어/영어 ICa·북륙철도·898F·이용 종류·충전·리더·할인 검색, 제작자 사이트/스토어 및 공개 GitHub 경로를 확인했다. 동명의 독립성분분석(ICA), ICOCA/Suica 검색 결과는 제외했다.
- Metrodroid의 확인 커밋 `b910c1806fd86aa545223baf1d21fc5afe68eee2` 트리와 저장소 검색에서는 ICa 전용 파서를 확인하지 못했다. 이는 전체 버전/다른 포크에 절대 없다는 결론이 아니다.
- 앱마다 ICa의 모든 기능을 실제 설치해 확인한 것은 아니다. 비공개 앱은 코드별 분류 표를 공개 설명에서 찾지 못했으며, 지원 목록을 그 표 대신 사용하지 않는다.
- 코드/DB를 가져오지 않았다. 향후 편입 시에는 해당 버전의 이용 조건을 별도로 확인한다.
- 코드/설정 변경이 없어 Flutter 테스트/분석은 재실행하지 않았다. 조사 문서 및 링크 정리만 수행했다.
