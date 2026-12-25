extends "res://tests/sight.gd"
## The inside of the front step, as seen by the following camera.
## The first position is also a common restore after leaving the table.
var centers={
    "kitchen":[-6.60,-.88,-2.58394],
    "oven":[-8.21,.581,-2.29],
    "prep":[-6.499,1.37,3.106],
    "door":[-5.148,-.849,3.818],
    "flour":[-20.619,-6.28,.03],
    "step":[-7.913,-.037,3.153],
    "linen":[-3.266,-.551,.293],
    "box":[-1.621,-.846,-2.813],
    "tray":[-5.382,.957,1.319],
    "lamp":[.67,-1.11,2.214],
    "water":[7.71,.371,.721],
}
var full=12
func run():
    options=OS.get_cmdline_user_args()
    for item in options:
        if item.begins_with("prefix="):out=item.substr(7)
        if item.begins_with("n="):full=int(item.substr(2))
    g=Game.new()
    g.test_mode=true
    g.benchmark=true
    g.no_input=true
    g.saving_disabled=true
    root.add_child(g)
    await g.booted
    await process_frame
    g.play()
    g.film.skip()
    g.touch="touch" in options
    g.ui.visible="touch" in options
    b=g.book
    c=g.lens
    h=g.hero
    b.day=2
    b.delivered=true
    b.rang=true
    b.home=true
    b.water=true
    b.milled=true
    b.shaken=7
    b.fruit_bits=63
    b.picked=[true,true,true]
    b.tray=[0]
    g.sync()
    step(3.179)
    for k in centers:
        if "all" not in options and k not in options:continue
        var input=centers[k]
        var at=g.land.at(input[0],input[1])
        if not g.nav.navigable(at):at=g.nav.snap(at)
        for j in full:
            if "choose" in options and not str(j) in options:continue
            var a=input[2]+TAU*float(j)/float(full)
            h.warp(at,.0)
            c.snap_angle(a,.296)
            c.pursuit(.0)
            step(1.31 if j==0 else .743)
            var direction=(c.cam.position-c.focus).normalized()
            var limit=g.nav.camera_space(c.focus,direction,c.goal_radius,true)
            print(k,j,"  pivot ",c.focus," cam ",c.cam.position," wall ",snappedf(limit,.01)," aperture ",snappedf(c.aperture,.01)," kiln ",snappedf(c.kiln.level,.01))
            await git(k+str(j))
    g.sound.stop_all()
    print("PORCH ",shown," views")
    quit(0 if shown else 1)
