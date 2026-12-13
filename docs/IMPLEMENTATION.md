# 구현 노트 — 한 방울 연구소 v0.1

> 설계 문서(`GAME_DESIGN.md`)를 바탕으로 만든 첫 플레이 버전입니다.
> 설계와 구현이 다른 부분은 이 문서에 정직하게 적습니다.

---

## 1. 현재 상태

- Godot 4.8 프로젝트: `one-drop-lab/`
- 플랫폼: PC 웹 / 태블릿 가로
- 플레이 언어: 한국어
- 5개 레벨 캠페인 플레이 가능
- 타이틀 → 마당 → 조제대 → 결과 → 다음 손님 → 축제 엔딩 흐름 동작
- 로컬 저장, 설정, 손님 카드, 업데이트 내역, 일시정지 동작
- 웹 빌드 및 GitHub Pages 배포

## 2. 구현된 것

### 게임 흐름

- 타이틀: 새로 시작 / 이어하기 / 설정 / 만든 사람 / 업데이트 내역
- 마당: 5명의 손님 카드, 다음 손님 표시, 손님 카드 도감
- 조제대: 병 고르기 → 잔 고르기 → 붓기 → 판정
- 결과: 별 1~3개, 사용한 붓기, 최소 붓기, 다시 하기, 다음 손님
- 엔딩: 다섯 손님과 모은 별, `한 방울 명인` 칭호

### 학습·퍼즐

- 정수 기반 `Fraction` 연산 (float 비교 없음)
- 등치분수, 통분, 대분수, 두 색 비율, 세 잔 배분
- 넘침/모자람을 정확한 분수로 표시
- 최소 붓기 기준 별 3개
- 힌트 3단계 + 일반 안내, 힌트는 별에 영향 없음
- `완벽한 한 방울` 도장 (첫 시도 + 최소 붓기 + 힌트 없음)
- 다시 시작 시 새 시도로 기록

### 화면·접근성

- 1280×720 기준, 1024×768에서도 플레이 가능
- 태블릿 세로 화면에서는 "가로로 돌려 주세요" 안내
- 56px 기본 버튼 높이 (1024 화면에서 약 45px)
- 병 카드·잔·버튼 터치 조작, 두 단계 확인
- 키보드 Tab/Enter로 병·잔·버튼 조작
- H 힌트, Esc 일시정지
- 음악/효과음 토글, 움직임 줄이기
- 저장, 기록 지우기
- 한국어 폰트 Pretendard

## 3. 설계와 다른 점

| 설계 | 구현 v0.1 | 이유 |
|---|---|---|
| 격자 마당을 걷고 손님에게 말 걸기 | 카드형 마당에서 손님 선택 | 첫 버전에서 퍼즐과 저장 흐름을 먼저 완성. 격자 탐험은 다음 단계 |
| 글자 크기 3단계 | 기본 크기만 | 화면 재구성 비용이 커서 v0.2로 미룸 |
| 그림자/파티클 등 세부 연출 | 정적 그림자 + 간단한 트윈 | 작은 화면에서 읽기 쉬운 쪽 우선 |
| 웹 빌드 15MB 목표 | 약 37MB (wasm 32MB 포함) | Godot 4.8 웹 엔진 자체가 큼. gzip 전송 시 감소 |
| 손님 5명과 5개 레벨 | 동일 | 구현 완료 |

## 4. 테스트

```bash
GODOT="/Volumes/ External Drive 256G/Download-Ex/Godot.app/Contents/MacOS/Godot"
"$GODOT" --headless --path one-drop-lab --script "res://tests/test_fraction.gd"
"$GODOT" --headless --path one-drop-lab --script "res://tests/test_levels.gd"
```

- `FRACTION_TESTS_OK`
- `LEVEL_TESTS_OK`

수동 확인:

- 5개 레벨 각각 성공/별/저장
- 넘침 실패와 다시 시도
- 힌트 표시
- 일시정지/설정/기록 지우기
- 손님 카드와 업데이트 내역
- 세로 화면 안내
- 웹 빌드 로드

## 5. 빌드와 배포

```bash
GODOT="/Volumes/ External Drive 256G/Download-Ex/Godot.app/Contents/MacOS/Godot"
"$GODOT" --headless --path one-drop-lab --export-release "Web" "build/web/index.html"
python3 -m http.server 8080 --directory one-drop-lab/build/web
```

- GitHub Pages: `build/web` 내용을 `gh-pages` 브랜치에 올림
- 플레이 URL: https://wbmaker2.github.io/one-drop-lab/
- 빌드에 비밀 키 없음. 서버·계정·개인정보 수집 없음.

## 6. Godot AI MCP

- 편집 중 Godot AI 플러그인(4.5.3)을 `one-drop-lab/addons/godot_ai`에 설치
- OpenCode v2 설정: `mcp.servers.godot-ai` (올바른 구조)
- 에디터에서 프로젝트를 열면 MCP 서버가 8000/9500 포트에 시작
- 게임 실행, 런타임 UI 검사, `game_eval`, 스크린샷으로 QA
- 이 플러그인은 개발 도구이며, 웹 빌드의 게임 플레이에는 필요 없음

## 7. 다음 단계

1. 격자 마당 탐험 복원 (데모의 grid movement 재사용)
2. 글자 크기 3단계와 큰 화면 레이아웃
3. 웹 빌드 크기/첫 로딩 최적화
4. 5인 플레이테스트와 증거 기록
5. 레벨 추가 또는 도전 모드
