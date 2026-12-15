# 전체역 코인락커 링크 조사 결과

확인일: 2026-11-03. 승인된 10개 도도부현·60행정구역의 원천1,936그룹과 관광지 접근역 추가35그룹, 합계 **1,971그룹 전부의 세사이트 조사 기록**을 완료했다. 일본 전국 모든 역을 조사했다는 뜻은 아니다.

## 결과

| 항목 | 결과 |
|---|---:|
| 원천그룹 | 1,971 / 1,971 |
| 사이트별 조사 조합 | 5,913 / 5,913 |
| 관련 기사 확보 조합 | 1,948 |
| 검색·검토 후 기사 미확보 조합 | 3,944 |
| 접근/본문범위/내용충돌 확인 보류 조합 | 21 |
| 하나 이상 관련 기사를 확보한 원천그룹 | 1,081 |
| 검증 링크를 확보하지 못한 원천그룹 | 890 |
| 확보한 고유 기사 URL | 1,934 |

조합은 ‘원천그룹 × 사이트’다. 기사 수·락커 수·최종 역 일대 수와 다르다. 한 기사가 복수 원천그룹을 다룰 수 있고 한 조합에 복수 기사가 있을 수 있다. **기사확보에는 해당 역 구내 락커 없음 안내와 인접시설 안내도 포함**되므로 시설 있음/최신 영업/공실 확인 수치로 사용하면 안 된다. 미확보도 기사 또는 시설 부재의 증명이 아니다.

## 검증과 자료 위치

- [진행표](FULL_SURVEY_PROGRESS.md)와 [집계JSON](survey-progress.json), 집계JSON의 모든 배치 파일을 조사 원본으로 사용한다.
- [기존 대장](full-survey-ledger.json)·[접근역 확장대장](approved-access-extension.json)에 원천별 세사이트 상태와 배치 참조를 동기화했다.
- 전체1,971 ID 고유성, 기존1,936 + 추가35, 슬롯5,913, 지역 합계, 상태합계, 확인일, 허용3호스트, 대장 상태를 대조: 누락ID0·추가ID0·대장불일치0·허용호스트위반0.
- 과거153 고유URL 중152를 배치에서 재사용하고, 도요타시 운영사충돌1URL은 원본 이력에 격리 보존했다. usable 과거URL 미반영0.
- [목차 감사](final-index-audit.json): 지역 목차 교차확인으로32조합 보강 및3조합 접근보류 추가. 앞선 종료감사에서는5조합과 요코하마 운영사별 기사 등을 보강했다.
- [구조 검증 스크립트](validate-full-survey.ps1)는 연구자료를 읽기만 하며 앱을 변경하지 않는다.

## 확인 한계 / 후속 작업과 구분

- 각 역별 세사이트 검색·명시적 후보 본문 대조를 수행했다. 검색엔진이 모든 게시물을 반환한다거나 사이트 목차의 모든 페이지를 전부 열람했다는 보장은 아니다. 도쿄 시오리 목차45개 중37개 조회 실패 이력은 [당시 감사](tokyo-index-audit.json)에 보존했다. 다른 지역도 모든 페이지네이션 완전 열람으로 표현하지 않는다.
- 접근확인/오류는 우회하지 않았고 아래21조합을 보류했다. 지도/사진만으로 알 수 있는 시설별 위치나 실제 현장 상태까지 검증한 것은 아니다.
- **1,971은 원천그룹 수**다. 같은 이름300m 기준 기본집계와 기존89자료행의 확정 검색경계를 보존했다. 나머지 별칭·환승통로를 전부 병합한 최종 검색용 일대 목록은 별도 후속 작업이다. 기존대장 hub_mapping pending1,836행을 임의로 확정하지 않았다. 신주쿠–신주쿠산초메 병합, 삿포로–오도리–스스키노 장거리망 분리 원칙도 그대로다.
- 앱의 기존44거점·104URL, 코드/UI/설정/버전/빌드/배포는 변경하지 않았다. 연구문서만 변경하여 Flutter 검사/빌드는 실행하지 않았다.

## 확인 보류 21조합

| 원천ID | 역명 | 사이트 | 보류 사유 |
|---|---|---|---|
| 003565 | 篠崎 | guide | 명시적 범위 기사 URL을 검색에서 확보했지만 웹 조회가 2회 시간초과. 기사/시설없음이 아님. 후속 브라우저 확인 필요: https://coinlocker.click/shinozaki-toei-subway-station.php |
| 003763 | 浜田山 | guide | 후보 URL의 조회에서 One moment, please 접근 확인 화면만 반환. 본문 미검증·제한 우회 안함. https://coinlocker.click/hamadayama-keio-station.php |
| 003785 | 東京 | guide | JR도쿄역 일반 기사 URL은 확보했으나 게이요선 별도 원천그룹 직접 안내 범위는 텍스트로 확인하지 못함. 이미지/지도 구역 대조 필요. https://coinlocker.click/tokyo-station.php |
| 006664 | 桃山台 | guide | 후보 URL에서 One moment, please 접근 확인 화면만 반환. 본문 검증 보류·제한 우회 안함. https://coinlocker.click/momoyamadai-kitaosaka-kyuko-station.php |
| 006772 | 豊津 | guide | 후보 URL에서 One moment, please 접근 확인 화면만 반환. 본문 검증 보류·제한 우회 안함. https://coinlocker.click/toyotsu-hankyu-station.php |
| 007014 | 千船 | guide | 접근 확인 화면 One moment, please만 반환. 본문 검증 보류·접근제한 우회 안함. https://coinlocker.click/chibune-hanshin-station.php |
| 007061 | 扇町 | guide | 접근 확인 화면 One moment, please만 반환. 본문 검증 보류·접근제한 우회 안함. https://coinlocker.click/ogimachi-osaka-subway-station.php |
| 007554 | 粉浜 | guide | https://coinlocker.click/kohama-nankai-station.php — One moment, please 접근검증 페이지; 본문확인보류 |
| 007690 | 新金岡 | guide | https://coinlocker.click/shinkanaoka-osaka-subway-station.php — One moment, please 접근검증 페이지; 본문확인보류 |
| 007707 | 石津川 | guide | 공개목차 클릭 재시도에서 실주소 확인, 접근확인 화면으로 본문 미검증·우회하지 않음. https://coinlocker.click/ishizugawa-nankai-station.php |
| 005338 | 庄内通 | guide | https://coinlocker.click/shonaidori-nagoya-subway-station.php — One moment, please 접근검증 페이지; 본문검토보류 |
| 005426 | 本陣 | guide | https://coinlocker.click/honjin-nagoya-subway-station.php — One moment, please 접근검증 페이지; 본문검토보류 |
| 005528 | 荒畑 | guide | https://coinlocker.click/arahata-nagoya-subway-station.php — One moment, please 접근검증 페이지; 본문검토보류 |
| 005640 | 堀田 | guide | https://coinlocker.click/horita-nagoya-subway-station.php — One moment, please 접근검증 페이지; 본문검토보류 |
| 005691 | 鳴子北 | guide | https://coinlocker.click/narukokita-nagoya-subway-station.php — 웹조회오류 재확인후 본문검토보류 |
| 005733 | 豊田市 | miitsuketa | https://coin-locker.net/toyotashi/ — 제목/운영사 설명 충돌; 기존 격리 유지, 시설 범위 미확정 |
| 008696 | 香春口三萩野 | guide | 접근확인 화면. 공개목차에서 실주소 확인, 본문 미검증·우회하지 않음. https://coinlocker.click/kawaraguchimihagino-kitakyusyumonorail-station.php |
| 008786 | 徳力嵐山口 | guide | 공개목차 클릭 재시도에서 실주소 확인, Cache miss로 본문 조회불가. https://coinlocker.click/tokurikiarashiyamaguchi-kitakyusyumonorail-station.php |
| 009100 | 茶山 | guide | https://coinlocker.click/chayama-fukuoka-subway-station.php — One moment, please 접근검증 페이지; 본문검토보류 |
| 009186 | 野芥 | guide | https://coinlocker.click/noke-fukuoka-subway-station.php — 웹조회오류 재확인후 본문검토보류 |
| 000307 | 自衛隊前 | shiori | https://coinlocker-shiori.com/jieitaimae-station/ — 웹조회오류 재확인후 본문검토보류 |

