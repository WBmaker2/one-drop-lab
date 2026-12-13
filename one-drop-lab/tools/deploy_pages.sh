#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
"$ROOT/one-drop-lab/tools/build_web.sh"

REMOTE="$(git -C "$ROOT" remote get-url origin)"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
cp -R "$ROOT/one-drop-lab/build/web/." "$TMP/"
touch "$TMP/.nojekyll"

cd "$TMP"
git init -b gh-pages >/dev/null
git add .
git -c user.name="$(git -C "$ROOT" config user.name || echo WBmaker2)" \
    -c user.email="$(git -C "$ROOT" config user.email || echo WBmaker2@users.noreply.github.com)" \
    commit -m "Deploy 한 방울 연구소" >/dev/null
git remote add origin "$REMOTE"
git push --force origin gh-pages

echo "Deployed to: https://wbmaker2.github.io/one-drop-lab/"
