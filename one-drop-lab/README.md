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

![조제대](../docs/screenshots/bench.png)

| 플레이 기록 | 설정 |
|---|---|
| ![플레이 기록](../docs/screenshots/playtest.png) | ![설정](../docs/screenshots/settings.png) |

## 조작

### 마당

- 방향키/WASD 또는 화면 왼쪽 아래 D-pad로 이동합니다.
- 손님을 누르거나 `만나기` 버튼으로 조제대에 들어갑니다.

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

## v0.2 기능

- 로컬 플레이 기록(JSONL)과 F2 기록 패널
- 첫 병/잔 온보딩, 8초 힌트 넛지
- 격자 마당과 슬라임 이동
- 글자 크기 3단계 (설정)
- 엔딩의 `도전: 4붓기`
- 한국어 로딩 스플래시

## 손님과 레벨

| 손님 | 목표 | 배우는 것 |
|---|---|---|
| 몽글 | 3/4컵 | 등치분수, 1/2 = 2/4 |
| 차곡 | 5/6컵 | 통분, 1/2 + 1/3 |
| 부풀이 | 1과 1/4컵 | 대분수, 5/4 |
| 노을 | 금빛 3/4 + 파란색 1/4 | 부분-전체와 보수 |
| 별이 | 3/4, 1/2, 1컵 | 제한된 재료의 배분 |

별 3개는 첫 시도에 최소 붓기로 성공하면 받습니다. 힌트는 별을 깎지 않고, `완벽한 한 방울` 도장만 사라집니다.

## 실행

```bash
GODOT="/Volumes/ External Drive 256G/Download-Ex/Godot.app/Contents/MacOS/Godot"
"$GODOT" --path one-drop-lab
```

Godot 에디터에서 `project.godot`을 열고 F5를 눌러도 됩니다.

## 웹 빌드와 배포

```bash
./one-drop-lab/tools/build_web.sh
python3 -m http.server 8080 --directory one-drop-lab/build/web
```

`http://localhost:8080`에서 확인합니다. GitHub Pages 배포는 다음 스크립트를 사용합니다.

```bash
./one-drop-lab/tools/deploy_pages.sh
```

`GODOT` 환경 변수로 Godot 실행 파일 경로를 바꿀 수 있습니다.

## 테스트

```bash
"$GODOT" --headless --path one-drop-lab --script "res://tests/test_fraction.gd"
"$GODOT" --headless --path one-drop-lab --script "res://tests/test_levels.gd"
```

- `test_fraction.gd`: 분수 덧셈, 비교, 기약분수, 대분수 표기
- `test_levels.gd`: 5개 레벨 데이터와 문서에 적힌 최적 조합 검증

## 구조

```
one-drop-lab/
├─ main.tscn / main.gd          # 화면 전환, 저장, 오버레이
├─ scripts/
│  ├─ fractions/fraction.gd     # 정수 기반 분수 연산
│  ├─ levels/levels.gd          # 5개 레벨 데이터
│  ├─ bench/bench_screen.gd     # 조제대 퍼즐
│  ├─ screens/                  # 타이틀, 마당
│  ├─ ui/                       # 비커, 병 카드, 결과, 설정, 모달
│  └─ save/game_state.gd        # 로컬 저장 (autoload)
├─ art/fonts/Pretendard-*.otf   # SIL OFL 1.1
├─ art/shaders/hue_shift.gdshader
├─ audio/                       # 직접 만든 CC0 톤
└─ tests/
```

## 라이선스 / 크레딧

- Godot RPG Demo 에셋: MIT (Godot Engine contributors)
- Pretendard: SIL OFL 1.1
- 음악/효과음: 프로젝트에서 직접 생성한 CC0 톤
- Godot Engine: MIT

학습 효과를 보장하지 않습니다. 수업·가정에서 즐겁게 플레이하는 것을 목표로 한 프로토타입입니다.
