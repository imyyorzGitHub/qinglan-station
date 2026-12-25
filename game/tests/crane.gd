extends "res://tests/porch.gd"
## Inspect the woodcuts, corners and the two sides of the opened boat.
const Boat=preload("res://actors/chart.gd")
func run():
    flags=OS.get_cmdline_user_args()
    prefix="crane"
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
    g.ui.hide()
    g.fade=.0
    var cam=g.lens.cam
    cam.near=.033
    p.stage=g.galley.table_pos+Vector3(.23,1.26,.081)
    var boat=Boat.new().mount(g,1)
    boat.node.position=p.stage
    for m in [.0,.324,.836,1.,1.487,2.,2.329,2.766,3.,3.57,4.,4.473,5.,5.57,6.,6.461,6.76,7.]:
        boat.place(m)
        check(boat.node.mesh.get_surface_count()==1,"single sheet")
        var head="f"+str(roundi(m*100.))
        await shot(head,Vector3(.103,.109,.598 if m<3.1 else .387),Vector3.ZERO,32.)
    for k in 4:
        boat.tint(k)
        await shot("ship"+str(k),Vector3(.096,.124,.337),Vector3.UP*.025,27.)
    await shot("back",Vector3(-.111,.039,-.339),Vector3.UP*.025,24.)
    await shot("inside",Vector3(.0,.348,-.048),Vector3.UP*.027,25.)
    print("Paper ",calls," checks ",bad," issues")
    g.sound.stop_all()
    g.queue_free()
    await process_frame
    quit(1 if bad else 0)
