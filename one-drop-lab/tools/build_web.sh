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
p.write_text(text, encoding="utf-8")
PY

touch "$OUT/.nojekyll"
echo "Web build: $OUT"
