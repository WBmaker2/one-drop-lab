# 한 방울 연구소 (One Drop Lab)

분수를 붓고 손님을 웃게 하는 작은 연금술 퍼즐 RPG.

- 플랫폼: PC 웹 / 태블릿 가로
- 엔진: Godot 4.8 (GL Compatibility)
- 언어: 한국어
- 기준: 초등 5학년 분수 (등치분수, 통분, 대분수 복습, 부분-전체, 배분)

## 플레이

브라우저에서 실행합니다: https://wbmaker2.github.io/one-drop-lab/

## 스크린샷

| 타이틀 | 마당 |
|---|---|
| ![타이틀](../docs/screenshots/title.png) | ![마당](../docs/screenshots/hub.png) |

| 마당 대화 | 조제대 |
|---|---|
| ![마당 대화](../docs/screenshots/dialogue.png) | ![조제대](../docs/screenshots/bench.png) |

| 보너스 7/12 | 결과 |
|---|---|
| ![보너스 7/12](../docs/screenshots/bonus.png) | ![결과](../docs/screenshots/results.png) |

| 축제 엔딩 | 플레이 기록 | 설정 |
|---|---|---|
| ![축제 엔딩](../docs/screenshots/ending.png) | ![플레이 기록](../docs/screenshots/playtest.png) | ![설정](../docs/screenshots/settings.png) |

## 조작

### 마당

- 방향키/WASD 또는 화면 왼쪽 아래 D-pad로 이동합니다.
- 손님을 누르면 인접 칸까지 걸어가 대화를 열고, `조제대로`를 누르면 조제대에 들어갑니다.
- `말 걸기` 버튼이나 `E`/`Space`/`Enter`로 가까운 손님과 이야기합니다.
- 잠긴 손님은 "아직 준비 중이에요"라고 알려 줍니다.
- 캠페인 클리어 후에는 `축제·도전`으로 엔딩과 보너스에 다시 들어갈 수 있습니다.

### 조제대

| 동작 | 마우스 / 터치 | 키보드 |
|---|---|---|
| 병 고르기 | 병 카드 누르기 | Tab으로 이동, Enter |
| 잔 고르기 | 잔 또는 잔 이름 버튼 누르기 | Tab + Enter |
| 붓기 | 잔 누르기 또는 `붓기` 버튼 | Tab + Enter |
| 힌트 | `힌트` 버튼 | H |
| 플레이 기록 | 설정의 `플레이 기록 보기` | F2 |
| 일시정지 | `일시정지` 버튼 | Esc |

- 병을 고르면 잔 위에 반투명 미리보기가 표시됩니다.
- 목표를 넘기면 그 시도는 끝나고, 정확한 넘침 양을 보여 줍니다.
- 실패해도 바로 다시 시도할 수 있습니다.

## v0.3 기능

- 손님에게 걸어가 대화한 뒤 조제대로 들어가는 마당
- 연못·덤불·바위 장애물과 BFS 자동 이동, 잠긴 손님 안내
- 플레이 기록 요약(첫 병/첫 붓기, 재시도, 힌트, 마당 이동)과 JSONL 파일 저장
- `느긋한 실험`(붓기 1회 추가), `조작 안내 다시 보기`
- 보너스 `도전: 7/12` (이슬)와 캠페인 별과 분리된 보너스 기록
- 캠페인 클리어 후 마당의 `축제·도전` 버튼
- 웹 빌드에서 불필요 리소스 제외 + Pretendard 서브셋 (전송 약 10.15MB)
- 한국어 로딩 스플래시와 gzip 로컬 서버

## 손님과 레벨

| 손님 | 목표 | 배우는 것 |
|---|---|---|
| 몽글 | 3/4컵 | 등치분수, 1/2 = 2/4 |
| 차곡 | 5/6컵 | 통분, 1/2 + 1/3 |
| 부풀이 | 1과 1/4컵 | 대분수, 5/4 |
| 노을 | 금빛 3/4 + 파란색 1/4 | 부분-전체와 보수 |
| 별이 | 3/4, 1/2, 1컵 | 제한된 재료의 배분 |

보너스 도전:

| 도전 | 목표 | 최적 | 대안 |
|---|---|---|---|
| 4붓기 | 별이의 세 잔 | 4붓기 | - |
| 이슬의 7/12 | 7/12컵 | 1/3 + 1/4 (2붓기) | 1/3 + 1/6 + 1/12 (3붓기) |

별 3개는 첫 시도에 최소 붓기로 성공하면 받습니다. 힌트는 별을 깎지 않고, `완벽한 한 방울` 도장만 사라집니다. 보너스 도전의 별은 캠페인 15별과 따로 저장됩니다.

## 실행

```bash
GODOT="/Volumes/ External Drive 256G/Download-Ex/Godot.app/Contents/MacOS/Godot"
"$GODOT" --path one-drop-lab
```

Godot 에디터에서 `project.godot`을 열고 F5를 눌러도 됩니다.

## 웹 빌드와 배포

```bash
./one-drop-lab/tools/build_web.sh
python3 one-drop-lab/tools/serve_web.py --port 8080
```

`http://localhost:8080`에서 확인합니다. `serve_web.py`는 gzip 전송을 흉내 냅니다.
`measure_web.sh`는 원본/gzip 크기를 표로 보여 줍니다.

폰트를 바꾸거나 새 문장을 추가해 글자가 빠지면:

```bash
./one-drop-lab/tools/subset_fonts.sh
```

원본 폰트는 `docs/fonts-original/`에 있고, 서브셋 폰트는 `art/fonts/`에 있습니다.
GitHub Pages 배포는 다음 스크립트를 사용합니다.

```bash
./one-drop-lab/tools/deploy_pages.sh
```

`GODOT` 환경 변수로 Godot 실행 파일 경로를 바꿀 수 있습니다.

## 테스트

```bash
"$GODOT" --headless --path one-drop-lab --script "res://tests/test_fraction.gd"
"$GODOT" --headless --path one-drop-lab --script "res://tests/test_levels.gd"
"$GODOT" --headless --path one-drop-lab --script "res://tests/test_hub_path.gd"
"$GODOT" --headless --path one-drop-lab --script "res://tests/test_font_coverage.gd"
```

- `test_fraction.gd`: 분수 덧셈, 비교, 기약분수, 대분수 표기
- `test_levels.gd`: 5개 캠페인 + 보너스 7/12의 두 해 검증
- `test_hub_path.gd`: BFS, 장애물, 5명 손님 도달 가능성
- `test_font_coverage.gd`: 서브셋 폰트의 글자 커버리지

## 구조

```
one-drop-lab/
├─ main.tscn / main.gd          # 화면 전환, 저장, 오버레이
├─ scripts/
│  ├─ fractions/fraction.gd     # 정수 기반 분수 연산
│  ├─ levels/levels.gd          # 캠페인 5개 + 보너스 7/12
│  ├─ bench/bench_screen.gd     # 조제대 퍼즐
│  ├─ screens/                  # 타이틀, 마당, hub_layout/hub_path
│  ├─ ui/                       # 비커, 병 카드, 결과, 설정, 모달
│  ├─ evidence.gd               # 로컬 JSONL 기록 (autoload)
│  └─ save/game_state.gd        # 로컬 저장 (autoload)
├─ art/fonts/Pretendard-*.otf   # SIL OFL 1.1 서브셋
├─ art/shaders/hue_shift.gdshader
├─ audio/                       # 직접 만든 CC0 톤
├─ tools/                       # 빌드, 측정, 폰트 서브셋, 로컬 서버
└─ tests/
```

## 라이선스 / 크레딧

- Godot RPG Demo 에셋: MIT (Godot Engine contributors)
- Pretendard: SIL OFL 1.1
- 음악/효과음: 프로젝트에서 직접 생성한 CC0 톤
- Godot Engine: MIT

학습 효과를 보장하지 않습니다. 수업·가정에서 즐겁게 플레이하는 것을 목표로 한 프로토타입입니다.
