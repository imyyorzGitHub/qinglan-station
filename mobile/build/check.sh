#!/usr/bin/env bash
# Local-only acceptance suite. No platform credentials, upload or submission.
set -euo pipefail
cd "$(dirname "$0")"/..
work="${HARBOUR_WORK:-$PWD/.private}"
export PATH="$work/venv/bin:$work/web/node_modules/.bin:$PATH"
export NODE_PATH="$work/web/node_modules"
export PYTHONPATH="$work/py:$PWD/build:$PWD/tests"
export PYTHONDONTWRITEBYTECODE=1
export OPENBLAS_NUM_THREADS=1
target="$work/test"
archive="$work/Windbell.zip"
results="${HARBOUR_RESULTS:-$work/results}"
mkdir -p "$results"
test -f "$archive" || { echo "Build the release first with bash build/make.sh" >&2; exit 1; }
FAST=1 bash build/make.sh --probe
failures=()
total=0
run_case(){
    local key="$1"
    shift
    total=$((total + 1))
    printf 'Running %s\n' "$key"
    if "$@" >"$results/$key.log" 2>&1; then
        printf 'PASS %s\n' "$key"
    else
        failures+=("$key")
        printf 'FAIL %s\n' "$key" >&2
        tail -n 15 "$results/$key.log" >&2
    fi
}
run_kit() (
    # A custom WebKit library path, if needed, stays out of Chromium and Node.
    if [[ -n "${WEBKIT_LIBS:-}" ]]; then
        export LD_LIBRARY_PATH="$WEBKIT_LIBS${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
    fi
    python3 -u "$@" --engine webkit
)
run_case package python3 -u tests/archive.py "$archive"
run_case poses python3 -u tests/poses.py "$archive"
run_case pace python3 -u tests/pacing.py
run_case economy python3 -u tests/economy.py "$target"
run_case model python3 -u tests/loaf_math.py "$target"
run_case contracts python3 -u tests/host_contract.py "$target"
run_case chromium python3 -u tests/release.py "$archive" --out "$results/chromium"
run_case webkit run_kit tests/release.py "$archive" --out "$results/webkit"
run_case packets python3 -u tests/startup.py "$archive"
run_case packets-webkit run_kit tests/startup.py "$archive"
run_case touches python3 -u tests/thumbs.py "$target" --shots "$results/touches"
run_case paths python3 -u tests/paths.py "$target"
run_case framing python3 -u tests/framing.py "$target"
run_case recovery python3 -u tests/lifecycle.py "$target" --frames "$results/recovery"
run_case chapter python3 -u tests/chapter.py "$target" --route split --shots "$results/chapter"
run_case keeper python3 -u tests/firstloaf.py "$target" --fast --pies 2 --reload
if [[ "${1:-}" != "--quick" ]]; then
    run_case shopkeeper-layout python3 -u tests/loaf_layout.py "$target" -o "$results/shopkeeper-layout.json"
    run_case shopkeeper-hands python3 -u tests/loaf_edges.py "$target" --case hands
    run_case shopkeeper-independent python3 -u tests/loaf_edges.py "$target" --case independent
    run_case shopkeeper-storage python3 -u tests/loaf_edges.py "$target" --case storage
    run_case keeper-rolls python3 -u tests/firstloaf.py "$target" --size 320x568 --fast --pies 0
    run_case keeper-mix python3 -u tests/firstloaf.py "$target" --size 375x667 --fast --pies 1
    run_case keeper-pies python3 -u tests/firstloaf.py "$target" --size 640x320 --fast --pies 3
    run_case layout python3 -u tests/layout.py "$target" -o "$results/layout.json"
    run_case rotation python3 -u tests/rotation.py "$target"
    run_case press python3 -u tests/press.py "$target" "$results/press"
    run_case facade python3 -u tests/facade.py "$target" --shots "$results/shop"
    run_case audio-chromium python3 -u tests/listen.py "$target"
    run_case audio-webkit run_kit tests/listen.py "$target"
    run_case rolls python3 -u tests/chapter.py "$target" --route rolls --size 320x568 --fast
    run_case pies python3 -u tests/chapter.py "$target" --route pies --size 640x320 --fast
    run_case flowers python3 -u tests/nectar.py "$target" --frames "$results/flowers"
    run_case sugar python3 -u tests/nectar.py "$target" --land --fast
    run_case tickets python3 -u tests/daypass.py "$target" --fast
    run_case saved python3 -u tests/daypass.py "$target" --saved --size 640x320 --fast
    run_case harbour python3 -u tests/excursions.py "$target" --fast
    run_case harbour-wide python3 -u tests/excursions.py "$target" --size 640x320 --fast
    run_case draws python3 -u tests/draw_budget.py "$target" -o "$results/draws.json"
    run_case orbit python3 -u tests/orbit.py "$target" -o "$results/orbit.json"
    run_case mask python3 -u tests/orbit.py "$target" --mask -o "$results/mask.json"
    run_case memory python3 -u tests/resources.py "$target" --repetitions 25 -o "$results/memory.json"
fi
if ((${#failures[@]}));then
    printf 'Failed (%d/%d) %s\n' "${#failures[@]}" "$total" "${failures[*]}" >&2
    exit 1
fi
printf 'PASS all %d local checks\n' "$total"
