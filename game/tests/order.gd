extends "res://tests/crossing.gd"
func run():
    flags=OS.get_cmdline_user_args()
    game_day=2
    dt=.0528
    prefix="order"
    for opt in flags:
        if opt.begins_with("prefix="):prefix=opt.substr(7)
        if opt.begins_with("day="):game_day=int(opt.substr(4))
        if opt.begins_with("fps="):dt=1./float(opt.substr(4))
    g=Game.new()
    g.test_mode=true
    g.benchmark=true
    g.no_input=true
    root.add_child(g)
    await g.booted
    b=g.book
    f=g.fairs
    keys=g.hands
    h=g.hero
    v=g.voyage
    sea=v.sea
    a=v.walk
    g.play()
    g.film.skip()
    if "touch" in flags:g.touch=true
    if "large" in flags:g.prefs.large=true
    if "reduced" in flags:g.prefs.reduced=true
    if "pad" in flags:keys.pad=true
    b.delivered=true
    b.cat_friend="nocat" not in flags
    b.water=true
    b.gates=[0,2,0]
    sell([0,1,0,1])
    check(b.mend(),"payday")
    b.rang=true
    b.home=true
    b.letters=[4]
    if "hat" not in flags:b.clothes=2 if "sailor" in flags else 1
    for d in range(1,game_day):
        b.dawn()
        if d<game_day-1 or "sunset" in flags or "sleep" in flags:sell([0,0,1,1])
    var order=[0,1,3]
    if "pair" in flags:order=[3,4]
    if "three" in flags:order=[0,1,2]
    if "one" in flags:order=[3]
    if "drink" in flags:order=[2]
    if "two" in flags:order=[4,1]
    for k in order:check(Cargo.add(b,k),"add")
    check(Cargo.dock(b),"dock")
    if "sleep" in flags:b.dawn()
    g.sync()
    step(.81)
    if "dock" in flags:h.warp(g.town.landmarks.dock,.26)
    else:h.warp(g.land.at(-5.363,2.887),-2.88)
    g.lens.snap_angle(.525,.223,3.78)
    g.lens.pursuit(.0)
    step(.997)
    g.banner_time=.0
    await photo("at_home")
    resume("unopened")
    await delivery()
    end_trip()
