#!/bin/sh
# Builds a release web export and packs it for upload.
#   tools/package_web.sh            -> dist/labyrinth-hunter-web-VERSION-YYYYMMDD.zip
# Set GODOT to use another Godot binary.
set -eu
cd "$(dirname "$0")/.."
GODOT="${GODOT:-/Applications/Godot.app/Contents/MacOS/Godot}"
STAMP="$(date +%Y%m%d)"
OUT="dist/labyrinth-hunter-web-$(cat VERSION)-$STAMP"

"$GODOT" --headless --path . -s res://tools/stamp_version.gd >/dev/null || { echo "bad VERSION file"; exit 1; }
echo "1/4 running tests"
"$GODOT" --headless --path . --import >/dev/null 2>&1
"$GODOT" --headless --path . -s res://tests/run_tests.gd 2>&1 | grep -E 'FAIL|tests,' || true
"$GODOT" --headless --path . -s res://tests/run_tests.gd >/dev/null 2>&1 || { echo "tests failed, not packaging"; exit 1; }

echo "2/4 exporting"
rm -rf build/web "$OUT" "$OUT.zip"
mkdir -p build/web "$OUT"
touch build/.gdignore
"$GODOT" --headless --path . --export-release Web build/web/index.html >/dev/null 2>&1

echo "3/4 checking"
for f in index.html index.js index.wasm index.pck; do
  [ -s "build/web/$f" ] || { echo "missing build/web/$f"; exit 1; }
done
if strings build/web/index.pck | grep -qE '^res://(tests|openspec|server|models/originals|daysky)'; then
  echo "export contains development files"; exit 1
fi

echo "4/4 packing"
cp build/web/* "$OUT"/
cp tools/DEPLOY.txt "$OUT"/DEPLOY.txt
touch "$OUT"/.nojekyll   # GitHub Pages: serve files as they are
(cd "$OUT" && zip -qr "../$(basename "$OUT").zip" . -x '.DS_Store')
(cd dist && shasum -a 256 "$(basename "$OUT").zip" > "$(basename "$OUT").zip.sha256")
du -h "$OUT.zip"
echo "$OUT.zip"
