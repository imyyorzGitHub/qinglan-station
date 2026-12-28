#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"/..
work="${HARBOUR_WORK:-$PWD/.private}"
export PATH="$work/venv/bin:$work/web/node_modules/.bin:$PATH"
export NODE_PATH="$work/web/node_modules"
export PYTHONPATH="$work/py:$PWD/build:$PWD/tests"
export PYTHONDONTWRITEBYTECODE=1
export OPENBLAS_NUM_THREADS=1
g=${GODOT:-godot}
cache="$work/dev"
if [[ ! -s "$cache/libmeshopt.so" ]];then
    echo 'Run bash build/prepare.sh first' >&2
    exit 1
fi
if [[ ! -e ../game/.godot/imported ]] ; then
    "$g" --headless --path ../game --import
fi
if [[ "${FAST:-0}" != 1 || ! -e "$cache/sculpt.dat" ]] ; then
    "$g" --headless --path ../game --script "$PWD/build/sample.gd" -- "$cache/poses.json"
    python3 build/geometry.py "$cache"
fi
if [[ "${1:-}" == --probe ]]; then
    python3 build/pack.py "$cache" "$work/test" --probe
else
    python3 build/pack.py "$cache" "$work/run" --archive "$work/Windbell.zip"
fi
