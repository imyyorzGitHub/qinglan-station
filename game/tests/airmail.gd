extends "res://tests/scribe.gd"
## Follow the roll through departure and touchdown. Take the same
## measurements at several rates and with the landing pilot disabled.
var carrier=preload("res://actors/messenger.gd").new()
var trip=carrier.crossing
var arc=carrier.path
var post=carrier.post
var camera
var dove
var prev=Vector3.ZERO
var old_dir=Vector3.ZERO
var peak=.0
var peak_delta=.0
var near1=999.
var at=""
var off={}
var proof=1
var screen=Vector2.ZERO
func measure(id,t,out=true):
    g.lens.tick(step)
    var k=dove.position
    var rate=(k-prev)/step
    var acc=rate.distance_to(old_dir)/step
    if acc>peak_delta:
        peak_delta=acc
        at=id+str(t)
    peak=maxf(peak,rate.length())
    prev=k
    old_dir=rate
    var aimed=dove.to_global(Vector3(.0,.144,.0))
    var z=camera.position.distance_to(aimed)
    near1=minf(near1,z-camera.near)
    check(aimed.is_finite() and camera.basis.is_finite(),"stable")
    check(rate.length()<19.4,"speed")
    screen=camera.unproject_position(aimed)/root.get_visible_rect().size
    if out:
        var clipped=camera.is_position_behind(aimed) or screen.x<.0 or screen.y<.0 or screen.x>1. or screen.y>1.
        if clipped:
            if not id in off:off[id]=[]
            if off[id].size()<4:off[id].append([t,screen])
    if "report" in flags and t%3==0:
        print(id," ",t," at ",k.snapped(Vector3.ONE*.01)," v ",snappedf(rate.length(),.01)," roll ",snappedf(g.lens.roll,.1)," seen ",screen.snapped(Vector2.ONE*.01))
func photo(id,j):
    if DisplayServer.get_name()=="headless":return
    var key=id+str(j)
    if "all" not in flags and key not in flags:return
    g.ui.hide()
    g.town.kit.distance_models(camera.position,g.prefs.quality)
    await shot(key)

func delivery():
    writer.begin(g,proof)
    writer.move(step,7.)
    writer.move(step,13.)
    g.lens.staging(writer.eye,writer.look,writer.fov,.0)
    var spot=g.posthouse
    camera=g.lens.cam
    dove=spot.bird
    prev=dove.position
    carrier.setup(g,writer)
    for j in ceili(3./step):
        var done=carrier.pick(step,j*step)
        measure("pick",j,false)
        await photo("pick",j)
        if done:break
    carrier.open_hand()
    for j in ceili(5./step):
        var done=carrier.summon(step,j*step)
        measure("call",j)
        await photo("call",j)
        if done:break
    check(carrier.hop.done,"arrives at hand")
    for j in ceili(1.26/step):
        var k=j*step
        carrier.greet(step,k,pow(maxf(.0,sin(k*2.57)),3.))
        measure("hello",j)
        await photo("hello",j)
    carrier.start_loading()
    for j in ceili(2.6/step):
        var done=carrier.load_ring(step,j*step)
        measure("load",j,not carrier.close)
        await photo("load",j)
        if done:break
    check(post.issued and spot.insert.visible and not post.page.node.visible,"secured to ankle")
    carrier.dispatch()
    print("Lift ",actor.position," ",actor.rotation.y," bird ",dove.position," toward ",arc.end_at.origin," spans ",arc.span)
    for j in ceili(6./step):
        var done=carrier.lift(step)
        measure("lift",j)
        await photo("lift",j)
        if done:break
    check(arc.done,"leaves")
    var r=trip.road
    check(r.position.distance_to(dove.position)<.071,"in flight")
    print("Exit ",dove.position," facing ",dove.basis.z," target ",r.position," ",r.velocity)
    var complete=false
    if "tour" in flags:r.pilot(r.SIGHT)
    else:r.pilot(r.HOME)
    for j in ceili(34./step):
        trip.run(step,Vector2.ZERO)
        measure("cruise",j)
        await photo("cruise",j)
        if r.near and "drop" in flags:r.request()
        if r.landing:
            complete=true
            break
    check(complete,"finds home")
    print("In ",dove.position," speed ",old_dir)
    carrier.expect()
    print("Catch ",carrier.pu.position," aligned ",arc.gate," for ",arc.end_at.origin," steps ",arc.start_run," + ",arc.DROP)
    for j in ceili(7./step):
        var done=carrier.swoop(step)
        measure("dive",j)
        await photo("dive",j)
        if done:break
    check(arc.done,"caught")
    check(dove.position.distance_to(post.arm.perch.origin)<.001,"in Pu's hand")
    for j in ceili(1.25/step):
        carrier.greet(step,j*step)
        measure("receive",j)
        await photo("receive",j)
    carrier.start_loading()
    for j in ceili(2.6/step):
        var done=carrier.load_ring(step,j*step)
        measure("open",j,not carrier.close)
        await photo("open",j)
        if done:break
    check(not spot.insert.visible and post.page.node.visible,"recovered")
    carrier.upward()
    for j in ceili(6.86/step):
        var t=j*step
        carrier.read(step,t,maxf(.0,t-4.376))
        measure("read",j,false)
        await photo("read",j)
    check(spot.depot.distance_to(dove.position)<.001,"on ledge")
    check(carrier.reader.tip_gap<.00071 and post.max_load<.00024,"grips")
    check(post.page.node.get_parent()==g.town,"note in town")
    carrier.clear()
    writer.finish()
    check(post.page.node.get_parent()==writer.box1.root,"back to case")
    check(off.is_empty(),"frames")
    print("Offscreen ",off," speed ",peak," peak acceleration ",peak_delta," ",at," closest lens ",near1)
func run():
    flags=OS.get_cmdline_user_args()
    prefix="dove"
    for option in flags:
        if option.begins_with("prefix="):prefix=option.substr(7)
        if option.begins_with("proof="):proof=option.substr(6).to_int()
        if option.begins_with("fps="):step=1./float(option.substr(4))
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
    RenderingServer.global_shader_parameter_set("follow_view",.0)
    g.posthouse.active=true
    g.posthouse.bird.show()
    p.stage=g.land.at(1.86,2.02)
    actor=g.hero.body
    actor.position=p.stage
    var toward=g.posthouse.atop-p.stage
    actor.rotation.y=atan2(toward.x,toward.z)-1.39
    actor.carry_object()
    if "evening" in flags:g.land.daylight(.94)
    else:g.land.daylight(.354)
    if "reduced" in flags:g.prefs.reduced=true
    await delivery()
    print("Air mail ",calls," tests ",bad," issues")
    g.sound.stop_all()
    g.queue_free()
    await process_frame
    quit(int(bad>0))
