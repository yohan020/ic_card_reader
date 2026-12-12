# 코인락커 3단계 최소 연결 검증

- 확인일: 2026-11-03 (Asia/Seoul)
- 요청: `이제 3단계 진행해`
- 결과: **최소 연결 검증 완료**. 104개 고유 URL을 공개 문서 도구와 실제 데스크톱 인앱 브라우저에서 확인했다.
- 모든 URL에서 안내 제목과 본문을 확인했고 최종 브라우저 주소가 요청 주소와 같았다. 다른 역/지역으로 잘못 연결된 사례는 발견하지 않았다.
- 이는 **실시간 HTTP 상태 코드·중간 리디렉션 체인·모든 사진/지도 자산·Android 실기기 성공**을 검사했다는 뜻이 아니다. HTTP 코드는 제공되지 않아 JSON에 `null`로 유지한다.
- 44개 거점에 104개 링크. 다자이후는 여전히 세 사이트 일치 URL 미확보이며, 락커 없음으로 판단하지 않는다.
- 사용자 초기 목록/디자인 승인과 앱 구현은 아직 하지 않았다. 외부 링크 후보이며 실제 배포 승인은 아니다.

## 확인 방법과 데이터

1. 104개 URL의 문서 제목·역 안내를 다시 열고, 주의가 필요한 기사는 본문 구역을 추가 확인했다.
2. 실제 브라우저에서 104개 모두 이동 후 안내 제목/본문과 최종 주소를 확인했다. 고유 URL104·제목/본문104·주소 변경0·문서 미확인0이었다.
3. 공개 정책 페이지와 사이트 소개·기사 하단을 확인했다. 문서 도구에서 두 정책 페이지가 열리지 않았지만 브라우저에서는 정상적으로 정책 본문을 읽었다. 접근 제한 우회나 관리자 문의 전송은 하지 않았다.
4. 진보초·삿포로·나하공항은 충돌/노후 가능성을 공식 자료와 대조했다. 전체 역 가격·락커 수·현장 재조사는 하지 않았다.
5. 구조·호스트·URL 일치 검사는 아래 연구 자료를 기준으로 별도 실행했다.

- [최신 인벤토리](inventory.json): 기존 수집 근거를 보존하면서 `scope_reviewed`·3단계 확인 상태를 추가했다. `scope_preliminary`는 과거 수집 당시 기록이다.
- [URL별 검증 JSON](phase3-review.json): 요청/최종 주소, 문서 제목, 범위, 정책 참조, 주의사항, 앱 미승인·실기기 미검증 상태.
- 기사 날짜는 아래 주의 항목 등 일부만 기록했다. `article_date:null`은 날짜를 기록하지 않았다는 뜻이지 최신/날짜 없음이 아니다.

## 링크 이용정책과 표현 범위

| 사이트 | 확인 결과 | 이번 기능에 적용할 범위 |
|---|---|---|
| 미이츠케타 | [정책](https://coin-locker.net/privacy-policy/)에 모든 페이지 링크 허용 명시. 저작권은 보유하며 무단 복제는 금지 | 서비스명+단순 외부 링크. 사진·본문·데이터 복제 불가 |
| 시오리 | [정책](https://coinlocker-shiori.com/privacy-policy/) 7항은 콘텐츠 재사용 시 문의 필요. 단순 외부 링크에 별도 사전 허가가 필요하다는 조항은 확인되지 않음 | 외부 링크에 한정. 콘텐츠 재사용·번역·재배포 허가로 해석하지 않음 |
| 가이드 | [기사 하단](https://coinlocker.click/asakusa-toei-subway-station.php)에서 사진·문장 무단 사용 금지. 확인한 소개/하단에 단순 외부 링크 사전 허가 조항은 확인되지 않음 | 서비스명+단순 외부 링크. 사진·지도·본문을 앱에 복사/내장하지 않음 |

정책 부재를 포괄적 이용 허가로 보지 않는다. 세 사이트를 공식 제휴·공식 데이터 제공자로 표시하지 않는다. 사이트 로고·스크린샷·썸네일·본문 요약을 가져오지 않고, 연결 버튼에는 사이트명과 필요한 역 구역만 직접 작성한다. 추후 콘텐츠 재사용을 원하면 별도 권한 확인 단계에서 중단·문의 판단이 필요하다.

가이드는 [사용법](https://coinlocker.click/about.php)에서 모바일 Safari·Chrome·Firefox를 권장하며 다른 브라우저의 지도 표시를 보장하지 않는다. 따라서 외부 브라우저 방식은 유지하되 Android 실기기 사진/지도/복귀 검사는 계획5단계로 남긴다.

## 주요 범위 보정

- **이케부쿠로:** 시오리는 도쿄메트로, 가이드는 JR 중심. 같은 역 이름이라도 두 링크가 같은 운영사 범위를 뜻하지 않는다.
- **아키하바라:** 시오리 URL의 `tokyometro-`와 달리 [본문](https://coinlocker-shiori.com/tokyometro-akihabara-station/)은 JR·메트로·TX를 다룬다. URL 문자열로 운영사를 분류하지 않는다.
- **난바:** 시오리는 [난카이 난바·난바 CITY](https://coinlocker-shiori.com/nankai-nanba-station/), 가이드는 여러 운영사 난바 일대. JR난바까지 한 건물이라고 표시하지 않는다.
- **오사카·우메다 / 텐진 / 아라시야마:** 물리적으로 다른 역의 개별 기사는 병합 삭제하지 않는다. 한 사이트에 여러 링크를 제공할 수 있는 구조가 필요하다.
- **교바시·벳푸·겐초마에:** 각각 오사카·오이타·나하 대상임을 확인. 도쿄 교바시·후쿠오카 지하철 벳푸·고베 겐초마에와 섞지 않는다.
- **공항 3곳:** 나리타는 터미널1/2/3, 신치토세는 공항터미널, 나하는 국내선 터미널 안내. 철도역 내부 안내로 표시하지 않는다.
- **오조네:** 시오리는 [돔 주변 기사](https://coinlocker-shiori.com/nagoya-dome/) 안의 메이테쓰·지하철 오조네 절이다. 역 전용 기사처럼 이름 붙이지 않고 `오조네·주변 안내` 등으로 구분한다. 가이드도 메이테쓰·지하철을 다루며 JR 내부 안내가 아니다.

모든 범위는 **해당 기사가 다루는 구역**이며 전 구역·전 시설·현재 설치 여부 보증이 아니다. 한 기사에 주변역이 언급된다고 주변역을 새 후보로 추가하지 않았다.

## 오래된 정보·중복 주의 5건

| 대상 링크 | 확인 내용 | 후속 표시/관리 원칙 |
|---|---|---|
| [가이드 도에이 아사쿠사](https://coinlocker.click/asakusa-toei-subway-station.php) | 2018-02-09 표시. [아사쿠사 종합](https://coinlocker.click/asakusa-metro-subway-station.php)과 도에이 구역이 겹침 | 별도 과거 기사로 구분. 두 기사 시설 수를 합산하지 않음. 사용자의 존재 링크 모두 제공 방향을 유지하고 임의 삭제하지 않음 |
| [미이츠케타 진보초](https://coin-locker.net/jimbocho/) | 2019-08-26 구내1곳 설명은 [도에이 공식 E/F 두 구역](https://www.kotsu.metro.tokyo.jp/other/kanren/stores/jimbocho.html) 안내와 범위 차이 | 과거/부분 안내. 현재 전체 역 안내로 보증하지 않음 |
| [시오리 JR삿포로](https://coinlocker-shiori.com/jr-sapporo-station/) | 조사일2023-05-16. [공식 관광안내2025-03-18](https://www.sapporo.travel/news/sapporostation-locker/)는 공사 영향과 현재 배치 안내를 제공 | JR 중심 과거 조사·공사 변경 주의. 지하철 포함 전체 역 최신 안내로 보증하지 않음 |
| [시오리 나하공항](https://coinlocker-shiori.com/naha-airport/) | 2020-01-11 표시. [공항 공식](https://www.naha-airport.co.jp/news/20492/)은 2026-01-24 기본요금 인상 공지 | 위치 참고용 외부 안내. 기사 요금을 앱의 현재 가격으로 복제하지 않음 |
| [시오리 오조네 관련 기사](https://coinlocker-shiori.com/nagoya-dome/) | 2020-03-21 표시·2019년2월 기준 내용. 돔 기사 안에 오조네 부분만 포함 | 관련 기사임을 범위에 표시. JR 포함 역 전용/최신 안내라고 부르지 않음 |

이 5건은 전체 노후 기사의 총개수가 아니라 최소 검증에서 별도로 기록한 주요 주의 사례다. 다른 기사도 최신성을 보장하지 않는다. 앱에 시설 수/요금을 자체 표시하거나 합산하는 기능은 이번 범위에 없다.

## URL별 연결·범위 확인표

모든 행의 연결 결과는 `브라우저 제목·본문 확인 / 최종 주소 동일`이다. 번호는 검증 목록 식별용이며 추천 순위가 아니다. `주의`는 위 표를 참고한다.

| # | 거점 | 사이트 | 안내 범위 | URL | 주의 |
|---|---|---|---|---|---|
| 1 | 도쿄 | shiori | JR 도쿄 중심 | [열기](https://coinlocker-shiori.com/jr-tokyo-station/) | — |
| 2 | 도쿄 | guide | JR 도쿄 및 관련 보관 안내 | [열기](https://coinlocker.click/tokyo-station.php) | — |
| 3 | 신주쿠 | shiori | JR 신주쿠 | [열기](https://coinlocker-shiori.com/jr-shinjuku-station/) | — |
| 4 | 신주쿠 | guide | JR 신주쿠 중심·주변 보관 안내(사철 전역 보장 아님) | [열기](https://coinlocker.click/shinjuku-station.php) | — |
| 5 | 시부야 | shiori | JR 시부야 | [열기](https://coinlocker-shiori.com/jr-shibuya-station/) | — |
| 6 | 시부야 | guide | JR·게이오·메트로·도큐 시부야 일대 | [열기](https://coinlocker.click/shibuya-station.php) | — |
| 7 | 이케부쿠로 | shiori | 도쿄메트로 이케부쿠로 | [열기](https://coinlocker-shiori.com/tokyometro-ikebukuro-station/) | — |
| 8 | 이케부쿠로 | guide | JR 이케부쿠로 중심 | [열기](https://coinlocker.click/ikebukuro-station.php) | — |
| 9 | 우에노 | miitsuketa | 우에노 일대 | [열기](https://coin-locker.net/ueno/) | — |
| 10 | 우에노 | shiori | JR 우에노 | [열기](https://coinlocker-shiori.com/jr-ueno-station/) | — |
| 11 | 우에노 | guide | JR·메트로·게이세이 우에노 일대 | [열기](https://coinlocker.click/ueno-station.php) | — |
| 12 | 시나가와 | miitsuketa | 시나가와 일대 | [열기](https://coin-locker.net/shinagawa/) | — |
| 13 | 시나가와 | shiori | JR 시나가와 | [열기](https://coinlocker-shiori.com/jr-shinagawa-station/) | — |
| 14 | 시나가와 | guide | JR·게이큐 시나가와 | [열기](https://coinlocker.click/shinagawa-station.php) | — |
| 15 | 아키하바라 | miitsuketa | 아키하바라 일대 | [열기](https://coin-locker.net/akihabara/) | — |
| 16 | 아키하바라 | shiori | JR·메트로·TX 아키하바라 | [열기](https://coinlocker-shiori.com/tokyometro-akihabara-station/) | — |
| 17 | 아키하바라 | guide | JR·메트로·TX 아키하바라·전기상가 주변 | [열기](https://coinlocker.click/akihabara-station.php) | — |
| 18 | 아사쿠사 일대 | miitsuketa | 메트로·도에이·도부·TX 아사쿠사 일대 | [열기](https://coin-locker.net/asakusa/) | — |
| 19 | 아사쿠사 일대 | shiori | 도부·메트로·도에이·TX 아사쿠사(별개 역 포함) | [열기](https://coinlocker-shiori.com/asakusa-station/) | — |
| 20 | 아사쿠사 일대 | guide | 아사쿠사 메트로·도에이 중심(표제 도부 포함·TX 별도) | [열기](https://coinlocker.click/asakusa-metro-subway-station.php) | — |
| 21 | 아사쿠사 일대 | guide | 도에이 아사쿠사·가미나리몬 방면 개찰 외(과거 별도 기사) | [열기](https://coinlocker.click/asakusa-toei-subway-station.php) | 있음 |
| 22 | 진보초 | miitsuketa | 진보초·주변; 과거 기사 범위 차이 주의 | [열기](https://coin-locker.net/jimbocho/) | 있음 |
| 23 | 진보초 | shiori | 진보초; 메트로·도에이 관련 접근 설명 | [열기](https://coinlocker-shiori.com/jinbocho-station/) | — |
| 24 | 진보초 | guide | 메트로·도에이 진보초 | [열기](https://coinlocker.click/jinbocho-metro-subway-station.php) | — |
| 25 | 오사카·우메다 일대 | shiori | 오사카역 중심 | [열기](https://coinlocker-shiori.com/osaka-station/) | — |
| 26 | 오사카·우메다 일대 | guide | JR 오사카 중심 | [열기](https://coinlocker.click/osaka-station.php) | — |
| 27 | 오사카·우메다 일대 | guide | 한큐 오사카우메다 | [열기](https://coinlocker.click/umeda-hankyu-station.php) | — |
| 28 | 신오사카 | shiori | JR 신오사카 | [열기](https://coinlocker-shiori.com/jr-shinosaka-station/) | — |
| 29 | 신오사카 | guide | JR·오사카메트로 미도스지선 신오사카 | [열기](https://coinlocker.click/shinosaka-station.php) | — |
| 30 | 난바 일대 | shiori | 난카이 난바·난바CITY | [열기](https://coinlocker-shiori.com/nankai-nanba-station/) | — |
| 31 | 난바 일대 | guide | 메트로·난카이·긴테쓰·한신·JR 난바 일대 | [열기](https://coinlocker.click/namba-station.php) | — |
| 32 | 덴노지 일대 | shiori | JR 덴노지 | [열기](https://coinlocker-shiori.com/jr-tennoji-station/) | — |
| 33 | 덴노지 일대 | guide | 덴노지·아베노바시 | [열기](https://coinlocker.click/tennoji-station.php) | — |
| 34 | 교바시 | shiori | JR 교바시(오사카) | [열기](https://coinlocker-shiori.com/jr-kyobashi-station/) | — |
| 35 | 교바시 | guide | JR·게이한 교바시(오사카) | [열기](https://coinlocker.click/kyobashi-station.php) | — |
| 36 | 하카타 | shiori | JR 하카타 | [열기](https://coinlocker-shiori.com/jr-hakata-station/) | — |
| 37 | 하카타 | guide | JR 하카타 중심 | [열기](https://coinlocker.click/hakata-station.php) | — |
| 38 | 텐진 일대 | shiori | 지하철 텐진 | [열기](https://coinlocker-shiori.com/subway-tenjin-station/) | — |
| 39 | 텐진 일대 | shiori | 니시테츠 후쿠오카(텐진)·고속버스터미널 | [열기](https://coinlocker-shiori.com/nishitetsu-tenjin-station/) | — |
| 40 | 텐진 일대 | guide | 지하철 텐진·니시테츠 후쿠오카(텐진)·버스터미널 | [열기](https://coinlocker.click/tenjin-station.php) | — |
| 41 | 고쿠라 | shiori | 고쿠라 중심 | [열기](https://coinlocker-shiori.com/kokura-station/) | — |
| 42 | 고쿠라 | guide | JR 고쿠라 | [열기](https://coinlocker.click/kokura-station.php) | — |
| 43 | 지바 | miitsuketa | JR 지바 및 주변 | [열기](https://coin-locker.net/chiba/) | — |
| 44 | 지바 | shiori | JR 지바 | [열기](https://coinlocker-shiori.com/jr-chiba-station/) | — |
| 45 | 지바 | guide | JR·지바도시모노레일·게이세이 지바 일대 | [열기](https://coinlocker.click/chiba-station.php) | — |
| 46 | 마이하마 | miitsuketa | 마이하마·주변 | [열기](https://coin-locker.net/maihama/) | — |
| 47 | 마이하마 | shiori | 마이하마 | [열기](https://coinlocker-shiori.com/maihama-station/) | — |
| 48 | 마이하마 | guide | JR 마이하마 | [열기](https://coinlocker.click/maihama-station.php) | — |
| 49 | 가이힌마쿠하리 | miitsuketa | 가이힌마쿠하리 | [열기](https://coin-locker.net/kaihimmakuhari/) | — |
| 50 | 가이힌마쿠하리 | shiori | 가이힌마쿠하리 | [열기](https://coinlocker-shiori.com/kaihin-makuhari-station/) | — |
| 51 | 가이힌마쿠하리 | guide | JR 가이힌마쿠하리 | [열기](https://coinlocker.click/kaihinmakuhari-station.php) | — |
| 52 | 나리타공항 일대 | guide | 공항 제1/2/3터미널; 철도역만의 안내가 아님 | [열기](https://coinlocker.click/narita-airport-terminal.php) | — |
| 53 | 교토 | shiori | JR 교토 중심 | [열기](https://coinlocker-shiori.com/jr-kyoto-station/) | — |
| 54 | 교토 | guide | JR·지하철 교토 중심·주변 | [열기](https://coinlocker.click/kyoto-station.php) | — |
| 55 | 교토카와라마치 | miitsuketa | 교토카와라마치·주변 | [열기](https://coin-locker.net/kyoto-kawaramachi/) | — |
| 56 | 교토카와라마치 | shiori | 한큐 교토카와라마치 | [열기](https://coinlocker-shiori.com/kyoto-kawaramachi-station/) | — |
| 57 | 교토카와라마치 | guide | 한큐 교토카와라마치 | [열기](https://coinlocker.click/kawaramachi-hankyu-station.php) | — |
| 58 | 기온시조 | miitsuketa | 기온시조 | [열기](https://coin-locker.net/gion-shijo/) | — |
| 59 | 기온시조 | shiori | 게이한 기온시조 | [열기](https://coinlocker-shiori.com/gion-shijo-station/) | — |
| 60 | 기온시조 | guide | 게이한 기온시조 | [열기](https://coinlocker.click/gionshijo-keihan-station.php) | — |
| 61 | 아라시야마 일대 | miitsuketa | 아라시야마 일대 | [열기](https://coin-locker.net/arashiyama/) | — |
| 62 | 아라시야마 일대 | shiori | 한큐 아라시야마 | [열기](https://coinlocker-shiori.com/hankyu-arashiyama-station/) | — |
| 63 | 아라시야마 일대 | shiori | 란덴 아라시야마 | [열기](https://coinlocker-shiori.com/randen-arashiyama-station/) | — |
| 64 | 아라시야마 일대 | shiori | JR 사가아라시야마 | [열기](https://coinlocker-shiori.com/saga-arashiyama-station/) | — |
| 65 | 아라시야마 일대 | guide | 한큐 아라시야마 | [열기](https://coinlocker.click/arashiyama-hankyu-station.php) | — |
| 66 | 후시미이나리 | miitsuketa | 게이한 후시미이나리 | [열기](https://coin-locker.net/fushimi-inari/) | — |
| 67 | 후시미이나리 | shiori | 게이한 후시미이나리 | [열기](https://coinlocker-shiori.com/fushimi-inari-station/) | — |
| 68 | 삿포로 일대 | shiori | JR 삿포로 중심 | [열기](https://coinlocker-shiori.com/jr-sapporo-station/) | 있음 |
| 69 | 오도리 | shiori | 오도리 | [열기](https://coinlocker-shiori.com/odori-station/) | — |
| 70 | 오타루 | shiori | 오타루 | [열기](https://coinlocker-shiori.com/otaru-station/) | — |
| 71 | 신치토세공항 일대 | shiori | 공항터미널 중심; JR역 자체 안내 아님 | [열기](https://coinlocker-shiori.com/new-chitose-airport/) | — |
| 72 | 오이타 | shiori | 오이타 | [열기](https://coinlocker-shiori.com/oita-station/) | — |
| 73 | 오이타 | guide | JR 오이타 | [열기](https://coinlocker.click/oita-station.php) | — |
| 74 | 벳푸 | shiori | JR 벳푸(오이타) | [열기](https://coinlocker-shiori.com/beppu-station/) | — |
| 75 | 벳푸 | guide | JR 벳푸(오이타) | [열기](https://coinlocker.click/beppu-station.php) | — |
| 76 | 유후인 | shiori | 유후인·역 주변 | [열기](https://coinlocker-shiori.com/yufuin-station/) | — |
| 77 | 유후인 | guide | 유후인·보관소 포함 | [열기](https://coinlocker.click/yufuin-station.php) | — |
| 78 | 겐초마에 | shiori | 유이레일 겐초마에(나하) | [열기](https://coinlocker-shiori.com/yuirail-prefectural-office-station/) | — |
| 79 | 마키시 | shiori | 마키시 | [열기](https://coinlocker-shiori.com/makishi-station/) | — |
| 80 | 나하공항 일대 | shiori | 공항터미널; 유이레일역 자체 안내 아님 | [열기](https://coinlocker-shiori.com/naha-airport/) | 있음 |
| 81 | 나고야 일대 | miitsuketa | 나고야 일대 | [열기](https://coin-locker.net/nagoya/) | — |
| 82 | 나고야 일대 | shiori | JR 나고야 | [열기](https://coinlocker-shiori.com/jr-nagoya-station/) | — |
| 83 | 나고야 일대 | guide | JR·메이테쓰·긴테쓰 나고야·버스센터 등 역 일대 | [열기](https://coinlocker.click/nagoya-station.php) | — |
| 84 | 가나야마 | miitsuketa | 가나야마 | [열기](https://coin-locker.net/kanayama/) | — |
| 85 | 가나야마 | shiori | 가나야마 | [열기](https://coinlocker-shiori.com/kanayama-station/) | — |
| 86 | 가나야마 | guide | JR·메이테쓰·지하철 가나야마 | [열기](https://coinlocker.click/kanayama-station.php) | — |
| 87 | 사카에 | miitsuketa | 사카에·주변 | [열기](https://coin-locker.net/sakae/) | — |
| 88 | 사카에 | shiori | 지하철 사카에 | [열기](https://coinlocker-shiori.com/subway-sakae-station/) | — |
| 89 | 사카에 | guide | 지하철 사카에 | [열기](https://coinlocker.click/sakae-nagoya-subway-station.php) | — |
| 90 | 오조네 | miitsuketa | 오조네 | [열기](https://coin-locker.net/ozone/) | — |
| 91 | 오조네 | shiori | 나고야돔 주변 기사 안의 메이테쓰/지하철 오조네 절; 역 전용기사 아님 | [열기](https://coinlocker-shiori.com/nagoya-dome/) | 있음 |
| 92 | 오조네 | guide | 메이테쓰·지하철 오조네(JR 내부 안내 아님) | [열기](https://coinlocker.click/ozone-meitetsu-station.php) | — |
| 93 | 요코하마 | miitsuketa | 요코하마 일대 | [열기](https://coin-locker.net/yokohama/) | — |
| 94 | 요코하마 | shiori | 요코하마·주변 | [열기](https://coinlocker-shiori.com/yokohama-station-around/) | — |
| 95 | 요코하마 | guide | 요코하마역 일대(운영사 전 구역 망라 보장 아님) | [열기](https://coinlocker.click/yokohama-station.php) | — |
| 96 | 신요코하마 | miitsuketa | 신요코하마 | [열기](https://coin-locker.net/shin-yokohama/) | — |
| 97 | 신요코하마 | shiori | 신요코하마 | [열기](https://coinlocker-shiori.com/shin-yokohama-station/) | — |
| 98 | 신요코하마 | guide | JR·요코하마지하철·소테쓰 신요코하마 | [열기](https://coinlocker.click/shinyokohama-station.php) | — |
| 99 | 오다와라 | miitsuketa | 오다와라 | [열기](https://coin-locker.net/odawara/) | — |
| 100 | 오다와라 | shiori | 오다와라 | [열기](https://coinlocker-shiori.com/odawara-station/) | — |
| 101 | 오다와라 | guide | JR·오다큐·하코네등산·이즈하코네 오다와라 | [열기](https://coinlocker.click/odawara-station.php) | — |
| 102 | 가마쿠라 | miitsuketa | 가마쿠라·주변 | [열기](https://coin-locker.net/kamakura/) | — |
| 103 | 가마쿠라 | shiori | 가마쿠라 | [열기](https://coinlocker-shiori.com/kamakura-station/) | — |
| 104 | 가마쿠라 | guide | JR 가마쿠라 중심·주변 | [열기](https://coinlocker.click/kamakura-station.php) | — |

## 인수와 다음 단계

- 3단계 최소 연결/역 일치/운영사 범위/정책 점검은 완료했다.
- **다음은4단계:** 44개 링크 보유 거점(일반역·복합역일대·공항일대)과 사이트별 범위/주의 처리 방식을 사용자와 확인하고 화면 후보를 제작·승인받는다.
- 다자이후는 초기 제공 보류 후보. 미확보36조합은 부재 확정이 아니다.
- 구현 전제: 고정3사이트 순서 유지, 존재하는 링크 모두 제공, 동일 사이트의 운영사별 복수 링크 허용, 범위 표시, 단순 외부 브라우저 이동, 복제/예약/빈자리 보장 없음.
- 5단계에서 앱 검색/지역/동명역/복수 링크/열기 실패 자동검사와 Android 실기기 사진·지도·번역·뒤로/앱 복귀를 별도로 수행한다.
- 앱 코드·빌드·버전·배포는 변경하지 않았다.

