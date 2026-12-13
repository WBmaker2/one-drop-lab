#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
GODOT="${GODOT:-/Volumes/ External Drive 256G/Download-Ex/Godot.app/Contents/MacOS/Godot}"
OUT="$ROOT/one-drop-lab/build/web"

"$GODOT" --headless --path "$ROOT/one-drop-lab" --export-release "Web" "$OUT/index.html"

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
