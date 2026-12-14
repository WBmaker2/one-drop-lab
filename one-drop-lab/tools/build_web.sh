#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
GODOT="${GODOT:-/Volumes/ External Drive 256G/Download-Ex/Godot.app/Contents/MacOS/Godot}"
OUT="$ROOT/one-drop-lab/build/web"
TMP="$(mktemp -d)"
PROJECT="$TMP/project"
trap 'rm -rf "$TMP"' EXIT

rm -rf "$OUT"
mkdir -p "$OUT" "$PROJECT"

# Build from a clean copy without editor-only tools. This keeps the Godot AI
# plugin and its runtime helper out of the shipped PCK while leaving the
# developer project (and the open editor) untouched.
rsync -a \
  --exclude='.godot' \
  --exclude='build' \
  --exclude='addons' \
  "$ROOT/one-drop-lab/" "$PROJECT/"

python3 - "$PROJECT/project.godot" <<'PY'
from pathlib import Path
import sys

path = Path(sys.argv[1])
lines = path.read_text(encoding="utf-8").splitlines()
out = []
skip_section = False
for line in lines:
    stripped = line.strip()
    if stripped == "[editor_plugins]":
        skip_section = True
        continue
    if stripped.startswith("[") and stripped.endswith("]"):
        skip_section = False
    if skip_section:
        continue
    if stripped.startswith("_mcp_game_helper="):
        continue
    out.append(line)
path.write_text("\n".join(out) + "\n", encoding="utf-8")
PY

"$GODOT" --headless --path "$PROJECT" --editor --quit >"$TMP/import.log" 2>&1 || {
  echo "가져오기 실패 — 마지막 로그:" >&2
  tail -60 "$TMP/import.log" >&2
  exit 1
}

"$GODOT" --headless --path "$PROJECT" --export-release "Web" "$OUT/index.html" >"$TMP/export.log" 2>&1 || {
  echo "내보내기 실패 — 마지막 로그:" >&2
  tail -60 "$TMP/export.log" >&2
  exit 1
}

# Godot's web shell defaults to lang="en"; this game is Korean.
python3 - "$OUT/index.html" <<'PY'
from pathlib import Path
import sys
p = Path(sys.argv[1])
text = p.read_text(encoding="utf-8")
text = text.replace('<html lang="en">', '<html lang="ko">')
text = text.replace(
    '</style>',
    '#loading-copy { position:absolute; left:0; right:0; bottom:36px; z-index:2; text-align:center; color:#FFF4DC; font: 600 20px/1.5 -apple-system, "Apple SD Gothic Neo", "Malgun Gothic", sans-serif; text-shadow: 0 2px 6px rgba(0,0,0,.35); }\n'
    '#loading-copy small { display:block; margin-top:6px; font-size:14px; font-weight:400; color:#FFF4DC; opacity:.85; }\n'
    '</style>',
    1,
)
text = text.replace(
    '<div id="status">',
    '<div id="status">\n\t\t\t<div id="loading-copy">영약을 준비하고 있어요...<small>첫 로딩에는 잠시 시간이 걸려요.</small></div>',
    1,
)
text = text.replace('Your browser does not support the canvas tag.', '브라우저가 캔버스를 지원하지 않아요.')
text = text.replace('Your browser does not support JavaScript.', '브라우저에서 JavaScript를 켜 주세요.')
p.write_text(text, encoding="utf-8")
PY

touch "$OUT/.nojekyll"
echo "Web build: $OUT"
"$ROOT/one-drop-lab/tools/measure_web.sh" "$OUT"
