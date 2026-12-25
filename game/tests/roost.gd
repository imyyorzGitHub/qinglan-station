extends "res://tests/porch.gd"
## Inspect the new pennons, closed lids, approach and flight kinematics.
const Bird=preload("res://actors/sugar.gd")
func run():
    flags=OS.get_cmdline_user_args()
    prefix="roost"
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
    g.lens.cam.near=.032
    p.stage=g.galley.table_pos+Vector3(.23,1.26,.081)
    var bird=Bird.new()
    g.town.add_child(bird)
    bird.position=p.stage
    bird.hatch(g)
    var y=Vector3(.0,.134,.0)
    var foot_error=.0
    await shot("side",Vector3(.514,.083,.132),y,34.)
    await shot("front",Vector3(.319,.064,.487),y,33.)
    await shot("back",Vector3(-.214,.274,-.489),y,34.)
    await shot("bill",Vector3(-.195,.028,.221),Vector3(.0,.19,.063),29.)
    print("Joints ",bird.slot.size()," ankle ",bird.joint("FootL")," toes ",bird.joint("FootRToe3").origin," nape ",bird.joint("Nod").origin)
    for t in 39:
        bird.tuck=sin(float(t)*PI/38.)
        bird.aim=Vector3(.531,.041,.341)*bird.tuck
        bird.blink=smoothstep(.4,.91,bird.tuck)
        bird.sing=bird.tuck
        bird.pose(.025)
        var err=absf(bird.joint("FootR").origin.y-.00519)
        check(err<.0001,"balance")
        foot_error=maxf(err,foot_error)
        if t==18:
            await shot("blink",Vector3(.25,.021,.416),Vector3(.0,.145,.04),34.)
    bird.aim=Vector3.ZERO
    for j in 10:
        var s=float(j)/9.
        bird.airborne=s
        bird.span=s
        bird.beat=PI*1.47
        bird.pose(.0)
        if j in [2,4,6,9]:await shot("wing"+str(j),Vector3(.386,.361,-.748),y,32.6)
    bird.effort=1.
    for i in 40:
        bird.beat=i*TAU/40.
        bird.pose(.0)
        var z=bird.joint("WingL18").origin
        var a=bird.joint("WingR18").origin
        check((a*Vector3(-1.,1.,1.)).distance_to(z)<.0001,"wing symmetry")
        if i%10==0 or i%10==5:await shot("soar"+str(i),Vector3(.684,.22,.537),y,42.)
    bird.flare=1.
    bird.effort=.21
    bird.beat=.648
    bird.pose(.0)
    await shot("land",Vector3(.377,.172,.631),y,37.)
    print("Height drift ",foot_error*1000.," mm. Sugar ",calls," checks ",bad," issues")
    g.sound.stop_all()
    g.queue_free()
    await process_frame
    quit(1 if bad else 0)
