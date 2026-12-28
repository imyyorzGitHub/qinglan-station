#!/usr/bin/env bash
# Reproducible Linux build prerequisites. Never part of the H5 package.
set -euo pipefail
cd "$(dirname "$0")"/..
work="${HARBOUR_WORK:-$PWD/.private}"
mkdir -p "$work"/{web,dev}
python3 -m venv "$work/venv"
"$work/venv/bin/python" -m pip install --disable-pip-version-check -r build/requirements.txt
npm install --prefix "$work/web" --ignore-scripts --no-audit --no-fund --save-exact \
  tiny-inflate@1.0.3 acorn@8.15.0 terser@5.44.1
if [[ ! -d "$work/mesh/.git" ]]; then
    git clone --depth 1 --branch v1.2 https://github.com/zeux/meshoptimizer.git "$work/mesh"
fi
test "$(git -C "$work/mesh" rev-parse HEAD)" = 9d9890c73011d75920af614485296d1e03e95448
(
    cd "$work/mesh/src"
    c++ -O3 -std=c++17 -fPIC -shared \
      simplifier.cpp vcacheoptimizer.cpp vfetchoptimizer.cpp indexgenerator.cpp allocator.cpp \
      -o "$work/dev/libmeshopt.so"
)
echo "Ready to run bash build/make.sh"
