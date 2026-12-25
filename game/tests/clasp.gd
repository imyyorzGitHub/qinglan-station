extends "res://tests/scribe.gd"
## The rolled sheet and its empty cradle stay with their own character.
var post=preload("res://actors/tiny_post.gd").new()
var peak=.0
var twist=.0
var at=.0
var far=.0
var left
var right
var shell
func set_prev():
    left=actor.bone("HandL")
    right=actor.bone("HandR")
    shell=post.page.node.global_transform
func sample(t):
    var l=actor.bone("HandL")
    var r=actor.bone("HandR")
    var a=left.origin.distance_to(l.origin)
    var b=right.origin.distance_to(r.origin)
    var speed=maxf(a,b)/step
    if peak<speed:
        peak=speed
        at=t
    var angle=l.basis.get_rotation_quaternion().angle_to(left.basis.get_rotation_quaternion())
    angle=maxf(angle,r.basis.get_rotation_quaternion().angle_to(right.basis.get_rotation_quaternion()))
    if angle>twist:
        twist=angle
        far=t
    if t>=.0:
        var centre=post.page.axis()
        var prev=shell*centre
        var now=post.page.node.to_global(centre)
        check(now.distance_to(prev)/step<1.7,"letter stays with the hand")
    if actor==g.hero.body:
        var joints=[]
        for side in ["L","R"]:
            var hand=actor.bone("Hand"+side)
            var diff=hand.origin-actor.bone("Fore"+side).origin
            var angle1=diff.angle_to(-hand.basis.y)
            joints.append(roundi(rad_to_deg(angle1)))
        check(joints.max()<78,"comfortable wrist")
        if "angles" in flags:print("angles %.3f "%t,joints," L ",l.origin," R ",r.origin)
    set_prev()
func reverse(pu):
    var a=actor.name
    peak=.0
    twist=.0
    at=.0
    far=.0
    post.tune=.0
    if pu:
        post.holding(.0,.0)
    else:
        for i in 10:post.waiting(.033,1.+i*.033)
    set_prev()
    var z=post.TRAVEL
    var n=ceili(z/step)
    for j in n+1:
        var sample1=j*z/n
        var t=post.TRAVEL-sample1 if pu else sample1
        var u=post.draw(z/n,sample1)
        if not j:set_prev()
        sample(sample1)
        if "pose" in flags and j%8==0:
            print(a," t%.2f "%[t],"L ",left.origin," R ",right.origin," paper ",post.in_hand.origin," max ",post.max_gap)
        if pu and not "both" in flags:continue
        var bkt=roundi(t*10.)
        if j==roundi(n*(z-bkt*.1 if pu else bkt*.1)/z):
            if bkt in [0,3,5,8,10,11,12,13,15,18,21]:
                await detail(a+str(bkt),Vector3(-.27,.029,1.172),Vector3(.022,1.131,.175),36.)
            if bkt in [6,8,9,10,11,12,14,16,18]:
                var look_at=actor.to_local(post.shelf.carrier().origin)
                var camera=Vector3(.021,.042,.493)
                await detail(a+"w"+str(bkt),camera,look_at,38.)
                await detail(a+"t"+str(bkt),Vector3(-.069,-.021,.187),look_at,37.)
                if bkt in [6,8,9,10,11,12,14,16]:
                    var basis=actor.global_basis.inverse()*post.shelf.carrier().basis
                    await detail(a+"s"+str(bkt),basis*Vector3(-.053,.018,.191),look_at,39.)
                    await detail(a+"z"+str(bkt),basis*Vector3(.13,.038,.037),look_at,40.)
                    await detail(a+"m"+str(bkt),basis*Vector3(.124,.017,.061),look_at,42.3)
                    await detail(a+"n"+str(bkt),basis*Vector3(-.135,.031,.044),look_at,39.5)
    print(a," drift ",post.max_gap," tip ",post.max_tip," arm ",post.arm.max_gap," contact ",post.max_load," max speed ",peak," at ",at," angle ",rad_to_deg(twist)," at ",far)
    check(post.max_gap<.001 and post.max_tip<.001,"wrist reach")
    check(post.max_load<.00025,"attachment")
    check(post.arm.max_gap<.00071,"support")
    check(peak<3.17,"smooth arms")

func round_trip():
    g.lens.roll=.0
    writer.move(.04,7.)
    writer.move(.021,13.)
    post.setup(g,actor,writer)
    set_prev()
    for j in 61:
        var t=post.pick(step,j*post.PICK/60.)
        sample(-1.+minf(.99,t))
        if j in [0,9,16,21,34,40,52,60]:
            var at1=post.in_hand.origin
            var pt=writer.seat.basis
            await detail("lift"+str(j),pt*Vector3(-.147,-.017,.249),at1,37.)
            await detail("body"+str(j),Vector3(-.181,.023,1.436),Vector3(.0,1.007,.174),34.)
    print("Lift ",peak," ",at," max ",post.max_gap," ",post.max_tip," angle ",rad_to_deg(twist)," at ",far)
    check(post.max_gap<.001,"wrist")
    for j in 41:post.landing(step,j*step,j/40.)
    post.bird.perch_at(post.arm.perch)
    await reverse(false)
    post.stowed()
    post.release()
    actor.hide()
    actor=g.crowd.where("pu")
    actor.position=p.stage
    actor.rotation.y=.57
    actor.carry_object()
    actor.show()
    post.receive(actor)
    post.bird.perch_at(post.arm.perch)
    post.max_gap=.0
    post.max_tip=.0
    await reverse(true)
    await opening()

func run():
    flags=OS.get_cmdline_user_args()
    prefix="clasp"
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
    RenderingServer.global_shader_parameter_set("follow_view",.0)
    p.stage=g.land.at(-4.13,2.67)
    actor=g.hero.body
    actor.position=p.stage
    actor.rotation.y=.58
    actor.carry_object()
    step=1./60.
    writer.begin(g,3)
    await round_trip()
    print("Clasp ",calls," checks ",bad," issues")
    g.sound.stop_all()
    g.queue_free()
    await process_frame
    quit(int(bad>0))

func opening():
    var reader=preload("res://actors/postboy.gd").new()
    post.bird.hide()
    reader.begin(g,post)
    peak=.0
    twist=.0
    var prev=post.page.node.global_transform
    for i in 322:
        var s=step*i
        reader.step(step,s,maxf(.0,s-3.692))
        var neo=post.page.node.global_transform
        var d=neo.origin.distance_to(prev.origin)
        if i>0:check(d<.019,"unrolling")
        prev=neo
        if not i:set_prev()
        sample(-1.-s)
        if i in [0,11,24,32,40,46,55,69,84,98,115,132,153,183,227,268]:
            await detail("read"+str(i),Vector3(-.311,.047,1.33),Vector3(.0,1.152,.162),37.)
            await detail("close"+str(i),Vector3(-.105,.039,.611),Vector3(.0,1.006,.238),39.)
            var h=reader.frame.basis.orthonormalized()
            var at=reader.frame.origin
            g.lens.cam.near=.146
            await shot("pu"+str(i),actor.basis*h*Vector3(-.003,.016,.27),actor.to_global(at)-p.stage,34.)
            if i in [183,268]:
                await detail("wide"+str(i),Vector3(.321,.086,2.411),Vector3(.0,.897,.095),39.)
                await detail("angle"+str(i),Vector3(.59,.081,.843),Vector3(.0,1.155,.162),36.)
                await detail("note"+str(i),h*Vector3(.045,.0,.177),at,35.)
                await detail("reverse"+str(i),h*Vector3(-.196,.041,.254),at,36.)
    print("Reading. Gap ",reader.gap," tips ",reader.tip_gap," speed ",peak," at ",at," max angle ",rad_to_deg(twist)," at ",far," bend ",reader.arc," holds ",reader.grips)
    check(reader.tip_gap<.0007 and reader.arc.max()<64.,"grip")
    check(peak<2.31,"pages")
    g.hands.hidden=false
    reader.clear()
