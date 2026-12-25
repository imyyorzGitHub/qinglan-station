extends "res://tests/porch.gd"
## Walk to all the places on the islet. The same goals are available by
## hand, on the touch trail, and via the shortcut to the next errand.
var shore
var sites={}
var clock=.0
var feet=[]
var camera
var at_point=""
func run():
    prefix="citron"
    flags=OS.get_cmdline_user_args()
    for opt in flags:
        if opt.begins_with("prefix="): prefix=opt.substr(7)
        if opt.begins_with("fps="): step=1./float(opt.substr(4))
    g=Game.new()
    g.benchmark=true
    g.no_input=true
    g.test_mode=true
    root.add_child(g)
    await g.booted
    await process_frame
    f=g.film
    p=f.porch
    h=g.hands
    x=g.hero.body
    spend(.736)
    h.press(KEY_ENTER)
    f.skip()
    spend(3.07)
    x.carry_object()
    x.hold=.0
    camera=g.lens.cam
    shore=g.town.isle
    sites=shore.locations
    g.land.daylight(.276 if "peach" not in flags else .681)
    g.ui.hide()
    g.hero.warp(sites.lark,0.)
    x.tick(.11,.0)
    for j in 18:tick(step)
    await see("inlet",Vector3(5.71,5.216,-26.5),Vector3(-.176,2.673,-.677),36.)
    await see("flight",Vector3(12.437,21.616,-16.137),Vector3(-.87,1.427,-1.077),44.)
    await see("seaward",Vector3(-1.963,8.273,10.071),Vector3(2.864,2.91,.0),46.)
    await see("town",Vector3(.0,4.823,1.246),Vector3(1.27,2.44,-11.079),38.)
    await see("mooring",Vector3(-3.627,2.444,-18.788),Vector3(-1.56,1.416,-12.56),44.)
    check(not g.nav.inside(sites.lark.x,sites.lark.z),"clear mooring")
    for key in ["rocks","brine","lemon0","lemon1","lemon2","kiosk","turn","lark"]:
        var dest=sites[key]
        var way=g.nav.route(x.position,dest)
        var start=x.position
        check(way.size()>0,key+" reachable")
        if "report" in flags:print(key," from ",start," to ",dest," ",way)
        g.hero.cancel()
        g.hero.go(dest)
        for j in ceili(14./step):
            tick(step)
            if g.hero.arrived or g.hero.invalid:break
        check(x.position.distance_to(dest)<.439,"arrived "+key+" "+str(x.position))
        check(g.hero.grounded,"on floor")
        for j in range(ceili(.417/step)):tick(step)
        if key=="lark":x.rotation.y=-1.84
        if key=="brine":x.rotation.y=1.36
        if key.begins_with("lemon"):
            var v=shore.gnarl[int(key[-1])]-x.position
            x.rotation.y=atan2(v.x,v.z)
            print("arm offset ",key," ",v)
        if key=="kiosk":x.rotation.y=.0
        x.tick(step,.0)
        if key=="kiosk":
            await see("closed",Vector3(5.326,5.61,-1.313),Vector3(3.46,5.704,4.566),39.)
            shore.lid=1.
            shore.tick(1.,clock)
            check(shore.taps.size()==2 and shore.shutter.rotation.x<-1.44,"soda window open")
            check(shore.taps[0].global_position.distance_to(shore.taps[1].global_position)>.52,"two spouts")
            await see("open",Vector3(.547,5.624,-.167),Vector3(3.046,5.241,4.241),37.)
            await see("window",Vector3(3.94,5.234,1.636),Vector3(3.186,5.181,4.17),32.)
        if key=="brine":
            await see("salt",Vector3(1.513,2.331,-8.927),Vector3(3.521,1.817,-4.838),42.)
        if key=="lemon0":
            await see("fruit",Vector3(-1.313,2.956,-2.912),Vector3(-4.564,3.051,-1.372),39.)
        if key=="lemon2":
            await see("leaves",Vector3(-5.316,3.967,-.732),Vector3(-5.43,3.237,3.417),46.)
        RenderingServer.global_shader_parameter_set("girl_position",x.position)
        g.lens.snap_angle(x.rotation.y+.45,.29,4.1)
        g.lens.pursuit(.0)
        for j in 21:g.lens.tick(step)
        await capture(key)
    print("Grove walk: ",calls," checks, errors ",bad)
    # Let the mixer retire the last fruit and footstep streams before
    # SceneTree exits, including when no rendering frames were requested.
    g.sound.stop_all()
    g.queue_free()
    await process_frame
    await process_frame
    quit(1 if bad else 0)
func tick(dt):
    clock+=dt
    shore.tick(dt,clock)
    g.hero.tick(dt,Vector2.ZERO,.0,false,false)
    g.life.tick(dt,x.position)
func capture(tag):
    if DisplayServer.get_name()=="headless" or ("all" not in flags and tag not in flags): return
    g.town.kit.distance_models(camera.position,g.prefs.quality)
    await process_frame
    await RenderingServer.frame_post_draw
    root.get_texture().get_image().save_png("res://../build/"+prefix+"-"+tag+".png")
func see(tag,point,aim,z):
    var origin=Vector3(22.,.0,117.)
    g.lens.staging(point+origin,aim+origin,z,.0)
    g.lens.tick(.0)
    await capture(tag)
