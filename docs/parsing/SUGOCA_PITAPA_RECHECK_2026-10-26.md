# SUGOCA·PiTaPa 공개 브랜드 판별 규칙 재검토

> 조사 후 사용자 승인에 따른 구현(2026-10-26): SUGOCA `21C8+2208` 일반 Android 스캔 이름 표시를 추가했다. 문의19개와 분리한 일반21개 조회(최대5회/총900ms), 필수 쌍·전체 성공·충돌 없음만 허용한다. 공개 근거는 실물 성공 보장이 아니며 실제 카드 검증은 TODO에 남겼다. PiTaPa는 미활성이다. 아래는 구현 전 조사 기록이며 원본 외부 코드/데이터를 가져오지 않았다.

- 조사일: 2026-10-26, Asia/Seoul
- 사용자 요청: Goal 모드로 최신 공개 자료·GitHub를 최대한 찾아 기존 조사와 교차검증.
- 범위: 공개 코드/이력/문서 읽기, 공개 서비스 서명의 메모리 내 대조. 앱·서버·진단 수집·의존성은 변경하지 않았다.
- 전제: 두 카드의 우리 실물 표본은 없다. 코드의 존재, 공개 데이터와의 일치, 실제 단말에서의 성공은 서로 다르다.

## 1. 결론과 앞선 안내 정정

앞선 준비 상태 표의 `브랜드 판별 규칙 없음`은 **현재 앱에 미등록**이라는 뜻으로 한정해야 한다. **공개 판별 규칙 자체는 두 카드 모두 있다.** 기존 조사에서도 후보를 찾았으나 일반 스캔에 이식하지 않은 상태다.

| 카드 | 내용 없는 서비스 존재 조회로 대조할 후보 | 재검토 결과 | 현재 권고 |
| --- | --- | --- | --- |
| SUGOCA | 시스템 `0003`, `21C8`와 `2208` 모두 존재 | FareBot 판별 코드·하드웨어 분기·2026년 공개 서비스 서명 2항목이 일치. 공개 데이터 105항목 안에서 다른 브랜드 일치 없음 | 개발자 모드의 보수적 후보 판별은 설계 가능. 일반 스캔 확정 표시는 실물/세대/지연 검증 후 별도 승인 |
| PiTaPa | 시스템 `0003`, `1B88`와 `9748` 모두 존재 | FareBot/Metrodroid 코드와 하드웨어 분기는 확인. FareBot 검증은 인공 서비스 집합이며 독립 전체 실물 서비스 목록은 이번에도 확보하지 못함 | 개발자 모드에서 `PiTaPa 계열 후보` 정도가 적합. 일반 PiTaPa와 우대승차증의 구분을 보장하지 않음 |

위 두 쌍은 공식 독점 할당표가 아니라 **공개 구현·관찰에서 고른 실험 조건**이다. 여러 브랜드 특징 충돌, 필수 쌍 누락, 부분/오류 응답이면 미확인으로 남겨야 한다. 등록을 요청받기 전까지 앱 규칙에 추가하지 않는다.

## 2. 최신성: 저장소 갱신일과 규칙의 나이는 다르다

2026-10-26 GitHub 공개 API로 기본 브랜치 HEAD와 파일별 마지막 변경을 직접 확인했다. 검색엔진의 크롤링 시각을 코드의 변경일로 쓰지 않았다. 아래 날짜는 API의 UTC 날짜다.

| 프로젝트 | 확인 HEAD | HEAD 날짜 | 관련 파일/규칙의 실제 시점과 의미 |
| --- | --- | --- | --- |
| FareBot | `dc09f6f014ea3675b64bcd38335b4b78d77fa374` | 2026-02-24 | 현재 `SuicaUtil.kt` 마지막 변경 2026-02-22, 테스트 파일 2026-02-16. 파일 이동/리팩터링 시점이며 신규 실물 검증일이 아님 [F1][F2] |
| Metrodroid | `b910c1806fd86aa545223baf1d21fc5afe68eee2` | 2026-10-02 | 해당 `SuicaUtil.kt` 마지막 변경은 **2021-01-02** `fe491fe0…`. 최신 앱 저장소라는 이유로 규칙까지 2026년 신규 검증이라고 보지 않음 [M1][M2] |
| felica-tool | `5a94e4cf2196699ba0ba69a446363c0ee26e8fb0` | 2026-09-28 | `filesystems.json` 마지막 변경 2026-09-19. 파일이 처음 생긴 2026-06-28 `3265d855…`에도 SUGOCA 두 항목이 이미 있었음 [K1][K2] |
| toyowata 하드웨어 리더 | `e60752012dae0aa84cceff7dc2b59b58b96c832a` | 2025-03-16 | `main.cpp` 마지막 변경 2025-03-09. 실제 Request Service 분기를 확인했지만 모든 세대의 동작 표본표는 아님 [T1] |
| felica-rs | `11d71f45b89b0a891671294b816c01dc14bdb844` | **2026-10-25** | 관련 `dump_suica.rs` 마지막 변경은 2026-08-15. `0B → PiTaPa`는 브랜드 서비스 검출이 아니라 **거래 기록의 결제종별**임 [R1] |
| suica-viewer | `e9656e64d61a71ed4b9eac0bd6cfb283db716e4d` | **2026-10-24** | 발행자 정보 경로에 인증 서버/보호 서비스가 관여. 최소 서비스 존재 조회와 다른 접근이므로 적용 후보에서 제외 [R2] |
| CoreExtendedNFC | `595479657cb20993db851db01190228720734192` | **2026-10-24** | Japan IC 읽기 API 파일은 2026-10-16 갱신. 해당 리더의 이름 반환은 `Japan IC`이며 SUGOCA 등 지원 설명을 개별 브랜드 식별로 세지 않음 [C1] |
| PTDex | `9830dbb711873ee92cbdd542259e4290d950bd9f` | 2026-10-13 | 현재 관찰표의 SUGOCA 공개 읽기 서비스는 공통 코드 중심. 별도의 두 코드 판별 규칙을 검증하는 자료는 아님 [P1] |

관련 핵심 저장소의 HEAD는 앞선 같은 날짜 조사에서 고정한 버전과 같았다. 이번 재조사로 **더 최신의 확정 서비스 쌍으로 교체할 근거**는 확보하지 못했지만, 파일 이력과 최근 대체 프로젝트의 범위를 추가 확인했다.

## 3. SUGOCA 교차검증

### 3.1 실제 실행 경로

- FareBot은 SUGOCA 서비스 집합을 선언할 뿐 아니라 `SUGOCA` 판별 enum에서 사용한다. 다른 카드와 겹친 코드를 뺀 뒤 한 카드만 일치하면 이름을 고르는 방식이다. [F1]
- Metrodroid의 확인 버전에는 같은 집합 선언이 있지만 SUGOCA 판별 enum 항목은 없다. 선언/번역 문자열만으로 지원 완료라고 판단하지 않았다. 원본에는 검증 필요 주석도 있다. [M1]
- toyowata 리더에는 `21C8` 존재 시 SUGOCA를 표시하는 실행 분기가 있다. 다만 단일 코드와 순차 분기, 미일치 기본 추정을 그대로 복제할 대상은 아니다. [T1]

FareBot과 Metrodroid의 두 카드 서비스 집합은 동일했다. 유사 계보의 목록과 같은 작성자의 두 하드웨어 저장소를 각각 독립 실물 검증으로 늘려 세지 않았다.

### 3.2 공개 서명 105항목 대조

`filesystems.json`의 `signature[0003]`에서 **길이가 4인 16진수 노드만** 추출했다. `c821` 같은 원시 바이트 순서는 논리 서비스 코드 `21C8`로 정규화했다. 8자리 영역 범위는 서비스에서 제외했다. 전체 원본이나 카드 본문을 앱 자산으로 저장하지 않았다.

| 확인 항목 | 실행 결과 |
| --- | --- |
| 현재 파일 항목 수 | 105개 서명 항목. 105장의 독립 실물 실험을 의미하지 않음 |
| `21C8 + 2208` 모두 존재 | `SUGOCA`, `SUGOCA_MONO` 두 항목만 일치 |
| 같은 쌍에 일치한 다른 브랜드 | 이 데이터 안에서는 없음 |
| 두 항목의 추가 공통 후보 | `2248`, `2288`도 존재 |
| 우리 현재 조회 서비스 19개와 교집합 | 두 항목 모두 0개 |
| 2026-06-28 초기 파일 대조 | 당시 94항목, SUGOCA 두 항목은 이미 존재, PiTaPa는 없음 |

서로 다른 항목 이름 두 개가 두 명의 독립 검증자나 최신 발행 세대 두 종류를 증명하지는 않는다. 데이터의 관찰 원천/완전성도 별도 한계다.

### 3.3 구형 전체 목록을 그대로 요구하면 놓치는 이유

FareBot/Metrodroid SUGOCA 집합 12개와 두 공개 서명을 대조하면 각각 **10개만 일치**한다. 원본 목록의 `204B`, `21CB`가 서명에 없고 대신 `204A`, `21CA`가 있다. [F1][M1][K1]

이를 임의로 오타·발행 세대 변화라고 단정하지 않는다. 핵심은 전체 집합을 무조건 필수 조건으로 쓰지 않고 서로 대조되는 소수 쌍과 충돌 검사를 우선해야 한다는 것이다. 공통 `1F88`, `2048` 같은 코드만으로 SUGOCA를 확정하면 안 된다.

## 4. PiTaPa 교차검증과 한계

### 4.1 공개 판별 코드는 존재

- FareBot과 Metrodroid는 `1B88`, `1B8A`, `9748`, `974A`를 PiTaPa 집합으로 둔다. Metrodroid에는 검증 필요 주석이 남아 있다. [F1][M1]
- FareBot의 `testPiTaPaCardDetection`은 위 네 코드로 **직접 만든 집합**을 입력해 기대 이름을 검증한다. 단위 테스트의 존재는 확인했지만 NFC 실측·세대별 재현·독립 원본 카드 목록을 검증하는 테스트는 아니다. 이번에 해당 프로젝트 테스트를 직접 실행하지도 않았다. [F2]
- toyowata의 `1B88` Request Service 분기에서도 PiTaPa 이름을 반환한다. 다른 보드 저장소의 동일 작성자 코드는 추가 독립 표본으로 세지 않았다. [T1]
- felica-tool 105항목에서는 PiTaPa 이름의 항목이 없고, `1B88` 또는 `9748` **한 코드라도** 포함한 항목도 0개였다. 따라서 PiTaPa 후보 쌍의 교차 오탐률/실물 성공률은 이 데이터로 평가할 수 없다. [K1]

### 4.2 일반 PiTaPa 상품까지 정확히 구분한다는 보장은 없음

`ICカードこれひとつ` 개발자는 확인한 고베시 경로우대승차증·복지승차증의 비암호화 영역이 PiTaPa와 같아 구분하기 어렵다고 설명한다. 브랜드 내부 상품을 모두 구분한다는 자료가 아니다. [A1]

단, 이 설명만으로 우대승차증의 **인증 필요 서비스 존재 목록까지 완전히 같다**고 확대하지 않는다. 해당 목록을 확보하지 못했으므로 후보 서비스 쌍이 이를 분리하는지도 미검증이다. 그래서 현재 근거로는 `PiTaPa 계열 후보`라는 제한이 타당하다.

후불 이력은 잔액이 줄지 않아 이용금액 0엔으로 표시될 수 있다. Sony FAQ와 해당 앱 개발자의 설명이 서로 대조된다. 이는 브랜드 판별과 **금액/거래 해석을 별도로 검증해야 하는 이유**이지, 0엔 이력으로 PiTaPa를 판별하자는 규칙이 아니다. [A1][S2]

## 5. 이번에 추가로 찾은 최신 경로를 채택하지 않은 이유

| 경로 | 실제 의미 | 판별 근거로 채택하지 않은 이유 |
| --- | --- | --- |
| felica-rs의 `0B → PiTaPa` | `090F` 기록 byte 2의 `pay_type` 해석 | 카드의 정적 브랜드 코드가 아니라 거래별 필드다. 이력 없는 카드·기록 상태·다른 결제종별까지 보편 판별할 근거 없음 [R1] |
| `0107 → JR규슈`, `04AD → 스룻토KANSAI` | 발행자 코드 해석 | 확인한 경로는 인증 결과 IDi/보호된 발행 정보에 의존한다. 현재 내용 없는 서비스 조회와 다르며 키·외부 인증 서버·개인정보 범위 확대를 수반할 수 있어 제외 [R1][R2] |
| CoreExtendedNFC의 지원 카드 나열 | `0003`의 공통 잔액/이력 읽기 | 해당 리더 결과는 `Japan IC`. 브랜드명 나열을 자동 판별 규칙으로 오인하지 않음 [C1] |
| TRETJapanNFCReader·tattn/NFCReader | 전국호환 카드 공통 읽기·유형 필드 | 10종 읽기 지원과 10종 이름 판별은 다르다. 앞선 조사에서 확인한 `008B` 그룹 필드도 두 브랜드를 개별 확정하는 값이 아님 [C2][C3] |
| 2007년 FeliCa Raw Viewer | PiTaPa를 포함한 비보호 영역 읽기 지원 | 오래된 지원 목록/읽기 예시이지 최신 브랜드 판별 코드나 독립 전체 서비스 표본은 아님 [O1] |
| 최근 공식 공지·보안 공지·결제단말 API 브랜드 코드 | 서비스 운영·보안/결제 결과 인터페이스 | 카드가 NFC로 내놓는 Request Service 할당표와 구분한다. 인증 우회·상용 앱 분석·타 서비스 접속은 하지 않음 |

최근 코드가 있다는 이유만으로 키·발행 ID·전체 이력을 가져오는 방식으로 전환하면 사용자가 정한 최소 진단 원칙과 달라진다. 위 소스는 읽기만 했으며 실행·빌드·외부 인증 서버 접속·카드 데이터 전송은 하지 않았다.

## 6. 공식 자료와 프로토콜 확인 범위

- nfcpy 공식 문서는 Request Service에서 해당 서비스가 없을 때 `FFFF`, 명령 오류 때 예외를 구분한다. 따라서 오류를 부재로 처리하는 소거 판별은 금지해야 한다. [N1]
- Sony 공개 기술 정보 목록은 코드 설명 Version 1.7(2026-03-31), 카드 사용자 매뉴얼 발췌판 Version 2.31(2026-05-28)을 안내한다. [S1]
- 최신 PDF 링크는 웹 도구에서 리다이렉트 루프가 났고, 일반 공개 HTTP 요청도 PDF가 아닌 HTML을 반환했다. **PDF 본문을 검토했다거나 공식 브랜드별 할당표가 없음을 증명했다고 쓰지 않는다.** 공개 목록과 확인 가능한 문서만 근거로 사용했다.
- 검색 범위에서 두 카드의 서비스 쌍이 전 세대에 독점 할당된다고 보증하는 발행사 공개 명세는 확보하지 못했다. 공개 자료가 존재하지 않는다고 단정하는 뜻은 아니다.

## 7. 실제 후속 구현을 요청받는 경우

1. 우선 개발자 모드에서 서비스 존재 정보만으로 후보를 검증한다. 인증·키·서비스 본문·발행 ID·전체 덤프를 추가하지 않는다.
2. SUGOCA 후보 쌍은 `21C8 + 2208`, PiTaPa 계열 후보 쌍은 `1B88 + 9748`. 하나만 존재·충돌·시간 초과·부분 응답은 미확인으로 둔다. PMm 또는 다른 카드 특징이 없다는 이유로 이름을 붙이지 않는다.
3. 둘의 실제 카드에서 반복 스캔하고, 다른 발행 시기·정기/일반·제휴 상품 및 PiTaPa 우대승차증 음성 대조를 확보한다. 미보유 카드는 새로 정한 최소 진단 문의 범위와 동의하에 필요한 존재 결과만 확보한다.
4. 현재 앱의 19코드에 4코드를 더하면 23코드다. 현재 5개/요청 기준 단순 추가는 조회4회에서5회로 늘어나므로 지연·900ms 예산을 별도로 설계/검증해야 한다. 이미 읽은 잔액/이력이 옵션 판별 실패 때문에 사라지면 안 된다.
5. 진단/문의로 전송하는 경우 앱뿐 아니라 서버의 정확한 서비스 허용 목록·관리자 표시·동의 안내·관련 검증도 함께 검토해야 한다. 이번 조사는 어느 것도 수정하지 않았다.
6. 공개 근거만으로 일반 스캔에 즉시 이식하지 않는다. 우선순위는 SUGOCA 후보 → PiTaPa 계열 후보/예외 검증이며, 이름 표시·아이콘 연결·후불 금액 해석은 별도 작업이다.

## 8. 검색·검증 기록

- 영문/일문 브랜드명, `Request Service`, `service codes`, 판별/식별/서비스코드, 두 쌍 및 변형 코드, 2025년 이후 조건으로 일반 웹·GitHub 기본 브랜치 검색을 수행했다. 번호 우연 일치·개인 계정명·일반 결제 가이드·검색 미러는 근거에서 제외했다.
- 공개 GitHub API로 HEAD/파일 이력을 확인하고 원본 raw 파일과 실행 함수·테스트를 직접 읽었다. GitHub 커넥터 코드 검색을 추가로 사용해 새 프로젝트와 후보 필드를 찾았다. 일부 웹 캐시 실패는 공개 raw/API로 내용을 대조했지만, Sony PDF는 본문 미확보로 분리했다.
- 105개 서명에 대한 읽기 전용 메모리 대조와 94개 초기 버전 대조를 실행했다. 이는 외부 프로젝트 테스트 실행·정확도 측정·실제 NFC 검증이 아니다.
- 변경은 이 보고서·기존 조사 연결·제품 진행/TODO 문서뿐이다. Flutter 코드/설정 변경이 없어 이번에는 Flutter 테스트/분석·빌드를 새로 실행하지 않았다. 마지막 앱 검증379개 결과를 이번 조사 검증 결과로 재사용하지 않는다.
- 외부 프로젝트 코드·전체 서명·테스트·이미지를 앱에 편입하지 않았다. 공개 코드가 있다는 것이 코드/데이터 재사용 조건 검토를 면제하지는 않는다. 앞선 조사에 파일별 표기/주의사항을 기록했다.

## 출처

- [F1] [FareBot 서비스 집합·실제 SUGOCA/PiTaPa 판별](https://github.com/codebutler/farebot/blob/dc09f6f014ea3675b64bcd38335b4b78d77fa374/transit/suica/src/commonMain/kotlin/com/codebutler/farebot/transit/suica/SuicaUtil.kt)
- [F2] [FareBot PiTaPa 인공 서비스 집합 테스트](https://github.com/codebutler/farebot/blob/dc09f6f014ea3675b64bcd38335b4b78d77fa374/transit/suica/src/commonTest/kotlin/com/codebutler/farebot/transit/suica/SuicaUtilTest.kt)
- [M1] [Metrodroid 판별 파일](https://github.com/metrodroid/metrodroid/blob/b910c1806fd86aa545223baf1d21fc5afe68eee2/src/commonMain/kotlin/au/id/micolous/metrodroid/transit/suica/SuicaUtil.kt)
- [M2] [해당 규칙의 2021-01-02 변경](https://github.com/metrodroid/metrodroid/commit/fe491fe04ac7f12c08d3e5d506a07997f323f03a)
- [K1] [felica-tool 현재 공개 서명 파일](https://github.com/kormax/felica-tool/blob/5a94e4cf2196699ba0ba69a446363c0ee26e8fb0/shared/src/commonMain/composeResources/files/filesystems.json)
- [K2] [2026-06-28 초기 파일](https://github.com/kormax/felica-tool/blob/3265d855a35aeb4a665f6f1e5fb5e8347a1bb1d5/shared/src/commonMain/composeResources/files/filesystems.json)
- [T1] [toyowata 하드웨어의 서비스 조회/분기](https://github.com/toyowata/suica-reader-rcs620s/blob/e60752012dae0aa84cceff7dc2b59b58b96c832a/main.cpp)
- [R1] [2026-10-25 HEAD의 felica-rs 예제: 결제종별·보호 발행 정보 경로](https://github.com/soltia48/felica-rs/blob/11d71f45b89b0a891671294b816c01dc14bdb844/examples/dump_suica.rs)
- [R2] [suica-viewer: 인증 서버·전송 범위·서비스 설명](https://github.com/soltia48/suica-viewer/blob/e9656e64d61a71ed4b9eac0bd6cfb283db716e4d/README.md)
- [C1] [CoreExtendedNFC의 실제 Japan IC 리더](https://github.com/Lakr233/CoreExtendedNFC/blob/595479657cb20993db851db01190228720734192/Sources/CoreExtendedNFC/Cards/Transit/Japan/JapanICReader.swift)
- [C2] [TRETJapanNFCReader 지원/읽기 API 설명](https://github.com/treastrain/TRETJapanNFCReader/blob/03470a515c0b06d762de39e6d80f9a07ed502cae/README.md)
- [C3] [tattn/NFCReader 공통 카드 정보 유형](https://github.com/tattn/NFCReader/blob/37b0735351d7b002450cdfb9eb1a105251ad7d31/Sources/NFCReader/Tags/FeliCa/Suica/Suica%2BCardInformation.swift)
- [P1] [PTDex 현재 관찰표](https://github.com/ry4000/ptdex/blob/9830dbb711873ee92cbdd542259e4290d950bd9f/README.md)
- [O1] [FeliCa Raw Viewer: 2007년 공개 읽기 지원 설명](https://github.com/oasis3855/windows_misc_program/blob/b5f191505c864a28dc731f00bec162580dd91d1a/felica_raw_viewer/README.md)
- [A1] [ICカードこれひとつ 개발자 FAQ: 브랜드/상품 구분과 PiTaPa 관련 승차증](https://allnfc.app/jp/faq/tran_zen.html#zen_pitapa_4000)
- [S1] [Sony 공식 기술 문서 공개 목록](https://www.sony.co.jp/Products/felica/business/tech-support/)
- [S2] [Sony 공식 PiTaPa 이력 0엔 FAQ](https://www.sony.co.jp/Products/felica/consumer/support/faq/detail/309.html)
- [N1] [nfcpy 공식 Request Service 문서](https://nfcpy.readthedocs.io/en/latest/modules/tag.html#nfc.tag.tt3_sony.FelicaStandard.request_service)

GitHub 이력 재현: `GET /repos/{owner}/{repo}/commits/{default_branch}`와 `GET /repos/{owner}/{repo}/commits?path={file}&per_page=...`. 공개 raw URL은 위 고정 커밋에서 읽었다. 링크는 조사 버전 재현용이며 이후 최신 상태를 보증하지 않는다.
