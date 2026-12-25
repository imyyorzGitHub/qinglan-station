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
func at_window():pass
