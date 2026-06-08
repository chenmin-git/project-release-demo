#!/usr/bin/env bash
set -euo pipefail

ROOT="${1:-$(pwd)}"
cd "$ROOT"

echo "== git status =="
git status --short --branch || true

echo
echo "== remotes =="
git remote -v || true

echo
echo "== ignored files sample =="
git status --ignored --short | sed -n '1,120p' || true

echo
echo "== likely project commands =="
find . -maxdepth 3 -name package.json -not -path '*/node_modules/*' -print | while read -r pkg; do
  echo "-- ${pkg}"
  node -e "const p=require(process.argv[1]); console.log(p.scripts||{})" "$pkg" 2>/dev/null || true
done
find . -maxdepth 3 \( -name pom.xml -o -name build.gradle -o -name build.gradle.kts \) -print

echo
echo "== likely secrets or placeholders =="
rg -n \
  'ghp_|github_pat_|gitee|access_token|AKIA|AIza|SECRET|TOKEN|PASSWORD|DB_PASSWORD|SPARK_API_PASSWORD|api[-_]?key' \
  . \
  -g '!**/node_modules/**' \
  -g '!**/target/**' \
  -g '!**/dist/**' \
  -g '!**/*.mp4' \
  -g '!**/*.png' \
  -g '!**/*.jpg' \
  -g '!**/*.jpeg' \
  -g '!**/*.webp' || true

echo
echo "== large tracked/untracked candidates =="
find . -path '*/node_modules' -prune -o -path '*/target' -prune -o -path '*/dist' -prune -o -type f -size +20M -print
