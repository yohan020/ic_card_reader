# 일본 교통 IC 브랜드 식별 공개 자료 심층 조사

- 조사일: 2026-10-24 (Asia/Seoul)
- 범위: 공개 인터넷·오픈소스의 판별 근거, 사용자 제공 메타데이터와의 대조, 후속 진단 설계.
- 개발자 문의·외부 메시지 전송·앱 로직 수정·상용 바이너리 분석은 하지 않았다.
- 핵심 결론: **PMm/시스템 코드만으로 구분되지 않는 브랜드도 서비스 구성 또는 특정 카드 정보 필드를 이용하는 공개 구현이 존재한다.** 우리 앱이 지금 그 정보를 수집하지 않기 때문에 현재 로그가 같다고 판별 자체가 불가능한 것은 아니다.

> 2026-10-26 후속 조사: [미보유 Kitaca·manaca·PiTaPa·SUGOCA 조사](UNOWNED_IC_CARD_BRAND_RESEARCH.md)에 최신 FareBot의 SUGOCA 판별 항목, felica-tool의 세 브랜드 공개 서명, 하드웨어 리더의 네 카드 분기, PiTaPa 한계·SUGOCA 코드 차이·라이선스를 정리했다. 공개 서명 집합 대조이며 우리 실물 검증이나 일반 스캔 적용은 아니다. 아래 Metrodroid enum 누락 설명은 확인한 Metrodroid 버전에 대한 것으로, FareBot까지 동일하다는 뜻은 아니다.

> 후속 진행: 같은 날 사용자 승인으로 schema 2 서비스 존재 진단을 추가했고, 이후 사용자 실측 9개 표본(TOICA 재스캔 포함)을 받았다. 현재 schema 3은 이 관찰 조합 기반 판별 후보를 **개발용 진단 화면에만** 표시한다. 일반 스캔·비교 이식, 전체 열거·`008B` 본문 해석은 하지 않았다. 아래 조사 당시의 ‘미수집/미구현’은 당시 상태이며, 최신 증거 표·한계·실행 절차는 [진단 문서](CARD_BRAND_DIAGNOSTICS.md)를 따른다.

## 1. 결론과 근거 수준

| 발견 | 확인된 사실 | 아직 확인하지 못한 것 |
| --- | --- | --- |
| Metrodroid 서비스 구성 판별 | 실제 이름 결정 함수와 실물 서비스 목록을 사용한 검증 코드가 공개돼 있음 [M1][M2] | 사용자 카드·최신 발행 세대·모바일·지역연계형에서도 같은 특징이 유지되는지 |
| ICOCA 카드 정보 필드 | `tattn/NFCReader`는 `008B` 블록 0의 특정 4비트를 ICOCA 유형으로 해석 [T1] | 공식 발행사 명세에 따른 보편적 보증, 현재 소유 ICOCA/TOICA에서의 실제 값 |
| 서비스 메타데이터 조회 | 서비스 존재 확인과 서비스 목록 열거 API가 문서화돼 있음 [N1] | Android 기기·각 카드에서의 성공률·지연·세대별 차이 |
| 사용자가 테스트한 ICリーダー 앱 | 사용자는 보유 실물 카드의 브랜드 표시가 정확했다고 확인 | 그 앱의 실제 알고리즘·사용 라이브러리·주개발자 본인 GitHub·앱 소스 공개 여부 |

여기서 ‘확인’은 **공개 소스가 해당 방식을 구현한다는 확인**과 **우리 실물 카드에서 재현했다는 확인**을 구분한다. 조사 시점에는 시스템 코드/PMm만 있었으나 이후 사용자 제공 서비스 로그를 확보했다. 이는 모든 세대에 대한 식별 보증이나 새 판별 화면의 실기기 검증을 뜻하지 않는다.

## 2. 가장 중요한 단서: 읽을 수 있는 내용이 아니라 ‘서비스가 존재하는지’

Metrodroid의 `SuicaUtil`은 시스템 `0003` 안의 서비스 코드 집합을 입력받아, 비교 대상 카드 사이에서 차별적인 서비스가 정확히 한 브랜드에만 일치할 때 이름을 선택한다. 다른 브랜드 특징도 함께 잡히거나 근거가 없으면 미확인으로 남긴다. 댓글은 인증 필요한 서비스의 **존재 정보도 포함**해야 일부 카드가 구분된다고 설명한다. [M1]

다음은 전체 규칙표의 복제가 아니라 **실물 검증에 유용한 소수 예시**다. ‘차별적’은 해당 소스가 비교한 카드 집합 안에서의 의미이며, 전 세계·모든 세대에 독점적으로 할당됐다는 뜻은 아니다.

| 후보 | 서비스 코드 예 | 근거의 범위 |
| --- | --- | --- |
| ICOCA | `1A48`, `1A88`, `9608` | 판별 소스 및 실물 목록 검증 사례 |
| TOICA | `1E08`, `1E48`, `1E8B` | 판별 소스에 있으나 해당 목록은 검증 필요 주석 |
| PASMO | `1CC8`, `1D08` | 판별 소스 및 실물 목록 검증 사례 |
| nimoca | `1F48`, `1FC8`, `2008` | 판별 소스 및 실물 목록 검증 사례 |
| Suica 계열 | `1808`, `18C8` | 판별 소스 및 실물 목록 검증 사례; 지역연계형 구분은 별도 |
| 하야카켄 | `2448`, `2488` | 판별 소스 및 실물 목록 검증 사례 |

출처: [M1][M2]. 실제 제품에 이 표를 그대로 규칙으로 넣지 않는다.

특히 [M2]는 공통 공개 서비스 네 종류만 있으면 ICOCA/하야카켄을 구분하지 못하는 사례를 포함한다. 이는 **잔액·이력처럼 공개된 블록만 확인해서는 부족하다**는 직접적인 근거다. 단, 잠긴 서비스의 *내용*을 열거나 인증을 우회할 필요가 있다는 뜻은 아니다.

TOICA·Kitaca·manaca·PiTaPa 등 일부 목록에는 원본 자체에 추가 검증 주석이 있다. SUGOCA 관련 집합도 선언돼 있지만 확인한 [M1] 버전의 판별 enum에는 해당 항목이 없어, ‘전국 10종 완전 판별’로 요약하면 안 된다. [M1]

### 다른 프로젝트와 독립 근거 여부

FareBot에도 유사한 서비스 집합과 보수적 판별, TOICA 등을 대상으로 한 테스트가 있다. 다만 소스·자료 계보가 겹칠 수 있어 이를 완전히 독립된 실물 검증으로 세지는 않는다. [F1]

## 3. ICOCA의 두 번째 단서: `008B`의 유형 필드

`tattn/NFCReader`의 `Suica.CardInformation`은 서비스 `008B`에서 블록 0을 읽고, **0부터 세는 인덱스 8의 상위 4비트**를 유형으로 해석한다. 그 구현의 매핑은 다음과 같다. [T1]

| 유형 값 | 해당 라이브러리의 해석 |
| --- | --- |
| `0` | EX-IC |
| `2` | Suica·PASMO·TOICA·manaca·PiTaPa·nimoca·SUGOCA·하야카켄 등 공통 그룹 |
| `3` | ICOCA |

- 즉 ‘ICOCA와 나머지 그룹을 구분하는 단서’이지, 값 `2`만으로 Suica 브랜드를 확정하는 규칙이 아니다.
- 인덱스 8의 하위 4비트는 같은 구현에서 마지막 결제 영역으로 다루므로 전체 바이트를 발행 브랜드 값으로 취급하지 않는다.
- 소스 공개 시기는 오래됐고 현재 실물·모바일·파생 상품의 보편적 적용은 미검증이다.
- `008B` 블록에는 잔액 등 다른 정보도 있다. 나중에 진단을 확장하더라도 **블록 전체를 로그에 찍지 말고 필요한 유형 값만 추출**해야 한다.
- 현재 진단은 블록 본문을 전혀 읽지 않는 범위다. 이 경로는 그 범위를 넓히므로 설명·동의와 별도 구현 승인이 필요하다. 우선은 내용 없는 서비스 존재 정보부터 확인하는 편이 적합하다.
- 이 라이브러리의 저자 Tatsuya Tanaka와 ICリーダー의 Shintaro Kawamura는 다른 사람이다. 해당 상용 앱이 이 라이브러리를 쓴다는 증거는 발견하지 못했다. [T2][A1]

## 4. 안전하게 조사할 수 있는 프로토콜 경로

`nfcpy`의 공식 문서는 아래 두 작업을 구분한다. [N1]

| 작업 | 얻는 것 | 후속 조사에서의 용도 |
| --- | --- | --- |
| Request Service (`02`) | 지정한 서비스의 존재·키 버전 메타데이터 | 알려진 소수 후보 코드만 확인 |
| Search Service Code (`0A`) | 현재 시스템의 서비스/영역 목록 | 필요한 경우 제한된 목록 수집 |

Request Service는 정상 응답의 해당 값이 `FFFF`이면 서비스 부재로 설명한다. **통신 실패·잘못된 길이·시스템 미선택·잘못된 응답은 부재와 별도로 처리**해야 한다. 키 버전은 암호키 자체가 아니며, 메타데이터 조회가 보호된 데이터 접근 권한을 주는 것도 아니다. [N1]

목록 조회에는 영역 항목도 섞이므로 영역을 서비스로 오인하지 않는다. 시스템 활성화와 주소를 올바르게 처리하고, 서비스 코드가 little-endian인 점도 확인해야 한다. 공개 구현을 기계적으로 복사하지 않고 프로토콜·테스트와 대조한다. [M3]

`kormax/felica-tool`의 실제 관찰 표에서는 명령 지원이 칩 세대별로 다르다. 따라서 열거 실패나 특정 명령 불응답을 브랜드 판별 근거로 쓰지 않는다. [K1]

## 5. 사용자 제공 표본과 무엇이 연결되는가

사용자가 제공한 최초 9개 표본 중 조회 실패 3개는 재시도에서 성공했다. 아래는 최종 확인된 특성만 요약한 것이다. IDm·잔액·이용내역은 포함하지 않는다.

| 표본 | 현재 확인한 정보 | 아직 없는 정보 |
| --- | --- | --- |
| 실물 Suica | `0003`, `FE00`, `86A7` | 서비스 구성 |
| 모바일 Suica·모바일 PASMO | 둘 다 `0003` 및 같은 PMm | 서비스 구성; 현재 값만으로는 구분 불가 |
| 실물 ICOCA·TOICA | 둘 다 `0003` 및 같은 PMm | 차별적 서비스 존재, `008B` 유형 |
| 실물 하야카켄 | `0003`, `FE00`, `927A` | 서비스 구성 |
| 실물 nimoca | `0003`; 실물 Suica/하야카켄과 같은 PMm | 차별적 서비스 존재 |
| 실물 ICa(가나자와) | `80EF` | 다른 ICa 세대와의 대조 |
| 실물 KURURU 지역연계형 | `0003`, `FE00`, `86A7` | Suica 계열 안의 상품별 구분 근거 |

따라서 현재 로그는 잘못된 결과라기보다 **아직 서비스 층까지 관찰하지 않은 결과**다. 다만 우리가 사용한 프로그램의 정상 동작 보증까지 의미하지는 않으며 실패 원인은 별도 세분화가 필요하다.

## 6. 조사 당시 후속 진단 권고안 — 이후 진행은 상단 안내 참고

1. 기존 개발용 옵션·브랜드 수동 선택·명시적 동의·세션 한정·서버 비전송을 유지한다.
2. 시스템 `0003`을 올바르게 활성화한 뒤, ICOCA·TOICA·nimoca·PASMO 등의 소수 후보 서비스 존재를 Request Service로 확인한다. 한 코드만으로 즉시 이름을 확정하지 않는다.
3. 기록에는 코드별 `present / absent / unknown`과 정규화한 오류 범주만 남긴다. 키 버전 원문·응답/태그 전체·IDm·블록·잔액·이력·카드 번호는 남기지 않는다. 수동 라벨에도 개인 정보를 넣지 않는다.
4. 같은 카드에서 반복, 다른 브랜드와의 충돌, 발행 시기·모바일/실물·모바일 OS별 차이를 대조한다. 현재 9개 표본은 검증의 시작이지 보편적 판정 보증이 아니다.
5. 후보가 빠지거나 서로 충돌하면 미확인으로 유지한다. ‘없으므로 나머지 브랜드’처럼 소거법으로 이름을 붙이지 않는다. KURURU 같은 파생 카드는 필요하면 계열만 표시한다.
6. 필요할 때만 Search Service Code를 추가한다. 예컨대 총 128개 인덱스/10초 같은 제한을 **제품 설계상의 임시 상한**으로 정하고, 상한 도달은 ‘불완전’으로 남긴다. 이 수치는 FeliCa 명세의 최대값이 아니다. 전체 서비스 공간 무제한 탐색은 하지 않는다.
7. `008B` 유형은 별도 승인 후 최소 파생 값만 수집하는 교차검증 옵션으로 검토한다. 이번 진단 결과로 잔액 계산 방식까지 변경하지 않는다.
8. 실제 자동 식별 적용은 양성·음성·충돌·부분 수집·조회 실패 회귀 테스트와 라이선스 검토 후 별도 승인받는다.

## 7. 소스 이용 조건과 증거의 한계

| 자료 | 확인한 표시·성격 | 이번 작업에서 취한 범위 |
| --- | --- | --- |
| Metrodroid 소스/테스트 | 파일 헤더 GPL-3.0-or-later | 링크·해석·소수 사실 예시만 기록. 코드/전체 표/테스트를 앱에 복사하지 않음 |
| tattn/NFCReader | MIT, 저작권 및 고지 조건 명시 [T3] | 필드 해석 조사만. 실제 재사용 시 해당 조건과 출처 관리 필요 |
| FareBot 관련 파일 | 해당 파일 Apache-2.0 표시, 관련 자료와 계보 연관 | 중복 계보 가능성 참고. 이 표시만으로 다른 출처의 GPL 의무가 사라진다고 판단하지 않음 |
| PTDex | CC BY-NC-SA 4.0 표시 | 존재하는 공개 서비스 일부만 나열한 자료가 판별에 충분하지 않다는 참고. 표/자료를 상용 앱 자산에 편입하지 않음 [P1] |
| Sony 자료 | 공식 기술 문서 안내 | 일반 명령·식별 개념 확인. 최신 PDF 다운로드는 도구에서 실패했으므로 본문을 읽었다고 주장하지 않음 [S1] |

위 내용은 표시된 이용 조건의 조사 기록이며 법률 자문이나 재사용 허가 판단이 아니다. 외부 코드를 제품에 적용하는 단계에서 별도 검토한다.

ICリーダー 개발자에게 연락하지 않았고, 해당 앱의 알고리즘을 알아냈다고 주장하지 않는다. ‘다른 공개 앱에 이미 실용적인 접근법이 있다’는 발견이 핵심이다.

## 8. 조사 검증

- 아래 고정 커밋의 원본 파일 전문과 관련 함수·테스트를 읽고 대조했다.
- 조사 도구의 메모리 안에서 서비스 집합 교집합을 독립 계산했다. 원본 실물 목록 5종(Suica·PASMO·ICOCA·nimoca·하야카켄)은 각각 하나의 후보로 일치했고, 공통 공개 서비스만으로는 후보 없음, ICOCA/PASMO 특징을 인위적으로 섞으면 복수 후보였다.
- 이는 **원본 프로젝트 테스트 실행이나 실물 NFC 검증이 아니라 소스 내부 일관성 확인**이다. TOICA는 같은 수준의 실물 검증을 완료했다고 표현하지 않는다.
- 수정은 문서뿐이며 Flutter 코드·설정·버전·의존성은 변경하지 않았다. Flutter 분석/테스트 및 빌드는 이번 조사에서 실행하지 않았다.

## 출처

- [M1] [Metrodroid SuicaUtil.kt — 서비스 기반 이름 판별](https://github.com/metrodroid/metrodroid/blob/b910c1806fd86aa545223baf1d21fc5afe68eee2/src/commonMain/kotlin/au/id/micolous/metrodroid/transit/suica/SuicaUtil.kt)
- [M2] [Metrodroid SuicaTest.kt — 실물 목록과 모호한 목록](https://github.com/metrodroid/metrodroid/blob/b910c1806fd86aa545223baf1d21fc5afe68eee2/src/commonTest/kotlin/au/id/micolous/metrodroid/test/SuicaTest.kt)
- [M3] [Metrodroid FelicaProtocol.kt — 시스템 선택·서비스 목록](https://github.com/metrodroid/metrodroid/blob/b910c1806fd86aa545223baf1d21fc5afe68eee2/src/commonMain/kotlin/au/id/micolous/metrodroid/card/felica/FelicaProtocol.kt)
- [T1] [tattn/NFCReader Suica+CardInformation.swift](https://github.com/tattn/NFCReader/blob/37b0735351d7b002450cdfb9eb1a105251ad7d31/Sources/NFCReader/Tags/FeliCa/Suica/Suica%2BCardInformation.swift)
- [T2] [저자 Tatsuya Tanaka의 라이브러리 소개(2019, 2020 갱신)](https://qiita.com/tattn/items/aef6dd51d514e9a4bea7)
- [T3] [tattn/NFCReader MIT LICENSE](https://github.com/tattn/NFCReader/blob/37b0735351d7b002450cdfb9eb1a105251ad7d31/LICENSE)
- [N1] [nfcpy — FelicaStandard의 Request Service/Search Service Code](https://nfcpy.readthedocs.io/en/latest/modules/tag.html#nfc.tag.tt3_sony.FelicaStandard)
- [F1] [FareBot SuicaUtil.kt](https://github.com/codebutler/farebot/blob/dc09f6f014ea3675b64bcd38335b4b78d77fa374/transit/suica/src/commonMain/kotlin/com/codebutler/farebot/transit/suica/SuicaUtil.kt)
- [K1] [kormax/felica-tool — 칩별 명령 지원 관찰](https://github.com/kormax/felica-tool)
- [P1] [PTDex — FeliCa 카드 관찰 목록과 이용 조건](https://github.com/ry4000/ptdex/blob/9830dbb711873ee92cbdd542259e4290d950bd9f/README.md)
- [S1] [Sony FeliCa 기술 정보 — 문서 종류·현재 배포 안내](https://www.sony.co.jp/en/Products/felica/business/tech-support/)
- [A1] [ICリーダー App Store](https://apps.apple.com/jp/app/id1474445461), [공식 사이트](https://onigiri.pizza/ic/index.html), [개발협력자의 공개 기록](https://github.com/Uhucream/Portfolio-Frontend-Vue/blob/f9149d7bc229f0b6bebed9832884886b1dc0331b/src/components/pages/JoinedProjects/JoinedProjectPage.vue)
