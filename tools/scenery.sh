#!/usr/bin/env bash
# Rebuild the modelling sources and the game assets they generate.
# This overwrites generated .blend and .glb files. Back up manual edits first.
set -euo pipefail
cd "$(dirname "$0")/.."
: "${BLENDER:=blender}" "${GODOT:=godot}" "${PYTHON:=python3}" "${CXX:=c++}" "${THREADS:=2}"
mkdir -p build/logs
workshops=(children neighbours costumes friends finches landmarks village treasures orchard distance airmail visits loft railway shoreline windcar fairs bloom market lastnight keepsakes courier rainwear hamper hearth shopfront veranda awning honeysuckle festoons dinghy citron catering silverwing umineko shortcrust terrace rockpool printing presshands peal dining milkround oldcoach sea_book goodmorning petals lastsummer seltzer pressure confluence flowerboat sunveil skywhale magiclantern windtheatre shingle skyfish planish broom florist pochade wafer marquetry homer aviary airletter swallow parlour signallamp frills headroom tallybox biscuit miniatures rooftop keepsakecity)
make_prop() {
    local file="$1"
    local log="build/logs/blender-$file.log"
    printf 'Modelling %s\n' "$file"
    if ! "$BLENDER" -b -t "$THREADS" --python-exit-code 1 -P "art/$file.py" > "$log" 2>&1; then
        tail -30 "$log" >&2
        return 1
    fi
    grep 'Built ' "$log" || true
    if [[ "$file" == miniatures ]]; then
        "$CXX" -O3 -std=c++17 -fopenmp art/facades.cpp -o build/panels -lembree4 -lzstd
        OMP_NUM_THREADS="$THREADS" build/panels build/counters.bin game/assets/town/shopfronts.field
    fi
    if [[ "$file" == treasures ]]; then
        "$BLENDER" -b art/props/things.blend -t "$THREADS" --python-exit-code 1 -P art/glaze.py
        "$BLENDER" -b art/props/things.blend -t "$THREADS" --python-exit-code 1 -P art/bell_fit.py
    fi
}
bake_loft() {
    "$BLENDER" -b art/town/attic.blend -t "$THREADS" --python-exit-code 1 -P art/loft_bake.py
}
bake_parlour() {
    "$BLENDER" -b art/town/parlour.blend -t "$THREADS" --python-exit-code 1 -P art/parlour_bake.py
    "$CXX" -O3 -std=c++17 -fopenmp art/porcelain.cpp -o build/porcelain -lembree4 -lzstd
    OMP_NUM_THREADS="$THREADS" build/porcelain
}
bake_canopy() {
    # The wind also modulates leaf tint. Use the same clock on every bake.
    "$GODOT" --path game --audio-driver Dummy --disable-vsync --fixed-fps 30 --resolution 320x180 --script res://tests/bake_canopy.gd
}
bake_walls() {
    make_prop facades
    "$CXX" -O3 -std=c++17 -fopenmp art/facades.cpp -o build/facades -lembree4 -lzstd
    OMP_NUM_THREADS="$THREADS" build/facades
}
bake_island() {
    "$GODOT" --headless --path game --script res://tests/cumulus.gd -- save
    "$GODOT" --headless --path game --script res://tests/occlusion.gd
    "$CXX" -O3 -std=c++17 -fopenmp art/horizon.cpp -o build/horizon -lembree4
    OMP_NUM_THREADS="$THREADS" build/horizon
    "$GODOT" --headless --path game --script res://tests/occlusion.gd -- compress
    "$GODOT" --headless --path game --script res://tests/bake_daylight.gd
    "$GODOT" --headless --path game --script res://tests/post_altitude.gd -- save
}
case "${1:-help}" in
    all)
        "$PYTHON" art/landforms.py
        OPENBLAS_NUM_THREADS=1 "$PYTHON" art/contours.py
        "$PYTHON" art/citrus_shore.py
        for file in "${workshops[@]}"; do make_prop "$file"; done
        bake_loft
        bake_parlour
        bake_walls
        "$GODOT" --headless --path game --import
        bake_canopy
        bake_island ;;
    outdoors)
        "$GODOT" --headless --path game --import
        bake_island ;;
    attic) bake_loft ;;
    parlour) bake_parlour ;;
    facades) bake_walls; "$GODOT" --headless --path game --import ;;
    canopy) bake_canopy ;;
    hills)
        "$PYTHON" art/landforms.py
        OPENBLAS_NUM_THREADS=1 "$PYTHON" art/contours.py
        "$PYTHON" art/citrus_shore.py ;;
    models)
        shift
        if [[ $# -eq 0 ]]; then set -- "${workshops[@]}"; fi
        for file in "$@"; do
            [[ " ${workshops[*]} " == *" $file "* ]] || { echo "Unknown workshop: $file" >&2; exit 2; }
            make_prop "$file"
        done
        "$GODOT" --headless --path game --import ;;
    *) echo "Usage: tools/scenery.sh all | models [${workshops[*]}] | hills | outdoors | canopy | attic | parlour | facades" ;;
esac
