# 기술 설계 — 한 방울 연구소

> 대상: Godot 4.8 stable (GL Compatibility) / PC 웹 / 태블릿 가로
> 원본 에셋: `role-playing-game-demo/` (Godot 공식 RPG 데모, MIT)
> 게임 프로젝트: `one-drop-lab/` (새 프로젝트, 원본 데모는 참고용으로 보존)

---

## 1. 기술 목표

| 항목 | 목표 |
|---|---|
| 엔진 | Godot 4.8 stable |
| 렌더러 | GL Compatibility (웹) |
| 해상도 | 기준 1280×720, 1024×768 / 1280×800 지원 |
| 화면 | 가로 전용. 세로는 회전 안내 |
| 프레임 | 태블릿 60fps 목표, 최소 30fps |
| 빌드 크기 | 15MB 이하 (폰트 포함) |
| 첫 화면 | 학교 와이파이에서 5초 이내 |
| 입력 | 키보드 + 마우스 + 터치 |
| 언어 | 한국어 |
| 저장 | 기기 로컬 (`user://`) |
| 네트워크 | 없음. 계정, 광고, 분석 서버 없음 |
| 접근성 | 일시정지, 음소거, 움직임 줄이기, 글자 크기, 색+텍스트 |

확인된 환경:

- Godot 실행 파일: `/Volumes/ External Drive 256G/Download-Ex/Godot.app/Contents/MacOS/Godot` (4.8.stable)
- 웹 익스포트 템플릿: `~/Library/Application Support/Godot/export_templates/4.8.stable/` 에 web_nothreads 포함
- Godot은 PATH에 없으므로 스크립트에서 전체 경로를 변수로 둡니다.

---

## 2. 프로젝트 구조

```
rpg-demo/
├─ role-playing-game-demo/     # 원본 데모 (수정하지 않음)
├─ one-drop-lab/              # 새 게임 프로젝트
│  ├─ project.godot
│  ├─ main.tscn / main.gd
│  ├─ scenes/
│  │  ├─ title/
│  │  ├─ hub/
│  │  ├─ bench/
│  │  ├─ results/
│  │  └─ ui/
│  ├─ scripts/
│  │  ├─ fractions/fraction.gd
│  │  ├─ levels/level_data.gd
│  │  ├─ levels/level_library.gd
│  │  ├─ bench/bench_controller.gd
│  │  ├─ bench/pour_state.gd
│  │  ├─ save/save_game.gd
│  │  └─ evidence/evidence_log.gd
│  ├─ data/
│  │  ├─ levels/level_01.tres ... level_05.tres
│  │  └─ updates.json
│  ├─ art/                    # 복사한 데모 에셋 + 새 도형
│  ├─ audio/
│  ├─ theme/
│  ├─ tests/
│  └─ build/web/
└─ docs/                      # 이 문서들
```

원본 데모를 직접 수정하지 않는 이유:

- MIT 라이선스 원본을 참고 상태로 남겨 둡니다.
- 전투 코드와 교육용 조제 코드가 섞이지 않습니다.
- 실수로 원본을 지워도 복구가 쉽습니다.

복사할 에셋:

| 원본 | 용도 |
|---|---|
| `grid_movement/` | 마당 격자 이동, 슬라임 pawn |
| `decoration/` | 마당 소품, 조제대 위 약초 |
| `theme/` | 패널, 버튼, 색, 폰트 교체 기반 |
| `dialogue/` | 손님 대화 UI (문장 길이/폰트 수정) |
| `combat/combatants/sprites/` | 손님 슬라임 스프라이트, 놀람 표정 |
| `game.gd`의 페이드 | 화면 전환 |

사용하지 않는 것: 전투 씬, HP, 턴 큐, 공격/방어/도망 버튼.

### 2.1 라이선스

- 원본 Godot RPG 데모: MIT. `LICENSE.md`를 새 프로젝트의 `LICENSES/godot-rpg-demo-LICENSE.md`로 복사합니다.
- Pretendard: SIL OFL 1.1. 폰트 라이선스 파일을 `LICENSES/`에 포함합니다.
- 오디오: CC0만 사용하고, 파일별 출처를 `audio/CREDITS.md`에 기록합니다.
- 타이틀의 `만든 사람` 화면에 사용한 에셋과 라이선스를 짧게 표시합니다.
- 저작권이 있는 캐릭터, 음악, 폰트를 사용하지 않습니다.

---

## 3. 화면 구조

```
Autoload (프로젝트 설정)
├─ GameState                     # 저장, 별, 설정, 현재 레벨
└─ AudioManager                  # 음악/효과음, 웹 오디오 잠금 해제

Main (Node)
├─ World (Node)
│  ├─ TitleScreen (Control)
│  ├─ Hub (Node2D)               # 격자 마당
│  ├─ Bench (Control)            # 조제대
│  └─ Results (Control)
├─ DialogueLayer (CanvasLayer)
├─ UILayer (CanvasLayer)
│  ├─ PauseMenu
│  ├─ SettingsPanel
│  ├─ RotateOverlay
│  ├─ UpdateModal
│  └─ CardAlbum
└─ Transition (CanvasLayer + AnimationPlayer)
```

### 3.1 전환

- `Main.goto_title()`, `goto_hub()`, `goto_bench(level_id)`, `show_results(stars)`.
- 기존 데모의 `fade_to_black` 애니메이션을 재사용합니다.
- 조제대 진입: 마당 → 페이드 → 조제대. 복귀: 결과 → 페이드 → 마당.
- 전환 중 입력을 잠급니다.

### 3.2 마당

- `Hub`는 데모의 `exploration.tscn`을 단순화해 사용합니다.
- 12×8 격자, 고정 카메라. 화면에 전부 보입니다.
- 손님 5명은 `Pawn` + `DialoguePlayer`를 가집니다.
- 손님과 상호작용하면 대화가 끝난 뒤 `Main.goto_bench(level_id)`를 호출합니다.
- 잠긴 손님은 대화만 하고 조제대로 넘어가지 않습니다.
- 클리어한 손님은 다시 말을 걸어 재도전할 수 있습니다.
- 터치 방향 버튼은 `Input.action_press/release`로 기존 `move_*` 액션을 누릅니다. 포커스를 잃으면 모든 액션을 해제합니다.

---

## 4. 분수 모델

### 4.1 원칙

- 게임 로직은 **정수 분자/분모**만 사용합니다. `float` 비교 금지.
- 표시용 비율(액체 높이)만 `float`로 변환합니다.
- 모든 분수는 기약분수로 정규화합니다.
- 분모는 1~24 범위로 제한합니다. (레벨 데이터 검증)

### 4.2 `Fraction` 클래스

```gdscript
class_name Fraction
extends RefCounted

var num: int
var den: int

func _init(numerator: int, denominator: int = 1) -> void:
    assert(denominator != 0)
    num = numerator
    den = denominator
    _reduce()

func _reduce() -> void:
    if den < 0:
        num = -num
        den = -den
    var g := _gcd(absi(num), den)
    num /= g
    den /= g

static func _gcd(a: int, b: int) -> int:
    while b != 0:
        var t := b
        b = a % b
        a = t
    return maxi(a, 1)

func add(other: Fraction) -> Fraction:
    return Fraction.new(num * other.den + other.num * den, den * other.den)

func sub(other: Fraction) -> Fraction:
    return Fraction.new(num * other.den - other.num * den, den * other.den)

func compare(other: Fraction) -> int:
    return signi(num * other.den - other.num * den)

func equals(other: Fraction) -> bool:
    return num == other.num and den == other.den

func is_zero() -> bool:
    return num == 0

func to_float() -> float:
    return float(num) / float(den)

func to_text() -> String:
    if den == 1:
        return str(num)
    if absi(num) > den:
        var whole := int(num / den)
        var rem := absi(num % den)
        return "%d%s %d/%d" % [whole, _gwa(whole), rem, den]
    return "%d/%d" % [num, den]

func _gwa(whole: int) -> String:
    # 1과 1/4, 2와 1/2처럼 읽기 위한 조사.
    var last := absi(whole) % 10
    if last in [0, 1, 3, 6, 7, 8]:
        return "과"
    return "와"
```

- `signi`, `maxi`, `absi`는 Godot 4의 정수 함수입니다.
- 음수는 게임에서 쓰지 않지만, 뺄셈 피드백을 위해 지원합니다.
- `to_text()`는 "1과 1/4"처럼 읽습니다. UI의 쌓은 분수 라벨은 별도 컨트롤이 그립니다.

### 4.3 분수 라벨

`FractionLabel` (Control)이 직접 그립니다.

```
  1
 ───   또는   1과  1
  4              ───
                  4
```

- 분자/가로선/분모를 24~32px로 그립니다.
- 색, 굵기, 선 길이를 테마에서 받습니다.
- 텍스트만으로도 읽을 수 있도록 `accessibility_name`에 "4분의 1"을 넣습니다.
- 작은 화면에서도 최소 24px를 유지합니다.

---

## 5. 레벨 데이터

### 5.1 리소스 스키마

```gdscript
class_name LevelData
extends Resource

@export var id: StringName
@export var guest_name: String
@export_multiline var request_text: String
@export var cups: Array[CupData] = []
@export var bottles: Array[BottleData] = []
@export var pour_limit: int = 3
@export var optimal_pours: int = 2
@export var hint_lines: PackedStringArray = []
```

```gdscript
class_name CupData
extends Resource

@export var label: String
@export var bands: Array[BandData] = []
```

```gdscript
class_name BandData
extends Resource

@export var target_num: int = 1
@export var target_den: int = 1
@export var color_id: StringName = &"moon"
@export var color: Color = Color.WHITE
@export var color_name: String = ""
```

```gdscript
class_name BottleData
extends Resource

@export var amount_num: int = 1
@export var amount_den: int = 1
@export var color_id: StringName = &"moon"
@export var color: Color = Color.WHITE
@export var color_name: String = ""
```

### 5.2 레벨 파일

- `data/levels/level_01.tres` ~ `level_05.tres`
- `LevelLibrary`가 폴더를 스캔해 `id` 순으로 로드합니다.
- 에디터에서 각 레벨을 열어 수치를 수정할 수 있습니다.
- 레벨 추가는 `.tres` 파일 추가 + 마당의 손님 배치 + 잠금 순서 등록.

### 5.3 데이터 검증

에디터에서 저장할 때와 게임 시작 시:

- 분모 != 0, 분모 <= 24
- 목표 > 0
- 병의 수 >= 1
- `optimal_pours <= pour_limit`
- 각 레벨에 최소 하나의 해가 존재 (테스트에서 확인)
- 색이 맞는 밴드가 하나 이상 존재

---

## 6. 조제대 상태 머신

### 6.1 상태

```gdscript
enum State {
    IDLE,
    BOTTLE_SELECTED,
    POURING,
    RESOLVING,
    COMPLETE,
    FAILED,
}
```

### 6.2 흐름

```
IDLE
  → 병 선택: BOTTLE_SELECTED (고스트 미리보기)
  → 잔 선택(다중 잔): 선택한 잔 강조
  → 붓기 확정: POURING
      → 애니메이션 0.6~0.9초
      → RESOLVING
          → 넘침: FAILED (넘침 원인)
          → 모든 잔 완성: COMPLETE
          → 횟수 소진 + 미완성: FAILED (모자람 원인)
          → 그 외: IDLE
```

### 6.3 붓기 판정

```gdscript
func apply_pour(bottle: BottleData, cup: CupState) -> PourResult:
    var band := cup.find_band(bottle.color_id)
    if band == null:
        return PourResult.invalid("이 병은 이 잔에 맞지 않아요.")
    var next := band.current.add(Fraction.new(bottle.amount_num, bottle.amount_den))
    if next.compare(band.target) > 0:
        var excess := next.sub(band.target)
        return PourResult.overflow(excess, band)
    band.current = next
    _consume_bottle(bottle)
    _pour_count += 1
    if cup.is_complete():
        _lock_cup(cup)
    return PourResult.ok()
```

- `PourResult`는 성공/넘침/모자람/잘못된 색을 구분합니다.
- 넘침 시 `excess`를 UI에 그대로 전달합니다.
- 붓기 횟수는 **성공한 붓기**뿐 아니라 유효한 붓기마다 증가합니다. 넘침은 즉시 실패라 횟수와 무관합니다.

### 6.4 별 계산

```gdscript
func calculate_stars(attempt_index: int, pours_used: int, optimal: int) -> int:
    if attempt_index == 0 and pours_used <= optimal:
        return 3
    if attempt_index == 0 and pours_used <= optimal + 1:
        return 2
    if attempt_index == 1 and pours_used <= optimal:
        return 2
    return 1
```

- `attempt_index`는 0부터. 첫 시도 = 0.
- 힌트 사용은 별에 영향을 주지 않습니다.
- `완벽한 한 방울`은 `attempt_index == 0 and pours_used == optimal and not hint_used`.

### 6.5 다중 잔

- `BenchController`가 `cups: Array[CupState]`를 가집니다.
- 붓기 전에 `selected_cup_index`가 필요합니다. 잔이 하나면 자동 선택.
- 한 잔이 완성되면 `locked = true`, 선택 불가.
- 모든 잔이 완성되면 성공.
- 잔이 여러 개일 때 병 고스트는 선택한 잔 위에 표시합니다.

### 6.6 색 띠

- `CupState.find_band(color_id)`는 색 ID가 일치하는 밴드를 반환합니다. 표시용 `Color`와 매칭용 `color_id`를 분리합니다.
- 레벨 4는 한 잔에 금빛/파란 밴드 두 개.
- 밴드별로 `current`, `target`, `locked`를 가집니다.
- 잔의 액체 높이는 밴드 높이의 합으로 그립니다. 금빛 아래, 파란색 위.
- 밴드 목표를 넘으면 그 밴드에서 넘침. 다른 밴드는 건드리지 않습니다.

---

## 7. UI와 터치

### 7.1 레이아웃

- 기준 1280×720. `canvas_items` + `expand`.
- 1024×768: 여백 24px, 병 카드 폭 84px까지 축소, 분수 라벨 24px 유지.
- 1280×800: 세로 여유를 배경에 사용.
- 세로 비율(`size.x < size.y`): `RotateOverlay` 표시. 게임 입력 정지.

### 7.2 병 카드

- 96×120px (1280 기준). 1024에서는 84×108px.
- 병 그림 + 분수 라벨 + 색 이름.
- 선택 시 위로 8px, 금빛 테두리, 고스트 표시.
- 사용한 병은 빈 병 그림/회색 처리하고 선택 불가.
- 호버에만 의존하지 않습니다. 라벨은 항상 보입니다.

### 7.3 잔

- 잔 하나당 최소 120px 폭.
- 잔 높이는 최대 용량에 비례해 200~320px. 1과 1/4 비커는 320px, 3/4 비커는 240px 정도.
- 눈금 간격은 밴드 목표 분모의 최소공배수로 그립니다. (예: 1/2+1/3 → 6칸, 3/4+1/4 → 4칸)
- 1280×720에서 손님 말풍선/병 선반과 겹치지 않도록 위아래 여백 24px를 확보합니다.
- 목표선은 점선 + 분수 라벨.
- 액체는 `clip_contents`로 자른 `ColorRect`/`Polygon2D` + 물결 `Line2D`.
- 넘침 시 0.4초 붉은 테두리 + "넘침" 텍스트. 색만으로 구분하지 않음.
- 완성 시 "딱!" 라벨 + 체크 아이콘 + 잔 테두리 민트.

### 7.4 입력

| 입력 | 동작 |
|---|---|
| 병 탭/클릭 | 선택/해제 |
| 잔 탭/클릭 | 잔 선택 |
| 붓기 버튼 또는 잔 재탭 | 붓기 확정 |
| ← → | 병 이동 |
| 1~3 | 잔 선택 |
| Enter/Space | 붓기 |
| Esc | 일시정지 |
| H | 힌트 |

- 터치에서 실수로 바로 붓지 않도록 **병 선택 → 잔/붓기 확인**의 두 단계.
- 키보드 포커스는 항상 보입니다. 포커스 링 3px.
- 애니메이션 중 입력 잠금. 잠금 중 버튼은 비활성 스타일.

### 7.5 마당 터치

- 56px 방향 버튼 4개 + 72px "말 걸기" 버튼.
- `button_down` → `Input.action_press("move_up")`, `button_up` → release.
- `NOTIFICATION_APPLICATION_FOCUS_OUT`에서 모든 액션 해제.
- 터치가 감지될 때만 표시. 설정에서 "터치 버튼 항상 보기" 제공.

### 7.6 웹 캔버스

- HTML 셸에서 `touch-action: none`, 텍스트 선택 방지, 컨텍스트 메뉴 방지.
- 캔버스 더블 탭 확대 방지. 대신 게임 내 글자 크기 설정을 제공.
- 첫 포인터/키 입력에서 오디오 컨텍스트 잠금 해제.

---

## 8. 폰트와 한국어

- **Pretendard** (SIL OFL 1.1) 사용. `Regular`, `Bold` 두 개.
- 기존 Montserrat는 숫자/라틴 보조로만 남기거나 제거합니다.
- 웹 빌드에는 사용 글자만 서브셋한 TTF/WOFF2를 넣습니다.
  - 게임 내 모든 문자열을 수집해 서브셋.
  - 예상 용량: 0.3~1.0MB.
- 폰트 폴백: Pretendard → Noto Sans KR → 시스템.
- 검사할 가장 긴 문장:
  - "세 잔 부탁해요. 3/4, 1/2, 1컵. 재료는 한 번뿐이에요."
  - "1과 1/4컵... 저, 큰 비커가 필요해요."
  - "파란색이 1/8만큼 넘쳤어요. 파란 띠는 1/4까지예요."
- 말풍선은 최대 2줄. 넘치면 폰트 크기를 줄이지 말고 문장을 줄입니다.
- 버튼 최소 폭은 가장 긴 라벨("다시 시도", "다음 손님") 기준.
- 코드 식별자와 주석은 영어, 플레이어 문장은 한국어.

---

## 9. 저장과 설정

### 9.1 저장 파일

`user://one_drop_lab_save.json`

```json
{
  "version": 1,
  "stars": { "level_01": 3, "level_02": 2 },
  "best_pours": { "level_01": 2, "level_02": 3 },
  "cleared": ["level_01", "level_02"],
  "seen_guests": ["mongle", "chagok"],
  "settings": {
    "music": 0.8,
    "sfx": 0.9,
    "reduced_motion": false,
    "large_text": 0,
    "relaxed": false,
    "touch_controls": "auto"
  },
  "stats": {
    "total_attempts": 12,
    "total_hints": 3
  }
}
```

- 게임 시작 시 로드. 없거나 깨졌으면 기본값.
- 레벨 완료, 설정 변경, 마당 복귀 시 저장.
- `version`이 다르면 알려진 키만 읽고 나머지는 기본값.
- 저장 실패 시 조용히 기본값으로 진행하고, 설정 화면에 "저장할 수 없어요" 한 줄.

### 9.2 설정

- 음악/효과음 0~1, 음소거.
- 움직임 줄이기.
- 글자 크기 3단계.
- `느긋한 실험`: 붓기 1회 추가. "손님이 조금 더 기다려 줘요"로 설명.
- 터치 버튼 표시: 자동/항상/숨김.
- `기록 지우기`: 확인 대화상자 후 저장 파일 삭제. 설정은 유지할지 선택.
- 설정은 즉시 적용, 저장.

### 9.3 증거 로그

`user://evidence.jsonl` (개발/플레이테스트 빌드에서만)

```json
{"t":"level_start","level":"level_02","time":0.0}
{"t":"first_attempt","level":"level_02","pours":1,"at":8.4}
{"t":"hint","level":"level_02","depth":2}
{"t":"retry","level":"level_02","attempt":1}
{"t":"level_clear","level":"level_02","stars":3,"pours":2,"attempt":0}
{"t":"quit","level":"level_02","at":52.1}
```

- 네트워크 전송 없음.
- 플레이테스트 후 디버그 화면에서 JSON을 복사/내보내기.
- 배포 빌드에서는 기본 비활성. 필요하면 숨은 설정으로 켭니다.

---

## 10. 오디오

- 버스: `Master` → `Music`, `SFX`.
- 웹: 첫 입력에서 `AudioServer` 잠금 해제.
- 음악 1개 (60~90초 루프), 효과음 8~10개.
- CC0만 사용. 파일별 출처를 `audio/CREDITS.md`에 기록.
- 음소거/볼륨 슬라이더.
- 소리와 같은 프레임에 시각 효과를 냅니다. (붓기 → 액체 상승 + 소리)
- `움직임 줄이기`는 소리를 끄지 않습니다. 움직임만 줄입니다.

---

## 11. 업데이트 내역 모달

- 타이틀 화면 하단 `업데이트 내역` 버튼.
- `data/updates.json`을 읽어 날짜별로 표시합니다.

```json
{
  "entries": [
    {
      "date": "2026-12-13",
      "title": "설계 문서 공개",
      "items": [
        "한 방울 연구소의 세계관과 5개 레벨을 설계했어요.",
        "PC 웹과 태블릿 조작 방식을 정했어요."
      ]
    }
  ]
}
```

- `docs/UPDATELOG.md`와 같은 내용을 유지합니다.
- 스크롤 가능, 키보드/터치 접근 가능, 닫기 버튼.
- 민감한 정보(키, 저장 위치, 운영 설정)는 넣지 않습니다.

---

## 12. 웹 빌드와 배포

### 12.1 익스포트 프리셋

- 이름: `Web`
- 플랫폼: Web
- Variant: `web_nothreads` (COOP/COEP 헤더 불필요)
- Thread Support: 끔
- Canvas Resize Policy: Adaptive
- Focus Canvas on Start: 켬
- VRAM 텍스처 압축: 2D이므로 손실 없음
- Export Path: `build/web/index.html`

### 12.2 빌드

```bash
GODOT="/Volumes/ External Drive 256G/Download-Ex/Godot.app/Contents/MacOS/Godot"
"$GODOT" --headless --path "one-drop-lab" --export-release "Web" "build/web/index.html"
```

### 12.3 로컬 확인

```bash
python3 -m http.server 8080 --directory "one-drop-lab/build/web"
```

- `http://localhost:8080`을 연다.
- 콘솔 오류, 404, 워터마크/로딩 실패를 확인한다.
- 확인 후 서버를 종료한다.

### 12.4 배포

| 대상 | 방법 | 주의 |
|---|---|---|
| GitHub Pages | `build/web/*`를 Pages 아티팩트로 업로드 | `.nojekyll`, 상대 경로 |
| itch.io | `build/web` 폴더를 zip으로 업로드 | HTML5, 가로 권장 |

- 빌드에 비밀 키를 넣지 않습니다. (이 게임은 키가 필요 없음)
- 배포 후 전체 URL을 사용자에게 알립니다.

### 12.5 빌드 크기 예산

| 항목 | 예상 |
|---|---|
| Godot wasm | 5~8MB |
| 게임 pck | 2~4MB |
| 폰트 서브셋 | 0.3~1MB |
| 오디오 | 1~2MB |
| 합계 | 8~15MB |

15MB를 넘으면 텍스처와 오디오부터 줄입니다.

---

## 13. 테스트

### 13.1 분수 단위 테스트

`tests/test_fraction.gd` (`extends SceneTree`)

- 1/2 + 1/3 = 5/6
- 3/4 + 1/2 = 5/4
- 1/8 + 1/8 = 1/4
- 기약분수 정규화
- 비교/뺄셈
- 0 나누기 방지

실행:

```bash
"$GODOT" --headless --path "one-drop-lab" --script "res://tests/test_fraction.gd"
```

### 13.2 레벨 해 검사

`tests/test_levels.gd`

- 각 레벨의 모든 병 조합을 열거합니다.
- 정확한 해가 최소 1개 있는지 확인합니다.
- 최소 붓기가 `optimal_pours`와 같은지 확인합니다.
- `pour_limit`을 넘는 해만 있는 레벨은 실패.
- 미끼 병이 최소 해에 들어가지 않는지 확인합니다.
- 다중 잔은 잔별 배분 DFS로 검사합니다.
- 레벨 데이터를 바꾸면 테스트가 실패해 설계가 깨지는 것을 막습니다.

### 13.3 씬 스모크 테스트

- 타이틀 → 마당 → 레벨 1 → 성공 → 결과 → 마당.
- 레벨 2 실패 → 재시도 → 성공.
- 일시정지 → 이어하기.
- 설정 변경 → 저장 → 재시작 → 유지.
- 세로 화면 → 회전 안내.

### 13.4 웹 QA (ego-browser)

글로벌 규칙에 따라 Chrome/Chromium 헤드리스 대신 **ego lite 브라우저**를 사용합니다.

1. `ego-browser skill`로 설치 버전 사용법 확인.
2. 로컬 서버 실행.
3. 타이틀 로드, 콘솔 오류 확인.
4. `새로 시작` → 레벨 1 플레이 → 성공.
5. 1024×768, 1280×720 캡처.
6. 태블릿 터치(가능하면 실기기) 확인.
7. `browser.close()` 및 서버 종료. headless 프로세스가 남지 않게 정리.

### 13.5 플레이테스트

- 5명 (최소 3명). 관찰만 하고 개입은 최소화.
- 기록: 첫 혼란, 첫 성공, 첫 실패, 5레벨 첫 시도, 다시 하겠다는 말.
- 증거: `artifacts/final-evidence.md`에 명령, 캡처, 발견, 남은 위험.
- 학습 효과의 인과 주장은 하지 않습니다.

---

## 14. 접근성 구현 체크

- [ ] 모든 터치 대상 48px 이상
- [ ] 키보드만으로 타이틀 → 마당 → 레벨 → 결과 가능
- [ ] 포커스 링 표시
- [ ] 색 + 텍스트 + 아이콘
- [ ] `움직임 줄이기`: 흔들림/물보라/긴 트윈 제거
- [ ] 음소거 및 볼륨
- [ ] 글자 크기 3단계, 가장 긴 문장 검사
- [ ] 일시정지 언제든 가능
- [ ] 세로 화면 회전 안내
- [ ] 첫 입력 오디오 잠금 해제
- [ ] 저장 실패 시 조용한 폴백
- [ ] 업데이트 내역 모달 스크롤/닫기

---

## 15. 성능

- 2D만 사용, 3D/셰이더 최소화.
- 파티클은 화면당 100개 이하, `움직임 줄이기`에서 0.
- 매 프레임 문자열 할당을 피합니다. 분수 라벨은 값이 바뀔 때만 갱신.
- 텍스처 아틀라스 재사용. 새로 그리는 큰 배경은 없음.
- 웹에서 `Performance.get_monitor()`로 프레임 시간 확인.
- 태블릿 60fps 목표. 30fps 아래로 떨어지면 물결/파티클부터 끕니다.

---

## 16. 제작 순서와 게이트

| 단계 | 산출물 | 게이트 |
|---|---|---|
| 0. 준비 | 새 프로젝트, 에셋 복사, 폰트, 타이틀, 웹 빌드 | 웹에서 타이틀/콘솔 오류 0 |
| 1. 그레이박스 | 레벨 2 조제대, 분수 모델, 붓기/넘침/재시도 | 30초 첫 결정, 재시도 2초 |
| 2. 캠페인 | 레벨 1~5 데이터, 별, 결과, 해 검사 | 모든 레벨 해 검사 통과 |
| 3. 세계 | 마당, 대화, 잠금, 저장, 일시정지/설정 | 왕복 플레이, 저장 유지 |
| 4. 표현 | 손님 반응, 연출, 사운드, 엔딩, 업데이트 모달 | 플레이스홀더 없음, 펄스/모션 설정 |
| 5. QA | 터치/웹/한글/접근성/플레이테스트 | 여섯 검증 증거 |

콘텐츠(레벨 3~5)는 레벨 2의 재미와 판독이 확인된 뒤에 만듭니다.

---

## 17. 리스크와 대응

| 리스크 | 대응 |
|---|---|
| 웹에서 한글 폰트가 깨짐 | Pretendard 서브셋, 폰트 폴백, 실기기 캡처 |
| 태블릿에서 버튼이 작음 | 48px 이상, 1024×768부터 검사 |
| 붓기 애니메이션이 답답함 | 0.6~0.9초, `움직임 줄이기`에서 0.3초 |
| 분수 라벨이 작음 | 쌓은 라벨 24px 이상, 확대 선택 |
| 무작위 플레이 | 붓기 제한, 별, 5레벨 배분, 힌트 사다리 |
| 레벨 데이터 오류 | 헤드리스 해 검사, 데이터 검증 |
| 웹 오디오 잠금 | 첫 입력에서 해제, 무음 아이콘 표시 |
| 저장 손상 | 기본값 폴백, 버전 필드 |
| 원본 데모와 혼선 | 새 프로젝트에 에셋만 복사, 전투 코드 제외 |
| 배포 경로 | 상대 경로, `.nojekyll`, 배포 후 전체 URL 확인 |

---

## 18. 완료의 정의

- 웹 빌드가 열리고, 콘솔 오류가 없다.
- 타이틀 → 마당 → 5개 레벨 → 축제 엔딩이 끊기지 않는다.
- 1024×768과 1280×720에서 한국어가 잘리지 않는다.
- 키보드와 터치로 같은 플레이가 가능하다.
- 모든 레벨의 해 검사가 통과한다.
- 일시정지, 음소거, 움직임 줄이기, 글자 크기가 동작한다.
- 플레이테스트 5명의 관찰 기록이 있다.
- 배포 URL이 사용자에게 전달된다.
