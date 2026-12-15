# 시각 방향 대표컷 검증

- 상태: A/B/C 사용자 선택 전. 각2컷은 비교 시안이며 최종6개 기능의 업로드 세트가 아니다.
- 산출물: `.private-backups/store-redesign-2026-10-29/design-demos/dir-A/`, `dir-B/`, `dir-C/`의`balance.html/.png`, `map.html/.png`; 각 렌더 기록·180/360px미리보기. `direction-A.png`, `direction-B.png`, `direction-C.png`는 두 컷씩의 비교판이다. `three-directions.png`는 전체 비교, `six-candidates.png`는 예비3종을 포함한6개 초안이다.
- 방향별HTML은 제공 원본JPEG·실제 앱아이콘·Pretendard폰트를 base64로 자체 포함했다. 원본6장 복사본은 최초 스토어 제작본의 보관 파일을 사용한다. 외부에 실제 카드 기록을 보내지 않았다.
-1080×1920 실제 Chrome 렌더6장: Pretendard 로드true, JavaScript오류0, 텍스트 가로넘침0, 원본 전체 bounding rectangle이 캔버스 내부, 비균일 압축없음. 지도는 원본 상단 승차/하차 정보와 하단 지도·제공된Google로고를 동시에 유지한다.
- 부모 검증:6개 최종HTML의 JPEG내장 바이트가 원본과 동일함을 별도 비교하고 원본SHA-256·원본전체경계·uniformscale·글꼴·콘솔/넘침·PNG크기를 합산한 `design-demos/validation.json`을 남겼다. 전체3방향2컷 비교판을 직접 보았다.
- 로컬 브라우저 렌더러는 알려진 간단한 한글 컨트롤을 먼저 렌더하여 실행 가능성을 확인했고 실제 폰트는각문서의`document.fonts`로 검증했다. 임시 독립 프로필의 headlessChrome을 사용했고 사용자 브라우저 세션에 연결하지 않았으며 finally로 닫았다. HTTP(S)요청을 차단한 로컬 렌더라 원본/진단정보가 외부로 나가지 않는다.
- Huashu `design_lint.py check`6개/`compare`3개 명령은 실제 실행했지만 Python Playwright 미설치라는 명시적 skip을 반환했다. 명령종료0을 검사통과로 해석하지 않는다. 별도설치 없이 기존Node Playwright/Chrome실제렌더·직접시각검토로 관련 항목을 확인했다. 전역취향/ledger 저장·자동업데이트는 프로젝트 규칙에 따라 실행하지 않았다.
- 앱코드/설정/버전 변경없음, Flutter format/analyze/test/build는 새로 실행하지 않았다. 앱기능/실기기 검증/Play설치율실험과 이 시안 렌더 검증은 별개다.
- 다음단계: 사용자가A/B/C 또는 명시한 혼합방향을 고르면 `direction-approved.md`에 원문을 기록하고 나머지4개 기능 컷 및 최종 업로드용6장을 제작한다.
