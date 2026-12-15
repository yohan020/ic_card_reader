---
name: Contactless B Soft Layer — scoped list
description: 승인된 컨택리스 목록의 관찰된 시각 규칙; 앱 전역 정체성 규격이 아님
colors:
  accent-light: "#0877AB"
  accent-dark: "#66C8F2"
  company-accent-light: "#075F88"
  selected-region-light: "#E1F4FD"
  selected-region-dark: "#1A3D4E"
  canvas-light: "#F1F6FA"
  canvas-dark: "#10171C"
  header-light: "#ECF6FC"
  header-dark: "#142630"
  card-light: "#FFFFFF"
  card-dark: "#182229"
  expanded-light: "#DDEFFB"
  expanded-dark: "#1A3D4E"
  muted-light: "#526570"
  muted-dark: "#B5C6CF"
  separator-light: "#EDF2F5"
  separator-dark: "#2D3B43"
  supported-light: "#17623F"
  supported-dark: "#91D9B0"
  partial-light: "#8A4D05"
  partial-dark: "#FFD09A"
typography:
  company-title:
    fontSize: "15px"
    fontWeight: 700
  route-body:
    fontSize: "14px"
    fontWeight: 500
    lineHeight: 1.55
  region-selected:
    fontSize: "14px"
    fontWeight: 700
  region-unselected:
    fontSize: "14px"
    fontWeight: 500
  compact-status:
    fontSize: "12px"
    fontWeight: 600
rounded:
  company: "14px"
  search: "13px"
  region: "10px"
  compact-status: "6px"
  count: "5px"
spacing:
  inline: "6px"
  company-gap: "10px"
  content-inline: "12px"
components:
  company-collapsed-light:
    backgroundColor: "{colors.card-light}"
    rounded: "{rounded.company}"
    padding: "15px 12px"
  company-collapsed-dark:
    backgroundColor: "{colors.card-dark}"
    rounded: "{rounded.company}"
    padding: "15px 12px"
  region-selected-light:
    backgroundColor: "{colors.selected-region-light}"
    textColor: "{colors.accent-light}"
    rounded: "{rounded.region}"
    padding: "12px 3px"
  region-selected-dark:
    backgroundColor: "{colors.selected-region-dark}"
    textColor: "{colors.accent-dark}"
    rounded: "{rounded.region}"
    padding: "12px 3px"
---

# Design System: Contactless B Soft Layer — scoped list

## Overview

**Creative North Star: "B 소프트 레이어"**

2026-11-01 사용자가 선택한 [승인 방향](direction-approved.md)의 Flutter 구현을 기록한다. 왼쪽 지역 인덱스와 오른쪽 회사 목록을 부드러운 명도 차이로 구분하고, 펼친 회사의 연한 하늘색 헤더 아래에 노선 행이 한 카드처럼 이어진다. 새 앱 전역 시각 체계를 정의하거나 기존 공통 테마를 교체하지 않는다.

관찰 근거는 `lib/src/features/contactless/presentation/contactless_page.dart`의 `ContactlessPage`, `_ListColors`, `_CompanyHeading`, `_RouteRow`, `ContactlessBadge`이며, 공유 색·글꼴 상속은 `lib/src/core/design/app_theme.dart`의 `AppColors`와 `AppTheme`를 따른다. 전자는 목록 로컬값, 후자는 변경하지 않은 상속값이다. 프런트매터의 px는 이 Flutter 화면의 논리 픽셀 값이며 물리 픽셀·고정 텍스트 크기를 의미하지 않는다.

**Key Characteristics:**

- 기존 하늘색 강조색과 라이트/다크의 동등한 정보 계층.
- 외곽선·그림자 없는 회사 카드와 낮은 대비의 내부 구분선.
- 좁은 폭과 큰 글씨에서 줄바꿈·세로 재배치로 정보를 보존하는 목록.

## Colors

### Primary

프런트매터의 `accent-*`는 공유 `AppColors.accent`, `selected-region-*`는 `AppColors.softSurface`에서 온다. 선택 지역·검색 포커스에는 이 기존 앱 하늘색을 사용한다. 펼친 회사명과 건수는 라이트에서 대비를 확보한 더 짙은 로컬 `company-accent-light`, 다크에서는 공유 `accent-dark`를 사용한다. `expanded-*`는 목록 로컬의 펼침 헤더 배경이며 선택 지역 배경과 별개 역할이다.

### Secondary

`supported-*`와 `partial-*`는 기존 `ContactlessBadge`의 지원/일부 지원 텍스트다. 배지 바탕은 해당 텍스트색의 10% 알파이며, 상태는 색만이 아니라 기존 `line.label`로도 표시한다. 압축 목록의 다른 상태는 라이트에서 `muted-light`로 대비를 확보한다. 다크와 상세 비압축 배지는 공유 `AppColors.mutedText`를 유지한다.

### Neutral

`canvas-*`, `header-*`, `card-*`, `muted-*`, `separator-*`는 `_ListColors`의 동명 역할을 그대로 옮긴 것이다. 제목·노선의 일반 글자는 로컬 고정색 대신 공통 텍스트 테마를 상속한다. 하단 자료 기준/출처도 목록 로컬 `muted-*`를 사용해 캔버스 위 가독성을 확보한다.

**The Scoped Sky Rule.** 이 값은 컨택리스 목록에만 적용한다. 다른 화면의 배경·카드·색 규칙을 이 목록 기준으로 덮어쓰지 않는다.

## Typography

**Body Font:** Flutter `ThemeData`의 기존 플랫폼 글꼴 상속. 앱 테마와 목록에는 별도 `fontFamily` 지정이 없다. 위젯 렌더 미리보기에서 사용한 맑은 고딕은 검증 보조일 뿐 앱 글꼴 토큰이 아니다.

### Hierarchy

- 회사명은 `company-title`, 노선명은 `route-body`, 지역은 선택 상태에 따른 프런트매터 역할을 따른다.
- 목록 소제목 `회사별 노선`은 작은 굵은 제목(13sp, w700), 검색 입력은 일반 본문(15sp), 회사 건수는 작은 일반 글자(12sp)다.
- 상태는 `compact-status`, 자료 기준/출처는 작은 보조 글자(12sp, 줄높이 1.6)다.
- 앱바 제목은 변경하지 않은 공통 `AppTheme.appBarTheme` 상속(20sp, w800, 자간 -0.4)이다. 이 화면의 회사명 규격이나 새 제목 기본값으로 승격하지 않는다.

**The Content Before Compression Rule.** 회사명·노선명·배지 문구를 임의 축소하거나 한 줄 말줄임으로 교체하지 않는다. 가용 폭과 실제 텍스트 배율에 따라 아래 Layout의 세로 재배치를 사용한다.

## Layout

검색은 앱바 아래에 고정되며 외부 패딩은 좌/상/우/하 (18/4/18/18dp), 입력 내부 패딩은 가로/세로 (14/14dp)다. 그 아래 왼쪽 레일(76dp)과 오른쪽 목록은 각각의 스크롤 컨트롤러를 갖는다. 레일 패딩은 좌/상/우/하 (6/12/6/16dp), 지역 버튼 간격은 (8dp), 오른쪽 목록 패딩은 (12/16/12/28dp)다.

회사 헤더는 최소 높이(65dp), 내부 패딩 가로/세로(12/15dp)다. 노선 행은 최소 높이(55dp), 내부 패딩(12/13dp)다. 헤더의 내부 `LayoutBuilder` 가용 폭이 (180dp 미만)이거나 `textScaler.scale(15) > 21`이면 건수를 회사명 아래로 보낸다. 노선의 내부 가용 폭이 (225dp 미만)이거나 `textScaler.scale(14) > 19`이면 상태 배지를 노선명 아래로 보낸다. 둘 모두 세로 간격은 `inline`이며, 화면 전체 폭 기준의 미디어 쿼리가 아니다.

지역 버튼은 최소 크기(48×49dp)와 자연스러운 텍스트 줄바꿈을 유지한다. 오른쪽 노선의 가로 배지 배치에만 최대 폭(110dp)이 적용된다. 세로 배치에서는 고정 행 높이를 강제하지 않으며 이름·건수·상태가 늘어나도 내용 높이가 커질 수 있다. 카드 사이 간격은 `company-gap`, 목록 소제목 아래 간격은 `content-inline`, 출처 위 간격은 (20dp)다.

## Elevation & Depth

회사 헤더와 노선 행의 Card는 elevation 0, 투명 surface tint, 외곽 BorderSide 없음이다. 그림자는 추가하지 않는다. 깊이는 목록 캔버스·카드·펼친 헤더의 색면 차이로 만들고, 노선 사이에만 낮은 대비의 1dp 상단 구분선을 둔다. 일반 앱 공통 Card의 테두리 규칙을 바꾸는 결정은 아니다. 터치 피드백은 기존 테마의 `InkRipple`과 `InkWell`/`TextButton` 동작을 상속하며 새 모션은 정의하지 않는다.

## Shapes

접힌 회사 카드는 `company` 반경의 네 모서리를 갖는다. 펼치면 헤더는 위 모서리만, 마지막 노선 행은 아래 모서리만 같은 반경을 갖고 중간 행은 직각으로 이어진다. 각 Card는 anti-alias clipping을 사용한다. 검색은 `search`, 선택 지역은 `region`, 압축 상태 배지는 `compact-status`, 건수 표식은 `count` 반경이다. 왼쪽 레일은 우상단만 둥근 형태(17dp)다.

## Components

### Navigation

지역 레일은 선택 상태에 하늘색 바탕·강조 글자와 w700을 사용하고 비선택은 투명 바탕·보조색과 w500을 사용한다. 선택 상태는 `Semantics.selected`로도 제공한다. 회사 헤더는 펼침/접힘 화살표(18dp)와 `Semantics.expanded`를 갖고, 노선 행은 같은 크기의 오른쪽 화살표로 기존 상세 이동을 나타낸다. 화살표 자체는 `ExcludeSemantics`로 중복 읽기를 방지한다. 검색·선택·펼침·복귀의 기존 동작은 이 문서가 재정의하지 않는다.

### Cards / Containers

**The Joined Surface Rule.** 펼친 회사는 시각적으로 하나의 카드처럼 이어지지만 헤더와 노선은 각각 별도 Card/목록 항목이다. `ListView.builder`가 행을 개별 생성하도록 유지하며, 단일 거대 Column/Card로 합치지 않는다. 접힌 회사와 마지막 노선 아래에만 회사 간 간격을 둔다.

### Chips

건수 표식은 화면에 `n개`, 접근성 이름에는 `n개 노선`을 표시한다. 패딩은 가로/세로(5/2dp)이며 접힘 상태는 canvas 바탕, 펼침 상태는 card 바탕의 65% 알파다. 목록 상태 배지는 가로/세로(6/3dp) 패딩을 사용한다. 상세용 비압축 배지의 기존 값이나 화면은 이번 목록 규칙으로 교체하지 않는다.

### Inputs / Fields

검색 입력은 카드색 바탕에 기본 테두리가 없으며, 포커스 때만 기존 accent의 윤곽선(2dp)을 표시한다. 왼쪽 검색 아이콘과 조건부 검색 지우기 버튼·툴팁을 유지한다. 에러/로딩/검색 결과 없음 상태와 재시도 버튼은 기존 동작·공통 위젯을 유지하며 별도 새 컴포넌트 체계로 추출하지 않는다.

## Do's and Don'ts

### Do:

- **Do** 라이트/다크에서 카드 경계·회사 펼침·지역 선택의 같은 계층을 유지한다.
- **Do** 작은 폭·큰 글씨에서 건수와 상태 배지를 아래로 재배치하고 실제 글자 배율을 존중한다.
- **Do** 회사 기본 접힘·검색/지역·검색 해제 시 수동 펼침 복원·상세 이동·안내 모달을 보존한다.

### Don't:

- **Don't** 목록 전용 경계선 없음 규칙을 앱 전역 카드로 확대하거나 기존 하늘색 체계를 교체한다.
- **Don't** 이어진 카드의 외관을 이유로 지연 행 생성을 제거하거나 문구를 잘라 맞춘다.
- **Don't** HTML 시안 또는 Flutter 위젯 렌더 검증을 실제 Android 기기·에뮬레이터 검증으로 표현한다.
- **Don't** 로컬 프리뷰용 글꼴, 미확정 디자인 드리프트, 미승인 전역 규칙을 정식 앱 토큰으로 기록한다.
