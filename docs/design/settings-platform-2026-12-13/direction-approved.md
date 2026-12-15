# 설정 화면 선택 상태

앱 전체는 사용자가 선택한 플랫폼 A안이 기준이다. 이번 요청은 “이제 설정페이지도 현재 디자인에 맞게 개선해보고 싶은데 디자인 시안 3개정도 만들어줘!”였다.

설정 화면 A 테마 미리보기, B 언어 바로가기, C 한눈에 보는 목록을 제작했다. [비교판](design-demos/Settings-light.png)과 [조작 가능한 세 시안](design-demos/Settings.html)을 함께 확인할 수 있다.

사용자가 A안을 선호하며 보완한 결과를 다시 요청했다. [기존안과 개선안 비교](design-demos/Settings-A-comparison.png)와 [개선안의 라이트·다크 전체 목록](design-demos/Settings-A-themes.png), [조작 가능한 개선본](design-demos/Settings-A-refined.html)을 추가했다.

“그럼 너가 중앙모달을 괜찮은 디자인 하나 구상해서 또 예상디자인 만들어줘”라는 요청에 따라 개선 A안에서 한 가지 모달을 두 삭제 항목에 적용한 [조작형 예상도](design-demos/Settings-A-modal.html)를 만들었다. [라이트](design-demos/Settings-A-modal-light.png)와 [다크](design-demos/Settings-A-modal-dark.png)에서 두 경우를 나란히 비교할 수 있다.

## 2026-12-13 Flutter 적용

사용자가 Flutter 적용 범위를 확인한 뒤 “그럼 전부다 적용해줘”라고 요청해 개선 A안과 두 삭제 확인 창을 채택했다. 시스템·라이트·다크 열차 그림은 Flutter에서 직접 그리며, 제목 위치는 다른 세 탭과 동일하게 맞췄다. 언어 선택은 하단 시트로 유지한다. 현재 이용내역 지우기와 역 스탬프 전체 삭제에만 공통 중앙 확인 창을 사용한다. 앱 버전·업데이트 상태·이용내역 건수는 기존 앱에서 전달한 값을 사용한다.
