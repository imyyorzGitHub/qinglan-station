extends "res://tests/porch.gd"
## View both cross-sections in their actual shaders. Check that the
## roll and pie have a real bite on the edge towards the buyer.
func measure(who,limit):
    var kit=g.town.kit
    var source=kit.parts[who][0]
    var mesh=source[1]
    var points=mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
    var nearest=.0
    var outer=.0
    for point in points:
        var t=source[2]*point
        if absf(t.x)<.009 and t.y<.057 and t.y>.034:nearest=maxf(nearest,-t.z)
        outer=maxf(outer,t.z)
    print(who," dent ",nearest," crust ",outer)
    check(nearest>.021 and nearest<=limit and outer-nearest>.034,"crescent on "+who)
func run():
    flags=OS.get_cmdline_user_args()
    prefix="wafer"
    for option in flags:
        if option.begins_with("prefix="):prefix=option.substr(7)
    g=Game.new()
    g.test_mode=true
    g.no_input=true
    g.benchmark=true
    root.add_child(g)
    await g.booted
    g.play()
    f=g.film
    p=f.porch
    f.skip()
    g.advance(.04)
    var kit=g.town.kit
    check(kit.parts.has("Uchiwa"),"workshop")
    measure("NibbledRoll",.068)
    measure("NibbledPie",.076)
    if DisplayServer.get_name()!="headless":
        g.ui.hide()
        g.fade=.0
        g.lens.cam.near=.033
        var stage=g.galley.table_pos+Vector3(.14,1.086,.124)
        p.stage=stage
        var paper=kit.make("Doily",g,stage)
        for kind in ["Pie","Roll"]:
            var item=kit.make("Nibbled"+kind,paper,Vector3.UP*.003)
            kit.make("Broken"+kind,item)
            for j in item.get_children():
                if j is MeshInstance3D:j.lod_bias=4.
            await shot(kind,Vector3(-.151,.209,-.271),Vector3.UP*.063,32.)
            await shot(kind+"side",Vector3(.096,.079,-.29),Vector3.UP*.064,31.)
            await shot(kind+"top",Vector3(.0,.352,-.084),Vector3.UP*.045,45.)
            item.free()
        paper.free()
        var fan=kit.make("Uchiwa",g,stage)
        await shot("fan",Vector3(.0,.249,.717),Vector3.UP*.119,35.)
        await shot("back",Vector3(-.373,.176,-.612),Vector3.UP*.119,35.)
        fan.free()
    print("Baked ",calls," checks ",bad," errors")
    g.sound.stop_all()
    quit(1 if bad else 0)
