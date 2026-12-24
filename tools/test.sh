#!/usr/bin/env bash
# Local, disposable save. The scene runner only activates inside the editor.
set -euo pipefail
cd "$(dirname "$0")/.."
: "${GODOT:=godot}"
dest="$PWD/build/qa"
mkdir -p "$dest"
function run_qinglan_check() {
  local id="$1"
  local expected="$2"
  shift 2
  local log="$dest/$id.log"
  if ! "$@" > "$log" 2>&1 || grep -qE '^(SCRIPT ERROR|ERROR|FATAL):|^LAYOUT ' "$log" || ! grep -qE "$expected" "$log"; then
    tail -55 "$log" >&2
    exit 1
  fi
  echo "$id passed."
  grep -E '^(GAME TESTS|LP checks|All independent|WEB PASS)' "$log" || true
}
run_qinglan_check import 'DONE' "$GODOT" --headless --path game --import
run_qinglan_check lp '^LP checks [[:digit:]]+ errors 0' "$GODOT" --headless --path game -s tests/test_linear.gd
export QINGLAN_QA="$dest/screens"
run_qinglan_check headless '0 errors; layout warnings 0' "$GODOT" --headless --path game --quit-after 1800 -- --test --all
for extra in "$@"; do
  case "$extra" in
    graphics) run_qinglan_check graphics '0 errors; layout warnings 0' "$GODOT" --path game --resolution 1440x810 --audio-driver Dummy --disable-vsync --quit-after 1800 -- --test --all ;;
    solver) run_qinglan_check highs 'All independent checks passed' python3 tests/check_solutions.py ;;
    web) run_qinglan_check web 'WEB PASS' python3 tests/web_smoke.py ;;
    *) echo 'Usage: bash tools/test.sh [graphics] [solver] [web]' >&2; exit 2 ;;
  esac
done
