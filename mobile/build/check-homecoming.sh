#!/usr/bin/env bash
# Local acceptance only. No account, upload, submission, or publication.
set -euo pipefail
cd "$(dirname "$0")"/..
work="${HARBOUR_WORK:-$PWD/.private}"
export PATH="$work/venv/bin:$work/web/node_modules/.bin:$PATH"
export NODE_PATH="$work/web/node_modules"
export PYTHONPATH="$work/py:$PWD/build:$PWD/tests"
export PYTHONDONTWRITEBYTECODE=1 OPENBLAS_NUM_THREADS=1
suite="$work/homecoming"
results="${HARBOUR_RESULTS:-$suite/results}"
archive="$suite/Windbell.zip"
page="$suite/Windbell.html"
quick=0
mcp=0
for flag in "$@"; do
    case "$flag" in
        --quick) quick=1 ;;
        --mcp) mcp=1 ;;
        *) echo 'Usage: bash build/check-homecoming.sh [--quick] [--mcp]' >&2; exit 2 ;;
    esac
done
mkdir -p "$results"
bash build/make.sh --homecoming
FAST=1 bash build/make.sh --homecoming --probe
python3 tests/archive.py "$archive"
python3 tests/poses.py "$archive"
python3 build/playfile.py "$archive" "$page"
python3 -u tests/homecoming.py --bundle "$suite/test" --fast
python3 -u tests/homecoming_hands.py "$suite/test"
python3 -u tests/homecoming_layout.py "$suite/test" -o "$results/layouts.json"
python3 -u tests/voyage.py "$suite/test" --fast --rotate
python3 -u tests/voyage_render.py "$suite/test" --out "$results/workload.json"
python3 -u tests/resources.py "$suite/test" --homecoming -o "$results/allocations.json"
python3 -u tests/homecoming_layout.py "$suite/test" --voyage -o "$results/voyage-layouts.json"
for engine in chromium webkit; do
    (
        if [[ "$engine" == webkit && -n "${WEBKIT_LIBS:-}" ]]; then
            export LD_LIBRARY_PATH="$WEBKIT_LIBS${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
        fi
        python3 -u tests/startup.py "$archive" --engine "$engine"
        python3 -u tests/voyage_audio.py "$suite/test" --engine "$engine"
        python3 -u tests/voyage_browser.py "$archive" --engine "$engine"
    )
done
player(){
    local engine="$1" dest="$2"
    shift 2
    (
        if [[ "$engine" == webkit && -n "${WEBKIT_LIBS:-}" ]]; then
            export LD_LIBRARY_PATH="$WEBKIT_LIBS${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
        fi
        python3 -u tests/homecoming_release.py "$archive" --engine "$engine" --out "$results/$dest" "$@"
    )
}
if ((quick)); then
    player chromium desk --route silk --turn
    player webkit small --route wave --size 320x568
else
    player chromium bow --route silk --through --turn
    player webkit bell --route bell --through
    player webkit wave --route wave --size 320x568 --through
    player webkit standalone --route bell --page "$page" --through
    player chromium single-wide --route silk --page "$page" --through --turn
fi
if ((mcp)); then
    python3 -u tests/minitool.py "$archive" --homecoming --out "$results/simulator"
fi
printf 'Checked %s and %s\n' "$archive" "$page"
