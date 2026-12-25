extends "res://tests/passage.gd"
## Watch the same turn from deck level, the chase camera and overhead.
var wash
var vessel
var high_water=0
var peak=0
func frame(name,p,look,field):
    var pos=vessel.hull.position
    var orient=Basis(Vector3.UP,sea.yaw)
    g.lens.staging(pos+orient*p,pos+orient*look,field,.0)
    g.lens.tick(.017)
    await photo(name)
    v.lens.sail(g,.0,sea,vessel,true)
    g.lens.tick(.016)
func observe(seconds):
    for i in ceili(seconds/dt):
        var part=seconds/ceili(seconds/dt)
        step(part)
        peak=maxi(peak,g.life.used)
        high_water=maxi(high_water,wash.hull_path.size())
func run():
    flags=OS.get_cmdline_user_args()
    prefix="wash"
    dt=1./30.
    for opt in flags:
        if opt.begins_with("fps="):dt=1./float(opt.substr(4))
        if opt.begins_with("prefix="):prefix=opt.substr(7)
    await boot()
    g.touch="touch" in flags
    v.board(0)
    v.skip()
    vessel=v.ship
    wash=vessel.wash
    if "late" in flags:g.land.daylight(.682)
    if "night" in flags:g.land.daylight(.952)
    observe(2.761)
    var start=wash.splashes
    await photo("start")
    g.hands.hidden=true
    keys.press(KEY_E)
    observe(1.414)
    keys.keys[KEY_SPACE]=true
    var early=wash.hull_path.size()
    observe(.217)
    await photo("catch")
    observe(.123)
    await frame("blade",Vector3(-3.67,.64,-1.38),Vector3(-2.14,.305,.093),27.6)
    await frame("rise",Vector3(-4.91,.41,-1.41),Vector3(-.322,.632,.371),42.)
    observe(.372)
    await photo("foam")
    observe(1.1)
    await frame("oars",Vector3(2.313,3.1,6.723),Vector3(.0,.537,.312),40.3)
    observe(1.37)
    check(wash.splashes-start>=4,"oars wet "+str(wash.splashes))
    check(wash.drops.size()>0 and wash.discs.size()>0,"splashes")
    keys.press(KEY_E)
    observe(1.87)
    await photo("wake")
    keys.keys[KEY_A]=true
    observe(.86)
    keys.keys.erase(KEY_A)
    observe(.643)
    await photo("turn")
    await frame("high",Vector3(.0,13.43,-2.33),Vector3(.0,.0,-2.816),58.4)
    await frame("side",Vector3(8.12,5.1,-1.47),Vector3(.0,.717,-2.214),46.2)
    await frame("prow",Vector3(-1.257,1.216,5.23),Vector3(.0,.927,-1.16),43.)
    check(wash.hull_path.size()>=7,"stored path")
    keys.keys.clear()
    keys.keys[KEY_S]=true
    observe(1.438)
    await photo("brake")
    observe(5.736)
    check(wash.drops.is_empty() and wash.discs.is_empty(),"settled")
    check(wash.hull_path.is_empty() and not wash.graphic.visible,"faded path")
    check(high_water<115 and peak<g.life.MAX,"bounded")
    print("Wake ",early," at first turn, ",wash.splashes-start," entries. Pool ",peak," / ",g.life.MAX,", slices ",high_water)
    end_trip()
