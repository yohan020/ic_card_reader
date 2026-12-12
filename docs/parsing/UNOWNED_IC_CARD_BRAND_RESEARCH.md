# 미보유 Kitaca·manaca·PiTaPa·SUGOCA 판별 근거 조사

- 조사일: 2026-10-26 (Asia/Seoul)
- 사용자 요청: Goal 모드로 공개 인터넷과 GitHub에서 브랜드 구분 코드·근거 조사.
- 범위: 공개 문서·소스·파일시스템 서명 대조 및 기존 앱 확인. 앱 기능은 변경하지 않았다.
- 전제: 네 카드의 사용자 실물 표본은 없다. 아래의 공개 서명·테스트는 우리 Android 실기기 검증을 대신하지 않는다.

> 같은 날 추가 재조사: [SUGOCA·PiTaPa 최신 공개 자료 교차검증](SUGOCA_PITAPA_RECHECK_2026-10-26.md). 2026-10-25까지 갱신된 대체 프로젝트, 규칙 파일의 실제 나이, 공개 서명105개/초기94개 대조, PiTaPa 관련 승차증의 한계를 재확인했다. 아래의 과거 `현재 15개 조회` 설명은 조사 당시 상태이며 현 앱은19개다. 두 카드의 공개 규칙 자체는 있으나 앱에 미등록이다.

> 조사 후 사용자 결정(2026-10-26): Kitaca/manaca만 일반 스캔에 적용하도록 승인했다. 아래 조사 당시의 개발자 모드 우선 권장은 당시 판단이며, 최신 구현 범위·한계·최소 진단 문의는 [후속 구현 문서](CARD_SUPPORT_INQUIRIES.md)를 따른다. PiTaPa/SUGOCA는 일반 스캔에 적용하지 않는다.

## 1. 결론

네 카드 모두 **브랜드 판별에 사용하는 공개 코드가 있다.** “정보가 없어서 구현할 수 없다”는 상태는 아니다. 다만 코드의 존재, 공개 표본과의 일치, 우리 앱의 실제 판별 성공은 별개다.

| 카드 | 조사에서 확인한 특징 서비스 예 | 추후 개발용으로 대조할 최소 조합 제안 | 근거 수준과 남은 한계 |
| --- | --- | --- | --- |
| Kitaca / 키타카 | `2088`, `208B`, `20C8`, `20CB` 등 | `208B` + `20CB` | Metrodroid/FareBot 목록·판별, 하드웨어 판별 코드, felica-tool의 Kitaca 서명 1항목, PTDex 관찰이 대조된다. 우리 실물 검증 없음. |
| manaca / 마나카 | `9888`, `988B`, `98CC`, `98CF` 등 | `9888` + `98CC` | 위 판별 코드들과 felica-tool의 manaca 서명 2항목이 대조된다. PTDex에도 일부 코드가 있다. 우리 실물 검증 없음. |
| PiTaPa / 피타파 | `1B88`, `1B8A`, `9748`, `974A` | `1B88` + `9748` | Metrodroid/FareBot 목록·판별 및 하드웨어 판별 코드가 있다. FareBot의 해당 테스트는 직접 만든 작은 서비스 집합이다. 이번에 확인한 felica-tool 서명에는 없고 독립적인 전체 실물 서비스 목록은 확보하지 못했다. 관련 우대승차증과의 구분도 주의해야 한다. |
| SUGOCA / 스고카 | `21C8`, `2208`, `2248`, `2288` 등 | `21C8` + `2208` | FareBot 실제 판별 항목·하드웨어 코드, felica-tool의 SUGOCA/mono SUGOCA 서명 2항목이 대조된다. 자료 사이에 일부 서비스 코드 차이가 있으므로 전체 목록 고정 일치 규칙은 부적절하다. 우리 실물 검증 없음. |

근거: [M1], [F1], [F2], [K1], [T1], [P1]. 위 조합은 **이번 조사에서 제안한 보수적 실험 후보**이지 공식 발행사 명세나 배포 확정 규칙이 아니다. 모든 서비스는 논리값 기준 16진수이며 대상 시스템은 `0003`이다.

권장 판단은 다음과 같다.

- 키타카·마나카·스고카: 개발용 실험을 설계할 공개 근거는 충분히 확보했다. 배포 전에는 실제 카드·발행 세대 대조가 필요하다.
- 피타파: 실험 후보는 확보했지만 근거가 상대적으로 약하다. 우선 `PiTaPa 계열 후보` 수준으로 다루고 실물/관련 카드 대조를 먼저 해야 한다.
- 네 카드 모두 일반 스캔에 즉시 확정 브랜드로 표시하는 것은 이번 조사 결과만으로 권장하지 않는다.

## 2. 무엇을 조회해서 구분하는가

FeliCa의 `Request Service` 명령(`02`)으로 특정 서비스의 존재 여부를 질의한다. nfcpy 문서는 서비스/영역의 존재와 키 버전을 확인하며 존재하지 않으면 `FFFF`, 실행 오류는 예외라고 설명한다. 따라서 **응답 실패와 서비스 부재를 구분해야 한다.** [N1]

이는 잠긴 서비스 본문을 해독하거나 인증을 우회하는 방법이 아니다. 잔액·이력의 내용 대신 카드에 어떤 서비스가 구성돼 있는지를 특징으로 사용하는 방식이다. 제조 정보인 PMm, 공통 시스템 `0003`, 자주 함께 발견되는 `FE00`만으로 네 브랜드를 확정하지 않는다. Android의 `getManufacturer()`와 `getSystemCode()`도 발행사 브랜드 식별 API가 아니다. [A1]

현재 앱은 `card_diagnostics.dart`에서 다음 15개만 조회한다.

```text
ICOCA     1A48 1A88 9608
TOICA     1E08 1E48 1E8B
nimoca    1F48 1FC8 2008
PASMO     1CC8 1D08
Suica계열 1808 18C8
하야카켄  2448 2488
```

새 후보 네 종류의 특징 코드는 이 목록에 없다. 따라서 **현재 앱에 네 브랜드를 구분하는 조회/규칙이 없는 것은 맞지만, 공개된 구분 방법 자체가 없는 것은 아니다.** 일반 스캔에는 승인된 Suica 계열 아이콘만 연결돼 있고, 다른 브랜드 진단 후보와 일반 화면 표시는 별도 단계다. ICa의 `80EF`/`898F` 경로도 이번 조사 대상과 별개로 유지한다.

## 3. 소스별 확인 결과

### Metrodroid

- `SuicaUtil.kt`에 네 카드의 서비스 집합이 선언돼 있다. Kitaca/manaca/PiTaPa 집합은 판별 enum에서 실제 사용되지만 확인한 버전에는 **SUGOCA enum 항목이 없다**. SUGOCA 집합 선언만 보고 10종 모두 판별한다고 하면 안 된다. [M1]
- 네 카드의 목록에는 `TODO: verify`가 남아 있다. 테스트 파일에서 확인한 상세 실물 목록은 하야카켄·ICOCA·nimoca·PASMO·Suica에 관한 것으로, 네 카드 모두의 실물 검증을 입증하지 않는다. [M2]
- 여러 브랜드와 겹치는 서비스는 제거하고 하나의 후보만 잡힐 때 이름을 정하는 접근은 참고할 만하다. 단, 비교 집합 안에서의 차별성이지 전 세계 독점 할당의 증명은 아니다.

### FareBot

- 확인한 현재 소스에는 **SUGOCA를 포함한 네 카드가 실제 판별 enum에 들어 있다.** Metrodroid의 enum 누락과 구분해야 한다. [F1]
- Kitaca/manaca/PiTaPa 판별 테스트가 있다. 그러나 몇 개의 해당 서비스만 넣은 인공 입력으로 기대 이름을 확인하는 형태다. NFC 통신·실물·다른 세대 검증이 아니다. 해당 테스트 파일에서는 SUGOCA 전용 판별 테스트를 확인하지 못했다. [F2]
- Metrodroid와 비슷한 목록·구현 계보가 있으므로 양쪽을 완전히 독립된 실물 관찰 두 건으로 세지 않는다.

### felica-tool: 이번 후속 조사의 중요한 추가 근거

- `filesystems.json`은 조사한 커밋에서 **105개 서명 항목**이다. 105명의 사용자나 105장의 독립 실물 카드라는 뜻은 아니다. [K1]
- Kitaca 1항목, manaca 2항목(일반/PLAIN 및 DO/USTAR 그룹), SUGOCA 2항목(일반 및 MONO)이 있다. PiTaPa는 이 파일과 확인한 카드/노드 목록에서 찾지 못했다.
- `CardTypeInferrer.kt`는 시스템·노드 일치, 누락·추가 노드, 일부 데이터 패턴 등의 점수를 비교한다. PMm의 ROM/IC 정보는 매체 형태 판별에도 쓰며 PMm 하나를 발행사명으로 치환하는 방식이 아니다. 이 전체 탐색/본문 패턴 로직을 우리 가벼운 스캔에 이식하자는 제안은 아니다. [K2]
- README에 다른 공개 프로젝트를 참고한 이력이 있다. 별도 저장소라는 이유만으로 모든 값이 독립 실측이라고 단정하지 않는다.

### 하드웨어 리더 구현

- `toyowata/suica-reader-rcs620s`에는 `208B → Kitaca`, `9888 → manaca`, `1B88 → PiTaPa`, `21C8 → SUGOCA`의 실제 분기가 있다. `requestService()`가 `02`를 보내고 응답 코드/길이/카드 일치 및 `FFFF`를 검사하는 코드까지 확인했다. [T1]
- 단일 서비스·순차 분기이며 미일치 시 Suica-IO로 되돌아가는 구현이다. 이 우선순위나 기본 추정을 우리 앱에 복제하지 않는다. 통신 실패를 부재와 함께 반환하는 부분도 우리 진단에는 부적절하다.
- README의 동작 예시는 네 카드 모두의 검증표가 아니다. 같은 작성자의 유사 리더 저장소도 독립 실물 검증 한 건으로 추가 계산하지 않았다.

### 다른 공개 데이터와 앱 개발자의 설명

- PTDex는 Kitaca의 `208B/20CB` 등과 manaca 일부 서비스를 관찰 목록으로 게시한다. PiTaPa/SUGOCA 항목의 공통 읽기 서비스만으로는 새로운 판별 근거가 되지 않는다. 읽기 가능한 서비스만 적힌 표에 특징 서비스가 없다고 해서 `Request Service`에서도 없다는 뜻은 아니다. [P1]
- Proxmark3의 노드 데이터에도 Kitaca/manaca/SUGOCA에 대응하는 영역 정보가 있다. 데이터 계보와 표현이 겹칠 수 있어 독립적인 실물 근거로 세지 않는다. [R1]
- `ICカードこれひとつ` 개발자는 10종의 구분이 가능하지만 세부 상품 구분에는 한계가 있다고 설명한다. 특히 **고베시 경로우대/복지 승차증의 비암호화 영역은 PiTaPa와 같아 구분하기 어렵다**고 밝힌다. 공개 판별 소스는 아니지만 PiTaPa 로고 상품까지 보장하면 안 된다는 직접적인 한계 자료다. 이 앱과 사용자가 앞서 테스트한 iOS 앱은 동일 앱으로 취급하지 않는다. [O1]
- 공식 Android/Sony 자료에서도 조사 범위 내에서 이 네 브랜드의 독점 서비스 할당을 보증하는 발행사 명세는 확보하지 못했다. Sony의 대응 카드 목록은 카드 읽기 지원의 자료이지 공개 판별 알고리즘의 증명이 아니다. [S1]

## 4. 공개 서명 대조: 실행한 것과 실행하지 않은 것

GitHub에서 읽은 [K1]의 105개 항목을 메모리에서 파싱해, 시스템 `0003`의 4자리 서비스 노드만 추출했다. 리틀엔디언 바이트 표현을 논리값으로 바꾼 뒤 두 코드가 모두 있는 항목을 찾았다.

| 제안 조합 | 일치한 공개 서명 | 같은 조합의 다른 브랜드 교차 일치 |
| --- | --- | --- |
| `208B` + `20CB` | Kitaca 1항목 | 해당 데이터 안에서는 없음 |
| `9888` + `98CC` | manaca 2항목 | 해당 데이터 안에서는 없음 |
| `21C8` + `2208` | SUGOCA/mono SUGOCA 2항목 | 해당 데이터 안에서는 없음 |
| `1B88` + `9748` | 없음 | PiTaPa 서명 자체가 없어 평가 불가 |

같은 다섯 항목에 현재 앱의 15개 조회 코드를 대조했을 때 일치 코드는 모두 0개였다. 새 네 브랜드가 기존 조회 목록만으로 검출되지 않는 이유와 일치한다.

이것은 **공개 서명 내부의 읽기 전용 집합 대조**다. 다음을 수행했다는 뜻이 아니다.

- 실제 NFC 스캔, Android 통신/지연/카드 떼기 검증
- 발행사 공식 인증, 모든 제품·모바일·세대의 배타성 증명
- 105장 실물 시험이나 정확도 100% 측정
- 앱 자동 테스트 또는 `flutter analyze` 실행

전체 외부 데이터셋/실제 이력/IDm은 프로젝트에 저장하지 않았고 앱에도 포함하지 않았다. 확인 커밋과 대조 절차만 남긴다.

## 5. 잘못 적용하기 쉬운 부분

### SUGOCA 목록 차이

Metrodroid/FareBot 목록에는 `204B`, `21CB`가 있지만 felica-tool의 두 SUGOCA 서명에는 각각 `204A`, `21CA`가 있다. 공통으로 확인되는 `21C8`, `2208` 등을 실험 후보로 고른 이유다. 어느 소스가 틀렸다고 단정하거나 특정 세대 변화라고 추정하지 않는다. **옛 전체 목록을 모두 필수로 요구하면 공개된 다른 서명부터 놓칠 수 있다.**

또한 `1F88`과 `2048`은 nimoca/하야카켄과 겹친다. `1848/184B`도 Kitaca만의 특징이 아니다. 이 공통 코드 한 개로 브랜드를 정하지 않는다. [M1][K1]

### 서비스/영역·바이트 순서 구분

felica-tool의 `8b20`은 바이트 순서 때문에 논리 서비스 `208B`다. `8020bf21`처럼 8자리인 노드는 Kitaca 영역의 시작/끝 정보를 담은 것이지 32비트 서비스나 새 시스템 코드가 아니다. 영역과 서비스를 섞어서 `02` 요청을 만들지 않는다. manaca의 `8098bf99`, SUGOCA의 `c021ff22`도 같은 주의가 필요하다. [K1][N1]

### 브랜드와 거래 해석은 별개

브랜드가 맞게 판별돼도 잔액·후불 이용금액·버스/철도 내역의 모든 해석이 맞다는 뜻은 아니다. 특히 PiTaPa의 후불 동작은 별도 검증 대상이다. 이번 조사는 잔액 산식이나 이용내역 파서를 변경하지 않는다.

## 6. 라이선스와 재사용 판단

법적 적합성을 보증하는 문서가 아니라 조사 당시 확인한 표기와 실무 주의사항이다. 이번 작업에서는 외부 구현·전체 데이터·테스트를 앱에 복사하지 않았다.

| 자료 | 확인한 표기 | 후속 구현 시 주의 |
| --- | --- | --- |
| Metrodroid [M1][M2] | 파일 헤더 GPL-3.0-or-later | 코드·테스트·표 전체를 현 앱으로 복제하지 않는다. 직접 의존/이식은 라이선스 검토가 먼저다. |
| FareBot [F1][F2][F3] | 유틸 파일은 Apache-2.0 헤더, 테스트 및 루트 COPYING은 GPL v3 계열 | 단일 헤더만 보고 저장소 전체가 자유로운 Apache 코드라고 결론 내리지 않는다. 파일별 조건과 이력 확인 필요. |
| felica-tool [K1][K2][K3] | 루트 LICENSE Apache-2.0 | 실제 코드/데이터를 재사용할 때 해당 파일·외부 기여 자료의 조건, 고지/변경 표시/NOTICE 유무까지 확인한다. 이번에는 특징 사실을 대조하는 용도만 사용. |
| toyowata [T1] | 확인한 main.cpp 헤더 SPDX Apache-2.0 | 다른 라이브러리·이미지·저장소 전체까지 같은 조건이라고 확대하지 않는다. 통신 구현을 그대로 복사할 필요도 없다. |
| PTDex [P1] | README CC BY-NC-SA 4.0 | 비상업 조건이 있어 앱에 데이터 표를 그대로 포함할 대상으로 삼지 않는다. 공개 관찰의 대조 출처로만 기록. |
| Proxmark3 [R1] | 이번에는 개별 데이터 파일만 대조 | 앱 재사용 라이선스를 승인한 상태가 아니다. 중복 근거로 참고한 데이터이며 이식 대상에서 제외. |
| 앱 개발자 FAQ [O1] | 알고리즘 공개 아님 | 설명을 인용·링크하는 근거일 뿐 내부 구현을 확보한 것으로 취급하지 않는다. |

## 7. 사용자가 후속 구현을 요청할 경우의 순서

1. **일반 스캔은 유지**하고 개발자 진단에만 별도 실험 후보를 추가한다. 브랜드를 사용자가 먼저 선택하게 만들지 않고 조회 결과에서 자동 후보를 계산하되, 검증용 정답 라벨 입력은 별도 선택 사항으로 둔다.
2. 표의 8개 추가 서비스부터 조회하는 최소 설계를 검토한다. 인증·쓰기·`008B` 본문·전체 서비스 열거·전체 이력 덤프는 추가하지 않는다.
3. 실패/잘못된 길이/시간 초과/부분 응답은 `unknown`, 정상 응답의 `FFFF`만 `absent`로 처리한다. 기존 15개와 신규 후보의 충돌도 검사한다. 다중 일치·불완전 관찰·필수 쌍 누락이면 미확인으로 둔다.
4. 단일 코드나 조회 순서로 확정하지 않는다. 공개 표본만 있는 세 카드는 실험 후보, 피타파는 특히 관련 승차증까지 고려한 계열 후보로 구분한다.
5. 공개 서비스 존재 메타데이터로 합성 단위 검증을 작성하고, 통신 실패·충돌·타임아웃·취소·기존 카드 오탐 여부도 확인한다. 이 테스트와 실물 검증을 구분한다.
6. 보유 Suica/PASMO/ICOCA/TOICA/하야카켄/nimoca/ICa/KURURU로 오탐과 스캔 지연을 확인한다. 네 미보유 카드는 소유자의 동의 아래 익명 서비스 존재 결과로 실측을 보충한다. 카드 번호/IDm·원시 이력을 수집하지 않는다.
7. 네 카드의 실제 관찰·성능과 실패 시 기존 잔액/내역 보존을 확인한 뒤 일반 스캔 연결 여부를 별도로 결정한다. 이번 조사 완료는 구현 승인이나 배포 승인으로 취급하지 않는다.

## 8. 출처와 확인 버전

고정 커밋은 재현성을 위한 조사 기준이며 프로젝트의 향후 최신 상태를 보증하지 않는다.

- [M1] [Metrodroid SuicaUtil.kt](https://github.com/metrodroid/metrodroid/blob/b910c1806fd86aa545223baf1d21fc5afe68eee2/src/commonMain/kotlin/au/id/micolous/metrodroid/transit/suica/SuicaUtil.kt)
- [M2] [Metrodroid SuicaTest.kt](https://github.com/metrodroid/metrodroid/blob/b910c1806fd86aa545223baf1d21fc5afe68eee2/src/commonTest/kotlin/au/id/micolous/metrodroid/test/SuicaTest.kt)
- [F1] [FareBot SuicaUtil.kt](https://github.com/codebutler/farebot/blob/dc09f6f014ea3675b64bcd38335b4b78d77fa374/transit/suica/src/commonMain/kotlin/com/codebutler/farebot/transit/suica/SuicaUtil.kt)
- [F2] [FareBot SuicaUtilTest.kt](https://github.com/codebutler/farebot/blob/dc09f6f014ea3675b64bcd38335b4b78d77fa374/transit/suica/src/commonTest/kotlin/com/codebutler/farebot/transit/suica/SuicaUtilTest.kt)
- [F3] [FareBot COPYING](https://github.com/codebutler/farebot/blob/dc09f6f014ea3675b64bcd38335b4b78d77fa374/COPYING)
- [K1] [felica-tool 파일시스템 서명](https://github.com/kormax/felica-tool/blob/5a94e4cf2196699ba0ba69a446363c0ee26e8fb0/shared/src/commonMain/composeResources/files/filesystems.json)
- [K2] [felica-tool CardTypeInferrer.kt](https://github.com/kormax/felica-tool/blob/5a94e4cf2196699ba0ba69a446363c0ee26e8fb0/shared/src/commonMain/kotlin/com/kormax/felicatool/util/CardTypeInferrer.kt)
- [K3] [felica-tool LICENSE](https://github.com/kormax/felica-tool/blob/5a94e4cf2196699ba0ba69a446363c0ee26e8fb0/LICENSE)
- [T1] [toyowata 하드웨어 리더 main.cpp](https://github.com/toyowata/suica-reader-rcs620s/blob/e60752012dae0aa84cceff7dc2b59b58b96c832a/main.cpp)
- [P1] [PTDex 카드 관찰 목록·라이선스](https://github.com/ry4000/ptdex/blob/9830dbb711873ee92cbdd542259e4290d950bd9f/README.md)
- [R1] [Proxmark3 FeliCa 노드 데이터](https://github.com/RfidResearchGroup/proxmark3/blob/fabf0f7b947628b9540a93f71c48c8ae4cd270c4/client/resources/felica/felica_system_code_list.json)
- [N1] [nfcpy FeliCa Request Service 문서](https://nfcpy.readthedocs.io/en/latest/modules/tag.html#nfc.tag.tt3_sony.FelicaStandard.request_service)
- [A1] [Android NfcF API](https://developer.android.com/reference/android/nfc/tech/NfcF)
- [O1] [ICカードこれひとつ 개발자 FAQ: 브랜드·PiTaPa의 한계](https://allnfc.app/jp/faq/tran_zen.html)
- [S1] [Sony SFCard Viewer 2](https://www.sony.co.jp/Products/felica/consumer/app/sfcardviewer2.html)

검색은 영문/일문 브랜드명과 `service`, `Request Service`, `1B88`, `9748`, `208B`, `9888`, `21C8` 등의 조합, GitHub 코드·테스트·서명·라이선스를 중심으로 진행했다. 숫자가 우연히 같은 전화번호/문자표·검색 미러는 근거에서 제외했다. 공개 검색으로 찾지 못한 자료가 존재하지 않는다고 단정하지 않는다. 개발자 문의·외부 메시지 전송·상용 앱 바이너리 분석은 하지 않았다.
