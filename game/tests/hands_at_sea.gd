extends "res://tests/crossing.gd"
var total={}
func run():
    flags=OS.get_cmdline_user_args()
    prefix="tend"
    dt=1./37.
    for opt in flags:
        if opt.begins_with("prefix="):prefix=opt.substr(7)
        if opt.begins_with("fps="):dt=1./float(opt.substr(4))
    g=Game.new()
    g.benchmark=true
    g.test_mode=true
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
    b.delivered=true
    b.water=true
    b.gates=[0,2,0]
    sell([0,0,1,1])
    b.mend()
    b.rang=true
    b.home=true
    b.cat_friend=true
    b.letters=[4]
    if "sailor" in flags:b.clothes=2
    if "apron" in flags:b.clothes=1
    b.dawn()
    g.sync()
    step(.32)
    v.arrive(g.town.isle.locations.lark)
    sea.target=0
    a.first=false
    g.banner_time=.0
    step(.586)
    if "stand" in flags:await at_window()
    if "just" not in flags:
        for key in ["brine","lemon0","lemon1","lemon2"]:
            await pick_one(key)
    for k in total:check(total[k][0]<.0095,k+" contact "+str(total[k]))
    print("Hands ",total)
    end_trip()
func pick_one(key):
    h.warp(a.shore.locations[key],.33)
    g.lens.pursuit(.0)
    step(.442)
    a.begin(key)
    var artist=a.forage
    if key=="brine" and "report" in flags:print("Level ",artist.low," above boots")
    var label="fl" if key=="brine" else "ls"+key[-1]
    var local=.0
    var j=0
    for t in [.233,.639,.817,1.057,1.376,1.652,1.934,2.243,2.563,3.017]:
        step(t-local)
        await photo(label+str(j))
        j+=1
        local=t
    for k in artist.records:
        var prev=total.get(k,[.0,.0])
        if artist.records[k][0]>prev[0]:total[k]=artist.records[k]
    check(a.action=="" and b.freight.size()==1,"finished "+key)
    var v0=b.freight[0] if not b.freight.is_empty() else -1
    a.undo()
    check(b.freight.is_empty(),"removed")
    if key!="brine" and v0>=0:
        check(a.shore.stash[v0].position.distance_to(a.shore.gnarl[v0])<.04,"fruit restored")
func at_window():
    var second="second" in flags
    b.soda=second
    a.restore()
    h.warp(a.shore.locations.kiosk,.0)
    g.lens.pursuit(.0)
    step(.483)
    a.begin("kiosk")
    var pour=a.soda
    var j=0
    for t in [.264,.561,.896,1.122,1.52,1.796,2.18,2.531,3.228,3.88,4.543,4.839]:
        if t>=pour.t:step(t-pour.t)
        await photo("pop"+str(j))
        j+=1
    step(1.77)
    check(pour.waiting,"time to choose")
    await photo("choose")
    if "plain" not in flags:
        keys.press(KEY_SPACE)
        step(.371)
        await photo("slice")
        step(.403)
        check(pour.selected(1),"mother has two")
        if "double" in flags:
            keys.press(KEY_1)
            step(.821)
            check(pour.selected(0),"two each")
        await photo("mom")
    keys.press(KEY_E)
    check(pour.served,"toast")
    j=0
    for t in [4.993,5.342,5.723,5.983,6.221,6.538,6.792,7.147,7.619,8.086,8.413,8.976,9.517,10.946,11.421]:
        step(t-pour.t)
        await photo("cheers"+str(j))
        j+=1
    check(a.action=="" and b.soda,"shutters propped")
    check(11 in b.letters,"old invoice")
    restore_check("soda")
    for k in pour.errors:check(pour.errors[k][0]<.007,k+" grip")
    check(absf(pour.distance-.1319)<.0037,"clink")
    print("Seltzer grips ",pour.errors," distance ",pour.distance)
    await photo("closed")
