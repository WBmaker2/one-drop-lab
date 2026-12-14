# 구현 노트 — 한 방울 연구소 v0.3

> 설계 문서(`GAME_DESIGN.md`)를 바탕으로 만든 플레이 버전입니다.
> 설계와 구현이 다른 부분은 이 문서에 정직하게 적습니다.
> 5인 플레이테스트는 실제 참가자가 필요해 아직 하지 않았습니다.

---

## 0. v0.3 추가

- **마당 대화**: 손님 탭 → 인접 칸까지 자동 이동 → 대화 패널 → `조제대로`.
- **장애물과 경로**: 연못·덤불·바위, `HubPath` BFS, 5명 손님 도달 가능성 테스트.
- **키보드**: `E`/`Space`/`Enter` 말 걸기, `Esc` 대화 닫기, 기존 방향키/WASD 유지.
- **잠긴 손님**: "아직 준비 중이에요. OO 님을 먼저 만나 주세요." 안내.
- **플레이 기록**: 레벨별 첫 병/첫 붓기 시간, 재시도, 힌트 깊이, 마당 탭/자동 이동/대화 횟수 요약.
- **기록 내보내기**: 웹은 JSONL 다운로드, 데스크톱은 `user://` 저장. 요약 복사 추가.
- **느긋한 실험**: 붓기 1회 추가. 도전/보너스에는 적용하지 않음.
- **조작 안내 다시 보기**: 다음 조제대에서 온보딩을 다시 표시.
- **보너스 7/12**: 새 손님 `이슬`, 목표 7/12, 최적 2붓기(1/3 + 1/4), 대안 3붓기(1/3 + 1/6 + 1/12).
- **보너스 기록 분리**: `four_pours`와 `bonus_7_12`를 캠페인 별과 별도 저장.
- **축제·도전 버튼**: 캠페인 클리어 후 마당에서 엔딩/보너스에 다시 진입.
- **웹 다이어트**: 사용하지 않는 데모 리소스·개발 도구 제외, Pretendard 사용 글자 서브셋.
- **웹 측정 도구**: `tools/measure_web.sh`, `tools/serve_web.py`(gzip).

---

## 1. 현재 상태

- Godot 4.8 프로젝트: `one-drop-lab/`
- 플랫폼: PC 웹 / 태블릿 가로
- 플레이 언어: 한국어
- 캠페인 5개 레벨 + 보너스 도전 2개(`4붓기`, `이슬의 7/12`)
- 타이틀 → 마당 → 손님 대화 → 조제대 → 결과 → 다음 손님 → 축제 엔딩 흐름 동작
- 로컬 저장, 설정, 손님 카드, 업데이트 내역, 일시정지 동작
- 웹 빌드와 GitHub Pages 배포
- 자동 테스트: 분수, 레벨/보너스, 마당 경로, 폰트 커버리지
- 웹 전송 크기(gzip): 약 **10.15MB** (wasm 9.08MB + pck 0.81MB + js 0.07MB)

## 2. 구현된 것

### 게임 흐름

- 타이틀: 새로 시작 / 이어하기 / 설정 / 만든 사람 / 업데이트 내역
- 마당: 12×6 잔디, 장애물, 5명 손님, 다음 손님 금빛 표시, 잠긴 손님 안내
- 마당 상호작용: 손님 탭/`말 걸기` → 자동 이동 → 대화 → `조제대로`
- 캠페인 클리어 후 마당 상단 `축제·도전` → 엔딩
- 조제대: 병 고르기 → 잔 고르기 → 붓기 → 판정
- 결과: 별 1~3개, 사용한 붓기, 최소 붓기, 다시 하기, 다음 손님
- 엔딩: 다섯 손님과 모은 별, `한 방울 명인`, 보너스 도전 2개

### 학습·퍼즐

- 정수 기반 `Fraction` 연산 (float 비교 없음)
- 등치분수, 통분, 대분수, 두 색 비율, 세 잔 배분
- 보너스 전이: 7/12 = 1/3 + 1/4, 대안 1/3 + 1/6 + 1/12
- 넘침/모자람을 정확한 분수로 표시
- 최소 붓기 기준 별 3개
- 힌트 3단계 + 일반 안내, 힌트는 별에 영향 없음
- `완벽한 한 방울` 도장 (첫 시도 + 최소 붓기 + 힌트 없음)
- 다시 시작 시 새 시도로 기록

### 마당·접근성

- 12×6 격자, BFS 자동 이동, 장애물 5칸, 손님 5칸
- 손님 직접 탭 접근성 경로 유지, `말 걸기`/키보드 병행
- 터치 D-pad와 키보드 이동, 이동/대화 중 입력 잠금
- 1280×720 기준, 1024×768 확인
- 태블릿 세로 화면 회전 안내
- 56px 기본 버튼 높이
- 키보드 Tab/Enter 병·잔·버튼 조작
- H 힌트, Esc 일시정지/대화 닫기, F2 플레이 기록
- 음악/효과음 토글, 움직임 줄이기, 글자 크기 3단계
- `느긋한 실험`(붓기 1회 추가), `조작 안내 다시 보기`
- 색 + 이름 + 무늬/라벨, 한국어 폰트 Pretendard 서브셋

### 플레이 기록

- `Evidence` autoload: `user://evidence.jsonl`
- 이벤트: `session_start`, `hub_enter`, `guest_tapped`, `guest_locked_tapped`,
  `guest_approach`, `dialogue_open`, `dialogue_close`, `bench_enter`,
  `level_ready`, `level_start`, `first_decision`, `first_pour`, `pour`,
  `hint`, `hint_nudge`, `retry`, `retry_nudge`, `level_fail`, `level_clear`,
  `bonus_start`, `bonus_clear`, `transfer_success`, `lenient_pour_added`,
  `tutorial_start`, `tutorial_step`, `tutorial_done`, `tutorial_reset`,
  `setting_toggle`, `text_scale_changed`, `level_abandon`
- 요약: 레벨별 첫 병/첫 붓기, 붓기, 힌트, 재시도, 실패, 클리어 별
- 요약: 마당 입장/손님 탭/잠김 탭/자동 이동/대화/조제대
- 요약: 온보딩/넛지/느긋한 실험
- 내보내기: 웹 JSONL 다운로드, 데스크톱 파일 저장, 클립보드 전체/요약 복사
- 네트워크 전송 없음, 기기에만 저장

### 웹 로딩

- 부팅 스플래시 + 한국어 로딩 안내 + `lang="ko"`
- 사용하지 않는 데모 리소스, 테스트, 에디터 도구를 빌드에서 제외
- Pretendard Regular/Bold를 게임과 문서에 나온 글자만 서브셋
  - 원본: `docs/fonts-original/`
  - 재생성: `one-drop-lab/tools/subset_fonts.sh`
- 빌드는 깨끗한 임시 복사본에서 수행해 Godot AI 플러그인을 PCK에 넣지 않음
- `tools/measure_web.sh`로 원본/gzip 전송 크기 확인
- `tools/serve_web.py`로 gzip 전송 로컬 테스트

---

## 3. 설계와 다른 점

| 설계 | 구현 v0.3 | 이유 |
|---|---|---|
| 격자 마당을 걷고 손님에게 말 걸기 | BFS 자동 이동 + 대화 패널 + 직접 탭 | 손님이 문/복도 없이 마당에 서 있어 단순 BFS로 충분 |
| 마당 장애물/문/경로 퍼즐 | 연못·덤불·바위 5칸, 도달 가능성만 보장 | 첫 버전에서 길 찾기 스트레스를 주지 않으려고 최소 장애물만 사용 |
| 손님 5명 캠페인 | 5명 캠페인 + 보너스 손님 이슬 | 캠페인 별 15개 계산을 깨지 않고 전이 과제를 추가 |
| 4붓기 도전을 캠페인과 분리 | `four_pours` 별도 저장으로 수정 | v0.2에서 5레벨 별을 덮어쓸 수 있던 문제 해결 |
| 글자 크기 3단계 | 기본/크게/아주 크게, 설정 2열 + 전체 폭 버튼 | 항목이 늘어 1024×768에서도 잘리지 않게 재배치 |
| 터치 버튼은 터치 감지 시 표시 | D-pad 항상 표시 | 태블릿/마우스 모두에서 발견하기 쉽게 유지 |
| 웹 빌드 15MB 이하 | 전송 약 10.15MB (원본 31.85MB) | wasm 9.08MB는 Godot 4.8 엔진 자체 크기. PCK/폰트/도구를 줄임 |
| 증거 로그는 개발 빌드에서만 | 모든 빌드에서 로컬 기록 | 플레이테스트 도구가 배포 빌드에도 필요. 네트워크 전송은 없음 |
| 그림자/파티클 등 세부 연출 | 정적 그림자 + 간단한 트윈 | 작은 화면에서 읽기 쉬운 쪽 우선 |

---

## 4. 테스트

```bash
GODOT="/Volumes/ External Drive 256G/Download-Ex/Godot.app/Contents/MacOS/Godot"
"$GODOT" --headless --path one-drop-lab --script "res://tests/test_fraction.gd"
"$GODOT" --headless --path one-drop-lab --script "res://tests/test_levels.gd"
"$GODOT" --headless --path one-drop-lab --script "res://tests/test_hub_path.gd"
"$GODOT" --headless --path one-drop-lab --script "res://tests/test_font_coverage.gd"
```

- `FRACTION_TESTS_OK`
- `LEVEL_TESTS_OK` — 캠페인 5개 + 보너스 7/12의 두 해 검증
- `HUB_PATH_TESTS_OK` — BFS, 장애물, 5명 손님 도달 가능성
- `FONT_COVERAGE_OK` — 서브셋 폰트가 스크립트/프로젝트 문자열의 모든 글자를 포함

수동 QA(v0.3, 2026-12-14):

- 타이틀 → 마당 → 몽글 탭 → 자동 이동 → 대화 → 조제대로 → 레벨 1 성공
- 마당 장애물/연못/잠긴 손님 안내, `말 걸기`, `E`/`Space`, `Esc`
- 설정: 느긋한 실험(붓기 4번), 조작 안내 다시 보기, 글자 크기 아주 크게
- 플레이 기록: 요약/전체 복사/요약 복사/파일 저장
- 엔딩 → 도전 7/12(2붓기 3별) → 축제로 → 도전 4붓기(4붓기 3별)
- 4붓기 도전 후 캠페인 5레벨 별이 덮어쓰이지 않음
- 1024×768/1280×720, 웹 로딩/타이틀/마당/대화/조제대/결과, 웹 기록 다운로드
- Godot AI 런타임 QA와 ego-browser 웹 QA 스크린샷 확인

## 5. 빌드와 배포

```bash
./one-drop-lab/tools/build_web.sh
python3 one-drop-lab/tools/serve_web.py --port 8080
./one-drop-lab/tools/measure_web.sh
```

- `build_web.sh`는 `.godot`, `build`, `addons`를 뺀 임시 복사본에서 빌드합니다.
  - Godot AI 런타임 도우미 autoload를 임시로 제거해 웹 PCK에 개발 도구가 들어가지 않게 합니다.
  - 실제 프로젝트 파일과 열린 에디터는 건드리지 않습니다.
- `measure_web.sh` 결과(v0.3):
  - 원본 합계: 31.85MB
  - gzip 전송 합계: 10.15MB
  - wasm 9.08MB, pck 0.81MB, js 0.07MB
  - 15MB 전송 예산 통과
- `serve_web.py`는 로컬에서 gzip `Content-Encoding`을 붙여 실제 전송과 비슷하게 테스트합니다.
- GitHub Pages: `build/web` 내용을 `gh-pages` 브랜치에 올림
- 플레이 URL: https://wbmaker2.github.io/one-drop-lab/
- 빌드에 비밀 키 없음. 서버·계정·개인정보 수집 없음.

### 폰트 서브셋 갱신

새 문장을 추가해 폰트에 없는 글자가 생기면:

```bash
./one-drop-lab/tools/subset_fonts.sh
```

`FONT_COVERAGE_OK` 테스트가 실패하면 이 스크립트를 다시 실행합니다.
원본 폰트는 `docs/fonts-original/`에 있습니다.

## 6. Godot AI MCP

- 편집 중 Godot AI 플러그인(4.5.3)을 `one-drop-lab/addons/godot_ai`에 설치
- OpenCode v2 설정: `mcp.servers.godot-ai` (올바른 구조)
- 에디터에서 프로젝트를 열면 MCP 서버가 8000/9500 포트에 시작
- 게임 실행, 런타임 UI 검사, `game_eval`, 스크린샷으로 QA
- **웹 빌드에는 포함하지 않습니다.** `build_web.sh`가 임시 복사본에서 autoload를 제거합니다.

## 7. 다음 단계

1. **3~5인 실제 플레이테스트** — `docs/PLAYTEST.md`로 실시하고 결과를 `PLAYTEST_RESULTS.md`에 기록
2. 플레이테스트 결과에 따른 온보딩/힌트/마당 안내 조정
3. 교실용 기록 내보내기/교사용 요약 (선택)
4. 플레이테스트에서 "더 원한다"는 증거가 나오면 전이 레벨 추가
5. 학교 와이파이에서 첫 화면이 5초를 넘으면 Cloudflare/itch 미러 검토
6. 새 문장 추가 시 폰트 서브셋 재실행 + 커버리지 테스트

5인 플레이테스트는 실제 사람이 필요합니다. 이번 작업은 도구·스크립트·자가 QA까지입니다.
학습 효과의 인과 주장은 하지 않습니다.
