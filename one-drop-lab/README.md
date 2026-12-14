# 한 방울 연구소 (One Drop Lab)

분수를 붓고 손님을 웃게 하는 작은 연금술 퍼즐 RPG.

- 플랫폼: PC 웹 / 태블릿 가로
- 엔진: Godot 4.8 (GL Compatibility)
- 언어: 한국어
- 기준: 초등 5학년 분수 (등치분수, 통분, 대분수 복습, 부분-전체, 배분)

## 플레이

브라우저에서 실행합니다: https://wbmaker2.github.io/one-drop-lab/

## 스크린샷

| 타이틀 | 1장 마당 | 2장 마당 |
|---|---|---|
| ![타이틀](../docs/screenshots/title.png) | ![1장 마당](../docs/screenshots/hub.png) | ![2장 마당](../docs/screenshots/hub_ch2.png) |

| 2장 대화 | 6/8 조제대 | 0.6 조제대 |
|---|---|---|
| ![2장 대화](../docs/screenshots/dialogue.png) | ![6/8 조제대](../docs/screenshots/bench_ch2_06.png) | ![0.6 조제대](../docs/screenshots/bench_ch2_07.png) |

| 두 잔 조제대 | 2장 엔딩 | 2장 손님 카드 |
|---|---|---|
| ![두 잔 조제대](../docs/screenshots/bench_ch2_08.png) | ![2장 엔딩](../docs/screenshots/ending_ch2.png) | ![2장 손님 카드](../docs/screenshots/album_ch2.png) |

| 2장 도전: 0.6 | 2장 도전: 세 번의 한 잔 | 2장 결과 |
|---|---|---|
| ![2장 도전: 0.6](../docs/screenshots/challenge_ch2.png) | ![2장 도전: 세 번의 한 잔](../docs/screenshots/challenge_ch2_c2.png) | ![2장 결과](../docs/screenshots/results_ch2.png) |

| 1장 엔딩 | 플레이 기록 | 설정 |
|---|---|---|
| ![1장 엔딩](../docs/screenshots/ending.png) | ![플레이 기록](../docs/screenshots/playtest.png) | ![설정](../docs/screenshots/settings.png) |

## 조작

### 마당

- 방향키/WASD 또는 화면 왼쪽 아래 D-pad로 이동합니다.
- 손님을 누르면 인접 칸까지 걸어가 대화를 열고, `조제대로`를 누르면 조제대에 들어갑니다.
- `말 걸기` 버튼이나 `E`/`Space`/`Enter`로 가까운 손님과 이야기합니다.
- 잠긴 손님은 "아직 준비 중이에요"라고 알려 줍니다.
- 마당 상단 `1장`/`2장` 탭으로 장을 오갈 수 있습니다. 2장은 1장 클리어 후 열립니다.
- 캠페인 클리어 후에는 `축제·도전`(1장) / `2장 엔딩`(2장)으로 엔딩과 도전에 다시 들어갈 수 있습니다.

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

## v0.4 기능

- 2장 `축제 이후`: 전이 레벨 3개(여울 6/8, 고치 0.6, 달래 두 잔)
- 2장 도전 2개: `도전: 0.6 두 붓기`, `도전: 세 번의 한 잔`
- 마당 `1장`/`2장` 탭, 2장 손님 3명과 축제 이후 장식
- 1장/2장 엔딩과 손님 카드 탭, 장별 별/기록 분리
- `6/8 = 3/4`, `0.6 = 3/5` 표시 라벨, `두 잔 합계` 라벨
- 4붓기/C1/C2 도전 공통화, 기존 4붓기 저장 유지
- v0.3 기능 유지: 손님 대화/자동 이동, 플레이 기록/파일 저장, 느긋한 실험, 글자 크기 3단계
- 웹 빌드에서 불필요 리소스 제외 + Pretendard 서브셋 (gzip 전송 약 10.17MB)

## 손님과 레벨

| 손님 | 목표 | 배우는 것 |
|---|---|---|
| 몽글 | 3/4컵 | 등치분수, 1/2 = 2/4 |
| 차곡 | 5/6컵 | 통분, 1/2 + 1/3 |
| 부풀이 | 1과 1/4컵 | 대분수, 5/4 |
| 노을 | 금빛 3/4 + 파란색 1/4 | 부분-전체와 보수 |
| 별이 | 3/4, 1/2, 1컵 | 제한된 재료의 배분 |

2장 손님:

| 손님 | 목표 | 배우는 것 |
|---|---|---|
| 여울 | 6/8컵 (= 3/4) | 약분·등치분수 |
| 고치 | 0.6컵 (= 3/5) | 분수와 소수 |
| 달래 | 5/8 + 3/8 (합 1컵) | 복합 배분·보수 |

보너스/도전:

| 도전 | 목표 | 최적 | 대안 |
|---|---|---|---|
| 4붓기 | 별이의 세 잔 | 4붓기 | - |
| 이슬의 7/12 | 7/12컵 | 1/3 + 1/4 (2붓기) | 1/3 + 1/6 + 1/12 (3붓기) |
| 0.6 두 붓기 | 0.6컵 | 1/2 + 1/10 | - |
| 세 번의 한 잔 | 1컵 | 1/2 + 1/3 + 1/6 | 1/2 + 1/4 + 1/4 |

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
"$GODOT" --headless --path one-drop-lab --script "res://tests/test_levels_ch2.gd"
"$GODOT" --headless --path one-drop-lab --script "res://tests/test_chapter_state.gd"
"$GODOT" --headless --path one-drop-lab --script "res://tests/test_hub_path.gd"
"$GODOT" --headless --path one-drop-lab --script "res://tests/test_font_coverage.gd"
```

- `test_fraction.gd`: 분수 덧셈, 비교, 기약분수, 대분수 표기
- `test_levels.gd`: 1장 5개 캠페인 + 보너스 7/12의 두 해 검증
- `test_levels_ch2.gd`: 2장 3레벨 + C1/C2 해/대안 검증
- `test_chapter_state.gd`: 2장 해금과 장별 별/도전 분리
- `test_hub_path.gd`: BFS, 장애물, 1장 5명 + 2장 3명 도달 가능성
- `test_font_coverage.gd`: 서브셋 폰트의 글자 커버리지

## 구조

```
one-drop-lab/
├─ main.tscn / main.gd          # 화면 전환, 저장, 오버레이
├─ scripts/
│  ├─ fractions/fraction.gd     # 정수 기반 분수 연산
│  ├─ levels/levels.gd          # 1장 5개 + 2장 3개 + 도전 4개
│  ├─ bench/bench_screen.gd     # 조제대 퍼즐, 도전/표시 라벨
│  ├─ screens/                  # 타이틀, 마당(1장/2장), hub_layout/hub_path
│  ├─ ui/                       # 비커, 병 카드, 결과, 설정, 엔딩, 카드 탭
│  ├─ evidence.gd               # 로컬 JSONL 기록 (autoload)
│  └─ save/game_state.gd        # 장별 로컬 저장 (autoload)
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
