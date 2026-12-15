# 메인 헤더 재탐색 — 장식 없는3안

2026-11-02. 사용자 “그럼 디자인 후보3개 뽑아줘” 이후 **“A로하자” 승인에 따라 A 왼쪽 미니멀을 Flutter에 적용했다.** 후보 제작은 huashu-design, 승인안 구현은 ui-ux-pro-max를 사용했다. [승인](direction-approved.md) · [적용/검증](IMPLEMENTATION.md). 아래는 후보 탐색 당시 기록이다.

## 공통 spec / brand-spec

- 대상: 휴대폰 근거리의 홈/이용내역/도구/설정 상단. 차분한 Operate 화면. 페이지 이름을 꾸미기보다 본문을 빨리 보게 하는 구성이 목적이다.
- 사용자 원본4장과 기존 앱 AppColors·본문·흰 하단바를 재사용한다. 새 로고·사진·캐릭터·큰 아이콘 박스를 추가하지 않는다. 헤더의 불필요한 소개를 제거하되 C는 실제 스캔 상태 정보만 후보로 남긴다.
- 제목21px 이하/w700, 설명 있는 경우14px, 스캔 버튼48px. canvas #F6F9FC/ink #16232D/skyDark #0877AB/muted #657681/border #DCE6EC.
- 본문은 사용자2026-11-02 제공 스크린샷을 HTML에 내장해 상단만 잘라 보이는 확대 문맥이다. 전체 앱 화면/Flutter 실화면/실동작 구현을 의미하지 않는다. HTML 탭 전환·스캔 안내만 데모 상호작용한다. 카드 내역/IDm/개인정보를 새로 생성하거나 외부 전송하지 않는다.
- 기존 `main-headers-2026-11-02/build-demos.cjs`의 원본 내장/레이아웃/탭 코드를 재사용하고 별도 출력 폴더로 분리한다. 원래 후보/승인/앱 구현은 덮어쓰지 않는다.

## 방향 카드 6개

| 방향 | 근거와 구조 | form이 내용에서 나온 부분 | 선택 |
|---|---|---|---|
| A 왼쪽 미니멀 | 사용자 앱의 기존 왼쪽 읽기선 + 토스 공식 상단의 텍스트 우선 배치를 참고. 제목21, 한 줄 제목행/스캔만 유지 | 이름을 확인하면 바로 잔액/스캔/기능/설정으로 내려감 | 본안 |
| B 중앙 앱바 | 컴팩트한 내비게이션 헤더 해석. 제목20을 화면 중심에 두고 스캔은 오른쪽48 | 본문 중심축과 구분해 페이지 식별만 담당 | 본안 |
| C 상태 중심 | Google Wallet/Monzo의 콘텐츠 우선 + 스캔 앱 상태 정보의 필요성을 결합. 홈 이름18브랜드색·나머지21, 홈/내역에만 상태 | 스캔 전/후처럼 의미가 바뀌는 정보와 고정 소개를 구별 | 본안 |
| 우측 정렬 | 짧은 제목을 오른쪽으로 옮긴 탐색 | 한글 왼쪽 읽기선/기존 본문과 끊겨 제외 | 예비 |
| 구분선 | 제목 아래 얇은 선으로 본문 경계 표시 | 앱 자체 카드 경계가 이미 충분해 제외 | 예비 |
| 작은 컬러 제목 | 전체18/강조색 제목 | 페이지 제목의 위계가 약해 제외 | 예비 |

기존 하늘색 Android 앱 맥락을 우선해 무작위 스타일 전체 이식은 하지 않았다. 폰트를 크게 늘리거나 A/B/C를 단순 배색 변경으로 만들지 않는다. 출처는 참고 구조이며 타 브랜드 외형·로고 복제가 아니다.

## 실제 참조 / product-facts

바로 앞 연구에서 공식 이미지를 로컬로 받아 직접 확인한 자료:

- [토스 공식 Play](https://play.google.com/store/apps/details?id=viva.republica.toss&hl=ko), [Top 컴포넌트](https://tossmini-docs.toss.im/tds-mobile/components/top/). 로고/알림 후 자산 콘텐츠 및 유연한 텍스트 중심 상단.
- [Google Wallet 공식 Play](https://play.google.com/store/apps/details?id=com.google.android.apps.walletnfcrel). 작은 브랜드·액션 다음 카드 중심의 홍보 화면.
- [Monzo 공식 Play](https://play.google.com/store/apps/details?id=co.uk.getmondo&hl=en)와 [Apple2026-10-05 인터뷰 화면](https://developer-rno.apple.com/news/?id=1q3azf1j). 프로필/액션 후 카드·잔액·내역 중심.
- 참조 원본 `.private-backups/header-reference-research-2026-11-02/`. 홍보물/다른 OS 예시를 모든 최신 Android 설치본의 동일 UI라고 일반화하지 않는다. 우리 새 시안에 타사 로고는 표시하지 않는다.

## 산출물과 검증

- `.private-backups/main-headers-minimal-2026-11-02/`: 후보3개 각각4화면 HTML/PNG, comparison, thumbs.
- `node build-demos.cjs`, `node render-check.cjs`로 기존 Node Playwright/Chrome을 사용해 렌더/확인. Python Playwright 미설치 시 기존 Node 검사를 사용하며 새 설치·서버·클라우드·개인취향 기록 없음.
- 검사: 제목4개/장식아이콘0/소개문구0 또는상태2개/21이하폰트/이미지로드/흰하단바/넘침/탭/스캔48/안내닫기/콘솔.
- 결과는 DEVELOPMENT_STATUS/TEST_MATRIX에 기록. 앱에 반영하려면 이번 새 A/B/C 선택을 따로 받은 뒤 진행한다.
