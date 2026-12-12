# 디자인 스킬 선택 및 설치 기록

- 확인일: 2026-10-27
- 목적: 여러 스킬을 매번 함께 실행하지 않고, 작업에 맞는 주도 스킬 하나를 선택한다.
- 앱 UI/기능·버전·종속성은 이번 설치에서 변경하지 않았다.

## 선택 기준

스토어 홍보이미지 추가·개선은 먼저 [확정 A안 재사용 가이드](STORE_PROMOTION_IMAGE_GUIDE.md)를 읽는다. 새 스타일 탐색이 아니라 기존 승인 방향의 확장인지 구분하고, 앱 내부 UI 토큰과 섞지 않는다.

| 작업 | 주도 스킬 | 주의점 |
|---|---|---|
| 일반 UI 시각 구현 | frontend-design | 기존 디자인 시스템을 유지하는 기본값 |
| 기존 화면의 여백·글꼴·정렬·모달 정돈 또는 평가 | impeccable | refinement와 redesign을 구분하고 Android/native 참조를 선택 |
| 새 기능의 화면 구성 또는 Flutter UI 지침 조회 | ui-ux-pro-max | 실제 프로젝트의 Flutter 버전을 확인하고 `--stack flutter` 사용 |
| 서로 다른 시안 비교·전면 개편 탐색·HTML 프로토타입 | huashu-design | 시안 승인 뒤 Flutter 구현은 별도; HTML 검증은 실기기 검증이 아님 |

선택 이유를 사용자에게 먼저 알리고 해당 SKILL.md 전체와 필요한 참조만 읽는다. 새 디자인 방향을 정하는 경우와 이미 확정한 방향을 조금 수정하는 경우를 구분한다. 보조 스킬은 별도 문제를 해결할 때만 추가한다.

## 사용자 설치 위치 및 원본

| 스킬 | 설치 위치 | 원본 고정 커밋 |
|---|---|---|
| frontend-design | `C:/Users/yohan/.codex/skills/frontend-design` | 기존 설치를 그대로 보존 |
| huashu-design 3.0.0 | `C:/Users/yohan/.agents/skills/huashu-design` | `alchaincyf/huashu-design@4fc7bfdbd5ec3fa2d43ce7a6433de60976a5e4b1` |
| impeccable 4.8.0 | `C:/Users/yohan/.agents/skills/impeccable` | `pbakaus/impeccable@0468fc19467ef2407bb71c7f7dec6f2e47611a99` |
| ui-ux-pro-max | `C:/Users/yohan/.agents/skills/ui-ux-pro-max` | `nextlevelbuilder/ui-ux-pro-max-skill@28b3b8dee8c976df4fa3e94aed4e092ad43fcb03` |

skill-installer의 공식 `install-skill-from-github.py --method download`를 사용했다. Huashu는 루트 전체(assets/demos/references/scripts 포함), Impeccable은 `.agents/skills/impeccable`, UI UX Pro Max는 `.claude/skills/ui-ux-pro-max`의 데이터/스크립트/참조를 함께 설치했다. 자동 훅 설치 CLI는 실행하지 않았다.

UI UX Pro Max의 원본 예시에는 Claude 전용 `${CLAUDE_PLUGIN_ROOT}` 경로가 있어, 설치본 SKILL.md에 Codex의 실제 절대 경로로 해석하도록 작은 호환 안내를 추가했다. 데이터/검색 코드는 변경하지 않았다. 업그레이드할 때 이 안내와 전체 리소스 포함 여부를 재확인하고 기존 스킬을 무단 덮어쓰지 않는다.

## 실행 및 경계

- UI UX Pro Max: `python C:/Users/yohan/.agents/skills/ui-ux-pro-max/scripts/search.py "large fonts" --stack flutter --json`. 검색어에는 개인 데이터 대신 UI 개념을 넣는다. 미리보기 결과를 자동 저장하거나 기존 앱 테마를 대체하지 않는다.
- Impeccable: Windows에서는 설치 경로의 `scripts/impeccable.cmd` 사용. 공식 엔진0.1.18을 준비했고 원본 manifest의 Windows x64 SHA-256 `8f61e96b0c97001546a824d79b44f46b423b560f3eb1a0cc44a8695a1b395d9f`로 검증한다. `engine-probe`만 실행했으며 훅·컨텍스트 생성·doctor 수리·앱 수정은 하지 않았다. 엔진은 `C:/Users/yohan/.impeccable/bin/0.1.18/impeccable.exe`에 있다.
- Huashu: HTML 기반 시각 탐색용이다. 일반적인 새 방향은 시안 비교 후 사용자 선택을 기다린다. 기존 승인 방향 반복 수정/사용자 명시 생략은 원본의 예외 기준을 따른다. 브랜드 로고 수집 지침 때문에 승인된 카드 아이콘을 교체하지 않는다.
- Huashu의 `~/.huashu-design/` 취향/외관 기록과 클라우드 기능은 활성화하지 않았다. 공개 레퍼런스/폰트 다운로드는 별도 네트워크 요청일 수 있으며, 스킬 전체를 완전 오프라인이라고 표현하지 않는다.
- Huashu의 Python Playwright/Chromium·FFmpeg 및 PPTX/영상의 추가 의존성은 설치하지 않았다. 해당 기능을 실제 요청받았을 때 기존 제공 도구로 처리할 수 있는지 검토하고 필요한 것만 승인 범위에서 준비한다. 이번 검증은 실제 HTML 렌더/영상 내보내기까지 통과했다는 뜻이 아니다.
- 전면 개편 시 대표 화면 시안 → 방향 승인 → 새 공통 토큰/위젯 → 화면별 적용 → Android 라이트/다크·큰 글씨 검증 순으로 진행한다. 시각 규칙 교체 범위를 기록하고 NFC/해석/데이터/이동 흐름은 별도 승인 없이는 유지한다.

## 인식 및 검증

- 세 스킬 모두 공식 `quick_validate.py` 통과. 검증용 PyYAML6.0.3만 무시된 `.dart_tool/design-skill-check-deps`에 설치했으며 전역 Python 패키지는 바꾸지 않았다.
- 설치 원본389개/63개/73개 파일을 GitHub 고정 커밋의 blob 해시와 대조했다. Windows `.cmd`의 CRLF는 LF로 정규화해 비교했고 UI UX Pro Max의 호환 안내 추가만 제외하면 원본과 일치한다. Huashu의 리소스/데모를 포함해 단일 SKILL.md만 설치되는 문제는 없다. Impeccable·UI UX Pro Max의 루트 LICENSE도 별도 보존했다.
- 로컬 Codex `skills/list`에서 기존/신규4개 모두 user scope·enabled=true, loader 오류0개 확인. 모델 turn·외부 메시지·기존 앱 설정 변경은 없었다.
- 설치된 CLI0.120.0은 앱 설정의 `service_tier=default`를 읽지 못했다. 읽기 전용 검사 프로세스 인수에만 `-c service_tier="fast"`를 주어 검사했으며 `config.toml`은 수정하지 않았다. 모델은 실행하지 않았다.
- UI UX Pro Max 실제 Flutter 검색 결과3개, Huashu capability 조회, Impeccable engine-probe 통과. 취향 기록 디렉터리/프로젝트 훅은 생성되지 않았다.
- 새 스킬은 다음 대화 턴에서 사용한다. 목록에 보이지 않으면 Codex를 다시 열어 확인한다. 전면 디자인 개편은 아직 시작하지 않았다.

## 공식 출처

- [Codex 스킬 설치·인식](https://learn.chatgpt.com/docs/build-skills)
- [Huashu Design](https://github.com/alchaincyf/huashu-design)
- [Impeccable](https://github.com/pbakaus/impeccable)
- [UI UX Pro Max](https://github.com/nextlevelbuilder/ui-ux-pro-max-skill)
