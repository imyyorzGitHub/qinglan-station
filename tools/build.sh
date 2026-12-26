#!/usr/bin/env bash
# Build from committed resources. Font masters and Blender are optional.
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p build/{site,linux,win,mac,logs}
: "${GODOT:=godot}"
"$GODOT" --version
cd game
"$GODOT" --headless --import > ../build/logs/import.log 2>&1
if [[ $# == 0 ]]; then set -- Web Linux Windows macOS; fi
for preset in "$@"; do
  case "$preset" in
    Web) out=site/index.html ;;
    Linux) out=linux/Windbell.x86_64 ;;
    Windows) out=win/Windbell.exe ;;
    macOS) out=mac/Windbell.zip ;;
    *) echo 'Usage: tools/build.sh [Web] [Linux] [Windows] [macOS]' >&2; exit 2 ;;
  esac
  echo "Exporting $preset"
  log="../build/logs/$preset.log"
  if ! "$GODOT" --headless --export-release "$preset" "../build/$out" > "$log" 2>&1; then
    tail -n 25 "$log" >&2; exit 1
  fi
  grep -E '(^ERROR|^WARNING|^SCRIPT ERROR)' "$log" | head -n 10 || true
  if grep -qE '^(SCRIPT ERROR|ERROR):' "$log"; then exit 1; fi
  test -s "../build/$out"
  if [[ $preset == Web ]]; then
    python3 ../tools/windowseat.py ../build/site
    python3 ../tools/shipments.py ../build/site
    python3 ../tools/serve.py --pack
    mkdir -p ../build/site/licenses
    cp -p ../licenses/*.[tT][xX][tT] ../build/site/licenses/
    cp -p assets/fonts/posthand.gd ../build/site/licenses/Posthand-Strokes.txt
  fi
  if [[ $preset == Linux ]]; then chmod 755 "../build/$out"; fi
done
