extends "res://tests/crossing.gd"
func run():
    flags=OS.get_cmdline_user_args()
    prefix="galley"
    for opt in flags:
        if opt.begins_with("prefix="):prefix=opt.substr(7)
    g=Game.new()
    g.test_mode=true
    g.benchmark=true
    g.no_input=true
    root.add_child(g)
    await g.booted
    b=g.book
    f=g.fairs
    h=g.hero
    keys=g.hands
    g.play()
    g.film.skip()
    b.delivered=true
    b.water=true
    b.gates=[0,2,0]
    sell([0,0,1,1])
    b.mend()
    b.rang=true
    b.home=true
    b.cat_friend=true
    b.letters=[4]
    b.clothes=1
    if "late" not in flags:b.dawn()
    g.sync()
    step(.44)
    g.state("prep")
    h.warp(g.land.at(-6.5,-.683),.0)
    g.ui.hide()
    var model=preload("res://actors/ferry_tools.gd").new()
    model.setup(g)
    model.assemble()
    model.basket.show()
    if "hands" in flags:
        await exercise(model)
        model.clear()
        end_trip()
        return
    for view in [0,1,4,2,5,3,0]:
        var done=not model.stowed.is_empty()
        if view==3:
            model.pack(0,3)
            model.pack(1,3)
            model.pack(0,3)
        if view==4:model.refresh_juice(.347,1.064,.483,.0,.06)
        if view==2:model.refresh_juice(.989,6.311,1.,1.,.06)
        if view==5:model.refresh_mould(.819,.764,false)
        if view==3:model.refresh_mould(.0,1.,true)
        model.view(view,.0)
        step(.453)
        await photo("shot"+str(view)+("b" if done else ""))
    model.clear()
    end_trip()
func exercise(m):
    var baker=preload("res://actors/commis.gd").new()
    baker.begin(g,m)
    for view in [1,0]:
        baker.walk_to(view)
        m.view(5 if view else 4,.0)
        for i in 136:
            var t=clampf((i-45.)/89.,.0,1.)
            if view:m.refresh_mould(t,.0,false)
            else:m.refresh_juice(t,t*TAU*2.,t,t,.016)
            baker.preparing(.016,1.)
            g.lens.tick(.016)
            if i==83 and view==0:m.view(1,.0)
            if i==99 and not view and "camera" in flags:
                await camera_angles(m)
                m.view(1,.0)
            if i in [49,71,86,99,117,135]:await photo(("iron" if view else "mill")+str(i))
    for j in [0,1,0]:m.pack(j,3)
    baker.present()
    for i in 264:
        baker.handoff(i*.016,.016)
        g.lens.tick(.016)
        if i in [27,61,87,109,121,143,167,190,216,254]:await photo("gift"+str(i))
    print("Contact ",baker.errors)
    baker.stop()
func camera_angles(m):
    var alt=[Vector3(-1.741,.944,1.137),Vector3(-.04,.99,1.31),Vector3(.412,1.131,.831),Vector3(.705,.889,.849),Vector3(.969,.811,.64),Vector3(1.161,.704,.433),Vector3(.81,.774,1.104),Vector3(.951,1.136,.611),Vector3(.703,1.145,1.217)]
    for j in alt.size():
        g.lens.staging(m.root.to_global(alt[j]),m.root.to_global(Vector3(-.673,.238,-.097)),40.709,.0)
        g.lens.tick(.016)
        await photo("angle"+str(j))
