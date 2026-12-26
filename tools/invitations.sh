#!/usr/bin/env bash
# Recreate the timetable from fresh starts. Keeps the
# printed PNG souvenirs separate so they don't inflate the game upload.
set -euo pipefail
cd "$(dirname "$0")/.."
: "${GODOT:=godot}"
out=build/trips
mkdir -p "$out"
rides() {
    recipe="$1"
    shift
    log="$out/run-$recipe.log"
    "$GODOT" --path game --headless -s res://tests/waybills.gd -- prefix=trips/ride "recipe=$recipe" "$@" >"$log" 2>&1
    grep '^Ticket ' "$log"
    ! grep -E 'ERROR|^FAIL' "$log" && grep -q '^PASS' "$log" || { tail "$log" >&2;exit 1; }
}
if [[ ${1:-} != --pack ]];then
    rides 0 days=2 cat flowers tea
    rides 1
    rides 2
    rides 3 hand cat trayvisit postmark
    log="$out/run-summer.log"
    "$GODOT" --path game --headless -s res://tests/long_summer.gd -- days=5 print prefix=trips/ride >"$log" 2>&1
    grep '^Ticket ' "$log"
    ! grep -E 'ERROR|^FAIL' "$log" && grep -q '^PASS' "$log" || { tail "$log" >&2;exit 1; }
    log="$out/run-raincheck.log"
    "$GODOT" --path game --headless -s res://tests/raincheck.gd -- print slow >"$log" 2>&1
    grep '^Ticket ' "$log"
    ! grep -E 'ERROR|^FAIL' "$log" && grep -q '^RAIN .* 0 failures' "$log" || { tail "$log" >&2;exit 1; }
    log="$out/run-two-mornings.log"
    "$GODOT" --path game --headless -s res://tests/two_mornings.gd -- print prefix=trips/ride >"$log" 2>&1
    grep '^Ticket ' "$log"

    log="$out/run-float.log"
    "$GODOT" --path game --headless -s res://tests/puntticket.gd >"$log" 2>&1
    grep '^Ticket ' "$log"
    ! grep -E 'ERROR|^FAIL' "$log" && grep -q '^PASS' "$log" || { tail "$log" >&2;exit 1; }
fi
python3 - <<'PY'
from pathlib import Path
import json
routes = "breeze oneleft goodmorning night attic soda picnic tram whale table shells tongue punt postmark solstice raincheck wingpost echo".split()
journey = {k: json.loads(Path(f"build/trips/ride-{k}.json").read_text()) for k in routes}
for row in journey.values():
    row.setdefault('flowerboat',False)
assert len(journey['punt']['cellar'])==3
assert journey['postmark']['flour_dab'] == 1
assert journey['postmark']['tender'] == 9 and journey['postmark']['tray'].count(1) == 3
assert journey['solstice']['day']==5 and journey['solstice']['departures'] & 16
assert journey['solstice']['tray']==[0,1,0,1] and journey['solstice']['phase']==0
assert 'lane:postmark' not in journey['postmark']['tutorial']
assert all(x['introduced'] and x['revision'] == 1 for x in journey.values())
assert journey['oneleft']['tray'] == [0, 0, 0]
assert [journey[x]['tender'] for x in ('shells','tongue')] == [8,10]
assert journey['night']['home'] and journey['attic']['indoors']
assert journey['tram']['wind_car']
assert journey['raincheck']['bags']==23 and journey['raincheck']['wheels'][3]
assert journey['raincheck']['run_sheet']==[[1,0,1,2,0,1],0,False]
assert journey['wingpost']['tickets']==[0,0,[0,1,2,1,0,2]]
assert journey['wingpost']['vanes']==45 and journey['wingpost']['bags']==23
assert journey['echo']['vanes']==63 and journey['echo']['bags']==49
assert journey['echo']['day']==4 and journey['echo']['wheels'][3] and journey['echo']['tender']==24
# Each row stands alone, keeping changes in one route easy to review.
lines = [json.dumps({k:v}, ensure_ascii=False, separators=(',',':'), sort_keys=True)[1:-1] for k,v in journey.items()]
Path("game/assets/souvenirs/excursions.field").write_text("{\n"+",\n".join(lines)+"\n}\n")
PY
