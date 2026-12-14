#!/usr/bin/env bash
# Rebuild the bundled Pretendard fonts from docs/fonts-original using only the
# characters that appear in the game and its Korean documentation. This keeps
# the web PCK small without risking missing Hangul glyphs.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
SRC="$ROOT/docs/fonts-original"
DST="$ROOT/one-drop-lab/art/fonts"
TMP="$(mktemp)"
trap 'rm -f "$TMP"' EXIT

if [[ ! -f "$SRC/Pretendard-Regular.otf" ]]; then
  echo "원본 폰트가 없습니다: $SRC/Pretendard-Regular.otf" >&2
  echo "docs/fonts-original에 원본 Pretendard 폰트를 두세요." >&2
  exit 1
fi

python3 - "$ROOT" "$TMP" <<'PY'
from pathlib import Path
import sys

root = Path(sys.argv[1])
out = Path(sys.argv[2])
chars: set[str] = set()

roots = [root / "one-drop-lab", root / "docs"]
skip_dirs = {"addons", "build", ".godot", "screenshots"}
exts = {".gd", ".tscn", ".tres", ".godot", ".md", ".cfg"}
for base in roots:
    for path in base.rglob("*"):
        if not path.is_file() or path.suffix.lower() not in exts:
            continue
        if any(part in skip_dirs for part in path.parts):
            continue
        try:
            chars.update(path.read_text(encoding="utf-8"))
        except UnicodeDecodeError:
            continue

# Always include printable ASCII, common UI symbols, and Hangul jamo.
chars.update(chr(c) for c in range(0x20, 0x7F))
chars.update("★☆↑↓←→↻…·—–“”‘’《》〈〉「」『』【】〔〕（）［］｛｝！？，．：；～％＆＊＃＠＋－＝／｜＜＞＾｀")
chars.update(chr(c) for c in range(0x3000, 0x3040))
chars.update(chr(c) for c in range(0x3131, 0x318F))
chars.update(chr(c) for c in range(0xFF01, 0xFF5F))

# Keep the file ordered and stable for reproducible subsets.
text = "".join(sorted(chars))
out.write_text(text, encoding="utf-8")
print(f"서브셋 문자 수: {len(chars)}")
PY

for weight in Regular Bold; do
  uvx --from fonttools pyftsubset "$SRC/Pretendard-$weight.otf" \
    --text-file="$TMP" \
    --output-file="$DST/Pretendard-$weight.otf" \
    --layout-features='*' \
    --no-hinting \
    --drop-tables+=DSIG
done

echo "폰트 서브셋 완료"
ls -lh "$DST/Pretendard-Regular.otf" "$DST/Pretendard-Bold.otf"
