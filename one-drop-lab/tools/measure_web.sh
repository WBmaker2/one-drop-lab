#!/usr/bin/env bash
set -euo pipefail

OUT="${1:-$(cd "$(dirname "$0")/../.." && pwd)/one-drop-lab/build/web}"
if [[ ! -f "$OUT/index.wasm" ]]; then
  echo "웹 빌드가 없습니다. 먼저 tools/build_web.sh를 실행하세요: $OUT" >&2
  exit 1
fi

python3 - "$OUT" <<'PY'
import gzip
import os
import sys

root = sys.argv[1]
# Files a browser actually requests for this export.
files = [
    "index.html",
    "index.js",
    "index.wasm",
    "index.pck",
    "index.png",
    "index.icon.png",
    "index.apple-touch-icon.png",
    "index.audio.worklet.js",
    "index.audio.position.worklet.js",
]
rows = []
total_raw = 0
total_wire = 0
for name in files:
    path = os.path.join(root, name)
    if not os.path.exists(path):
        continue
    raw = os.path.getsize(path)
    if name.endswith((".wasm", ".pck", ".js", ".html")):
        with open(path, "rb") as f:
            wire = len(gzip.compress(f.read(), 9))
    else:
        wire = raw
    rows.append((name, raw, wire))
    total_raw += raw
    total_wire += wire

print("웹 빌드 크기 (gzip 전송 가정)")
print(f"{'파일':32} {'원본':>10} {'전송':>10}")
for name, raw, wire in rows:
    print(f"{name:32} {raw/1024/1024:9.2f}M {wire/1024/1024:9.2f}M")
print("-" * 56)
print(f"{'합계':32} {total_raw/1024/1024:9.2f}M {total_wire/1024/1024:9.2f}M")
print()
print(f"전송 예산 15MB: {'통과' if total_wire <= 15*1024*1024 else '초과'} (wasm 자체는 엔진 크기)")
print("목표: 일반 학교 와이파이에서 첫 화면 5초 이내. tools/serve_web.py로 실제 로딩을 확인하세요.")
PY
